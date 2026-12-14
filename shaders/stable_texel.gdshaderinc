// A magnified source texel occupies a flat interior. Only a physical pixel
// that straddles two source cells needs their weighted average. During
// minification we keep the original local coordinate and sample an explicit LOD.
vec2 texel_coverage(vec2 uv, vec2 dimensions, vec2 footprint) {
	if (min(footprint.x, footprint.y) >= 1.0) { return uv; }
	vec2 units = uv * dimensions;
	vec2 center = floor(units) + .5;
	vec2 d = units - center;
	vec2 span = clamp(footprint, vec2(.001), vec2(1.));
	vec2 overlap = max((abs(d)-.5)/span + .5, vec2(0.));
	return (center + sign(d)*overlap)/dimensions;
}
// Restore fine interior accents after minification. Do not sharpen the
// transparent silhouette, as it must retain its coverage against each backdrop.
vec3 interior_detail(vec4 pix, vec4 up, vec4 left, vec4 right, vec4 down, float strength) {
	float mask = min(pix.a, min(min(up.a,down.a),min(left.a,right.a)));
	vec3 near_color = .25*(up.rgb+left.rgb+right.rgb+down.rgb);
	vec3 delta = clamp(pix.rgb-near_color,vec3(-.24),vec3(.24));
	return clamp(pix.rgb+delta*(strength*smoothstep(.82,1.,mask)),vec3(0.),vec3(1.));
}