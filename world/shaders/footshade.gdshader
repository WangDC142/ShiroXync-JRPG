shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled,shadows_disabled;
uniform float density=.78;
#include "res://world/shaders/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

}
void fragment(){
 vec2 p=(UV-.5)*2.;
 float d=dot(p,p);
 float mask=(1.-smoothstep(.09,.98,d))*.64+.36*exp(-8.*d);
 ALBEDO=vec3(.055,.039,.057);
 ALPHA=mask*density;
}