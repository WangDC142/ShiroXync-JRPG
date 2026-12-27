shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled, fog_disabled;
global uniform float night_mix;
global uniform float environment_light;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 academy_origin;
uniform mat3 room_inverse=mat3(1.);
uniform int family;
uniform float weight;
uniform float grain;
uniform vec3 dye:source_color=vec3(1.);
// 0 non-timber, 1 floorboards, 2 casework, 3 structural oak.
uniform int timber;
uniform bool dark_oak;
uniform bool page;
uniform bool leaf_glow;
uniform vec2 traveller;
uniform vec2 left_table;
varying vec3 model_point;
varying vec3 pos;
varying vec3 face;
varying vec4 tint;
varying vec2 finish;
void vertex(){
 model_point=VERTEX;
 pos=room_inverse*((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-academy_origin);
 face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 tint=COLOR;
 finish=UV2;
}
float pool(vec3 v){return exp(-dot(v,v));}
// Inverse projection onto the leaded lancet at z=-4.653.
float left_window(vec3 p){
 float run=p.z+4.653;
 vec2 uv=vec2(p.x+4.123-.61*run,p.y-1.27+.555*run);
 float tip=max(0.,(uv.y-2.36)/1.21);
 float blur=.055+.025*run;
 float opening=(1.-smoothstep(-blur,blur,abs(uv.x)-.84*(1.-tip*tip)))*smoothstep(-blur,blur,uv.y);
 vec2 lattice=abs(fract((uv.y+vec2(1.28,-1.28)*uv.x)/.64+.5)-.5);
 float lead=smoothstep(.015,.126+.012*run,min(lattice.x,lattice.y));
 // Intersect the incoming ray with the desk top and near stool before lighting the floor.
 vec2 slope=vec2(.61,1.)/.555;
 vec2 on_desk=p.xz-slope*(1.03-p.y)-left_table;
 vec2 d=abs(on_desk)-vec2(1.536,.548);
 float desk=(1.-smoothstep(-.094,.104,max(d.x,d.y)))*(1.-smoothstep(.97,1.026,p.y));
 vec2 on_seat=p.xz-slope*(.71-p.y)-left_table-vec2(.674,.92);
 float stool=(1.-smoothstep(.269,.436,length(on_seat)))*(1.-smoothstep(.65,.709,p.y));
 vec2 delta=p.xz-traveller;
 float travel=clamp(dot(delta,slope)/dot(slope,slope),0.,max(0.,1.63-p.y));
 float body=(1.-smoothstep(.19,.48,length(delta-slope*travel)))*smoothstep(.02,.24,travel);
 return max(0.,opening)*(.67+.33*lead)*(1.-max(desk,stool))*(1.-.92*body)*smoothstep(.05,.41,run);
}
// Distances in metres on the school rug. The same thread receives the same window light as the pile.
float rug_star(vec2 p,float r){
 vec2 a=abs(p);
 vec2 b=vec2(max(a.x,a.y),min(a.x,a.y));
 vec2 folded=vec2(b.x+b.y,b.x-b.y)*.70710678;
 if(folded.x>b.x)b=folded;
 vec2 edge=vec2(.41*.92387953-1.,.41*.38268343);
 return dot(b-vec2(r,0.),normalize(vec2(edge.y,-edge.x)));
}
float rug_thread(vec2 p){
 vec2 a=abs(p);
 float px=max(.0001,.54*length(fwidth(p)));
 vec2 d=a-vec2(0.,1.262);
 float border=abs(max(d.x,d.y)-1.56)-.018;
 border=min(border,abs(max(d.x,d.y)-1.436)-.0125);
 border=min(border,abs(max(d.x,d.y)-1.386)-.008);
 // Fold the repeat onto one diagonal in the original side braid.
 float phase=abs(fract((p.y+2.68)/.137)-.5)*2.;
 float braid=abs(a.x-(1.547-.097*phase))*.577-.012;
 braid=max(braid,max(abs(a.x-1.4985)-.061,abs(p.y-.06)-2.74));
 float thread=min(border,braid);
 if(a.y<1.2){
  vec2 v=vec2(max(a.x,a.y),min(a.x,a.y));
  vec2 diag=vec2(v.x+v.y,v.x-v.y)*.70710678;
  if(diag.x>v.x)v=diag;
  vec2 radius=vec2(.41268,.173326);
  vec2 ellipse=(v-vec2(.66246,0.))/radius;
  float dist=abs(length(ellipse)-1.)*max(.173326,length(ellipse)/max(.001,length(ellipse/radius)));
  thread=min(thread,min(abs(length(p)-1.086)-.017,dist-.015));
  thread=min(thread,rug_star(p,.25521));
 }else{
  thread=min(thread,rug_star(a-vec2(1.147,2.39),.169));
  thread=min(thread,rug_star(a-vec2(0.,1.849),.213));
  thread=min(thread,max(abs(a.x-.45)-.291,abs(a.y-1.84)-.012));
 }
 return 1.-smoothstep(-px,px,thread);
}

void fragment(){
 vec3 p=pos;
 vec3 n=normalize(face);
 float day=1.-night_mix;
 float up=max(0.,n.y);
 vec3 raw=texture(paint,UV,.19).rgb;
 vec3 normal_tex=texture(relief,UV,.51).rgb;
 float depth=weight;
 if(timber!=0){
  // Keep long fibres along the UV axis, reduce the contrast of pores and baked dark joints.
  vec3 broad=texture(paint,UV,2.48).rgb;
  vec3 base=dark_oak?vec3(.257,.145,.091):vec3(.49,.302,.187);
  raw=raw*.47+broad*.19+base*.34;
  depth*=.49;
  if(timber==1)raw=raw*vec3(1.01,1.045,1.095)+vec3(.029,.018,.009);
  if(timber==2)raw*=vec3(.90,.86,.895);
  if(timber==3)raw*=vec3(.774,.792,.856);
 }
 if(family==8)raw=(vec3(.553)+.365*raw)*(.954+.093*texture(noise_map,UV*vec2(.89,1.13)).r);
 if(family==9)raw=vec3(.48)+.62*raw;
 if(family==10)raw=vec3(.82)+.22*raw;
 vec3 c=raw*tint.rgb*dye;
 if(finish.x>14.5){
  float thread=rug_thread(model_point.xz);
  c=mix(c,raw*vec3(.91,.712,.356),thread);
 }
 // In daylight separate the oiled boards from the darker walnut joinery.
 if(day>0. && timber!=0){
  float rear=1.-smoothstep(-2.6,3.95,p.z);
  if(timber==1){
   float wash=up*(1.-smoothstep(4.4,6.1,p.z));
   c+=day*wash*(c*vec3(.045,.247,.217)+vec3(.019,.026,.006))*(.55+.45*rear);
  }else if(timber==2){
   float edge=smoothstep(4.42,6.74,abs(p.x));
   c*=vec3(1.)+day*mix(vec3(-.112,-.034,.048),vec3(-.215,-.044,.124),edge);
  }
 }
 vec3 luma=vec3(.27,.59,.14);
 c=mix(vec3(dot(c,luma)),c,grain*.735);
 NORMAL_MAP=normal_tex;
 NORMAL_MAP_DEPTH=depth;
 float ao=tint.a;
 float side=smoothstep(4.28,7.26,abs(p.x));
 float corner=1.-.118*smoothstep(3.72,5.12,-p.z);
 float fall=(1.-.43*smoothstep(4.97,7.53,p.z))*corner;
 vec3 env=mix(vec3(.521,.579,.676),vec3(.201,.267,.409),night_mix);
 env*=.91+.094*n.y+.037*n.z;
 env*=mix(vec3(1.),vec3(.725,.805,.953),side);
 // Project broad window light along a fixed ray onto desks, rugs and boards.
 vec2 ray=vec2(p.x-.38*(p.z+4.65)+.64*p.y,p.z-1.53*p.y);
 float beam=exp(-pow(abs(ray.x+.21)*.292,2.)-pow(abs(ray.y+.44)*.235,2.));
 float facing=max(0.,dot(n,normalize(vec3(-.43,.76,-.55))));
 float sun=day*beam*(.34+.66*facing);
 float sill=pool(vec3((abs(p.x)-4.12)*.59,(p.y-2.89)*.55,(p.z+4.63)*.74));
 float rose=pool(vec3(p.x*.49,(p.y-4.41)*.52,(p.z+4.67)*.61));
 vec3 daylight=vec3(.204,.159,.115)*sun+vec3(.101,.163,.21)*(sill+rose)*day;
 float window_light=left_window(p)*day*max(0.,dot(n,normalize(vec3(-.61,.555,-1.))));
 bool foliage=abs(finish.x-14.)<.35;
 if(foliage)window_light*=.135;
 float headroom=1.-.61*smoothstep(.29,.76,dot(c,luma));
 daylight+=vec3(1.68,1.52,1.2)*window_light*headroom;
 vec3 v=vec3(abs(p.x),p.y,p.z);
 float light=pool((v-vec3(5.55,3.98,-2.97))*vec3(.559,.439,.57));
 light+=pool((v-vec3(6.24,3.71,1.9))*vec3(.57,.45,.594));
 vec3 to_lamp=vec3(5.58,1.546,4.735)-p;
 float reader=pool(to_lamp*vec3(.832,1.19,.95));
 light+=.61*reader;
 vec3 amber=vec3(.445,.258,.105)*light*(.79+night_mix*1.1);
 float bounce=pool((v-vec3(3.97,1.26,.11))*vec3(.376,.478,.33));
 amber+=vec3(.248,.163,.096)*bounce*(.37+.74*night_mix);
 amber+=vec3(.127,.112,.111)*night_mix*pool((p-vec3(0.,1.76,-3.55))*vec3(.35,.47,.42));
 float gain=(.77+.116*smoothstep(.0,1.1,p.y))*fall;
 // Light reaches the lectern and upper desk surfaces from the hanging lamps.
 float worktop=pool((v-vec3(3.49,1.23,.0))*vec3(.61,1.26,.361));
 float dais=pool((p-vec3(.62,1.44,-3.49))*vec3(.401,.679,.715));
 amber+=night_mix*vec3(.59,.382,.188)*(worktop*(.37+.63*up)+dais*.88)*smoothstep(.09,.77,p.y);
 // Diffuse return around the two lancets. The direct component above retains
 // the lead pattern and the desk, stool and traveller occlusion.
 if(day>0.){
  vec3 reveal=vec3((abs(p.x)-4.12)*.62,(p.y-2.89)*.45,(p.z+4.84)*.68);
  float surround=pool(reveal)*mix(1.,.63,smoothstep(-2.,2.,p.x));
  float reach=p.z+4.96;
  vec2 across=vec2(p.x+4.12-.61*reach,p.y-3.28+.555*reach);
  float reflected=exp(-dot(across*vec2(.47,.465),across*vec2(.47,.465))-.052*reach*reach);
  float rear=1.-smoothstep(-2.6,3.95,p.z);
  float receiver=timber==3?.08:(timber!=0?1.:.22);
  float plaster=family==0 && abs(finish.x-1.)<.35 && p.z< -4.9?1.:0.;
  float wall=surround*plaster;
  float timber_return=receiver*(surround*.81+reflected*(.52+.48*up));
  daylight+=day*ao*(vec3(.51,.493,.385)*wall+vec3(.337,.397,.384)*timber_return);
  float rear_floor=up*rear*(1.-side)*float(timber==1);
  daylight+=day*rear_floor*vec3(.152,.151,.107);
  if(timber==2){
   amber*=1.-day*(.19+.27*side);
   env*=vec3(1.)+day*(side*vec3(-.076,.016,.086)-vec3(.079)*(1.-rear));
  }
 }
 vec3 local=c*(env*ao+daylight+amber+vec3(.097,.063,.041))*gain;
 local+=vec3(.138,.203,.217)*window_light*ao*headroom;
 vec3 albedo=c*ao*gain*(.479+.106*night_mix)*(1.-.153*side);
 // Local falloff from the reading lamp, respecting the height of the cabinet top.
 if(p.x>4.21 && p.z>4.23 && p.y>.91 && p.y<1.68){
  float radius=length(to_lamp.xz);
  float surface=smoothstep(.994,1.057,p.y);
  float near_field=exp(-2.07*dot(to_lamp.xz,to_lamp.xz)-1.14*to_lamp.y*to_lamp.y);
  float cosine=max(0.,dot(n,normalize(to_lamp)));
  float cabinet=1.-smoothstep(1.57,1.67,p.y);
  float rim=smoothstep(.225,.341,radius);
  float pool_mask=surface*near_field*(.25+.75*cosine)*cabinet*(.13+.87*rim);
  float warm=pool_mask*(.86+night_mix*1.12);
  float woodtop=1.-smoothstep(.0,.027,abs(p.y-1.0525));
  float foot=woodtop*(1.-smoothstep(.207,.338,radius));
  float shadow=woodtop*exp(-pow(max(0.,radius-.236)*9.,2.));
  float deck=woodtop*smoothstep(.241,.411,radius);
  local+=warm*(c*vec3(.93,.478,.134)+vec3(.061,.032,.009))*(1.-foot);
  local+=vec3(.073,.038,.014)*deck*near_field*(.59+night_mix);
  local*=1.-.62*shadow;albedo*=1.-.57*shadow;
 }
 if(abs(finish.x-5.)<.35){
  vec2 st=vec2(p.x+p.z,p.y);
  float cell=floor((st.x+st.y*.78)*2.)+3.13*floor((st.x-st.y*.78)*2.);
  float gem=.49+.22*texture(noise_map,st*.49).r+.081*sin(3.6*cell)+.089*sin(st.x*3.+st.y*1.8);
  vec3 pane=mix(vec3(.089,.252,.35),vec3(.339,.681,.754),gem);
  float height=smoothstep(1.22,4.96,p.y);
  pane*=mix(vec3(.62,.68,.76),vec3(1.12,1.12,1.09),height);
  pane+=vec3(.092,.09,.054)*day*smoothstep(.8,3.81,-p.x)*height;
  // Daylight follows the actual leadwork. Fade variation into the rebates.
  if(day>0.){
   vec3 glass;
   if(abs(p.x)<1.6){
    vec2 q=(p.xy-vec2(0.,4.30))/vec2(.75,.77);
    float radius=length(q);
    vec2 a=abs(q);
    float along=max(max(a.x,a.y),.70710678*(a.x+a.y));
    float across=min(min(a.x,a.y),.70710678*abs(a.x-a.y));
    float ellipse=length(vec2(along-.844,across)/vec2(.436,.269));
    float petal=1.-smoothstep(.85,1.12,ellipse);
    float rim=smoothstep(1.06,1.34,radius);
    float top=smoothstep(-1.31,1.32,q.y);
    glass=mix(vec3(.136,.379,.531),vec3(.245,.547,.642),top);
    glass+=petal*(vec3(.059,.094,.069)+vec3(.018,.039,.018)*sin(4.*q.x+2.*q.y));
    glass*=1.-.19*rim-.09*(1.-smoothstep(.05,.32,abs(ellipse-1.)));
    glass+=vec3(.1,.104,.052)*(1.-smoothstep(.35,.47,radius));
   }else{
    float x=abs(p.x)>6.?p.z-.159:abs(p.x)-4.123;
    float y=p.y-1.27;
    vec2 grid=(y+vec2(1.28,-1.28)*x)/.64;
    vec2 id=floor(grid);
    vec2 dist=.5-abs(fract(grid)-.5);
    float core=smoothstep(.0,.18,min(dist.x,dist.y));
    float seed=dot(id,vec2(2.13,4.57))+sign(p.x)*1.72;
    float tone=.64*sin(seed)+.36*cos(seed*2.63);
    float tip=max(0.,(y-2.36)/1.21);
    float clear=smoothstep(.0,.28,.84-.927*tip*tip-abs(x));
    glass=mix(vec3(.138,.337,.451),vec3(.309,.618,.678),smoothstep(.02,3.48,y));
    glass+=core*(vec3(.064,.097,.064)*tone+vec3(.0,.043,.007)*cos(seed*1.37));
    glass*=.79+.12*clear+.09*core;
    glass+=vec3(.044,.048,.029)*smoothstep(.8,3.81,-p.x)*height;
   }
   glass+=vec3(.041,.056,.052)*(texture(noise_map,st*.49).r-.5);
   pane=mix(pane,glass,day);
  }
  local=pane*mix(vec3(.34,.506,.718),vec3(1.),day)+day*vec3(.054,.066,.073)*(.5+.5*rose);
  albedo*=.072;
 }
 if(abs(finish.x-6.)<.35){
  local+=c*(.44+.27*night_mix);albedo*=.78;
  if(p.y>3.){local*=vec3(.78,.71,.63);albedo*=.66;}
 }
 if(abs(finish.x-7.)<.35){
  float height=model_point.y;
  float azimuth=atan(model_point.z,model_point.x);
  float rib=abs(fract(azimuth*1.27323954)-.5)*2.;
  float centre=exp(-pow(abs(height+.045)*5.36,2.));
  float border=1.-smoothstep(.171,.286,abs(height));
  float edge=1.-.24*smoothstep(.51,1.,rib);
  float face_gain=.87+.11*n.z-.048*n.x;
  float vellum=.979+.042*texture(noise_map,UV*vec2(1.1,2.7)).r;
  float pulse=.99+.01*sin(TIME*3.1+p.x);
  vec3 shade=mix(vec3(.694,.345,.119),vec3(1.,.813,.427),.35*border+.65*centre);
  local=shade*edge*face_gain*vellum*pulse;
  albedo*=.017;
 }
 if(leaf_glow){local*=1.-.52*night_mix;albedo*=1.-.25*night_mix;}
 if(page && abs(finish.x-1.)<.35){
  local*=.923;
  albedo*=.78;
 }
 if(foliage){
  albedo*=.61;
  local=local*.92+c*vec3(.083,.105,.074);
  // The folded blades and flower spikes share a finish, but have distinct vertex tints.
  if(day>0.){
   float sky=abs(dot(n,vec3(-.33,.79,-.515)));
   if(tint.b>tint.g){
    float bloom=smoothstep(.32,.67,tint.g);
    vec3 lavender=mix(vec3(.405,.265,.487),vec3(.871,.728,.882),bloom);
    local=mix(local,lavender*(.87+.13*sky),.81*day);
   }else{
    float fold=smoothstep(.805,.965,ao);
    float lit=.49*fold+.31*sky+.20*smoothstep(.39,.61,tint.g);
    vec3 blade=mix(vec3(.076,.193,.152),vec3(.472,.645,.265),lit);
    local=mix(local,blade*(.89+.11*sill),.74*day);
   }
  }
 }
 EMISSION=local*environment_light;
 ALBEDO=albedo*environment_light;
 ROUGHNESS=.94;
}
void light(){
 float nd=max(0.,dot(NORMAL,LIGHT));
 float strength=LIGHT_IS_DIRECTIONAL?(.09+.91*nd):(.16+.84*nd);
 DIFFUSE_LIGHT+=strength*LIGHT_COLOR*ATTENUATION/PI;
}



