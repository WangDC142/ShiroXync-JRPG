shader_type canvas_item;
render_mode unshaded;
uniform float phase;
uniform int kind;
varying float fold;
void vertex(){
 vec2 p=UV*vec2(1672.,941.);
 if(kind==0){
  float u=clamp((p.x-1289.)/275.,0.,1.);
  fold=sin(phase*6.-u*8.);
  VERTEX.y+=u*(17.*fold+6.*sin(phase*11.-u*14.));
  VERTEX.x-=u*(5.+5.*cos(phase*6.-u*8.));
 }else{
  float v=kind==1?(p.y-262.)/326.:(p.y-361.)/218.;
  float x=kind==1?(p.x-1090.)/310.:(p.x-1341.)/192.;
  fold=sin(phase*4.-x*3.+float(kind))*.66+.34*sin(phase*7.+v*4.);
  VERTEX.x+=sin(v*3.14159)*(fold*11.-4.);
  VERTEX.y+=v*v*fold*5.;
 }
}
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 vec2 p=UV*vec2(1672.,941.);
 if(kind==0){c.a*=smoothstep(.042,.149,c.r-c.g);}
 else{
  float mask=smoothstep(.62,.736,c.r)*smoothstep(.025,.098,c.r-c.b);
  if(kind==1 && (p.x>1346. && p.y>359. || p.y<305.-(p.x-1156.)*.135-4.))mask=0.;
  if(kind==2 && p.y<394.-(p.x-1374.)*.18-5.)mask=0.;
  float offset=p.y-466.;
  if(kind==1){
   float right=1299.+.0024*offset*offset;
   float left=1090.+.0026*(p.y-486.)*(p.y-486.);
   if(p.x>right+7. || p.x<left-9. || p.y>542.+.0038*(p.x-1207.)*(p.x-1207.))mask=0.;
   if(p.y<306. && p.y>298.-(p.x-1156.)*.16 && p.y<310.-(p.x-1156.)*.16)mask=1.;
  }else{
   float y=p.y-498.;
   if(p.x>1487.+.004*y*y || p.x<1338.+.0034*y*y || p.y>552.+.004*(p.x-1437.)*(p.x-1437.))mask=0.;
  }
  c.a*=mask;
 }
 c.rgb*=.97+.055*fold;
 COLOR=c;
}

