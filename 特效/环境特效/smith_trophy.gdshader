shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
global uniform float night_mix;
uniform sampler2D oak_map:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D paint:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D grain_map:filter_linear_mipmap,repeat_enable;
uniform vec3 origin;
varying vec3 point;
varying vec3 face;
void vertex(){
 point=VERTEX;
 face=NORMAL;
}
float hang(vec2 p){
 vec2 v=vec2(abs(p.x),p.y-3.46);
 return 1.-smoothstep(.83,1.13,max(v.x+.47*max(0.,-v.y-.25),abs(v.y)*.916));
}
void fragment(){
 vec3 pos=point+origin;
 vec3 n=normalize(face);
 vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 if(dot(n,eye)<0.)n=-n;
 float sky=max(dot(n,vec3(-.54,.719,.431)),0.);
 float f=UV2.x;
 vec2 uv=pos.xy+.36*pos.z;
 float cloud=texture(grain_map,uv*.68).r-.5;
 float fine=texture(paint,uv*1.3).r-.4;
 vec3 base=COLOR.rgb;
 // Oak albedo uses the metre-scaled UV set baked by smith_uv.gd.
 vec3 oak=clamp(vec3(1.)+.72*(texture(oak_map,UV).rgb-vec3(.39,.28,.205)),vec3(.76),vec3(1.26));
 vec3 col;
 bool board=origin.z< -4.4;
 if(abs(f-12.)<.4 || abs(f-10.)<.4){
  col=base*(.626+.139*sky+.077*cloud)*mix(vec3(1.),oak,.83);
 }else if(abs(f-4.)<.4){
  col=base*(.797+.226*sky+.107*cloud+.091*fine);
  vec2 e=point.xy+vec2(-.012,.022);
  float haft=(1.-smoothstep(.066,.106,abs(e.x)))*(1.-smoothstep(.536,.603,abs(e.y)));
  float hammer=(1.-smoothstep(.36,.45,abs(e.x)))*(1.-smoothstep(.088,.15,abs(e.y-.431)));
  col*=1.-.37*max(haft,hammer);
 }else if(abs(f-11.)<.4){
  col=base*(.593+.34*sky+.129*fine);
 }else{
  float spec=pow(max(0.,dot(n,normalize(eye+vec3(-.56,.735,.19)))),10.);
  float band=exp(-pow(abs(pos.x+.35*pos.y-.57)*1.48,2.));
  col=base*(.636+.195*sky+.096*cloud+.087*fine);
  col+=vec3(.114,.123,.139)*spec+vec3(.037,.043,.048)*band;
  if(f>12.)col+=vec3(.058,.029,.009)*(.32+.68*sky);
 }
 if(board){
  vec2 p=pos.xy+vec2(-.052,.071);
  float axis=abs(p.x);
  float d=abs((p.y-3.371)*.756+axis*.65458);
  float cross_shadow=(1.-smoothstep(.07,.254,d))*(1.-smoothstep(1.735,1.945,axis));
  float guard=(1.-smoothstep(.048,.147,abs((axis-1.146)*.756-(p.y-2.38)*.655)))*(1.-smoothstep(.384,.654,length(vec2(axis-1.14,p.y-2.38))));
  float border=max(smoothstep(1.91,2.069,axis),smoothstep(1.61,1.788,abs(point.y)));
  col*=1.-.57*max(hang(p),.73*max(guard,cross_shadow));
  if(point.z<.065)col*=1.-.32*border;
 }else if(origin.z< -4.){
  col*=1.-.41*hang(pos.xy+vec2(-.028,.048));
 }
 float warm=exp(-.61*pow(abs(pos.x+2.26),2.)-.38*pow(abs(pos.y-2.49),2.));
 col*=mix(vec3(1.),board?vec3(.494,.525,.624):vec3(.595,.654,.75),night_mix);
 col+=base*vec3(.246,.116,.035)*warm;
 ALBEDO=col;
}
