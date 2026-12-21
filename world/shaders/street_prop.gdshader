shader_type spatial;
#include "res://world/shaders/travel_projection.gdshaderinc"
uniform vec3 tint : source_color;
uniform sampler2D surface : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile_scale = 0.;
uniform float glow = .31;
varying vec3 tile_pos;
varying vec3 weights;
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);
 tile_pos = VERTEX * tile_scale * vec3(1.,-1.,1.);
 weights = abs(NORMAL);
 weights /= max(.001, dot(weights,vec3(1.)));
}
void fragment(){
 vec3 color;
 if(tile_scale > 0.){
  color = texture(surface,tile_pos.xy).rgb * weights.z
        + texture(surface,tile_pos.xz).rgb * weights.y
        + texture(surface,tile_pos.zy * vec2(-1.,1.)).rgb * weights.x;
 }else{
  color = texture(surface,UV).rgb;
 }
 ALBEDO = color * tint;
 EMISSION = ALBEDO * glow;
 ROUGHNESS = .85;
}
