shader_type spatial;
render_mode cull_disabled;
#include "res://world/shaders/travel_projection.gdshaderinc"
uniform vec3 tint : source_color;
uniform sampler2D surface : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float glow = .31;
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);
}
void fragment(){
 vec4 leaf=texture(surface,UV);
 if(leaf.a<.41) discard;
 ALBEDO=leaf.rgb*tint;
 EMISSION=ALBEDO*glow;
 ROUGHNESS=.85;
}
