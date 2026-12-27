shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
#include "grotto_light.gdshaderinc"
#include "grotto_surface.gdshaderinc"
varying vec3 here;
varying vec3 facing;
void vertex(){
	here=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	vec3 base;vec3 light;vec3 grit;float rough;
	stone_surface(here,normalize(facing),1.,step(.5,UV.y),max(.12,UV.x),base,light,grit,rough);
	ALBEDO=base;
	EMISSION=light;
	NORMAL=mat3(VIEW_MATRIX)*grit;
	ROUGHNESS=rough;
	SPECULAR=.21;
}
