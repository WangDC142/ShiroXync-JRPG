shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform sampler2D art: source_color,filter_linear_mipmap,repeat_disable;
uniform bool flip_x=false;
uniform float seconds=0.;
uniform float power=.17;
uniform vec2 frame=vec2(0.,1.);
void fragment(){
	float d=UV.y;
	vec2 uv=vec2((frame.x+(flip_x?1.-UV.x:UV.x)+.015*d*sin(82.*d+2.1*seconds))/frame.y,1.-d);
	vec4 sample_px=texture(art,uv,.33);
	ALBEDO=sample_px.rgb*vec3(.74,.86,1.);
	ALPHA=power*sample_px.a*pow(1.-d,1.71);
}