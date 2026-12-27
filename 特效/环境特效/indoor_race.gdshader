shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
global uniform float night_mix;
uniform float flow;
varying vec2 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=pos;
 float t=flow*1.85;
 float wave=sin(13.*p.y-4.*t+sin(p.x*7.+t)*1.6)+.58*sin(p.y*27.+p.x*3.1-8.*t);
 float ring=sin(21.*length(p-vec2(253.83,-4.367))-t*4.3+wave*.45);
 float foam=smoothstep(.69,1.,ring)*exp(-1.6*distance(p,vec2(253.83,-4.367)));
 vec3 c=mix(vec3(.073,.215,.25),vec3(.29,.537,.564),.5+.27*wave);
 c+=vec3(.33,.43,.42)*(foam+.47*smoothstep(1.29,1.57,wave));
 ALBEDO=c*mix(vec3(1.),vec3(.41,.53,.69),night_mix);
}
