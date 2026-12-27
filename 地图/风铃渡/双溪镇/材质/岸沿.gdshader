shader_type spatial;
render_mode cull_disabled,diffuse_lambert,specular_disabled;
#include "res://地图/风铃渡/双溪镇/材质/街巷地表.gdshaderinc"
varying vec3 location;
varying vec3 axis;
void vertex(){
	location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	vec3 bump;
	vec3 base=brook_path(location.xz,bump);
	vec2 stone_uv=vec2(abs(axis.x)>abs(axis.z)?location.z:location.x,-location.y)/3.4;
	vec3 wall=texture(town_rock,stone_uv).rgb*vec3(.72,.76,.68);
	ALBEDO=mix(wall,base,smoothstep(.54,.92,abs(axis.y)))*.94;
	EMISSION=ALBEDO*.056;
	ROUGHNESS=.97;
}
