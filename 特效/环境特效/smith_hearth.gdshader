shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
global uniform float night_mix;
uniform sampler2D paint : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D grain_map : filter_linear_mipmap,repeat_enable;
uniform float heat=1.;
varying vec3 point;
varying vec3 face;
void vertex(){
 point=VERTEX;
 face=NORMAL;
}
void fragment(){
 vec3 p=point;
 vec3 n=normalize(face);
 vec2 uv=vec2(p.x+p.z*.67,p.y+p.z*.81);
 float cloud=texture(grain_map,vec2(uv.x+.6*uv.y,uv.y-.6*uv.x)*.38).r-.5;
 float grit=texture(grain_map,vec2(uv.y+.36*uv.x,uv.x-.36*uv.y)*2.4).r-.5;
 float stone=texture(paint,UV).r;
 float metal=1.-step(.4,abs(UV2.x-3.));
 vec3 base=COLOR.rgb;
 base*=1.+(1.-metal)*.48*(stone-.44);
 float sky=.49+.31*max(0.,dot(n,normalize(vec3(-.43,.82,.36))))+.13*abs(n.z);
 float inside=(1.-smoothstep(1.05,1.37,abs(p.x)))*(1.-smoothstep(.43,.79,p.z))*smoothstep(.91,1.1,p.y);
 float soot=smoothstep(1.34,2.89,p.y+.38*cloud)*inside;
 soot+=.46*exp(-6.*abs(p.y-3.12))*(1.-smoothstep(.65,1.7,abs(p.x)));
 vec3 dirt=mix(vec3(1.),vec3(.44,.39,.41),soot);
 vec3 lit=base*sky*dirt*(1.+.17*cloud+.123*grit)*mix(vec3(.97,.97,1.02),vec3(.55,.59,.72),night_mix);
 vec3 delta=(p-vec3(0.,1.21,.12))*vec3(.87,1.09,.89);
 float fire=exp(-.83*dot(delta,delta))*heat;
 lit+=fire*(vec3(.525,.167,.036)+base*vec3(.51,.27,.11))*(.4+.6*inside);
 if(metal>.5){
  float edge=pow(max(0.,dot(n,normalize(vec3(-.35,.71,.61)))),5.);
  lit+=vec3(.098,.105,.116)*edge+vec3(.093,.047,.021)*exp(-abs(p.y-3.28)*4.);
  lit+=vec3(.16,.052,.01)*fire;
  if(p.y<1.46)lit*=.72;
  if(p.y>3.3)lit*=.89+.13*smoothstep(3.38,4.32,p.y);
 }
 if(UV2.x>12.5){
  float coal=smoothstep(.19,.86,base.r);
  lit=mix(base*vec3(.51,.44,.5),vec3(1.,.245,.024),coal*heat);
  lit+=vec3(.24,.041,.006)*(1.-smoothstep(1.054,1.173,p.y))*(.86+.4*cloud);
 }
 ALBEDO=lit*COLOR.a;
}
