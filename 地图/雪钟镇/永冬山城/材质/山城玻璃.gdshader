shader_type spatial;
render_mode cull_disabled,diffuse_lambert,specular_disabled;
#include "res://地图/雪钟镇/永冬山城/材质/山城剖面.gdshaderinc"
uniform vec3 tint : source_color = vec3(.84);
uniform float density=.36;
uniform vec4 lane_window=vec4(0.);
uniform float lane_opacity=0.;
varying vec3 wp;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 if(hidden_section(wp))discard;
 float opacity=density;
 if(in_front(wp) && abs(PROJECTION_MATRIX[3][3])<.5){
  if(CAMERA_VISIBLE_LAYERS==262147u)discard;
  if(lane_opacity>0. && lane_window.w>0.){
   vec2 at=(SCREEN_UV-lane_window.xy)/lane_window.zw;
   float d=length(at*vec2(1.94,1.69));
   opacity*=1.-(1.-smoothstep(.28,.851,d))*lane_opacity;
  }
 }
 ALBEDO=tint;
 ALPHA=opacity;
 ROUGHNESS=.39;
}
