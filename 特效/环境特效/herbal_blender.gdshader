shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled,fog_disabled;
#include "res://特效/环境特效/herbal_light.gdshaderinc"
uniform sampler2D paint:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 academy_origin;
uniform bool hearth;
varying vec3 p;
varying vec3 pivot;
void vertex(){pivot=MODEL_MATRIX[3].xyz-academy_origin;p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-academy_origin;}
void fragment(){
 vec3 n=normalize(NORMAL);
 if(dot(n,VIEW)<0.)n=-n;
 NORMAL=n;
 vec3 N=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz);
 vec3 eyeDir=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 float f=round(UV2.x);
 vec3 c=COLOR.rgb;
 float ao=pow(COLOR.a,1.22)*(.73+.27*smoothstep(.0,.18,p.y));
 vec3 grain=texture(paint,herb_sample(UV,vec2(textureSize(paint,0)))).rgb;
 float top=max(N.y,0.);
 float side=max(0.,dot(N,normalize(vec3(-.56,.68,.39))));
 float day=1.-night_mix;
 bool back=abs(pivot.x)<2.1 && pivot.z< -3.6;
 bool sales=abs(pivot.x-.56)<.04 && abs(pivot.z+1.15)<.04;
 bool tier=pivot.x>3.2&&pivot.z<2.1&&pivot.z> -4.4;
 bool furniture=back||sales||tier;
 vec3 pigment=c;
 if(f==10.||f==12.){
  float value=clamp((c.r-.21)*1.8,0.,1.);
  vec3 walnut=mix(vec3(.223,.155,.139),vec3(.728,.528,.337),value);
  vec3 sage=mix(vec3(.174,.314,.264),vec3(.512,.671,.481),value);
  bool drawer=abs(c.r-.439)<.007||abs(c.r-.471)<.007;
  bool ledge=c.r>.628&&c.b<.34;
  pigment=walnut;
  if(furniture){
   pigment=mix(sage,vec3(.101,.315,.309),.68*abs(N.x));
   if(ledge || (sales&&p.y>.935)|| (tier&&p.y>.89&&top>.71))pigment=mix(walnut,vec3(.769,.552,.341),.424);
   if(drawer) pigment=vec3(.914,.856,.681);
   if(back&&abs(p.x)<1.137&&p.y<1.57) pigment=vec3(.158,.388,.371);
   if(back&&p.y>2.91&&abs(p.x)<2.014) pigment=mix(sage,walnut,.483);
  }
  if(!furniture&&pivot.x< -3.1&&p.y<.84) pigment=mix(walnut,sage,.442);
 }else if(f==4.){
  if(c.g>c.r) pigment=vec3(.127,.398,.291);
  else if(pivot.z>3.) pigment=vec3(.768,.693,.543);
  else pigment=c*vec3(.987,1.063,1.097);
 }else if(f==2.){
  if(c.r>.68&&c.g>.54)pigment=vec3(.914,.897,.782);
  else if(c.g>c.r)pigment=c*vec3(.94,1.197,1.2);
  else pigment=c*vec3(1.055,1.,1.06);
 }else if(f==8.){
  pigment=c*vec3(.977,1.203,1.145);
 }else if(f==1.){
  if(c.b>c.g&&c.r>.48)pigment=vec3(.778,.586,.904);
  else if(c.g>c.r)pigment=c*vec3(.928,1.206,1.22);
  else pigment=c*vec3(.971,1.026,1.144);
 }else if(f==13.)pigment=c*vec3(1.094,1.062,.99);
 bool basket=pivot.x< -4.1&&pivot.z>3.0&&(f==13.||f==1.)&&c.r>c.g&&c.g>c.b&&c.b<.55;
 if(basket){
  float strand=sin(p.y*148.+.5*sin(68.*(p.x+p.z)));
  float weave=sin(91.*(p.x+p.z))*strand;
  pigment*=vec3(.938,.907,.864)*(.957+.083*weave+.046*strand);
 }
 if(f==8.){
  pigment*=1.+.143*smoothstep(.89,.995,UV2.y);
  pigment*=.945+.092*smoothstep(.2,1.4,p.y);
 }
 if(f==2.){
  float band=sin(42.*p.y+1.56*sin(4.*p.x+2.*p.z));
  pigment*=.97+.033*band+.049*top;
  pigment+=vec3(.011,.025,.021)*pow(1.-abs(dot(n,VIEW)),2.);
 }
 c=pigment;
 if(f==10.||f==12.){
  c*=clamp(vec3(1.)+1.16*(grain-vec3(.39,.28,.205)),vec3(.75),vec3(1.23));
  if(top>.7){
   float worn=smoothstep(.512,.708,grain.r)*smoothstep(.72,1.,top);
   c=mix(c,vec3(.746,.565,.35),.17*worn);
  }
  c*=.75+.25*smoothstep(.0,.34,p.y);
 }
 if(f==8.)c*=.97+.15*top+.09*side;
 float lights=herb_lamps(p);
 float window=herb_sun(p);
 vec3 soft=c*(vec3(.215,.255,.411)*(.79+.36*side+.25*top)
  +vec3(.814,.437,.149)*lights+vec3(.924,.61,.304)*herb_counter(p)
  +vec3(.475,.32,.164)*herb_worklight(p));
 if(back)soft+=c*vec3(.128,.165,.208);
 vec3 ct=p-vec3(.67,1.47,-.87);
 vec3 skylight=vec3(.732,.766,.809);
 vec3 bounce=skylight*(.711+.246*side+.128*top);
 bounce+=vec3(.156,.099,.046)*lights;
 bounce+=vec3(.485,.413,.217)*window*(.558+.442*max(side,top));
 bounce+=vec3(.141,.124,.083)*exp(-.127*dot(ct,ct));
 if(back)bounce+=vec3(.058,.064,.076);
 if(f==8.)bounce+=vec3(.071,.073,.024);
 if(f==13.&&!basket)bounce+=vec3(.19,.156,.087);
 soft=mix(soft,c*bounce,day);
 if(f==2.||f==8.||f==1.){
  float peak=max(soft.r,max(soft.g,soft.b));
  soft/=1.+.69*max(peak-.61,0.);
 }
 vec3 reflect_dir=reflect(-eyeDir,N);
 if(f==2.||(f==13.&&!basket)){
  float glint=pow(max(0.,dot(N,normalize(eyeDir+vec3(-.71,.68,.19)))),f==2.?32.:14.);
  float pane=pow(max(0.,dot(normalize(reflect_dir.xz+vec2(.0001)),normalize(vec2(-.84,.55)))),85.);
  float edge=pow(1.-clamp(dot(n,VIEW),0.,1.),3.);
  soft+=(f==2.?vec3(.137,.175,.169):vec3(.302,.22,.107))*(glint+.44*pane+.27*edge)*(.97-.34*night_mix);
  if(f==2.)soft+=c*vec3(.063,.055,.036)*smoothstep(.2,.84,N.y);
 }
 ALBEDO=c*ao*(f==6.?.17:mix(.30,.214,day));
 EMISSION=soft*ao;
 ROUGHNESS=.87;
}

