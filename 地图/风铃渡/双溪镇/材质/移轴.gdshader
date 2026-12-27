shader_type spatial;
render_mode unshaded,depth_test_disabled,depth_draw_never,cull_disabled,fog_disabled,shadows_disabled;
uniform sampler2D screen_image : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_image : hint_depth_texture, repeat_disable, filter_nearest;
uniform float indoors=0.;
uniform float vista=0.;
uniform vec4 bounds=vec4(0.);
uniform vec4 wing=vec4(0.);
uniform bool two_parts=false;
uniform float focal=50.;
void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}
float distance_to_room(vec2 x,vec4 r){
	return length(max(max(r.xy-x,x-r.zw),vec2(.0)));
}
void fragment(){
	vec2 uv=SCREEN_UV;
	float z=textureLod(depth_image,uv,0.).r;
	vec3 ndc=vec3(uv,z)*2.-1.;
	vec4 view=INV_PROJECTION_MATRIX*vec4(ndc,1.);
	view/=view.w;
	vec3 w=(INV_VIEW_MATRIX*view).xyz;
	float to_edge=distance_to_room(w.xz,bounds);
	if(two_parts)to_edge=min(to_edge,distance_to_room(w.xz,wing));
	float outside=indoors*smoothstep(.08,1.12,to_edge);
	float coc=1.55*smoothstep(8.5+vista*21.,25.+vista*24.,abs(-view.z-focal));
	float blur=mix(coc,1.85*outside,indoors);
	// The shared actor shader places the stair walker near the lens to clear both rails.
	// Its depth is a draw-order marker, not a world point outside the building.
	if(z>.95){
		outside=0.;
		blur=0.;
	}
	vec3 sample_color=textureLod(screen_image,uv,blur).rgb;
	vec2 q=uv*2.-1.;
	float edge=1.-.12*smoothstep(.26,1.71,dot(q,q));
	vec3 toned=sample_color*vec3(.99,.993,1.)*edge;
	toned=mix(toned,toned*vec3(.43,.50,.55)+vec3(.025,.04,.045),outside);
	ALBEDO=toned;
}