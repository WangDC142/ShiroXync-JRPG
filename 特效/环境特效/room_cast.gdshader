shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled;
uniform sampler2D sheet:filter_linear,repeat_disable;
uniform vec4 frame;
uniform vec2 throw_dir;
uniform float weight;
void vertex(){
	// The near edge stays under the feet. The far edge follows the direction of the light.
	VERTEX=vec3((UV.x-.5)*1.32+throw_dir.x*(1.-UV.y),.009,throw_dir.y*(1.-UV.y));
}
float mask(vec2 p){
	return texture(sheet,frame.xy+frame.zw*clamp(p,vec2(.004),vec2(.996))).a;
}
void fragment(){
	vec2 p=(UV-vec2(.5,1.))*vec2(1.08,1.)+vec2(.5,1.);
	float radius=.008+.036*(1.-UV.y);
	vec2 d=vec2(radius,.0);
	vec2 e=vec2(.0,radius*.67);
	float alpha=mask(p)*.2+.115*(mask(p+d)+mask(p-d)+mask(p+e)+mask(p-e));
	alpha+=.085*(mask(p+d+e)+mask(p-d-e)+mask(p+d-e)+mask(p-d+e));
	ALBEDO=vec3(.049,.026,.072);
	ALPHA=weight*alpha*(.47+.53*UV.y);
}
