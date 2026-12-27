shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled, shadows_disabled;
global uniform float trip_focus;
uniform sampler2D flecks : filter_linear_mipmap, repeat_enable;
varying vec3 radiance;
varying vec3 drift;
varying float style;
varying float fade;
void vertex() {
	vec4 seed=INSTANCE_CUSTOM;
	vec3 center=MODEL_MATRIX[3].xyz;
	float clock=TIME;
	style=seed.a;
	float beat=6.283185*seed.x+clock*(.58+.33*seed.y);
	float life=fract(clock*(.045+.032*seed.z)+seed.x);
	vec2 size=vec2(1.);
	drift=vec3(seed.yz,clock*.013);
	if(style<.25){
		// A gauze-thin ribbon, held in the cleft and broken by its stone edges.
		center.x+=1.47*sin(beat*.27);
		center.y+=.13*cos(beat*.37);
		size=vec2(8.+seed.y*8.,1.1+seed.z*1.8);
		fade=.128+.024*sin(beat*.47);
		radiance=vec3(.17,.47,.62);
	}else if(style<.75){
		// Small suspended mineral motes confined to the sources, never to screen space.
		center+=vec3(.32*sin(beat),life*2.1,.18*cos(beat*.87));
		size=vec2(.026+.039*seed.z);
		fade=smoothstep(.05,.32,life)*(1.-smoothstep(.55,.96,life))*(.37+.24*sin(beat));
		radiance=mix(vec3(.21,.84,.93),vec3(.84,1.,.76),seed.z*.59);
	}else{
		// Light caught in the local vapour, behind each iron lantern cage.
		size=vec2(1.78+.22*seed.y);
		fade=.145+.014*sin(beat*1.62)+.009*cos(beat*3.07);
		radiance=vec3(1.,.54,.17);
	}
	vec4 view=VIEW_MATRIX*vec4(center,1.);
	fade*=smoothstep(13.,20.,-view.z)*(1.-smoothstep(trip_focus+12.,trip_focus+39.,-view.z));
	view.xy+=VERTEX.xy*size;
	POSITION=PROJECTION_MATRIX*view;
}
void fragment(){
	vec2 p=(UV-.5)*2.;
	float falloff=max(0.,1.-dot(p,p));
	float a=fade*falloff*falloff;
	if(style<.25){
		float grit=texture(flecks,drift.xy+vec2(UV.x*.93-drift.z,UV.y*.27)).g;
		a*=smoothstep(.09,.74,grit);
	}else if(style>.75)a*=exp(-dot(p,p)*3.4);
	ALBEDO=radiance;
	ALPHA=a;
}
