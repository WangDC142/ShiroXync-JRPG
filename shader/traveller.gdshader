shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
#include "res://shaders/stable_texel.gdshaderinc"
uniform sampler2D art:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D solid:hint_depth_texture,repeat_disable,filter_nearest;
uniform vec4 source=vec4(0.,0.,1.,1.);
uniform vec3 tint:source_color=vec3(1.);
uniform float fade=1.;
uniform bool guest=false;
uniform bool hostile=false;
uniform float danger=0.;
uniform bool mirror=false;
uniform bool cover=false;
uniform float distance_fade=0.;
uniform float upright=.42;
varying flat vec2 lower;
varying flat vec2 extent;
void vertex(){
	mat4 mvp=PROJECTION_MATRIX*MODELVIEW_MATRIX;
	vec4 o=mvp*vec4(0.,0.,0.,1.);
	vec4 clip=mvp*vec4(VERTEX,1.);
	vec2 grid=VIEWPORT_SIZE*.5;
	vec2 r=(mvp*vec4(VERTEX,0.)).xy/o.w*grid;
	vec2 delta=sign(r)*floor(abs(r)+vec2(.5006));
	vec2 center=round((o.xy/o.w+1.)*grid);
	lower=center-abs(delta);
	extent=max(2.*abs(delta),vec2(1.));
	clip.xy=((center+delta)/grid-1.)*clip.w;
	POSITION=clip;
}
void fragment(){
	vec2 at=(FRAGCOORD.xy-lower)/extent;
	if(mirror){at.x=1.-at.x;}
	vec2 dims=vec2(textureSize(art,0))*source.zw;
	vec2 uv=source.xy+at*source.zw;
	vec2 v=dims/extent;
	float lod=max(0.,log2(max(v.x,v.y))-(guest?.14:.32));
	if(guest){lod+=distance_fade*1.82;}
	if(hostile){uv=texel_coverage(uv,dims,v);}
	uv=clamp(uv,source.xy+.002,source.xy+source.zw-.002);
	vec4 c=textureLod(art,uv,lod);
	vec2 delta=source.zw/extent;
	vec4 a=textureLod(art,uv+vec2(delta.x,0),lod);
	vec4 b=textureLod(art,uv-vec2(delta.x,0),lod);
	vec4 f=textureLod(art,uv+vec2(0,delta.y),lod);
	vec4 e=textureLod(art,uv-vec2(0,delta.y),lod);
	float edge=max(max(a.a,b.a),max(e.a,f.a));
	float rim=1.-min(min(a.a,b.a),min(e.a,f.a));
	vec3 ink=c.rgb+clamp(c.rgb-(a.rgb+b.rgb+e.rgb+f.rgb)*.25,vec3(-.27),vec3(.27))*.197;
	ink*=tint;
	if(hostile){
		ink+=vec3(.058,.019,.003)*danger*c.a;
	} else {
		ink+=vec3(.19,.179,.126)*rim*c.a;
	}
	float depth=textureLod(solid,SCREEN_UV,0.).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc=vec3(SCREEN_UV,depth)*2.-1.;
	#else
	vec3 ndc=vec3(SCREEN_UV*2.-1.,depth);
	#endif
	vec4 behind=INV_PROJECTION_MATRIX*vec4(ndc,1.);
	float occ=smoothstep(.086,.213,-VERTEX.z+behind.z/behind.w-upright*(1.-at.y)*.91);
	float opacity=mix(1.,cover?.523:.0,occ);
	float silhouette=clamp(edge-c.a,0.,1.);
	vec3 col=mix(ink,vec3(.023,.031,.063),silhouette*.62);
	if(cover){col=mix(col,vec3(.793,.91,.942),occ*(.38+rim*.6));}
	col=mix(col,vec3(.39,.48,.63),distance_fade*.49);
	ALBEDO=col;
	ALPHA=clamp((c.a+silhouette*(hostile?.13:.341))*opacity*fade,0.,1.);
}
