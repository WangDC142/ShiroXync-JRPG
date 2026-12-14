shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled,blend_mix;
uniform float fade=1.;
void fragment(){
	float n=length((UV-.5)*vec2(2.,2.));
	ALBEDO=vec3(.017,.023,.044);
	ALPHA=pow(max(0.,1.-n*n),1.68)*.87*fade;
}