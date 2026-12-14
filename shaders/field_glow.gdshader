shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,blend_add,fog_disabled;
uniform vec3 tint:source_color;
uniform float amount=.22;
void fragment(){
	float d=length(UV-.5)*2.;
	float f=clamp(1.-d,0.,1.);
	ALBEDO=tint;
	ALPHA=f*f*(.86+.5*f*f)*amount;
}