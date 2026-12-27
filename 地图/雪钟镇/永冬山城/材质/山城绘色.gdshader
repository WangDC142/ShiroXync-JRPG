shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled,fog_disabled;
uniform vec3 tint : source_color = vec3(.84);
uniform int finish=0;
#include "res://地图/雪钟镇/永冬山城/材质/山城剖面.gdshaderinc"
varying vec3 wp;
varying vec3 wn;
global uniform float night_mix;
global uniform float trip_focus;
uniform sampler2D paint_tex:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D valley_field:filter_linear_mipmap,repeat_disable;
uniform float span=2.15;
uniform float contrast=1.;
uniform float grain=.46;
uniform float lamp=0.;
uniform float room_light=0.;
uniform vec3 average=vec3(.5);
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 if (hidden_section(wp) || (CAMERA_VISIBLE_LAYERS==262147u && abs(PROJECTION_MATRIX[3][3])<.5 && in_front(wp))) discard;
 vec3 n=normalize(wn);
 vec3 a=abs(n);
 vec2 st=wp.xz;
 vec3 tx=vec3(1.,0.,0.);
 vec3 ty=vec3(0.,0.,1.);
 if(a.y<max(a.x,a.z)){
  if(a.x>a.z){st=vec2(wp.z,-wp.y);tx=vec3(0.,0.,1.);}
  else st=vec2(wp.x,-wp.y);
  ty=vec3(0.,-1.,0.);
 }
 vec2 uv=st/span;
 vec2 size=vec2(textureSize(paint_tex,0));
 vec2 px=uv*size;
 vec2 fw=clamp(fwidth(px),vec2(.12),vec2(1.));
 vec2 pt=(floor(px)+.5+clamp((fract(px)-.5)/fw,-.5,.5))/size;
 vec3 ink=textureGrad(paint_tex,pt,dFdx(uv),dFdy(uv)).rgb;
 vec2 bump=texture(relief,uv).rg*2.-1.;
 vec3 c=tint*clamp(1.+(ink/average-1.)*contrast,.27,1.86);
 vec3 surface=normalize(n+grain*(tx*bump.x-ty*bump.y));
 NORMAL=normalize(mat3(VIEW_MATRIX)*surface);
 if(!FRONT_FACING) NORMAL=-NORMAL;
 vec3 field=texture(valley_field,(wp.xz+vec2(64.,56.))/128.).rgb;
 float mass=field.b-.5;
 float facing=clamp(n.x*.55+n.z*.28,-1.,1.);
 float ground=1.-smoothstep(.025,.21,min(min(abs(wp.y-3.6),abs(wp.y-6.4)),min(abs(wp.y-8.1),abs(wp.y-.66))));
 float contact=field.r*ground*abs(n.y)*(1.-room_light);
 float shelf=clamp(1.-abs(n.y),0.,1.);
 float base=1.-smoothstep(0.,.86,min(abs(wp.y-3.91),min(abs(wp.y-6.71),abs(wp.y-8.41))));
 if(finish==1){
  c*=vec3(.98,.91,.82)+mass*vec3(.30,.40,.48);
  float frost=smoothstep(.23,.53,1.-field.g+mass*.42+(ink.r-average.r)*.38);
  c=mix(c,vec3(.76,.83,.94),frost*.87*ground);
  c*=.96+.055*sin(wp.x*.58+sin(wp.z*.8));
 }else if(finish==2){
  vec3 flake=texture(paint_tex,uv*.41+vec2(.23,.17)).rgb;
  float drift=clamp(.46+mass*1.33+(flake.r-average.r)*2.1+(ink.r-average.r)*.84,0.,1.);
  float rim=min(1.,field.g*2.)*ground*abs(n.y);
  c*=mix(vec3(.74,.83,.925),vec3(1.065,1.048,1.03),drift);
  c=mix(c,c*vec3(.58,.66,.76),rim*(.84-.43*drift));
  c*=1.-.17*shelf;
 }else if(finish==4){
  c*=vec3(1.06,.94,.81)*(.98+mass*.26);
 }else if(finish==5){
  c*=mix(vec3(.83,.68,.58),vec3(1.07,1.,.94),clamp(.61+mass+(ink.r-average.r)*1.47,0.,1.));
 }else if(finish==7){
  c*=vec3(.87,.88,.93)+mass*.38;
 }
 c*=1.-base*shelf*.22*(1.-room_light);
 c*=mix(vec3(1.),vec3(.32,.41,.55),min(1.,contact));
 float sky=.82+.18*max(n.y,0.);
 float day=1.-night_mix;
 vec3 fill=mix(vec3(.43,.49,.59),vec3(.155,.231,.375),night_mix);
 c*=mix(.82,1.04,night_mix);
 vec3 local=c*fill*sky*(1.+.13*facing);
 float indoor=room_light;
 float warm=exp(-.085*dot(wp.xz-vec2(32.66,13.27),wp.xz-vec2(32.66,13.27)));

 if(finish==2){
  local+=vec3(.006,.012,.027)*day;
  c*=.77;
 }
 if(finish==3){
  float shine=pow(1.-abs(dot(normalize(CAMERA_POSITION_WORLD-wp),surface)),3.);
  local+=vec3(.06,.18,.215)*(.5+shine)*(.49+day*.51);
 }
 if(finish==6){
  float edge=pow(1.-clamp(abs(dot(normalize(CAMERA_POSITION_WORLD-wp),surface)),0.,1.),3.);
  local+=vec3(.22,.135,.04)*edge;
 }
 float flame=.95+.036*sin(TIME*2.5+wp.x*.67)+.014*cos(TIME*5.7);
 local+=vec3(1.,.50,.13)*warm*(.12+.32*night_mix)*flame;
 local+=c*vec3(.34,.19,.085)*indoor*(.6+.7*night_mix);
 if(lamp>0.){
  float k=lamp>1.5?(.49+night_mix*.84):(.22+night_mix*.78);
  local=mix(local,vec3(1.22,.74,.283)*flame,clamp(k,0.,1.)) + vec3(.32,.14,.028)*max(0.,k-.62);
  c*=1.-min(k,.92);
 }
 float space=max(0.,length(CAMERA_POSITION_WORLD-wp)-trip_focus);
 float mist=.76*smoothstep(8.,63.,space);
 vec3 haze=mix(vec3(.715,.808,.898),vec3(.117,.192,.315),night_mix);
 EMISSION=mix(local,haze,mist);
 ALBEDO=c*(1.-mist);
 ROUGHNESS=.91;
}
void light(){
 float nd=max(0.,dot(NORMAL,LIGHT));
 DIFFUSE_LIGHT+=(.09+.91*nd)*LIGHT_COLOR*ATTENUATION*(1./PI);
}


