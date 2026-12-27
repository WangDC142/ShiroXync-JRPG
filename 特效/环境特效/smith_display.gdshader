shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
global uniform float night_mix;
uniform sampler2D oak_map:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D paint:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D grain_map:filter_linear_mipmap,repeat_enable;
uniform bool showcase;
varying vec3 point;
varying vec3 normal;
void vertex(){point=VERTEX;normal=NORMAL;}
float spot(vec2 v){return exp(-dot(v,v));}
void fragment(){
 vec3 p=point;
 vec3 n=normalize(normal);
 vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 if(dot(n,eye)<0.)n=-n;
 float up=max(0.,n.y);
 float sky=max(0.,dot(n,vec3(-.52,.693,.5)));
 float f=UV2.x;
 vec2 plane=vec2(p.x+.62*p.z,p.y-.72*p.z);
 float cloud=texture(grain_map,plane*.76).r-.5;
 float fine=texture(paint,plane*2.04).r-.41;
 float light=.59+.25*sky+.121*up;
 vec3 base=COLOR.rgb;
 // Oak albedo uses the metre-scaled UV set baked by smith_uv.gd.
 vec3 oak=clamp(vec3(1.)+.72*(texture(oak_map,UV).rgb-vec3(.39,.28,.205)),vec3(.76),vec3(1.26));
 vec3 col;
 if(abs(f-10.)<.3 || abs(f-12.)<.3){
  col=base*(light+.071*cloud)*oak;
  col*=.72+.28*smoothstep(.03,.33,p.y);
  float top=showcase?.673:.631;
  if(p.y<top-.135)col*=1.-.21*exp(-abs(top-.14-p.y)*12.);
 }else if(abs(f-4.)<.3){
  col=base*(light+.116*fine+.07*cloud);
 }else if(abs(f-11.)<.3){
  col=base*(light+.16*cloud+.22*fine)*vec3(1.06,1.,.97);
 }else{
  float brass=step(12.5,f);
  float gleam=pow(max(0.,dot(n,normalize(eye+vec3(-.56,.8,.21)))),12.);
  float band=exp(-pow(abs(p.x+.35*p.y-.564)*3.1,2.));
  col=base*(.612+.195*sky+.109*up+.065*fine+.08*cloud);
  col+=vec3(.079,.102,.144)*gleam+vec3(.07,.061,.046)*band*(.34+.66*sky);
  col+=brass*vec3(.112,.069,.019)*(.39+.61*sky);
  if(showcase && f<2. && p.y>.89){
   float reflection=exp(-pow(abs(p.x+.14)*2.6,2.));
   col+=vec3(.066,.041,.015)*reflection*sky;
  }
 }
 if(showcase && p.y>.663 && p.y<.701){
  float feet=spot(vec2((p.x+.923)*4.96,(p.z-.027)*4.63))+spot(vec2((p.x-.618)*4.92,(p.z-.027)*4.63));
  float sheath=spot(vec2((p.x-.112)*.938,(p.z-.423)*9.24));
  float cover=spot(vec2(p.x*.94,(p.z-.027)*4.51));
  col*=1.-.39*feet-.48*sheath-.19*cover;
 }
 if(!showcase && p.y>.617 && p.y<.645)col*=.64+.36*smoothstep(.26,.44,abs(p.z-.119));
 vec3 night=vec3(.49,.547,.684);
 float pool=showcase?spot(vec2((p.x-1.37)*.67,(p.y-2.)*.63)):spot(vec2((p.x-1.04)*.78,(p.y-2.38)*.71));
 col*=mix(vec3(.978,.984,1.01),night,night_mix);
 col+=base*vec3(.183,.092,.029)*pool*(.38+.62*up);
 ALBEDO=col;
}
