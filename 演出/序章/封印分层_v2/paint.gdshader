shader_type canvas_item;
render_mode unshaded;
uniform float phase;
uniform float power;
uniform float hit;
uniform int layer;
void fragment(){
 vec2 uv=UV;
 vec2 p=uv;
 if(layer==3 || layer==4){
  float f=phase+float(layer)*1.74;
  float w=(1.-smoothstep(.42,.98,uv.y))*(1.-smoothstep(.71,.99,uv.x));
  p+=w*vec2(.016*sin(uv.y*19.+f*3.)+.008*sin(uv.x*28.+f*4.),.023*cos(uv.x*21.+f*3.)+.009*sin(uv.y*31.-f*5.));
 }
 vec4 col=texture(TEXTURE,p);
 if(layer==3 || layer==4){
  float fissure=max(0.,col.r-col.g*1.42);
  col.rgb*=vec3(.76,.68,.86);
  col.rgb+=vec3(1.,.21,.035)*fissure*(.78+.48*sin(phase*6.+uv.x*21.-uv.y*13.))*(1.1-.73*power);
  col.rgb+=vec3(.35,.18,.08)*hit*(1.-uv.y);
  if(layer==3){col.rgb*=vec3(.62,.52,.74);col.a*=.76;}
 }else if(layer==5){
  float shine=pow(max(0.,cos(uv.x*9.+uv.y*5.-phase*2.)),12.);
  col.rgb*=.79+.19*power;
  col.rgb+=vec3(1.,.63,.22)*(power*.19+hit*.42)*smoothstep(.22,.82,uv.y);
  col.rgb+=vec3(1.,.86,.49)*shine*.18*power;
 }else{
  col.rgb*=.78+.12*power;
  col.rgb+=vec3(1.,.72,.44)*(.13*power+.26*hit)*smoothstep(.12,.8,uv.y);
 }
 COLOR=col;
}
