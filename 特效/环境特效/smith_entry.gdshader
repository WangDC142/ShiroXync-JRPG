shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
global uniform float night_mix;
uniform sampler2D paint:source_color,filter_linear_mipmap,repeat_enable;
uniform int item;
varying vec3 local;
varying vec3 face;
varying vec2 timber_uv;
void vertex(){
 local=VERTEX;
 face=NORMAL;
 // Flat faces use an orthonormal basis in metres, including inclined staves.
 vec3 axis=UV2.x>11.5?vec3(0.,1.,0.):vec3(1.,0.,0.);
 if(abs(dot(axis,NORMAL))>.95)axis=vec3(0.,0.,1.);
 vec3 crossgrain=normalize(cross(NORMAL,axis));
 vec3 grain=cross(crossgrain,NORMAL);
 timber_uv=vec2(dot(VERTEX,grain),dot(VERTEX,crossgrain))/2.15+vec2(.173,.417);
}
void fragment(){
 vec3 p=local;
 vec3 n=normalize(face);
 vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 if(dot(n,eye)<0.)n=-n;
 float f=UV2.x;
 float light=.615+.26*max(0.,dot(n,vec3(-.47,.776,.422)))+.107*max(0.,n.y);
 vec2 sz=vec2(textureSize(paint,0));
 vec2 px=timber_uv*sz;
 vec2 fp=fwidth(px);
 vec2 crisp=floor(px)+clamp((fract(px)-.5)/max(fp,vec2(.24))+.5,0.,1.);
 vec2 coord=mix(crisp,px,smoothstep(.48,1.15,max(fp.x,fp.y)))/sz;
 vec3 fibre=textureGrad(paint,coord,dFdx(timber_uv),dFdy(timber_uv)).rgb;
 float g=dot(fibre,vec3(.29,.54,.17))-.36;
 vec3 col=COLOR.rgb*light;
 if(abs(f-10.)<.3 || abs(f-12.)<.3){
  col*=1.+.91*g;
 }else if(f<2.){
  float gleam=pow(max(0.,dot(n,normalize(eye+vec3(-.46,.83,.26)))),11.);
  col+=vec3(.108,.122,.137)*gleam+vec3(.045*g);
 }else{
  col*=1.+.119*g;
  if(item==2)col*=1.-.37*exp(-pow(length(vec2(p.x,p.y-.7225))/.184,4.));
  if(item==3 && p.y>.586)col*=.86+.153*max(0.,n.y);
 }
 if(item==0){
  float outer=smoothstep(.333,.414,length(p.xz));
  col*=mix(.51+.49*smoothstep(.76,1.155,p.y),1.,outer);
 }else if(item==1 && f<2. && abs(p.z)<.374){
  col*=.57+.43*smoothstep(.302,.509,p.y);
 }else if(item==2 && p.z<.095 && p.y<.36){
  col*=.76+.24*smoothstep(.15,.366,p.y);
 }else if(item==3 && p.y<.557 && p.y>.518){
  col*=1.-.45*(1.-smoothstep(.21,.31,abs(p.x+.032)))*(1.-smoothstep(.26,.33,abs(p.z)));
 }
 col*=.71+.29*smoothstep(0.,.21,p.y);
 col*=mix(vec3(1.),vec3(.508,.56,.692),night_mix);
 float lamp=exp(-.65*pow(abs(p.y-1.62),2.));
 ALBEDO=col*(vec3(1.)+vec3(.129,.061,.016)*lamp);
}
