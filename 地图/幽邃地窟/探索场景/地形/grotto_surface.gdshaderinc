uniform sampler2D phyllite : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D dripstone : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ashlar : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D flagstone : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D lichen : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D silt : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D strata_map : filter_linear,repeat_disable;
uniform sampler2D stone_normal : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D cliff_normal : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D step_normal : filter_linear_mipmap_anisotropic,repeat_enable;

// Distance from the landing along an actual bridge axis. Stairs use the
// same stone, but stay independent of the three landing transitions.
float inlay(vec2 at,vec2 a,vec2 b,float radius) {
	vec2 dir=normalize(b-a);
	vec2 offset=at-a;
	float u=dot(offset,dir);
	float v=abs(dot(offset,vec2(-dir.y,dir.x)));
	float end=min(u,length(b-a)-u);
	return (1.-smoothstep(radius,radius+.45,v))*(1.-smoothstep(.38,2.84,end))*step(-.31,end);
}
void stone_surface(vec3 p,vec3 n,float structure,float dressed,float shade,
			out vec3 base,out vec3 light,out vec3 relief,out float gloss) {
	vec3 w=cave_plane(n);
	vec4 control=texture(strata_map,(p.xz+.125)/128.);
	vec2 rockuv=p.xz/3.0;
	float vein=sin(.74*p.x+.29*p.z)+.58*cos(1.75*p.z-.81*p.y)+.37*sin(1.89*p.x+.65*p.y);
	float old=texture(silt,p.xz*.113+.57).r;
	vec3 stratum=p+vec3(.17*sin(p.z*.93),.19*vein,.13*sin(.65*p.x));
	vec3 split=mottled(phyllite,stratum/3.56,w);
	vec3 fluted=mottled(dripstone,(p+vec3(0.,.15*vein,0.))/vec3(2.96,3.82,2.96),w);
	vec3 moss=mottled(lichen,(stratum+vec3(1.32,0.,.61))/2.84,w);
	float damp=control.b;
	float faces=smoothstep(-.32,1.02,vein+.26*p.y/9.+structure*.43);
	vec3 wall=mix(split,fluted,.14+.74*faces);
	float exposure=clamp(.25+.64*control.g+.14*vein-.13*structure,0.,1.);
	wall=mix(wall,moss*vec3(.62,.97,.98),smoothstep(.53,.97,exposure+.41*(moss.g-wall.g))*.88);
	vec3 grit=texture(silt,p.xz/2.76).rgb*vec3(.95,1.05,1.13);
	vec3 shale=texture(flagstone,rockuv).rgb;
	float usetrail=smoothstep(.09,.81,control.r+.44*(shale.r-grit.r)+.22*(old-.29));
	vec3 floor_col=mix(grit,shale,clamp(.32+.71*usetrail-.11*damp,0.,1.));
	floor_col=mix(floor_col,moss*vec3(.79,1.,1.04),smoothstep(.26,.91,control.g+(.38-shale.r)*.74)*(1.-.83*usetrail));
	floor_col*=mix(vec3(.77,.83,.9),vec3(1.21,1.15,1.06),.07+.90*usetrail);
	float on_floor=smoothstep(.53,.91,n.y+.15*(old-.39));
	vec3 ground=mix(wall,floor_col,on_floor);
	vec2 axis=vec2(1.,0.);
	if(p.x<56.7 && p.z>58. && p.z<74.)axis=normalize(vec2(16.6,-12.9));
	else if(p.x>60. && p.z<57.)axis=normalize(vec2(17.65,-8.05));
	else axis=normalize(vec2(18.25,1.5));
	vec2 masonry=vec2(dot(p.xz,axis),dot(p.xz,vec2(-axis.y,axis.x)))/3.03;
	vec3 hewn=texture(ashlar,masonry).rgb;
	vec3 stepstone=mix(hewn,shale,.17+.23*control.g)*vec3(1.09,1.04,.97);
	vec3 built=mix(wall*vec3(.94,.86,.81),stepstone,smoothstep(.14,.8,n.y));
	vec3 rock=mix(wall,shale*.87,smoothstep(.64,.96,n.y)*.73);
	if (dressed>.5){
		float contact=max(inlay(p.xz,vec2(35.4,55.25),vec2(53.65,56.75),3.31),
			max(inlay(p.xz,vec2(60.9,56.2),vec2(78.55,48.15),3.24),
				inlay(p.xz,vec2(39.2,73.6),vec2(55.8,60.7),3.02)));
		float worn=smoothstep(.0,1.,contact+contact*(1.-contact)*((shale.r-.32)*2.4+.31*vein));
		built=mix(built,ground,worn);
	}
	base=mix(ground,mix(rock,built,dressed),structure);
	base*=mix(vec3(.78,.87,.98),vec3(1.11,1.03,.93),smoothstep(-7.,12.,p.y));
	base*=clamp(.92+.054*vein+.29*(old-.31),.73,1.13);
	base*=mix(1.,.77,damp*(1.-.85*dressed));
	float abyss=mix(.018,1.,smoothstep(-17.45,-9.81,p.y));
	// Worn bronze compass ring on the floor echoes the dial behind the bell.
	// Its angular gaps expose the same stone, moss and cracks as the path.
	if (p.z<27.6 && p.y< -6.75 && structure<.5 && on_floor>.75) {
		vec2 local=p.xz-vec2(63.,20.5);
		float r=length(local);
		float angle=atan(local.y,local.x+.00001);
		float sector=abs(fract(angle*5.092958+.5)-.5);
		float nick=.013*sin(19.*angle+3.*vein)+.012*sin(29.*angle);
		float band=min(abs(r-4.57+nick)-.043,abs(r-4.84+nick)-.018);
		float line=1.-smoothstep(-.01,.038,band);
		float tick=(1.-smoothstep(.025,.081,sector))*(1.-smoothstep(.12,.18,abs(r-4.71)));
		float broken=smoothstep(.06,.43,shale.r+.155*vein+.08-.35*control.g);
		float mark=max(tick,line)*broken*(1.-smoothstep(.4,.49,sector));
		base=mix(base,vec3(.48,.338,.17)*(.47+shale.r),mark*.87);
	}
	base*=shade*abyss;
	vec3 lum=vigil(p);
	light=(base+.026)*lum*vec3(2.43,1.94,1.61);
	light+=base*vec3(.072,.101,.153)*(.65+.35*on_floor);
	// Let the passage fade into shadow where the world transfer begins.
	float threshold=smoothstep(101.65,107.25,p.z);
	base*=1.-.92*threshold;
	light*=1.-.93*threshold;
	vec2 s=texture(stone_normal,rockuv).rg*2.-1.;
	vec2 st=texture(step_normal,masonry).rg*2.-1.;
	s=mix(s,axis*st.x+vec2(-axis.y,axis.x)*st.y,structure*dressed);
	vec2 kx=texture(cliff_normal,vec2(stratum.z,-stratum.y)/3.56).rg*2.-1.;
	vec2 kz=texture(cliff_normal,vec2(stratum.x,-stratum.y)/3.56).rg*2.-1.;
	vec3 cov=vec3(s.x,0.,-s.y)*w.y+vec3(0.,kx.y,kx.x)*w.x+vec3(kz.x,kz.y,0.)*w.z;
	relief=normalize(n+cov*.71);
	gloss=.89-.47*damp;
}
