shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform float power;
uniform float hit;
uniform vec2 center;
uniform float tilt;
uniform vec2 tip1;
uniform vec2 tip2;
uniform vec2 tip3;
uniform bool front;
float sq(float x){return x*x;}
float line(float d,float w,float aa){return 1.-smoothstep(w,w+aa,abs(d));}
float star(vec2 p){
 return exp(-length(p)*.036)+.78*exp(-abs(p.x)*.009-abs(p.y)*.38)+.62*exp(-abs(p.y)*.018-abs(p.x)*.55);
}
void fragment(){
 vec2 p=UV*vec2(1600.,900.);
 vec2 v=p-center;
 float ca=cos(tilt),sa=sin(tilt);
 vec2 q=vec2(ca*v.x+sa*v.y,-sa*v.x+ca*v.y);
 float ph=t*TAU/10.;
 float strength=.32+.68*power;
 if(front){
  float a=star(p-tip1)*smoothstep(.46,.83,power)+star(p-tip2)*smoothstep(.26,.67,power)+star(p-tip3)*smoothstep(.57,.95,power);
  float spread=exp(-length(q*vec2(.6,2.))*.003);
  vec3 light=vec3(1.,.73,.29)*a*(1.15+hit)+vec3(1.,.76,.4)*spread*(.17*power+.64*hit);
  float alpha=clamp(light.r,0.,1.); COLOR=vec4(light/max(.001,alpha),alpha);
 }else{
  float width=665.+115.*power+10.*sin(ph*2.);
  vec2 u=vec2(q.x,q.y/.192)/width;
  u/=max(.56,1.+.115*u.y);
  float r=length(u), a=atan(u.y,u.x);
  float aa=clamp(fwidth(r),.001,.009);
  float b=a+ph*.25;
  float c=a-ph*.5;
  float ink=line(r-1.,.003,aa)+line(r-.978,.001,aa)+line(r-.827,.002,aa)+line(r-.806,.001,aa);
  float weave=.9+.061*cos(24.*b);
  ink+=.84*line(r-weave,.001,aa)+.84*line(r-1.8+weave,.001,aa);
  float bead=length(vec2(r-.90,sin(b*12.)*.077));
  ink+=line(bead-.026,.002,aa)+line(bead,.008,aa);
  float petals=abs(cos(4.*c));
  ink+=line(r-.26-.53*petals,.002,aa)+.65*line(r-.22-.53*petals,.001,aa);
  ink+=line(r-.49,.002,aa)+line(r-.464,.001,aa)+line(r-.245,.003,aa);
  float spoke=abs(sin(8.*c));
  ink+=line(spoke*r,.002,aa)*smoothstep(.26,.30,r)*(1.-smoothstep(.74,.76,r));
  ink+=line(r-.14-.054*cos(8.*b),.003,aa)+line(r-.082,.005,aa);
  ink+=line(r-1.04,.001,aa)*smoothstep(.2,.8,cos(12.*a-3.*ph));
  ink+=line(r-1.074,.002,aa)*smoothstep(.92,.99,cos(96.*a-6.*ph));
  float gleam=pow(max(0.,cos(a*3.-ph*3.)),10.);
  float glow=exp(-abs(r-.98)*19.)+.6*exp(-abs(r-.48)*19.)+exp(-r*4.);
  float mask=1.-smoothstep(.52+.65*power,.76+.65*power,r);
  float ray=pow(max(0.,cos(24.*a+ph*6.)),8.)*exp(-r*1.5);
  vec3 gold=mix(vec3(.96,.48,.075),vec3(1.,.994,.825),clamp(.25+ink*.47+gleam*.52+hit,0.,1.));
  float density=clamp((ink*.92+.12*(1.-smoothstep(.9,1.,r)))*mask*strength,0.,1.);
  vec3 aura=vec3(1.,.63,.21)*(glow*(.28+gleam*.48)+ray*.21)*mask*strength;
  float wave=exp(-abs(r-(.48+1.1*(t-3.4)))*42.)*smoothstep(3.4,3.55,t)*(1.-smoothstep(4.,4.7,t));
  float opacity=clamp(density+.45*max(aura.r,wave),0.,1.);
  COLOR=vec4((gold*density+aura+wave*vec3(1.,.8,.5))/max(.001,opacity),opacity);
 }
}
