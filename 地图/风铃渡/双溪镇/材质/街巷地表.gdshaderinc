// Same world-space surface on Terrain3D and the narrow lips of quays and terraces.
// The fields are linear coverage: stone, worn soil, cut flagstones, and contact shade.
uniform sampler2D town_mask:filter_linear_mipmap,repeat_disable;
uniform sampler2D town_stone:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D town_turf:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D town_rock:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D town_dirt:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D stone_n:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D grass_n:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
float brook_hash(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1031,.1030,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
vec3 brook_path(vec2 p, out vec3 bump){
	vec4 m=texture(town_mask,(p+.03125)/128.+.5);
	vec2 uv=p/3.65;
	vec3 granite=texture(town_rock,p/3.94).rgb;
	vec3 cobble=texture(town_stone,uv,0.45).rgb;
	vec3 soil=texture(town_dirt,p/4.6).rgb;
	vec3 turf=texture(town_turf,p/3.25).rgb;
	float patch=texture(town_turf,(p+1.53)/14.7).g;
	float grain=dot(cobble,vec3(.3,.57,.13));
	float chips=(grain-.395)*1.4+(soil.g-.39)*.69+(turf.g-.38)*.46;
	float stone=smoothstep(.06,.92,m.r+chips*(.18+2.4*m.r*(1.-m.r)));
	float dirt=smoothstep(.08,.93,m.g+(soil.g-turf.g)*.69);
	float grass_mix=smoothstep(.18,.60,patch);
	vec3 moss=turf*mix(vec3(.60,.81,.79),vec3(1.06,1.14,.87),grass_mix);
	vec3 earth=soil*vec3(.95,.96,.92)*(.92+.19*grass_mix);
	// Pale compacted grit remains in seams where the road dissolves into earth.
	vec3 country=mix(moss,earth,dirt);
	vec3 worn=mix(cobble,vec3(grain),.27)*vec3(.99,1.,1.035);
	worn=mix(worn,vec3(.50,.446,.37),.12+.16*smoothstep(.21,.56,patch));
	worn*=mix(vec3(.84,.87,.82),vec3(1.075,1.06,1.015),grass_mix);
	vec3 surface=mix(country,worn,stone);
	vec3 detail=texture(stone_n,uv,.9).rgb;
	bump=mix(texture(grass_n,p/3.25).rgb,detail,stone);
	bump=mix(bump,vec3(.5,.5,1.),.51*dirt*(1.-stone));
	// Dressed limestone at the thresholds. Around the fountain the surrounding
	// voussoirs are laid in three actual concentric courses, following its rim.
	vec2 delta=p-vec2(0.,3.2);
	float radius=length(delta);
	float circle=1.-smoothstep(5.02,5.10,radius);
	float flags=max(m.b,circle);
	vec2 slab=p/vec2(1.03,.64);
	slab.x+=mod(floor(slab.y),2.)*.5;
	float theta=atan(delta.y,delta.x+.00001)/6.2831853+.5;
	float course=(radius-3.18)/.51;
	float sector=theta*(32.+floor(clamp(course,0.,3.))*4.)+.5*mod(floor(course),2.);
	if(radius<5.17)slab=vec2(sector,course);
	float weathering=(granite.g-.38)*.095+(soil.g-.38)*.036;
	vec2 joint=(.5-abs(fract(slab)-.5))*vec2(.91,.59);
	float seam=min(joint.x,joint.y)+weathering;
	float aa=clamp(length(fwidth(p))*.62,.009,.064);
	float grout=smoothstep(.015-aa,.022+aa,seam);
	float bevel=(1.-smoothstep(.026,.065+aa,seam))*grout;
	float unit=brook_hash(floor(slab));
	float fleck=dot(granite,vec3(.27,.61,.12));
	vec3 ashlar=mix(vec3(.415,.382,.32),vec3(.59,.535,.44),unit);
	ashlar*=.72+.48*fleck+.18*grain;
	// A cool double border ties the stonework to the blue school roof and the bronze fountain.
	float trim=1.-smoothstep(.118,.136+aa,abs(radius-4.84));
	float lip=1.-smoothstep(.025,.035+aa,abs(radius-4.566));
	if(p.y< -17.7 && abs(p.x-28.)<3.1){
		float dx=abs(p.x-28.);
		trim=1.-smoothstep(.105,.12+aa,abs(dx-2.74));
		lip=1.-smoothstep(.024,.04+aa,abs(dx-2.46));
		ashlar*=vec3(.955,1.,1.095);
	}
	ashlar=mix(ashlar,ashlar*vec3(.47,.68,.79),trim);
	ashlar=mix(ashlar,ashlar*vec3(1.23,1.09,.75),lip);
	ashlar*=.66+.34*grout+.075*bevel;
	surface=mix(surface,ashlar,flags);
	bump=mix(bump,mix(vec3(.5,.5,1.),detail,.34),flags);
	return surface*(.13+.99*m.a);
}
