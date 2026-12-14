shader_type spatial;
render_mode unshaded,cull_disabled,depth_test_disabled,depth_draw_never,fog_disabled,blend_mix;
uniform sampler2D picture : hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform sampler2D solid_depth : hint_depth_texture,filter_nearest,repeat_disable;
uniform float focus=23.;
uniform float iris=1.;
uniform float time_phase=0.;
uniform vec3 veil : source_color=vec3(.41,.56,.71);
uniform float fog=.08;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
float linear_depth(vec2 at,mat4 inv){
	float z=textureLod(solid_depth,at,0.).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc=vec3(at,z)*2.-1.;
	#else
	vec3 ndc=vec3(at*2.-1.,z);
	#endif
	vec4 p=inv*vec4(ndc,1.);
	return -p.z/p.w;
}
void fragment(){
	vec2 uv=SCREEN_UV;
	float d=linear_depth(uv,INV_PROJECTION_MATRIX);
	float back=smoothstep(2.75,7.7,d-focus);
	float front=smoothstep(1.87,4.5,focus-d);
	float aperture=max(front,back)*iris;
	vec2 px=vec2(VIEWPORT_SIZE.y/900.)/VIEWPORT_SIZE;
	vec3 raw=textureLod(picture,uv,.0).rgb;
	vec3 color=raw;
	if(aperture>.018){
		float radius=aperture*(4.2+back*4.4);
		float lod=clamp(log2(max(1.,radius*VIEWPORT_SIZE.y/900.))-.42,0.,3.1);
		vec3 blur=textureLod(picture,uv,lod).rgb;
		float w=1.;
		for(int i=0;i<8;i++){
			float phi=float(i)*.78539816;
			vec2 at=uv+vec2(cos(phi),sin(phi))*radius*.72*px;
			vec3 s=textureLod(picture,at,lod*.78).rgb;
			float a=1.+smoothstep(.48,.96,max(s.g,max(s.r,s.b)))*1.35;
			blur+=s*a;w+=a;
		}
		color=mix(color,blur/w,clamp(aperture*1.41,0.,1.));
	}
	vec3 glow=textureLod(picture,uv,2.8).rgb;
	vec3 aura=textureLod(picture,uv,4.25).rgb;
	color+=max(glow-vec3(.46),vec3(0.))*.46+max(aura-vec3(.31),vec3(0.))*.24;
	float low=smoothstep(.49,.99,uv.y);
	float haze=clamp(back*.88+low*.22+.18,0.,1.)*fog;
	color=mix(color,veil,haze);
	color=(color-vec3(.31)) * vec3(1.08,1.072,1.06)+vec3(.284,.29,.304);
	float vignette=smoothstep(.27,.72,length((uv-.5)*vec2(.96,1.08)));
	color*=1.-.35*vignette;
	ALBEDO=max(vec3(.002),color);
	ALPHA=1.;
}
