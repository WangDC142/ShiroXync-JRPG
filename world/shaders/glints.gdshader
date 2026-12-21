shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled, shadows_disabled;
global uniform float night_mix;
uniform float radius=1.;
uniform vec3 hue:source_color=vec3(1.,.61,.21);
uniform float strength=.23;
uniform int form=0;
varying float fade;
varying vec4 modulate;
#include "res://world/shaders/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

 vec3 center=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
 vec3 v=(VIEW_MATRIX*vec4(center,1.)).xyz;
 v.xy+=VERTEX.xy*radius;
 POSITION=PROJECTION_MATRIX*vec4(v,1.);
 fade=1.;
 modulate=COLOR;
}
void fragment(){
 vec2 xy=(UV-.5)*2.;
 float d=dot(xy,xy);
 if(d>1.)discard;
 float q=pow(max(0.,1.-sqrt(d)),2.39)*.78+.22*exp(-d*19.);
 // Keep the halo centred on the fixture at every camera and player position.
 float v=strength*.42*night_mix;
 ALBEDO=hue;
 ALPHA=q*v;
}
