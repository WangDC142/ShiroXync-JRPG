shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D timber: source_color, filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 stain:source_color;
uniform float brass;
global uniform float night_mix;
void fragment(){
	vec3 n=normalize(NORMAL);
	vec3 l=normalize(vec3(-.72,.81,.48));
	vec3 wood=texture(timber,UV*vec2(.55,.33)).rgb;
	float diffuse=max(dot(n,l),0.);
	float glint=pow(max(0.,dot(n,normalize(l+VIEW))),14.);
	vec3 grain=mix(vec3(.5)+wood*.67,vec3(.9)+wood*.18,brass);
	vec3 result=stain*grain*(vec3(.81,.72,.64)+vec3(.66,.58,.51)*diffuse);
	result*=.89+.22*smoothstep(-1.4,1.4,VERTEX.y+2.2);
	result+=vec3(.86,.51,.17)*glint*(.09+.69*brass);
	ALBEDO=result*mix(vec3(1.),vec3(.49,.52,.68),night_mix);
}
