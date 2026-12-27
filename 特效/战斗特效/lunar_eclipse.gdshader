shader_type canvas_item;
render_mode unshaded;
// Local spell time only. No TIME, so pausing and accelerated turns stay in sync.
uniform float clock_s;
uniform float eclipse;
uniform float rupture;
uniform float power;
uniform float spin;
uniform float pixel_span;
float hash(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float fog(vec2 p){
 vec2 i=floor(p), f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
vec2 fault(vec2 uv){
 vec2 g=floor(uv),f=fract(uv);
 float a=8.,b=8.,id=0.;
 for(int i=-1;i<=1;i++){
  for(int j=-1;j<=1;j++){
   vec2 n=vec2(float(i),float(j));
   vec2 d=n+.16+.68*vec2(hash(g+n),hash(g+n+94.))-f;
   float dist=dot(d,d);
   if(dist<a){b=a;a=dist;id=hash(g+n+21.);}else{b=min(b,dist);}
  }
 }
 return vec2(sqrt(b)-sqrt(a),id);
}
void fragment(){
 vec2 p=(floor(UV*pixel_span)+.5)/pixel_span*3.6-1.8;
 float r=length(p);
 float a=atan(p.y,p.x+.00001);
 float band=abs(r-1.);
 float rays=pow(abs(sin(13.*a+spin)+.22*sin(a*29.-spin*2.))*.81,5.);
 vec3 violet=vec3(.53,.27,1.);
 vec3 silver=vec3(.75,.91,1.);
 vec3 amber=vec3(1.,.78,.39);
 vec3 rim=mix(silver,amber,eclipse);
 float corona=exp(-band*6.)*(.4+.37*eclipse+.35*rays)+.23*rays*(1.-smoothstep(1.,1.77,r));
 vec4 col=vec4(mix(violet,rim,exp(-band*16.)),corona);
 if(r<=1.){
  float z=sqrt(max(0.,1.-r*r));
  vec3 n=vec3(p,z);
  vec2 uv=vec2(atan(n.x,z+.001)+spin,asin(clamp(n.y,-1.,1.)));
  uv+=.13*sin(uv.yx*3.);
  float hills=fog(uv*3.)*.53+fog(uv*7.)*.29+fog(uv*18.)*.18;
  float sun=clamp(.29+.69*dot(n,normalize(vec3(-.64,-.81,.65)))+.92*(hills-.43),0.,1.);
  vec2 cell=uv*2.35;
  vec2 id=floor(cell);
  vec2 cr=fract(cell)-.5+.18*vec2(hash(id)-.5,hash(id+29.)-.5);
  float pit=length(cr)/(.115+.225*hash(id+17.));
  sun+=.26*(1.-smoothstep(.05,.21,abs(pit-1.)))-.22*(1.-smoothstep(.68,.97,pit));
  sun=floor(clamp(sun,0.,1.)*9.)/9.;
  vec3 rock=mix(vec3(.105,.045,.26),violet,smoothstep(.0,.69,sun));
  rock=mix(rock,vec3(.98,.91,1.),smoothstep(.54,1.08,sun));
  float shadow=length(p-vec2(2.12*(1.-eclipse),-.14*(1.-eclipse)));
  rock=mix(rock,rock*.19+vec3(.046,.022,.14),1.-smoothstep(.91,.98,shadow));
  rock+=rim*.92*(1.-smoothstep(.0,.042,abs(shadow-.958)));
  vec2 split=fault(uv*2.9+.12*fog(uv*17.));
  float crack=smoothstep(.02,.39,rupture)*smoothstep(split.y*.6,split.y*.6+.22,rupture);
  rock+=crack*(exp(-split.x*10.)*violet+.97*silver*(1.-smoothstep(.012,.055,split.x)));
  rock+=rim*pow(r,16.)*.67;
  col=vec4(rock,1.);
 }
 if(band<.019)col=vec4(rim+vec3(.15),1.);
 if(r<1.&&rupture>.04){
  vec2 seam=fault(p*3.2+.09*fog(p*15.));
  float gap=smoothstep(.14,1.,rupture);
  float edge=seam.x-gap*(.12+.18*seam.y);
  col.rgb+=vec3(1.,.79,1.)*gap*exp(-abs(edge)*27.);
  col.a*=smoothstep(-.02,.014,edge);
 }
 COLOR=vec4(col.rgb,col.a*power);
}
