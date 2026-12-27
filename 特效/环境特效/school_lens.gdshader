shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform sampler2D glass: hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D zbuf: hint_depth_texture, filter_nearest, repeat_disable;
// School only. The existing screen pass runs before the transparent effects and HUD.
uniform vec3 room_origin;
uniform mat3 room_inverse=mat3(1.);
uniform vec2 player_foot;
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
 if(z<=0.) discard;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 vec3 ndc=vec3(uv,z)*2.-1.;
 #else
 vec3 ndc=vec3(uv*2.-1.,z);
 #endif
 vec4 v=INV_PROJECTION_MATRIX*vec4(ndc,1.);
 // Work in room space so pitch, aspect and the player's steps cannot shift the focal band.
 vec3 p=room_inverse*((INV_VIEW_MATRIX*vec4(v.xyz/v.w,1.)).xyz-room_origin);
 float side=smoothstep(2.65,3.93,abs(p.x));
 float cases=side*smoothstep(3.28,4.53,p.z);
 float rafters=smoothstep(2.88,4.22,p.y)*smoothstep(1.35,4.74,p.z);
 float panes=smoothstep(4.15,4.66,-p.z)*smoothstep(1.13,1.63,p.y);
 // Keep the board and instructor in focus. The pupil is inside the sharp middle band.
 panes*=max(side,smoothstep(2.89,3.35,p.y));
 float radius=max(2.76*max(cases,rafters),1.27*panes)*focus_strength;
 // Walker quads lean back by .204 radians. Exclude the sprite plane, even beside a cabinet.
 float plane=abs(p.z-player_foot.y+.207*p.y);
 if(abs(p.x-player_foot.x)<1.34 && p.y<2.24)radius*=smoothstep(.06,.13,plane);
 vec3 c=texture(glass,uv).rgb;
 vec2 unit_px=vec2(.00078125,.00138889);
 if(radius>.01 && z>0.) {
  vec2 step_uv=radius*vec2(1./(720.*VIEWPORT_SIZE.x/VIEWPORT_SIZE.y),1./720.);
  vec3 sum=c*2.;
  vec2 dir=vec2(.9238795,.3826834);
  for(int i=0;i<8;i++){
   sum+=texture(glass,uv+dir*step_uv*((i%2==0)?1.:.55)).rgb;
   dir=mat2(vec2(.7071068,.7071068),vec2(-.7071068,.7071068))*dir;
  }
  c=sum*.1;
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
 c+=glow*vec3(.83,.74,.53);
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

