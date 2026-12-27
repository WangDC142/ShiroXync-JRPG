shader_type canvas_item;
render_mode unshaded,blend_add;
uniform float clock_s;
uniform float strength;
uniform float reveal;
uniform float scale_px;
float line_at(float x,float w){return 1.-smoothstep(w,w+.006,abs(x));}
float dash(float a,float n){return abs(fract(a*n+.5)-.5);}
float poly(vec2 p,float n,float a){
 float h=6.2831853/n;
 float t=mod(atan(p.y,p.x+.0001)+a+h*.5,h)-h*.5;
 return length(p)*cos(t);
}
void fragment(){
 vec2 p=((floor(UV*scale_px)+.5)/scale_px-.5)*2.44;
 float r=length(p);
 float a=atan(p.y,p.x+.0001)/6.2831853;
 float t=clock_s;
 float b=a+t*.032;
 float c=a-t*.048;
 float arc=smoothstep(.0,.055,reveal-abs(fract(a+.75)-.5)*1.88);
 float gold=line_at(r-.992,.004)+line_at(r-.802,.003)+line_at(r-.753,.002);
 gold+=line_at(r-.944,.002)*step(.16,dash(c,12.));
 gold+=line_at(r-.69,.003)*step(.34,dash(b,8.));
 float ice=line_at(r-.974,.003)+line_at(r-.772,.005)+line_at(r-.475,.004)+line_at(r-.438,.003);
 ice+=line_at(r-.966,.018)*step(dash(b,128.),.092);
 float star=line_at(poly(p,3.,t*.32)-.37,.004)+line_at(poly(p,3.,t*.32+3.141593)-.37,.004);
 star+=line_at(poly(p,4.,-t*.41)-.51,.003)+line_at(poly(p,4.,-t*.41+.785398)-.51,.003);
 float rune=0.;
 if(r>.81&&r<.94){
  float id=floor(c*32.);
  vec2 v=vec2((fract(c*32.)-.5)*1.65,(r-.872)*15.);
  float flip=mod(id,2.)*2.-1.;
  rune=line_at(v.x,.043)+line_at(v.y-abs(v.x)*1.1+.64,.05)*step(abs(v.x),.56);
  rune+=line_at(v.y-v.x*flip-.13,.05)*step(abs(v.x),.49);
  if(mod(id,3.)<1.)rune+=line_at(abs(v.x)+abs(v.y-.37)-.39,.055);
 }
 float glint=length(vec2(dash(b,8.)*5.4,r-.985));
 float gem=line_at(abs(dash(b,8.)*3.2)+abs(r-.985)-.096,.005);
 float aura=exp(-abs(r-.97)*21.)+.63*exp(-abs(r-.76)*22.)+.58*exp(-abs(r-.46)*22.);
 vec3 col=vec3(.51,.2,1.)*(aura*.96+.22*step(r,.99))+vec3(.78,.57,1.)*(ice+star*.76)+vec3(1.,.78,.39)*(gold+rune+gem)+vec3(.74,.66,1.)*exp(-glint*24.)*2.;
 COLOR=vec4(col,strength*arc);
}
