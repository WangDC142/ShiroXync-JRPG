shader_type spatial;
render_mode cull_disabled,specular_disabled,ambient_light_disabled,fog_disabled;
#include "res://特效/环境特效/herbal_light.gdshaderinc"
uniform sampler2D paint: source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief: hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform int kind;
uniform vec3 academy_origin;
uniform bool hearth;
varying vec3 p;
varying vec3 local;
void vertex(){local=VERTEX;p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-academy_origin;}
void fragment(){
 vec3 n=normalize(NORMAL);
 if(dot(n,VIEW)<0.)n=-n;
 NORMAL=n;
 vec3 wn=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz);
 float sky=max(0.,dot(wn,normalize(vec3(-.46,.81,.39))));
 vec2 sample_uv=kind==5?local.xy/3.42+vec2(.5):UV;
 vec2 size=vec2(textureSize(paint,0));
 vec3 tex=texture(paint,herb_sample(sample_uv,size)).rgb;
 float relief_light=1.;
 if(kind<=2||kind==8){
  vec2 bump=texture(relief,UV,.51).rg*2.-1.;
  if(kind<=2){
   vec2 d=1./size;
   vec2 slope=vec2(texture(paint,UV-vec2(d.x,0.)).g-texture(paint,UV+vec2(d.x,0.)).g,
                   texture(paint,UV-vec2(0.,d.y)).g-texture(paint,UV+vec2(0.,d.y)).g);
   bump=.41*bump+1.54*slope;
  }
  bump=clamp(bump,vec2(-.43),vec2(.43));
  NORMAL_MAP=vec3(.5+.5*bump,1.);
  NORMAL_MAP_DEPTH=.75;
  relief_light=clamp(1.+dot(bump,vec2(-.46,.38)),.79,1.19);
 }
 float l=herb_lamps(p);
 float sun=herb_sun(p);
 vec3 c=tex;
 float grain=clamp(.965+2.36*(tex.g-.46),.667,1.29);
 if(kind==6){
  float inner=smoothstep(-.32,.015,local.y)*(1.-.56*smoothstep(.05,.31,local.y));
  c=mix(vec3(.851,.393,.132),vec3(1.,.802,.394),inner);
 }else if(kind==7){
  c=COLOR.rgb*vec3(.79,.714,.65);
 }
 float daylight=1.-night_mix;
 vec3 pigment=c;
 if(kind==0){
  pigment=(vec3(.798,.714,.592))*grain*COLOR.a;
  pigment*=1.-.34*herb_shade(p).b;
  pigment*=.655+.395*COLOR.g;
  pigment*=1.-.21*smoothstep(3.87,7.06,abs(p.x))-.103*smoothstep(2.68,4.9,-p.z);
  pigment*=1.-.26*smoothstep(3.59,5.21,p.z);
  vec2 lip=max(abs(p.xz-vec2(0.,2.04))-vec2(1.36,2.07),vec2(0.));
  pigment*=1.-.24*exp(-length(lip)*17.);
 }else if(kind==1||kind==2){
  vec3 beam=vec3(.289,.217,.201);
  vec3 frame=vec3(.458,.331,.244);
  pigment=(kind==1?beam:frame)*grain*COLOR.a;
  if(abs(p.x)>6.4 && p.y>4.6)pigment*=.84;
 }else if(kind==3){
  pigment=tex*(vec3(.878,1.17,1.245));
  if(tex.r>.42)pigment=tex*vec3(1.14,1.2,1.18);
 }else if(kind==4||kind==5){
  vec2 g=kind==5?local.xy:vec2(abs(p.z)>4.?local.x:local.z,local.y);
  vec2 cell=floor(g/vec2(.38,.47));
  float shift=kind==5?.0:sin(dot(cell,vec2(4.85,1.96)));
  float high=smoothstep(-1.58,1.6,g.y-.27*g.x);
  vec3 bottom=vec3(.197,.454,.454);
  vec3 top=vec3(.981,.953,.769);
  pigment=mix(bottom,top,high);
  pigment+=vec3(.063,.047,.032)*shift+.15*(tex.rgb-vec3(.48));
  pigment*=1.-.16*smoothstep(.68,1.66,length(g));
  if(kind==5)pigment=mix(pigment,vec3(.224,.643,.587),.21);
  else if(p.x<0.)pigment+=vec3(.106,.101,.058)*(1.-high);
 }else if(kind==8){
  float corner=smoothstep(4.95,6.81,abs(p.x))*smoothstep(2.75,4.71,abs(p.z));
  float eave=smoothstep(3.87,5.38,p.y+.31*max(abs(p.x)-4.,0.));
  pigment=vec3(.865,.844,.782)*(.65+.535*tex.r);
  pigment*=1.-.235*corner-.237*eave-.19*(1.-smoothstep(.0,1.45,p.y));
 }
 if(kind==4||kind==5) pigment=mix(pigment,vec3(.046,.078,.167)+pigment*vec3(.274,.352,.574),night_mix);
 if(kind==5)pigment+=vec3(.035,.083,.102)*night_mix;
 c=pigment*relief_light;
 vec3 light=vec3(.202,.232,.391)*(.81+.29*sky);
 light+=vec3(.213,.119,.042)*herb_worklight(p);
 light+=vec3(.67,.345,.108)*l+vec3(.55,.318,.144)*herb_counter(p);
 if(kind==3)light+=vec3(.184,.215,.189)*exp(-.23*dot(p.xz,p.xz));
 vec3 cool=vec3(.651,.701,.769);
 vec3 fill=cool*(.773+.24*sky+.067*max(0.,wn.y));
 if(kind==8)fill+=vec3(.049,.044,.031)+.068*exp(-.38*pow(abs(abs(p.x)-4.12),2.));
 fill+=l*vec3(.126,.077,.03);
 fill+=vec3(.557,.455,.262)*sun;
 fill+=vec3(.10,.084,.048)*exp(-.227*pow(abs(p.x+4.1),2.));
 if(kind==0)fill*=.923-.065*smoothstep(2.1,4.7,-p.z);
 if(kind==8)fill*=.962;
 light=mix(light,fill,daylight);
 ALBEDO=c*mix((kind==0?.293:.26),.197,daylight);
 EMISSION=c*light;
 if(kind==4||kind==5||kind==6){ALBEDO=vec3(0.);EMISSION=c;}
 ROUGHNESS=.91;
}

