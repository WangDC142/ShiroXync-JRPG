shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform sampler2D ink : filter_nearest, repeat_disable;
void fragment() {
	vec4 p = texture(ink, UV);
	vec3 c = p.rgb / max(p.a, .001);
	float v = dot(c, vec3(.24,.62,.14));
	vec3 water = vec3(.052,.145,.219);
	if (v > .20) water = vec3(.068,.268,.376);
	if (v > .33) water = vec3(.079,.414,.523);
	if (v > .45) water = vec3(.096,.562,.652);
	if (v > .57) water = vec3(.163,.709,.749);
	if (v > .68) water = vec3(.359,.829,.824);
	if (v > .78) water = vec3(.636,.921,.852);
	if (v > .88) water = vec3(.896,.98,.884);
	float a = floor(p.a*6.0+.5)/6.0;
	COLOR = vec4(mix(c,water,.84)*a,a);
}
