shader_type canvas_item;
render_mode unshaded;
uniform int kind;
uniform float phase;
uniform sampler2D base : source_color, filter_linear;
void fragment(){
 vec2 p=UV*vec2(1672.,941.);
 vec4 col=texture(TEXTURE,UV);
 if(kind==1){
  col.a*=smoothstep(.045,.15,col.r-col.g);
 }else if(kind==2){
  float d=abs((p.x-680.)*.798+(p.y-653.)*.603);
  if(p.y>648. && d<7.5){
   vec2 offset=vec2(p.x>637.?-17.:18.,0.);
   col.rgb=texture(TEXTURE,UV+offset/vec2(1672.,941.)).rgb;
  }
 }else if(kind==3){
  float s=sin(phase*5.-p.x*.017+p.y*.006);
  col.rgb*=.97+.042*s;
 }else if(kind==4){
  float gust=.5+.5*sin(phase*2.-p.x*.0038);
  col.rgb*=mix(vec3(.99,.977,.965),vec3(.82,.90,.965),gust*.73);
  float lamp=exp(-length((p-vec2(520.,515.))*vec2(1.,.86))*.016);
  col.rgb+=vec3(.175,.061,.006)*lamp*(.8+.2*sin(phase*5.));
 }else if(kind==5){
  col.a*=smoothstep(.042,.14,col.r-col.g);
  col.rgb+=vec3(.13,.054,.012)*(.65+.35*sin(phase*5.));
 }
 if(kind!=4){
  vec3 plaster=texture(base,SCREEN_UV).rgb;
  col.rgb+=.14*(plaster-vec3(.56,.57,.55));
 }
 COLOR=col;
}
