shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
global uniform float night_mix;
global uniform int province;
global uniform float trip_focus;
varying float dist;
#include "res://world/shaders/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);
 dist=distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz);
}
uniform sampler2D sheet: source_color,filter_nearest,repeat_disable;
uniform vec4 frame=vec4(0.,0.,1.,1.);
uniform float direction=1.;
uniform float charge=.0;
uniform vec3 pigment: source_color=vec3(1.);
uniform float pixel_grid=0.;
uniform float npc=0.;
uniform float hazard=.0;
uniform bool dyed=false;
uniform bool leafborn=false;
uniform bool profile=false;
uniform float ear_row=.285;
uniform vec2 pixel_span=vec2(16.,36.);
uniform vec3 livery:source_color=vec3(1.);
void fragment(){
 vec2 pos=UV;
 if(direction<0.)pos.x=1.-pos.x;
 if(pixel_grid>0.){
  vec2 grid=vec2(pixel_grid*float(textureSize(sheet,0).x)/float(textureSize(sheet,0).y),pixel_grid);
  pos=(floor(pos*grid)+.5)/grid;
 }
 if(leafborn)pos.x=(pos.x-.5)*1.68+.5;
 vec2 st=frame.xy+clamp(pos,vec2(0.),vec2(1.))*frame.zw;
 vec4 s=texture(sheet,st);
 vec3 c=s.rgb;
 bool covered=pos.x>=0. && pos.x<=1. && s.a>=.44;
 bool ear=false;
 if(leafborn){
  vec2 p=floor((pos-vec2(.5,ear_row))*pixel_span);
  float reach=profile?p.x-2.:abs(p.x+.5)-4.5;
  // Ear tips extend beyond the hair silhouette on the local sprite pixel grid.
  float yy=p.y+floor(reach*.52);
  if(reach>=.0 && reach<5. && yy>=-1. && yy<=min(2.,floor(2.1-reach*.47))){
   ear=true;
   c=(yy<.0 || yy==floor(2.1-reach*.47) || reach>=4.)?vec3(.187,.113,.083):
       (yy<1.?vec3(.973,.835,.568):vec3(.85,.54,.35));
   if(reach==1. && yy==1.)c=vec3(.897,.724,.241);
  }
 }
 if(!covered && !ear)discard;
 if(dyed && !ear){
  float value=dot(c,vec3(.285,.60,.115));
  float area=step(.369,pos.y)*(1.-step(.861,pos.y));
  float skin=step(.58,c.r)*step(.088,c.r-c.g)*step(.05,c.g-c.b);
  float keep=smoothstep(.025,.163,value)*(1.-.79*smoothstep(.693,.966,value));
  vec3 stain=min(vec3(1.),livery*(value*1.876+.246)+vec3(.09*value));
  c=mix(c,stain,area*keep*(1.-skin)*(leafborn?.88:.738));
 }
 c=pow(max(c,vec3(.0)),vec3(.91))*(1.03+.022*npc);
 c*=mix(vec3(1.0,.998,.978),vec3(.717,.812,1.03),night_mix);
 c*=.878+.122*(1.-smoothstep(.77,1.,UV.y));
 vec2 px=1./vec2(textureSize(sheet,0));
 vec4 lip=texture(sheet,st-vec2(px.x,px.y)*mix(2.,1.,npc));
 float outline=ear?.0:(1.-smoothstep(.14,.88,lip.a))*(1.-UV.y);
 c+=vec3(.52,.37,.18)*outline*mix(.49,.87,night_mix);
 c+=charge*vec3(.164,.131,.086);
 float fog=(province==3?smoothstep(trip_focus-4.,trip_focus+11.,dist)*.95:smoothstep(trip_focus+2.,trip_focus+29.,dist)*.81);
 vec3 haze=mix(province==3?vec3(.568,.685,.699):vec3(.681,.758,.798),vec3(.134,.217,.314),night_mix);
 ALBEDO=mix(c*pigment,haze,fog);
}