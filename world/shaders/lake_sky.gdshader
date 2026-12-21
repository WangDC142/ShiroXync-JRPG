shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
global uniform float night_mix;
uniform sampler2D distant : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
#include "res://world/shaders/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

}
void fragment(){
 vec2 tc=vec2(1.-abs(mod(UV.x,2.)-1.),clamp(UV.y,.003,.997));
 vec3 c=texture(distant,tc).rgb;
 c=mix(c,vec3(.157,.464,.899),smoothstep(.0,.29,-UV.y));
 float band=smoothstep(.805,.84,tc.y)*(1.-smoothstep(.862,.874,tc.y));
 float window=smoothstep(.71,.94,c.r)*smoothstep(.59,.88,c.g)*band;
 vec3 moon=c*vec3(.093,.183,.31)+vec3(.017,.038,.081);
 moon+=vec3(.56,.294,.067)*window;
 ALBEDO=mix(c*.94+vec3(.027,.035,.029),moon,night_mix);
}
