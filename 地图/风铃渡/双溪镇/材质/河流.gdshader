shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
global uniform float night_mix;
global uniform int province;
global uniform vec4 vessel;
global uniform float trip_focus;
global uniform float environment_light;
global uniform vec3 player_world;
uniform sampler2D streets:filter_linear_mipmap,repeat_disable;
uniform sampler2D wave:filter_linear_mipmap, repeat_enable;
uniform sampler2D reflection:source_color, filter_linear, repeat_disable;
uniform bool mirror_on=false;
uniform int flow=0;
varying vec3 wp;
varying vec4 tint;
#include "res://特效/环境特效/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 tint=COLOR;
}
float lines(float n,float width){
 return smoothstep(1.-width,1.,n);
}
void fragment(){
 float t=TIME;
 vec2 w=wp.xz;
 vec2 a=w*vec2(.13,.26);
 vec3 ripple=texture(wave,a+vec2(.011,-.069)*t).rgb;
 vec3 b=texture(wave,a*vec2(1.37,2.3)+vec2(-.019,-.115)*t+ripple.g*.036).rgb;
 float osc=(ripple.r-.5)*.65+(b.g-.5)*.37;
 float vein=1.-abs(b.r+ripple.g-1.);
 float shine=smoothstep(.60,.83,.32*ripple.g+.68*b.g)*smoothstep(.48,.70,ripple.r)*.63;
 float shore=1.-texture(streets,(w+.03125)/128.+.5).a;
 vec3 day=mix(vec3(.103,.312,.334),vec3(.266,.607,.56),.54+osc*.79);
 day=mix(day,vec3(.53,.78,.65),shore*.39);
 vec3 night=mix(vec3(.033,.104,.176),vec3(.064,.275,.322),.5+osc*.68);
 if(province==2){
  float swell=texture(wave,w*vec2(.022,.074)+vec2(.004,-.019)*t).r;
  vec2 shoal=(w-vec2(.2,-1.1))/vec2(29.,17.4);
  float shelf=1.-smoothstep(.94,1.26,length(shoal)+.114*(swell-.52)+osc*.135);
  float distance_haze=smoothstep(3.,117.,-w.y);
  vec3 lake=mix(vec3(.052,.363,.674),vec3(.391,.672,.891),distance_haze);
  day=mix(lake,vec3(.083,.557,.621),shelf*.91)+vec3(.04,.106,.133)*osc+.07*(swell-.5);
  night=mix(vec3(.024,.104,.214),vec3(.052,.269,.319),shelf)+vec3(.027,.061,.074)*osc;
  shine*=.66;
 }
 if(province==1){day*=vec3(.97,1.,.81);}
 if(province==6 || province==7){
  day=mix(vec3(.064,.165,.223),vec3(.182,.313,.374),.44+osc*.91);
  night*=vec3(.71,.6,.66);
 }
 if(province==9 || province==10) day*=vec3(.52,.91,.73);
 vec3 c=mix(day,night,night_mix);
 vec2 dv=vec2((ripple.g-.5)*.013,(b.g-.5)*.027+osc*.028);
 if(mirror_on && flow==0){
  vec3 img=texture(reflection,clamp(vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+dv,vec2(.004),vec2(.996))).rgb;
  float f=.31+.17*max(0.,1.-abs(dot(normalize(CAMERA_POSITION_WORLD-wp),vec3(0,1,0))));
  if(province==2)f=mix(.46,.18,smoothstep(24.,58.,length(w)))+.053*osc;
  c=mix(c,img*vec3(.87,1.03,1.07),f);
 }
 if (flow==1){
  // A head of foamy water curls over the shelf, separates into rivulets
  // and accelerates as the quadratic profile falls towards the pool.
  float v=UV.y;
  float u=UV.x+.0031*sin(t*2.9+27.*UV.x+v*8.3)+.0042*v*sin(6.*v-5.*t+37.*UV.x);
  vec3 lane=texture(wave,vec2(u*.73+.036,.57)).rgb;
  vec3 mist=texture(wave,vec2(u*.71,v*.63-.249*t)).rgb;
  vec3 rain=texture(wave,vec2(u*2.39,v*.76-t*.697+lane.g*.122)).rgb;
  vec3 thin=texture(wave,vec2(u*4.87,v*1.21-t*.95+lane.r*.08)).rgb;
  float edge=min(UV.x,1.-UV.x);
  float scale=smoothstep(.0,.147,edge);
  float rope=.51*lane.r+.29*mist.g+.2*rain.r;
  float white=smoothstep(.221,.764,rope)*.52+.25*smoothstep(.35,.77,rain.g)+.144*smoothstep(.53,.805,thin.r);
  float crest=1.-smoothstep(.0,.189,v);
  float foam=smoothstep(.719,.998,v+.15*(rain.g-.5));
  white=clamp(white+.116*crest+.14*foam,.0,.915);
  float strand=sin(u*32.48+1.03)+.61*sin(u*15.2-.7)+.24*sin(u*73.5-.5);
  float solidity=rope+.066*strand-.135*(1.-scale);
  if(solidity<.171+.038*v && v>.062) discard;
  vec3 deep=mix(vec3(.113,.322,.33),vec3(.17,.421,.436),scale);
  vec3 surface=mix(deep,vec3(.82,.925,.874),white);
  surface*=vec3(.867,.919,.923)*(.84+.14*scale+.069*strand);
  surface+=vec3(.081,.083,.055)*(foam+crest*.384);
  c=surface*mix(vec3(1.),vec3(.304,.433,.624),night_mix);
 } else if(flow==2) {
  c=mix(vec3(.17,.422,.447),vec3(.496,.708,.666),.56+osc*.67+.071*vein);
  c+=.103*shine;
  c*=mix(vec3(1.),vec3(.31,.475,.657),night_mix);
 } else {
  c+=shine*mix(vec3(1.,.989,.81),vec3(.26,.35,.41),night_mix);
  float rim=shore*smoothstep(.60,.92,vein)*(.48+.42*ripple.b);
  c=mix(c,mix(vec3(.82,.95,.84),vec3(.27,.52,.61),night_mix),rim*.68);
  c+=.044*vec3(.68,.96,1.)*smoothstep(.9,1.,vein);
 }
 if((province==6 || province==7) && flow==0){
  vec2 cell=w*1.316;
  vec2 seed=floor(cell);
  float hash=fract(sin(dot(seed,vec2(127.1,311.7)))*4375.5453);
  float phase=fract(t*(1.07+.36*hash)+7.39*hash);
  vec2 center=vec2(.3+.4*hash,.3+.4*fract(hash*11.72));
  float rad=length(fract(cell)-center);
  float ring=(1.-smoothstep(.009,.046,abs(rad-.269*phase)))*sin(3.14159*phase);
  c+=vec3(.088,.133,.162)*ring*(1.-night_mix*.52)*step(.27,hash);
 }
 if(province==7 && vessel.w>0.){
  vec2 xy=w-vessel.xy;
  vec2 forward=vec2(-sin(vessel.z),-cos(vessel.z));
  float back=-dot(xy,forward);
  float side=abs(dot(xy,vec2(-forward.y,forward.x)));
  float crest=abs(side-(.544+.288*max(0.,back)+.086*osc));
  float wake=(1.-smoothstep(.047,.24,crest))*smoothstep(-.62,1.15,back)*(1.-smoothstep(1.9,6.41,back));
  float bow=(1.-smoothstep(.043,.16,abs(length(vec2(side*1.65,back*.719))-1.13)))*smoothstep(-.9,.38,-back);
  c+=vec3(.43,.621,.681)*(.37+b.r*.82)*(bow*.41+wake)*min(1.,.11+vessel.w*.16)*(1.-.53*night_mix);
 }
 c*=vec3(.88,1.,1.02);
 float a_fog=smoothstep(trip_focus+3.,trip_focus+29.,distance(wp,CAMERA_POSITION_WORLD))*.61;
 if(province==2){
  a_fog=.32*smoothstep(22.,143.,-w.y);
  float stripe=texture(wave,w*vec2(.19,1.67)+vec2(.031,-.093)*t).r;
  float flake=smoothstep(.707,.885,stripe)*smoothstep(.47,.71,ripple.g);
  float fringe=1.-smoothstep(.0,.057,abs(length((w-vec2(.0,-1.))/vec2(29.,18.))+.051*(b.r-.5)+.075*osc-1.04));
  if(flow==0)c+=vec3(.64,.84,.97)*(flake*.86+fringe*.11*vein)*(1.-night_mix*.8);
 }
 if(province==3){
  float away=distance(CAMERA_POSITION_WORLD,wp)-trip_focus;
  float density=.68*smoothstep(-4.31,12.6,away)+.31*smoothstep(.5,21.,away);
  float wisp=texture(wave,wp.xz*.032+wp.y*vec2(.025,-.039)+vec2(TIME*.0025,0.)).g;
  a_fog=clamp(mix(.069+.13*wisp,.963,density)+.159*(wisp-.5)*sin(3.14159*density),.03,.966);
 }
 if(province==6 || province==7)a_fog*=.62;
 vec3 water_haze=mix(vec3(.65,.76,.78),vec3(.13,.22,.29),night_mix);
 if (province==3) water_haze=mix(vec3(.568,.685,.699),vec3(.134,.217,.314),night_mix);
 if(province==1){
  // Fade distant channels into the same sky colour beyond the last reed banks.
  float haze=smoothstep(24.,58.,distance(wp,CAMERA_POSITION_WORLD)-trip_focus);
  water_haze=mix(water_haze,mix(vec3(.706,.788,.804),vec3(.098,.196,.278),night_mix),haze);
  a_fog=mix(a_fog,1.,haze);
 }
 c=mix(c,water_haze,a_fog);
 ALBEDO=c*environment_light;
}
