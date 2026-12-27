shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D atlas : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform vec4 region;
uniform vec3 tint:source_color=vec3(1.);
global uniform float night_mix;
uniform vec3 head_world;
varying vec3 head_view;
void vertex(){
	head_view=(VIEW_MATRIX*vec4(head_world,1.)).xyz;
}
void fragment(){
	vec4 tex=texture(atlas,region.xy+UV*region.zw);
	if(tex.a<.46)discard;
	vec3 c=tex.rgb*tint;
	c*=mix(vec3(1.,.98,.93),vec3(.56,.56,.68),night_mix);
	ALBEDO=c*(1.-.22*smoothstep(.56,1.,UV.y));
	// Evaluate the occluder at head depth so the opening follows the same perspective as Luna.
	vec2 offset=VERTEX.xy*(head_view.z/VERTEX.z)-head_view.xy;
	float cover=1.-smoothstep(.32,.79,length(offset*vec2(1.12,1.)));
	float behind=smoothstep(.04,.63,VERTEX.z-head_view.z);
	ALPHA=1.-.76*cover*behind;
}
