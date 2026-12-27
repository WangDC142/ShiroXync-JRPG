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
void fragment(){
 vec3 p=point;
 vec3 pos=p+origin;
 vec3 n=normalize(face);
 vec3 view=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 if(dot(n,view)<0.)n=-n;
 float f=UV2.x;
 vec2 st=vec2(p.x+.41*p.z,p.y+.83*p.z);
 float cloud=texture(grain_map,mat2(vec2(.63,.37),vec2(-.37,.63))*st).r-.5;
 float grit=texture(paint,st*1.69).r-.41;
 float up=max(0.,n.y);
 float side=max(0.,dot(n,vec3(-.62,.68,.391)));
 float sky=.49+.26*side+.19*up;
 vec3 base=COLOR.rgb;
 // Oak albedo uses the metre-scaled UV set baked by smith_uv.gd.
 vec3 oak=clamp(vec3(1.)+.72*(texture(oak_map,UV).rgb-vec3(.39,.28,.205)),vec3(.76),vec3(1.26));
 vec3 col;
 vec3 ray=normalize(vec3(-4.09,1.54,-3.12)-pos);
 float fire=max(0.,dot(n,ray));
 float warm=exp(-.22*max(0.,pos.z+1.));
 if(f<2.){
  float gloss=smoothstep(.23,.58,base.b);
  vec3 h=normalize(view+normalize(vec3(-.63,.74,-.45)));
  float strip=pow(max(0.,dot(n,h)),15.);
  float edge=pow(1.-abs(dot(n,view)),3.);
  col=base*(sky+.165*cloud+.113*grit)*vec3(.93,.983,1.064);
  col+=vec3(.182,.205,.221)*(.21+.79*gloss)*(strip+.51*edge);
  col+=vec3(.225,.106,.041)*warm*(.25+.75*fire)*(.5+.5*gloss);
  if(abs(origin.y-.8)<.01){
   float contact=length((p.xz-vec2(-.238,-.054))*vec2(5.8,4.3));
   if(p.y>.627)col*=1.-.39*exp(-contact*contact);
   col*=.78+.22*smoothstep(-.11,.36,p.y);
   float lip=smoothstep(.552,.629,p.y);
   col+=vec3(.094,.048,.013)*lip*smoothstep(-.09,.28,-p.z);
   col+=vec3(.057,.031,.012)*exp(-abs(p.y-.427)*16.)*(.56-.34*p.x);
   if(p.y>.628){
    vec2 line=p.xz-vec2(-.238,-.054);
    float shadow=exp(-pow(abs(line.y-.144*line.x)*15.,2.))*smoothstep(.0,.17,line.x)*(1.-smoothstep(.61,.76,line.x));
    col*=1.-.29*shadow;
   }
  }
 }else if(abs(f-11.)<.4){
  float radius=length(p.xz);
  vec2 w=p.xz+vec2(.016*cloud,.026*cloud+.008*sin(31.*p.z+3.1*p.x));
  float pane=exp(-pow(abs(w.x+.19+.33*w.y)*4.5,2.)-pow(abs(w.y+.11)*2.22,2.));
  float fleck=exp(-pow(abs(w.y+.22+.24*w.x)*33.,2.)-pow(abs(w.x+.15)*3.7,2.));
  col=vec3(.069,.141,.169)+vec3(.094,.177,.197)*pane+vec3(.123,.179,.182)*fleck;
  col+=vec3(.211,.091,.028)*exp(-pow(abs(w.x-.176)*5.,2.)-pow(abs(w.y+.357)*11.,2.));
  col*=1.-.55*smoothstep(.46,.603,radius);
 }else{
  float endgrain=f>12.5?.046*sin(105.*length(p.xz*vec2(.78,1.))+.96*cloud):0.;
  col=base*(sky+endgrain+.06*cloud)*oak*vec3(1.,.923,.842);
  if(abs(origin.z-.317)<.01 && p.y>.64 && length(p.xz)<.619 && dot(n.xz,p.xz)<-.15)col*=.61+.39*smoothstep(.81,.951,p.y);
 }
 col*=mix(vec3(1.),vec3(.504,.562,.715),night_mix);
 col+=vec3(.074,.031,.009)*warm*(.27+.73*fire);
 ALBEDO=col;
}
