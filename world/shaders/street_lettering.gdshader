shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
#include "res://world/shaders/travel_projection.gdshaderinc"
uniform sampler2D lettering : source_color, filter_linear, repeat_disable;
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);
}
void fragment(){
 vec4 ink=texture(lettering,UV);
 ALBEDO=ink.rgb/max(.001,ink.a);
 ALPHA=ink.a;
}
