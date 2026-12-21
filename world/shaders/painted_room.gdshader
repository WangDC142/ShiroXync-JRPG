shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 hearth;
uniform vec4 lamp_a;
uniform vec4 lamp_b;
uniform vec4 window_area;
uniform float dusk;
uniform float time_s;
uniform float near_blur;
uniform bool mill;
varying vec3 projected;
void vertex(){
	// Projective texture coordinates keep the painted grain continuous over folds.
	float depth = 22.0 - (VERTEX.y - 1.42)*0.41469324 - VERTEX.z*0.90996127;
	projected = vec3(VERTEX.x / 1.12, (1.42 - VERTEX.y)*0.90996127/0.63 + VERTEX.z*0.41469324/0.63,depth);
}
float pool(vec2 p, vec4 lamp){
	vec2 q=(p-lamp.xy)/max(lamp.zw,vec2(0.1));
	return exp(-dot(q,q));
}
void fragment(){
	vec2 uv = projected.xy/projected.z + 0.5;
	if(any(lessThan(uv,vec2(0.0)))||any(greaterThan(uv,vec2(1.0))))discard;
	vec2 p=uv*vec2(560.,315.);
	float fire=pool(p,hearth);
	float warm=pool(p,lamp_a)+pool(p,lamp_b);
	float sky=pool(p,window_area);
	float pulse=.55*sin(time_s*5.1)+.25*sin(time_s*8.7+.6)+.2*sin(time_s*13.4);
	vec3 c=texture(paint,uv,near_blur*smoothstep(.74,1.,uv.y)*smoothstep(.24,.49,abs(uv.x-.5))).rgb;
	float lum=dot(c,vec3(.25,.6,.15));
	vec3 cool=mix(c,vec3(lum),.37)*vec3(.36,.49,.73);
	cool=mix(cool,vec3(.35,.59,.86)*lum,.78*min(1.,sky));
	float light=min(1.,fire*1.8+warm*1.42);
	c=mix(c,mix(cool,c*vec3(1.1,.91,.72),light),dusk);
	c+=vec3(1.,.52,.16)*((.06+.045*pulse)*fire+(.031+.008*sin(time_s*3.2))*warm)*(1.+dusk);
	if(mill){
		float glint=sin(p.y*2.8+time_s*4.+sin(p.x*.69))*sin(p.x*.42+time_s*1.8);
		c+=vec3(.13,.18,.21)*max(0.,glint)*sky*smoothstep(.49,.87,lum);
	}
	float border=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
	c*=.82+.18*smoothstep(0.,.075,border);
	ALBEDO=c;
}
