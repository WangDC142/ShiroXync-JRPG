shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform sampler2D glass: hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D zbuf: hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D lane : filter_linear, repeat_disable;
uniform vec4 lane_window = vec4(0.);
uniform float lane_depth = -1.;
uniform vec2 hero_uv=vec2(.5,.72);
uniform float focus=19.45;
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
 float far_coc=smoothstep(2.38,5.98,diff)*2.41;
 float near_coc=smoothstep(3.51,6.41,-diff)*3.48;
 float rim=max(smoothstep(.82,.997,uv.y)*2.65,(1.-smoothstep(.0,.159,uv.y))*2.13);
 float protect=smoothstep(.91,1.45,length((uv-hero_uv)/vec2(.061,.125)));
 float coc=max(max(far_coc,near_coc),rim)*focus_strength*protect;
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
 // Local warm bloom, without letting the bright pixels overtake the sprite.
 vec3 glow=hot(c)*.137;
 vec2 rad=unit_px*3.41;
 for(int j=0;j<6;j++){
  float a=float(j)*1.04719755+.21;
  vec2 dir=vec2(cos(a),sin(a));
  glow+=hot(texture(glass,uv+dir*rad).rgb)*.054;
  glow+=hot(texture(glass,uv-dir.yx*rad*2.34).rgb)*.032;
 }
 c+=glow*vec3(.68,.618,.48);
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
 c=c*vign*tone+vec3(grain-.5)*.003;
 ALBEDO=clamp(c+flash*vec3(.66,.76,.89),vec3(0.),vec3(1.));
 ALPHA=1.;
}
