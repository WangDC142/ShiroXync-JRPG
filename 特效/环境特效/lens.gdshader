shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform sampler2D glass: hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D zbuf: hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D lane : filter_linear, repeat_disable;
uniform vec4 lane_window = vec4(0.);
uniform float lane_depth = -1.;
uniform bool terrain_lane=false;
uniform float trail_reveal=0.;
uniform bool layered_foreground=false;
uniform float lane_opacity = 0.;
uniform bool bakery_cutaway=false;
uniform float focus=24.;
uniform float focus_strength=1.;
uniform float tone=1.;
uniform float flash=0.;
uniform float border=.205;
global uniform float night_mix;

void vertex() {
 POSITION=vec4(VERTEX.xy,1.,1.);
}
vec3 hot(vec3 a) {
 return max(a-vec3(.66,.62,.565),vec3(0.));
}
void fragment(){
 vec2 uv=SCREEN_UV;
 // Radius is expressed in pixels at 720p, so framing is stable at every resolution.
 float z=texture(zbuf,uv).r;
 if(bakery_cutaway && z<=0.) discard;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 vec3 ndc=vec3(uv,z)*2.-1.;
 #else
 vec3 ndc=vec3(uv*2.-1.,z);
 #endif
 vec4 v=INV_PROJECTION_MATRIX*vec4(ndc,1.);
 float depth=-v.z/v.w;
 float diff=depth-focus;
 // A small optical circle, followed by selective softening at the frame edge.
 // A true gather works in GL Compatibility, even where screen mips are absent.
 float coc=diff>0.?smoothstep(2.75,13.7,diff)*3.41:smoothstep(2.91,8.83,-diff)*4.45;
 // Ease nearby slope foliage out of focus before it reaches the cutaway.
 if(terrain_lane && diff<0.) coc=max(coc,smoothstep(1.35,6.8,-diff)*4.85);
 float frame=max(smoothstep(.774,1.,uv.y)*3.65,(1.-smoothstep(.0,.209,uv.y))*3.18);
 coc=max(coc,frame)*focus_strength;
 vec3 c=texture(glass,uv).rgb;
 vec2 unit_px=vec2(.00078125,.00138889);
 if(coc>.11) {
  vec2 step_uv=unit_px*coc;
  vec3 rgb=c*1.34;
  float w=1.34;
  vec2 q=vec2(.891,.454);
  mat2 turn=mat2(vec2(-.7373689,.6754903),vec2(-.6754903,-.7373689));
  for(int i=0;i<22;i++) {
   float r=(float(i)+.52)/22.;
   vec3 vcol=texture(glass,uv+q*sqrt(r)*step_uv).rgb;
   float gain=(1.04-.54*r)*(1.+.53*smoothstep(.65,.94,max(max(vcol.r,vcol.g),vcol.b)));
   rgb+=vcol*gain;
   w+=gain;
   q=turn*q;
  }
  c=rgb/w;
 }
 // Town and pass cutaways only. The cave has no overlaid viewport.
 float reveal=0.;
 if(lane_depth>0. && (trail_reveal>0. || depth<lane_depth+(layered_foreground ? .40 : -.18))){
  vec2 at=(uv-lane_window.xy)/lane_window.zw;
  float d=length(at*vec2(1.94,1.69));
  if (d<.86 && max(abs(at.x),abs(at.y))<.499) {
   float cover=0.;
   if(!terrain_lane) for (int i=0;i<9;i++){
    vec2 offset=vec2(float(i%3)-1.,float(i/3)-1.)*vec2(.047,.105);
    vec2 point=lane_window.xy+offset*lane_window.zw;
    float raw=texture(zbuf,point).r;
    #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    raw=2.*raw-1.;
    #endif
    vec4 hit=INV_PROJECTION_MATRIX*vec4(0.,0.,raw,1.);
    cover+=smoothstep(.28,.71,lane_depth+hit.z/hit.w);
   }
   float amount=(1.-smoothstep(.28,.851,d))*smoothstep(.16,.59,lane_depth-depth);
   amount*=terrain_lane ? 1. : .31+.69*smoothstep(.0,4.1,cover);
   // A single banister can cover the face while missing most of the nine
   // taps. Keep the same outer falloff and fade, protecting just the sprite.
   if(layered_foreground) amount=max(amount,(1.-smoothstep(.18,.275,d))*smoothstep(-.40,-.12,lane_depth-depth));
   // Use one continuous image across the bend, including the ground and its shadows.
   float edge=mix(-.18,.84,trail_reveal);
   reveal=(1.-smoothstep(edge-.18,edge,d))*lane_opacity;
   c=mix(c,texture(lane,at+.5).rgb,max(reveal,amount*lane_opacity));
  }
 }
 // Local warm bloom, without letting the bright pixels overtake the sprite.
 vec3 glow=hot(c)*.137;
 vec2 rad=unit_px*3.41;
 for(int j=0;j<6;j++){
  float a=float(j)*1.04719755+.21;
  vec2 dir=vec2(cos(a),sin(a));
  glow+=hot(texture(glass,uv+dir*rad).rgb)*.054;
  glow+=hot(texture(glass,uv-dir.yx*rad*2.34).rgb)*.032;
 }
 c+=mix(glow,hot(c)*.137,reveal)*vec3(.83,.74,.53);
 vec2 offset=(uv-.5)*vec2(1.08,.98);
 float vign=1.-border*smoothstep(.046,.533,dot(offset,offset));
 float l=dot(c,vec3(.248,.638,.114));
 c=mix(vec3(l),c,.957);
 c=(c-.37)*1.035+.38;
 c+=mix(vec3(.011,.021,.042),vec3(.008,.017,.031),night_mix)*(1.-smoothstep(.04,.47,l));
 c+=vec3(.043,.024,-.008)*smoothstep(.28,.93,l)*(1.-night_mix);
 // The long slope of the sky light falls from the upper left.
 float air=(1.-smoothstep(.0,.66,uv.y))*(1.-smoothstep(.20,1.,uv.x));
 c+=vec3(.038,.029,.016)*air*(1.-night_mix);
 float grain=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
 c=c*vign*tone+vec3(grain-.5)*.009;
 ALBEDO=clamp(c+flash*vec3(.66,.76,.89),vec3(0.),vec3(1.));
 ALPHA=1.;
}

