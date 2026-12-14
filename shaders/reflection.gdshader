shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D sprite_tex:source_color, filter_linear_mipmap,repeat_disable;
uniform float opacity=.23;
uniform float clock_s=0.;
void fragment(){
	float d=UV.y;
	float offset=(sin(220.*d+clock_s*2.8)+sin(d*379.+clock_s*1.1))*.009*d;
	vec2 p=vec2(UV.x+offset,1.0-d);
	vec4 pix=texture(sprite_tex,p);
	ALBEDO=pix.rgb*vec3(.7,.82,1.0);
	ALPHA=pix.a*opacity*pow(1.-d,1.7);
}