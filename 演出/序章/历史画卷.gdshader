shader_type canvas_item;
render_mode unshaded;
uniform sampler2D plate : source_color, filter_linear, repeat_disable;
uniform int shot;
uniform float t;
float hash(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float glow(vec2 p, float r){return exp(-dot(p,p)/(r*r));}
float dust(vec2 p,vec2 drift,float scale,float radius,float time){
 vec2 a=(p-drift*time)/scale;
 vec2 cell=floor(a);
 float n=hash(cell);
 vec2 v=fract(a)-.5+.57*(vec2(n,hash(cell+17.3))-.5);
 v.x+=.12*sin(time*1.7+n*43.);
 return exp(-dot(v,v)*scale*scale/(radius*radius*(.24+n)))*(.62+.38*sin(n*31.+time*2.));
}
float rain(vec2 p,float s,float time){
 p.x+=p.y*.195;
 vec2 a=(p-vec2(0.,time*s*13.))/vec2(s,s*3.5);
 vec2 id=floor(a);
 vec2 v=fract(a)-.5+.7*(vec2(hash(id),hash(id+8.))-.5);
 return exp(-abs(v.x)*s*1.65-v.y*v.y*96.)*hash(id+44.);
}
float rings(vec2 p,float time){
 vec2 a=p/vec2(92.,27.);
 vec2 id=floor(a);
 float n=hash(id);
 vec2 v=fract(a)-.5+.36*(vec2(n,hash(id+17.))-.5);
 float age=fract(time*(.96+.62*n)+n*64.);
 float d=length(v*vec2(1.,1.52));
 return (1.-smoothstep(.006,.044,abs(d-.30*age)))*(1.-age)*smoothstep(.0,.09,age);
}
void fragment(){
 float f=clamp(t/6.6,0.,1.);
 vec2 focus=vec2(.51,.5);
 float zoom=1.02+.104*f;
 if(shot==1){focus=vec2(.16+.62*f,.49);zoom=1.145-.065*f;}
 if(shot==2){focus=vec2(.74,.59);zoom=1.014+.123*f;}
 if(shot==3){focus=vec2(.298,.15);zoom=1.016+.23*f*f;}
 vec2 uv=(UV-focus)/zoom+focus;
 vec2 p=uv*vec2(1600.,900.);
 vec3 c=texture(plate,uv).rgb;
 float alpha=smoothstep(0.,.8,t);
 if(shot==0){
  alpha=1.;
  vec2 q=p-vec2(778.,463.);
  q=vec2(q.x*.982-q.y*.19,q.x*.19+q.y*.982);
  q.y*=9.15;
  float radius=length(q);
  float angle=atan(q.y,q.x);
  float k=smoothstep(.45,5.75,t);
  float r=780.-535.*k;
  float flare=glow(vec2(t-5.72,0.),.44);
  float arc=exp(-abs(radius-r)*.049)*(.68+.32*cos(7.*angle-3.6*t));
  float beam=exp(-abs(radius-710.)*.019)*pow(max(0.,cos(3.*angle+2.7*t)),6.);
  float sparks=dust(p,vec2(-46.,-106.),56.,2.7,t)+dust(p,vec2(-26.,-52.),38.,1.45,t);
  c*=.69+.22*k+.045*sin(t*3.);
  c+=vec3(1.,.63,.19)*(arc+beam)*.9;
  c+=vec3(1.,.43,.09)*sparks*smoothstep(180.,730.,p.y);
  c+=vec3(1.,.74,.34)*glow(p-vec2(825.,445.),250.+210.*k)*(.15+.11*sin(t*3.)+flare*.85);
  c=mix(c,vec3(1.,.975,.88),.73*smoothstep(5.61,6.48,t));
  c*=smoothstep(0.,1.05,t);
 }else if(shot==1){
  float wind=sin(t*1.65)*18.;
  float snow=dust(p+vec2(wind,0.),vec2(-38.,59.),36.,1.8,t)+dust(p+vec2(wind*1.6,0.),vec2(-78.,113.),69.,3.5,t)+dust(p+vec2(wind*2.,0.),vec2(-174.,223.),164.,7.,t)*.85;
  c=mix(c,vec3(1.),min(.96,snow));
  c+=glow(p-vec2(1275.,540.),87.)*vec3(.15,.069,.016)*(.7+.3*sin(3.*t));
 }else if(shot==2){
  float wet=smoothstep(684.,755.,p.y)+smoothstep(760.,1020.,p.x)*smoothstep(562.,670.,p.y);
  wet=min(1.,wet)*(1.-smoothstep(1390.,1490.,p.x));
  wet*=smoothstep(1.,1.22,length((p-vec2(1206.,548.))/vec2(84.,58.)));
  float ripples=rings(p,t)+rings(p*1.37+73.,t*1.18);
  c+=vec3(.65,.83,.95)*wet*ripples*.64;
  c+=vec3(.78,.91,1.)*(rain(p,20.,t*2.5)*.42+rain(p,44.,t*2.1)*.74+rain(p,82.,t*1.8)*.74);
  c+=vec3(.18,.085,.016)*glow(p-vec2(441.,200.),115.)*(.76+.24*sin(t*4.));
 }else{
  vec2 q=p-vec2(452.,103.);
  float a=atan(q.y,q.x);
  float rays=pow(.5+.5*sin(a*29.+t*.46+sin(13.*a-t*.28)),5.)*.12;
  c+=vec3(1.,.77,.32)*(glow(q,445.)*(.13+.045*sin(t*2.)+rays)+.74*dust(p,vec2(-14.,-24.),83.,2.3,t));
  float light=glow(p-vec2(1411.,135.),85.)+glow(p-vec2(1530.,259.),62.)+glow(p-vec2(1215.,120.),39.);
  c+=vec3(1.,.62,.16)*light*(.35+.09*sin(t*4.))*smoothstep(.3,2.8,t);
  float end=smoothstep(4.65,6.36,t);
  c=mix(c,vec3(1.,.986,.93),min(1.,end*(1.+glow(q,620.)*.7)));
 }
 COLOR=vec4(c,alpha);
}

