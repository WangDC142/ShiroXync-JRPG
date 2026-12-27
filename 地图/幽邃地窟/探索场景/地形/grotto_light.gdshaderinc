// Light field in metres. Each of the 32 horizontal slices is a separate
// height, so an amber beacon cannot illuminate a path thirteen metres below.
uniform sampler2D vigil_map : filter_linear, repeat_disable;
vec3 vigil_slice(vec2 pos, float i){
	vec2 tile=vec2(mod(i,8.),floor(i/8.));
	vec2 loc=clamp((pos*2.+.5)/256.,vec2(.002),vec2(.998));
	vec3 v=texture(vigil_map,(tile+loc)/vec2(8.,4.)).rgb;
	return v*v*2.;
}
vec3 vigil(vec3 p){
	float k=clamp((p.y+15.)*.8,0.,30.9999);
	return mix(vigil_slice(p.xz,floor(k)),vigil_slice(p.xz,floor(k)+1.),fract(k));
}
vec3 cave_plane(vec3 n){
	vec3 wt=pow(abs(n),vec3(5.));
	return wt/max(.0001,wt.x+wt.y+wt.z);
}
vec3 mottled(sampler2D tex,vec3 p,vec3 wt){
	return texture(tex,vec2(p.z,-p.y)).rgb*wt.x+texture(tex,p.xz).rgb*wt.y+texture(tex,vec2(p.x,-p.y)).rgb*wt.z;
}
