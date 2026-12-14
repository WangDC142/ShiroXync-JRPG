shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform sampler2D plate : source_color, filter_linear_mipmap, repeat_disable;
uniform float fade=1.;
void fragment(){
	vec3 col=texture(plate,UV,-.25).rgb;
	ALBEDO=col;
	ALPHA=fade;
}