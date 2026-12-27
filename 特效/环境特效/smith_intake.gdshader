shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
global uniform float night_mix;
uniform sampler2D oak_map:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D paint:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D grain_map:filter_linear_mipmap,repeat_enable;
uniform int piece;
varying vec3 point;
varying vec3 normal;
void vertex(){
 point=VERTEX;
 normal=NORMAL;
}
float contact(vec2 q,vec2 r){
 vec2 delta=max(abs(q)-r,vec2(0.));
 return exp(-dot(delta,delta)*276.);
}
void fragment(){
 vec3 p=point;
 vec3 n=normalize(normal);
 vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 if(dot(n,eye)<0.)n=-n;
 float up=max(0.,n.y);
 float sky=max(0.,dot(n,vec3(-.51,.73,.45)));
 float f=UV2.x;
 vec2 plane=vec2(p.x+.64*p.z,p.y-.65*p.z);
 float cloud=texture(grain_map,plane*.63).r-.5;
 float fine=texture(paint,plane*2.1).r-.41;
 float light=.58+.26*sky+.144*up;
 vec3 base=COLOR.rgb;
 // Oak albedo uses the metre-scaled UV set baked by smith_uv.gd.
 vec3 oak=clamp(vec3(1.)+.72*(texture(oak_map,UV).rgb-vec3(.39,.28,.205)),vec3(.76),vec3(1.26));
 vec3 col;
 if(abs(f-10.)<.4 || abs(f-12.)<.4){
  col=base*(light+.086*cloud)*oak;
  if(piece<2){
   float h=piece==0?1.09:1.03;
   col*=.75+.25*smoothstep(.05,.35,p.y);
   if(p.y<h-.148)col*=1.-.27*exp(-abs(p.y-h+.151)*12.);
   col*=1.-.113*exp(-abs(p.y-.288)*27.);
  }
 }else if(abs(f-6.)<.4){
  col=base*(.823+.113*sky+.064*fine);
  col*=.64+.36*smoothstep(.012,.095,abs(p.x));
 }else if(abs(f-4.)<.4 || abs(f-11.)<.4){
  col=base*(light+.153*cloud+.151*fine);
 }else{
  float brass=step(12.5,f);
  float strip=pow(max(0.,dot(n,normalize(eye+vec3(-.57,.78,.21)))),9.);
  col=base*(.59+.21*sky+.148*up+.113*fine+.071*cloud);
  col+=vec3(.123,.133,.161)*strip*(1.-.5*brass);
  col+=brass*vec3(.124,.076,.019)*(.35+.65*sky);
  if(piece==0 && p.y>1.111){
   col*=.73+.27*smoothstep(1.112,1.27,p.y);
   if(p.y<1.232 && up>.7)col*=1.-.45*contact(p.xz-vec2(1.012,-.032),vec2(.26,.116));
  }
 }
 if(piece==0 && p.y>1.078 && p.y<1.095){
  col*=1.-.49*contact(p.xz-vec2(-1.31,-.04),vec2(.53,.354));
  col*=1.-.55*contact(p.xz-vec2(1.83,-.09),vec2(.346,.247));
  col*=1.-.33*contact(p.xz-vec2(1.017,-.023),vec2(.37,.308));
  col*=1.-.19*contact(p.xz-vec2(-.066,-.012),vec2(.696,.398));
 }
 if(piece==0 && abs(p.y-1.114)<.001 && p.x>.61){
  col*=1.-.52*contact(p.xz-vec2(1.01,-.032),vec2(.298,.244));
 }
 if(piece==1 && abs(p.y-1.05)<.001){
  col*=1.-.49*contact(p.xz-vec2(-1.244,-.144),vec2(.444,.037));
  col*=1.-.42*contact(p.xz-vec2(-1.33,.176),vec2(.413,.064));
 }
 float x=p.x+(piece==0?.56:(piece==2?-.75:(piece==3?2.39:0.)));
 float glow=exp(-.33*pow(abs(x+3.03),2.));
 col*=mix(vec3(.996,.989,.988),vec3(.59,.619,.728),night_mix);
 col+=base*vec3(.23,.095,.033)*glow+vec3(.023,.016,.01)*up;
 ALBEDO=col;
}
