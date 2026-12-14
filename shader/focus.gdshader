shader_type spatial;
render_mode unshaded,cull_disabled,depth_test_disabled,depth_draw_never,fog_disabled,blend_mix;
uniform sampler2D picture:hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform sampler2D relief:hint_depth_texture,filter_nearest,repeat_disable;
uniform float focal=30.;
uniform vec2 mount=vec2(.5);
uniform float zoom=1.;
uniform float lens=1.;
uniform float roof_open=0.;
uniform float roof_scale=1.;
uniform vec2 roof_origin=vec2(.5);
uniform float clock=0.;
uniform float exposure=1.;
uniform float impact=0.;
uniform float chime=0.;
uniform vec2 wind=vec2(0.);
uniform bool nave=false;
uniform vec3 palette:source_color=vec3(.33,.41,.608);
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
float dist_at(vec2 at,mat4 inv){
	float raw=textureLod(relief,at,0.).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc=vec3(at,raw)*2.-1.;
	#else
	vec3 ndc=vec3(at*2.-1.,raw);
	#endif
	vec4 p=inv*vec4(ndc,1.);
	return -p.z/p.w;
}
vec3 bloom(vec2 uv){
	vec3 glow=textureLod(picture,uv,2.59).rgb;
	vec3 aura=textureLod(picture,uv,4.34).rgb;
	vec3 wide=textureLod(picture,uv,5.52).rgb;
	vec3 a=max(glow-vec3(.43),vec3(0.))*.42;
	vec3 b=max(aura-vec3(.33),vec3(0.))*.28;
	vec3 c=max(wide-vec3(.31),vec3(0.))*.21;
	return (a+b+c)*(nave?1.13:.96);
}
void fragment(){
	vec2 uv=SCREEN_UV;
	float d=dist_at(uv,INV_PROJECTION_MATRIX);
	float front=smoothstep(1.46,4.72,focal-d);
	float back=smoothstep(3.07,8.37,d-focal);
	float defocus=max(front,back)*lens;
	vec2 px=vec2(VIEWPORT_SIZE.y/900.)/VIEWPORT_SIZE;
	vec3 raw=textureLod(picture,uv,.0).rgb;
	vec3 col=mix(raw,textureLod(picture,uv,1.09).rgb,.29);
	if(defocus>.008){
		float rad=defocus*(11.47+back*4.96);
		float lod=clamp(log2(max(1.,rad*VIEWPORT_SIZE.y/900.))-.62,0.,4.2);
		vec3 blur=textureLod(picture,uv,lod).rgb;float w=1.;
		for(int i=0;i<11;i++){
			float phi=float(i)*.5711987;
			vec2 at=uv+vec2(cos(phi),sin(phi))*rad*.74*px;
			vec3 a=textureLod(picture,at,lod*.79).rgb;
			float b=1.+smoothstep(.39,.91,max(a.g,max(a.b,a.r)))*3.51;
			blur+=a*b;w+=b;
		}
		col=mix(col,blur/w,min(defocus*1.36,1.));
	}
	float lum=dot(col,vec3(.257,.649,.094));
	float highlight=smoothstep(.68,.98,lum);
	// Hold back blue and amber in the half tones. Match the slightly faded,
	// silvered print of the landscape, with clean warm practical lights.
	vec3 gray=vec3(lum);
	if(!nave){
		col=mix(gray,col,.62+.17*highlight);
		vec3 shade=vec3(.021,.045,.099);
		col=col*vec3(.774,.874,.946)+shade*(1.-lum);
		float mist=back*.228+.055+.026*sin(clock*.203+uv.x*4.81);
		col=mix(col,vec3(.402,.525,.815),max(0.,mist));
	}else{
		col=mix(gray,col,.672+.163*highlight);
		col=col*vec3(.934,.891,.845)+vec3(.021,.010,.013);
		col=mix(col,vec3(.181,.128,.125),back*.121);
	}
	vec2 field=(uv-mount)*vec2(1.,.82);
	float radius=length(field);
	vec2 eyes=vec2(uv-.5)*vec2(.989,1.11);
	float trim=smoothstep(.165,.677,length(eyes));
	float light=1.-smoothstep(.048,.391,radius);
	col+=bloom(uv)*(nave?.523:.747);
	if(!nave){
		float sky=1.-smoothstep(.13,.88,uv.y);
		float side=abs(uv.x-.49);
		float air=pow(max(.0,1.-side*1.98),1.42);
		float drift=sin(clock*.36+uv.x*6.5+wind.x*.086+wind.y*.086);
		float shafts=(.54+.46*sin((uv.x+.2*uv.y)*7.6+wind.x*.19+clock*.16));
		float diffusion=(.19+.39*back+.32*shafts)*sky*air*(1.-roof_open);
		col=mix(col,vec3(.62,.733,.94),diffusion*.61);
		col+=vec3(.019,.026,.073)*front;
		col+=vec3(.049,.054,.093)*max(0.,drift)*light*(1.-roof_open);
	}else{
		float centre=pow(max(.0,1.-abs(uv.x-.5)*3.),2.);
		col+=vec3(.018,.014,.019)*centre;
		col+=vec3(.106,.177,.253)*chime*light;
	}
	col+=(nave?vec3(.058,.034,.019):vec3(.097,.105,.096))*light;
	col+=vec3(.008,.009,.013);
	col*=mix(1.,nave?.275:.339,trim);
	if(roof_open>.0){
		float inside=1.-smoothstep(.178,.32,length((uv-roof_origin)*vec2(1.58,1.))*roof_scale);
		col*=1.-roof_open*(.575-.591*inside);
		col+=vec3(.067,.024,.0)*roof_open*inside;
		col=mix(col,col*vec3(1.036,.901,.772),roof_open*inside*.67);
	}
	ALBEDO=max(col*exposure+vec3(.142,.168,.19)*impact,vec3(.003));
	ALPHA=1.;
}
