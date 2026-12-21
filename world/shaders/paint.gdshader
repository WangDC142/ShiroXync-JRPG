shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled, fog_disabled;

global uniform float night_mix;
global uniform int province;
global uniform float trip_focus;
global uniform float environment_light;
global uniform vec3 player_world;
global uniform float cutaway;
global uniform float surface_level;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D outbound : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D outbound_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform int family=0;
uniform float weight=0.75;
uniform bool stained_glass=false;
uniform float internal_light=0.;
uniform float grain=1.;
uniform float contact=1.;
uniform float warmth=0.;
uniform vec3 dye: source_color = vec3(1.);
uniform bool clip_front = true;
uniform float leaf_angle = 0.;
uniform vec2 door_axis = vec2(1.,0.);
// Inner edge of the stone reveal on the original 81 x 100 cottage card.
bool in_leaf(vec2 px){
 vec2 q=vec2(px.x-40.5,min(px.y-38.5,0.));
 return dot(q,q)<20.35*20.35 && px.y<91.6;
}
varying vec3 world_pos;
varying vec3 wn;
varying float shade;
varying vec2 land;
varying vec3 paint_tint;
varying float atmosphere;
varying float soft;

float dither(vec2 pix) {
 return fract(52.982 * fract(dot(floor(pix), vec2(.06711,.005838))));
}
#include "res://world/shaders/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

 vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if (family==22) {
  float f=1.-UV.y;
  float swell=sin(dot(pos.xz,vec2(.78,.47))-TIME*1.84)+.47*sin(pos.z*1.44-pos.x*.38-TIME*2.57);
  VERTEX.x+=f*f*(.099+.106*swell);
  VERTEX.z+=f*f*swell*.047;
  VERTEX.y-=f*.048*abs(swell);
 } else if (family==3 || family==4 || family==7 || family==23) {
  float ay=family==7?UV.y:1.0-UV.y;
  float wind=sin(pos.x*.74+pos.z*.55+TIME*1.36)+.42*sin(pos.x*1.53+pos.z*.82+TIME*2.1);
  float amplitude=(family==3?.046:(family==4?.017:.026));
  if(province==1 && family==4){
   // Slow banks of wind pass along the wetland, with each stem fixed at its root.
   float gust=.5+.5*sin(dot(pos.xz,vec2(.38,.19))-TIME*1.52);
   amplitude+=.058*gust;
   wind+=.76*gust;
  }
  VERTEX.x+=pow(max(0.,ay),2.)*wind*amplitude;
  VERTEX.z+=wind*amplitude*.55*ay;
 }
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 shade=COLOR.a;
 paint_tint=COLOR.rgb;
 land=UV2;
 float distance_3d=distance(CAMERA_POSITION_WORLD,world_pos);
 float focus=length(CAMERA_POSITION_WORLD.y-surface_level)*2.02;
 float fd=province==0?max(trip_focus,clamp(focus,20.,36.)):trip_focus;
 if (province==3) {
  atmosphere=smoothstep(fd-5.,fd+11.6,distance_3d);
  soft=smoothstep(fd-.5,fd+18.,distance_3d);
 } else {
 atmosphere=smoothstep(fd+3.,fd+40.,distance_3d);
 soft=smoothstep(fd+15.,fd+53.,distance_3d);
 }
}
void fragment(){
 if (CAMERA_VISIBLE_LAYERS==1u && CAMERA_POSITION_WORLD.y<surface_level-.4 && world_pos.y<surface_level+.02) discard;
 // Shadow passes may include every visibility bit. Only the perspective cutaway camera
 // uses the exact lane mask. Never discard a directional shadow caster based on player position.
 if (CAMERA_VISIBLE_LAYERS==262147u && abs(PROJECTION_MATRIX[3][3])<.5 && cutaway>.5 && clip_front && world_pos.z>player_world.z+.31
     && world_pos.y>player_world.y-.78 && CAMERA_POSITION_WORLD.y>surface_level && land.y<.5) discard;
 // Keep nearby reed plumes and overhanging willow branches off the sprite.
 // Use view space so the soft margin follows the player at every camera pitch.
 if(province==1 && cutaway>.5 && (CAMERA_VISIBLE_LAYERS==786431u || CAMERA_VISIBLE_LAYERS==262147u)
    && (family==3 || family==4 || family==7) && CAMERA_POSITION_WORLD.y>surface_level){
  vec3 delta=mat3(VIEW_MATRIX)*(world_pos-player_world);
  if(delta.z>-.26){
   float edge=length(vec2(delta.x,max(0.,abs(delta.y)-.52)*.91));
   if(edge<.46 || (edge<.91 && dither(FRAGCOORD.xy)>smoothstep(.46,.91,edge))) discard;
  }
 }
 vec2 sample_uv=UV;
 vec2 texsize=vec2(textureSize(paint,0));
 vec2 fp=fwidth(UV)*texsize;
 vec2 px=UV*texsize;
 vec2 crisp=(floor(px)+clamp((fract(px)-.5)/max(fp,vec2(.24))+.5,0.,1.))/texsize;
 sample_uv=mix(crisp,UV,smoothstep(.48,1.15,max(fp.x,fp.y)));
 bool solid=(family==0 || family==11);
 // Thin brass tracery needs a continuous footprint, independent of pixel snapping.
 // Filter relief more broadly than color so a narrow bevel cannot reverse the light.
 vec4 src;
 vec3 ntex;
 if(stained_glass){
  vec2 dx=dFdx(UV), dy=dFdy(UV);
  vec2 footprint=vec2(length(dx*texsize),length(dy*texsize));
  float lod=log2(max(1.,max(footprint.x,footprint.y)*1.17));
  src=textureLod(paint,UV,lod);
  ntex=textureGrad(relief,UV,dx*2.15,dy*2.15).rgb;
 }else{
  src=texture(paint,solid?UV:sample_uv,family==11?.54:(solid?.19:.0));
  ntex=texture(relief,UV,solid?.51:.12).rgb;
 }
 bool plant=(family==3 || family==4 || family==7 || family==22 || family==23);
 if ((plant || family==5 || family==6 || family==27 || family==28) && src.a<.42) discard;
 // Inverse ray/plane intersection for an inward swing about the left hinge.
 // Retain the unmodified baked card, UVs, relief and lighting when closed.
 float doorway_light=0.;
 if (leaf_angle>0. && family==5 && in_leaf(px)) {
  vec3 ray=world_pos-CAMERA_POSITION_WORLD;
  float depth=max(.05,-dot(ray.xz,vec2(-door_axis.y,door_axis.x)));
  float sn=sin(leaf_angle);
  float cs=cos(leaf_angle);
  float run=(px.x-20.15)/max(.015,cs-sn*dot(ray.xz,door_axis)/depth);
  vec2 swung=vec2(20.15+run,px.y-ray.y/depth*sn*run*(1.96/2.45)*(100./81.));
  if(in_leaf(swung)){
   src.rgb=textureLod(paint,swung/texsize,0.).rgb*(.39+.61*cs);
   ntex=textureLod(relief,swung/texsize,0.).rgb;
  }else{
   // Lit plaster behind the leaf, with a darker skirting and a shallow oak sill.
   float floor_band=smoothstep(68.,70.,px.y);
   float baseboard=smoothstep(63.,64.,px.y)*(1.-floor_band);
   float reveal=smoothstep(0.,4.,20.35-length(vec2(px.x-40.5,min(px.y-38.5,0.))));
   float wash=.68+.32*reveal;
   float pool=smoothstep(20.,52.,px.y)*(1.-smoothstep(76.,93.,px.y));
   vec3 wall=mix(vec3(.18,.105,.059),vec3(.36,.217,.11),pool);
   vec3 boards=mix(vec3(.24,.117,.052),vec3(.51,.313,.157),smoothstep(70.,92.,px.y));
   src.rgb=mix(wall,boards,floor_band)*wash*(1.-.48*baseboard);
   doorway_light=wash*(.72+.86*pool)*(1.-.46*baseboard-.21*floor_band);
   ntex=vec3(.5,.5,1.);
  }
 }
 vec3 c=src.rgb;
 float ao=shade;
 float scatter=0.;
 if (family==1 || family==2 || family==12 || (family>=13 && family<=17)) {
  vec2 co=world_pos.xz;
  vec3 v=texture(noise_map,co*.091).rgb;
  if(family==12){
   float gravel=smoothstep(22.45,25.65,co.x+1.13*(v.b-.5)+.39*sin(5.*co.y+co.x));
   c=mix(c,texture(outbound,UV,.08).rgb,gravel);
   ntex=mix(ntex,texture(outbound_n,UV,.15).rgb,gravel);
  }
  vec2 gv=co*.321+vec2(.04,-.023)*v.r;
  vec3 gr=texture(grass,gv,.05).rgb;
  float blend=smoothstep(.27,.73,land.x+.45*(v.g-.5)+.15*(v.b-.5));
  if(family==14) blend=.32+.68*blend;
  if(family==17) blend=smoothstep(.19,.73,wn.y+.67*(v.g-.5));
  if(family==16) blend=0.;
  float sat=family==1?.88:1.;
  gr*=(family==14 || family==17 || family==15)?vec3(1.):vec3(.83,.94,.84)*sat;
  c=mix(c,gr,blend);
  ntex=mix(ntex,texture(grass_relief,gv,.16).rgb,blend);
  ao*=.90+.17*v.r+.05*v.b;
  c*=mix(vec3(.88,.94,1.),vec3(1.035,.997,.935),v.r);
 } else if(family==8){
  vec3 fibre=texture(noise_map,UV*vec2(.89,1.13)).rgb;
  c=(vec3(.553)+.365*c)*(.954+.093*fibre.r);
 } else if(family==9){
  c=vec3(.48)+.62*c;
 } else if(plant) {
  scatter=.055;
  // Trees have upward-facing leaf clusters even on the vertical crossed planes.
  NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(wn.x*.32,.82,.48)),0.)).xyz);
 } else if(family==10){
  c=vec3(.82)+.22*c;
 }
 // Sun-bleached board tops keep their grain in the warm afternoon light.
 if(province==1 && land.y>.5 && family==0 && wn.y>.82)
  c=c*vec3(1.18,1.24,1.31)+vec3(.025,.021,.017);
 c*=paint_tint*dye;
 c=mix(vec3(dot(c,vec3(.27,.59,.14))),c,grain);
 if (!plant){
  NORMAL_MAP=ntex;
  NORMAL_MAP_DEPTH=weight;
 }
 float mist=clamp(.68*atmosphere+.24*soft,0.,.94);
 vec3 haze=mix(vec3(.734,.816,.80),vec3(.123,.228,.34),night_mix);
 if(province==2){
  float shore_distance=length(world_pos.xz);
  float space=distance(CAMERA_POSITION_WORLD,world_pos)-trip_focus;
  float wide=smoothstep(43.,85.,trip_focus);
  mist=mix(.45*smoothstep(5.,55.,space),.14*smoothstep(7.,57.,space),wide);
  mist+=.31*smoothstep(58.,199.,shore_distance);
  haze=mix(vec3(.51,.736,.96),vec3(.071,.163,.297),night_mix);
 }
 if(province==3){
  // A common veil across tree cards, stonework and the river, sampled in 3D.
  // Evaluating range per pixel also prevents large arches from turning into vertical bars.
  vec2 high=world_pos.xz*.032+world_pos.y*vec2(.025,-.039);
  float tendril=texture(noise_map,high+vec2(TIME*.0025,0.)).g;
  float away=distance(CAMERA_POSITION_WORLD,world_pos)-trip_focus;
  float density=.68*smoothstep(-4.31,12.6,away)+.31*smoothstep(.5,21.,away);
  float bank=(.069+.13*tendril)*(1.-smoothstep(-.3,4.8,world_pos.y));
  mist=clamp(mix(bank,.963,density)+.159*(tendril-.5)*sin(3.14159*density),.03,.966);
  haze=mix(vec3(.568,.685,.699),vec3(.134,.217,.314),night_mix);
 }
 if(province==4 || province==5) haze=mix(vec3(.746,.811,.936),vec3(.191,.253,.412),night_mix);
 if(province==6 || province==7) haze=mix(vec3(.478,.578,.65),vec3(.095,.159,.231),night_mix);
 if(province==8) haze=mix(vec3(.98,.84,.62),vec3(.204,.236,.35),night_mix);
 if(province==9 || province==10) haze=mix(vec3(.374,.683,.578),vec3(.043,.198,.218),night_mix);
 float glow=0.;
 if (internal_light>.0) {
  float luma=dot(src.rgb,vec3(.27,.57,.16));
  float warm=smoothstep(.39,.77,src.r)*smoothstep(.07,.23,src.r-src.b)*smoothstep(.26,.63,src.g);
  if(family==6) warm=smoothstep(.31,.84,luma);
  glow=internal_light*warm;
  vec3 glass=vec3(.149,.187,.208)*(.46+.61*luma);
  vec3 amber=vec3(.90,.625,.316)*(.59+.39*luma);
  // The academy's gold inlay is metal, not a warm window-light mask.
  if(stained_glass && family==5){
   // Preserve the blue panes; compress highlights continuously instead of
   // switching between a dark daytime pane and a brass line at a threshold.
   c*=mix(vec3(1.),vec3(.53,.58,.68),smoothstep(.03,.46,src.r));
   glow=internal_light*smoothstep(.12,.85,luma)*.63;
   c=mix(c,amber,night_mix*.42*smoothstep(.12,.85,luma));
  }else if(family==5) c=mix(c,mix(glass,amber,night_mix),warm);
  else { c*=mix(.77,1.,night_mix); glow*=.34; }
 }
 // Only occupied cabins have lamps. The old districts and flooded holds stay unlit.
 if(family==28) {
  float old_pane=smoothstep(.39,.77,src.r)*smoothstep(.07,.23,src.r-src.b)*smoothstep(.26,.63,src.g);
  c=mix(c,vec3(.117,.205,.236)*(.54+.56*src.g),old_pane);
 }
 if(family==27) {
  float disc=1.-smoothstep(.274,.303,length(UV-vec2(.5,.506)));
  float glass_light=.486+.498*src.g;
  vec3 smoked=vec3(.175,.305,.356)*glass_light;
  vec3 berth=vec3(.87,.534,.249)*glass_light;
  c=mix(c,mix(smoked,berth,night_mix),disc);
  glow=.738*disc*glass_light;
 }
 float broad=dot(wn,vec3(0.,.37,.07))+.59;
 vec3 fill=mix(vec3(.50,.551,.636),vec3(.159,.24,.40),night_mix);
 fill*=.82+.2*broad;
 vec3 local=c*(fill+vec3(scatter))*ao;
 float baked=clamp((land.y-step(.5,land.y))/.43,0.,1.);
 // Warm panes and the fixed light falling on nearby surfaces are separate.
 // Lift the pool a little more than the lamp so its glass and frame stay legible.
 const vec3 lamp_core=vec3(.622,.395,.146);
 const vec3 lamp_spill=vec3(.309,.180,.074);
 local+=night_mix*(lamp_core*(glow+doorway_light)+c*lamp_spill*baked);
 if(family==26){
  float pane=smoothstep(.016,.27,src.b-src.r);
  vec3 opal=vec3(.185,.294,.455)*(.731+.33*src.g);
  vec3 candle=vec3(1.058,.724,.399)*(.53+.41*src.g);
  local=mix(local,mix(opal,candle,night_mix),pane*.737);
 }
 // Beacon lenses, furnace lamps and magical guide lights already have bright
 // primaries. Give their midtones headroom without lifting the daytime colour.
 if(family==25) local=mix(local*vec3(.58,.77,.87),vec3(1.19,.724,.279),night_mix);
 if(family==18) local+=vec3(1.38,.571,.113)*(.93+.054*sin(TIME*2.3+world_pos.x*4.))+night_mix*vec3(.0,.052,.022);
 if(family==19) local+=vec3(.105,.791,.868)*(.72+.21*sin(TIME*.81+world_pos.x))+night_mix*vec3(.067,.119,.099);
 if(family==24) {
  float sap=smoothstep(.06,.44,src.g-src.r)*smoothstep(.03,.3,src.b-src.r);
  local+=vec3(.027,.463,.331)*sap*(.34+.6*night_mix)*(.84+.16*sin(TIME*.712+1.3*world_pos.y+.59*world_pos.x));
 }
 if(family==23) local+=c*vec3(.32,.91,.92)*smoothstep(.24,.74,max(src.g,src.b))*(.33+night_mix*.84);
 if(family==6){
  // Most of a rose window is tinted glass, with a much brighter painted
  // centre. Keep the fine leadwork and the original near-white highlights.
  float midtone=1.-smoothstep(.30,.73,max(c.r,max(c.g,c.b)));
  local+=c*(.086+(.45+.077*min(internal_light,1.)*midtone)*night_mix);
 }
 if(family==22) local+=c*(.062+.046*sin(world_pos.x*.78+world_pos.z*.47-TIME*1.84))*(1.-UV.y);
 if(family==21)local+=vec3(.33,.4,.43)*(1.-night_mix*.7);
 if(family==16 || (province==7 && family==0 && wn.y>.79)){
  vec3 sheen=texture(noise_map,world_pos.xz*.126).rgb;
  local+=vec3(.086,.13,.172)*smoothstep(.48,.79,sheen.g)*(.9-.45*night_mix);
 }
 // Water-cooled contact tone and a warm rim on the upper leaves.
 local*=mix(vec3(.85,.93,.99),vec3(1.),smoothstep(surface_level,surface_level+1.19,world_pos.y));
 if(province==2){
  float sunlit=1.-night_mix;
  local+=sunlit*c*vec3(.034,.054,.076);
  if(plant) local+=sunlit*c*vec3(.043,.097,.059);
 }
 float lux=environment_light;
 EMISSION=mix(local,haze,mist)*lux;
 ALBEDO=c*ao*(1.-mist)*lux;
 ROUGHNESS=.94;
}
void light(){
 float nd=max(0.,dot(NORMAL,LIGHT));
 float n=LIGHT_IS_DIRECTIONAL?(.09+.91*nd):(.16+.84*nd);
 if(family==3 || family==4 || family==7) n=mix(n,.75,.33);
 DIFFUSE_LIGHT+=n*LIGHT_COLOR*ATTENUATION*(1.0/PI);
}
