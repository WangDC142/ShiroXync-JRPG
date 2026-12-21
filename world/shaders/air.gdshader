shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled, shadows_disabled;
global uniform float night_mix;
global uniform vec3 player_world;
global uniform int province;
global uniform float trip_focus;
uniform sampler2D noise_map:filter_linear_mipmap, repeat_enable;
varying vec2 drift;
uniform int kind=0;
uniform float bottom=-1.79;
varying vec4 col;
varying float alpha;
varying float spin;
#include "res://world/shaders/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

 vec4 k=INSTANCE_CUSTOM;
 float t=TIME*mix(.071,.139,k.b)+k.r;
 float f=fract(t);
 vec3 center=MODEL_MATRIX[3].xyz;
 float size=mix(.038,.11,k.g);
 float rot=TIME*.95+6.28*k.r;
 vec3 offset=vec3(0.);
 alpha=1.;
 if(kind==0) {
  offset=vec3(sin(rot*.63)*.88+.65*f,3.5-3.46*f,cos(rot*.43)*.81);
  size*=mix(.78,1.18,k.b);
  alpha=smoothstep(.0,.12,f)*(1.-smoothstep(.78,.995,f))*.89;
  col=vec4(mix(vec3(.83,.27,.08),vec3(1.,.80,.23),k.a),1.);
 }else if(kind==1){
  offset=vec3(sin(rot*.44)*.68,.67+sin(rot*.83)*.54+k.a*2.36,cos(rot*.58)*.59);
  size=mix(.015,.069,k.g);
  alpha=(.51+.43*sin(rot*2.2))*(.77+.23*night_mix);
  col=vec4(mix(vec3(1.,.94,.61),vec3(.68,.98,.86),night_mix*k.a),1.);
 }else if(kind==2){
  offset=vec3(.72*f+sin(rot+.75*f)*.17,f*2.21,cos(rot)*.128);
  size=mix(.34,1.21,f);
  col=vec4(mix(vec3(.858,.827,.788),vec3(.34,.43,.56),night_mix),1.);
  alpha=.27*sin(f*3.142);
 }else if(kind==3){
  f=fract(t*5.9);
  float haze=step(.71,k.a);
  offset=vec3((k.g-.5)*f*(.78+haze*.88),(.35+.64*k.g+haze*.39)*sin(f*3.1415),f*.95+(k.b-.5)*.713);
  size=mix(.135,.702,k.a)+haze*(.66+.43*f);
  col=vec4(mix(vec3(.81,.934,.902),vec3(.31,.52,.62),night_mix),1.);
  alpha=(.58-.315*haze)*sin(f*3.1416);
 }
 drift=k.rg;
 if(kind>=4){
  // Wrap in world space, not camera space. Weather stays put as the camera pans.
  vec2 extent=vec2(48.,46.);
  vec2 flow=vec2(.0);
  if(kind==4)flow=vec2(TIME*1.37,TIME*.44);
  if(kind==5)flow=vec2(-TIME*3.1,TIME*1.13);
  if(kind==6)flow=vec2(TIME*.43,0.);
  if(kind==7)flow=vec2(.13*TIME,-TIME*.13);
  center.xz=player_world.xz+mod(center.xz+flow-player_world.xz+.5*extent,extent)-.5*extent;
  if(kind==4){
   f=fract(TIME*(.087+.063*k.g)+k.r);
   offset=vec3(.59*sin(rot*.91)+.61*f,11.-f*14.,.49*cos(rot*.61));
   size=mix(.018,.094,k.a);
   alpha=mix(.38,.92,k.b)*smoothstep(0.,.093,f)*(1.-smoothstep(.814,1.,f));
   col=vec4(mix(vec3(.911,.971,1.),vec3(.654,.809,.98),night_mix),1.);
  }else if(kind==5){
   f=fract(TIME*(.83+.43*k.g)+k.a);
   offset=vec3(-.82*f,10.93-f*14.,.27*f);
   size=mix(.23,.76,k.b);
   alpha=(.106+.173*k.g)*smoothstep(0.,.04,f)*(1.-smoothstep(.79,.993,f));
   col=vec4(mix(vec3(.71,.86,.97),vec3(.483,.691,.823),night_mix),1.);
  }else if(kind==6){
   offset=vec3(.71*sin(rot*.38),.09+.43*sin(rot*.31)+.142*k.a,.21*cos(rot*.58));
   size=mix(3.7,12.6,k.r);
   alpha=(.113+.16*k.b)*(.86+.14*sin(rot*.5));
   col=vec4(mix(vec3(.584,.703,.715),vec3(.168,.291,.382),night_mix),1.);
  }else if(kind==7){
   offset=vec3(.77*sin(rot*.65),1.15+1.1*sin(rot*.81),.632*cos(rot*.69));
   size=mix(.043,.143,k.g);
   alpha=(.51+.47*sin(rot*2.34))*(.61+.39*night_mix);
   col=vec4(mix(vec3(.251,1.,.883),vec3(.991,.964,.457),k.a),1.);
  }
  alpha*=1.-smoothstep(.82,1.,max(abs(center.x-player_world.x)/24.,abs(center.z-player_world.z)/23.));
 }
 spin=rot;
 vec4 v=VIEW_MATRIX*vec4(center+offset,1.);
 alpha*=smoothstep(9.,15.,-v.z)*(1.-smoothstep(trip_focus+9.,trip_focus+24.,-v.z));
 if(kind==6)alpha*=smoothstep(trip_focus-8.,trip_focus+2.,-v.z);
 vec2 p=VERTEX.xy*size;
 if(kind==0){
  p.x*=.64+.31*sin(2.*rot);
  p=mat2(vec2(cos(rot),sin(rot)),vec2(-sin(rot),cos(rot)))*p;
 }
 if(kind==5){p.x=p.x*.026+p.y*.236;}
 if(kind==6){p.y*=.289;p.x*=1.76;}
 v.xy+=p;
 POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
 vec2 p=2.*(UV-.5);
 float r=length(p);
 float a=alpha;
 if(kind==0){
  if(abs(p.x)+.76*abs(p.y)>.8) discard;
  a*=1.-.41*night_mix;
 }else if(kind==1){a*=1.-smoothstep(.29,.98,r);}
 else if(kind==2){a*=pow(max(0.,1.-r),1.74);}
 else if(kind==4){a*=1.-smoothstep(.21,.96,r);}
 else if(kind==5){a*=smoothstep(.0,.36,UV.y)*(1.-smoothstep(.32,1.,UV.y))*(1.-smoothstep(.22,1.,abs(p.x)));}
 else if(kind==6){a*=pow(max(0.,1.-r),1.21)*texture(noise_map,UV*vec2(.65,.431)+drift+vec2(TIME*.017,.0)).g*1.73;}
 else if(kind==7){a*=(1.-smoothstep(.02,.97,r))*(.58+.57*(1.-smoothstep(.0,.31,r)));}
 else{a*=1.-smoothstep(.01,.99,r);}
 ALBEDO=col.rgb;
 ALPHA=a;
}
