shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
#include "res://shaders/stable_texel.gdshaderinc"
uniform sampler2D art: source_color,filter_linear_mipmap,repeat_disable;
uniform vec2 frame=vec2(0.,1.);
uniform float opacity=1.;
uniform bool squad=false;
uniform bool prop=false;
uniform sampler2D solid_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform bool flip_x=false;
uniform vec3 tint:source_color=vec3(1.);
uniform vec3 rim:source_color=vec3(1.,.9,.7);
uniform float backlight=.25;
varying flat vec2 rect_min;
varying flat vec2 rect_extent;
void vertex(){
	mat4 mvp=PROJECTION_MATRIX*MODELVIEW_MATRIX;
	vec4 o=mvp*vec4(0.,0.,0.,1.);
	vec4 clip=mvp*vec4(VERTEX,1.);
	vec2 grid=VIEWPORT_SIZE*.5;
	vec2 pivot=o.xy/o.w;
	vec2 radii=(mvp*vec4(VERTEX,0.)).xy/o.w*grid;
	vec2 delta=sign(radii)*floor(abs(radii)+vec2(.5006));
	vec2 center=round((pivot+1.)*grid);
	rect_min=center-abs(delta);
	rect_extent=max(2.*abs(delta),vec2(1.));
	clip.xy=((center+delta)/grid-1.)*clip.w;
	POSITION=clip;
}
void fragment(){
	vec2 tc=(FRAGCOORD.xy-rect_min)/rect_extent;
	if(flip_x){tc.x=1.-tc.x;}
	vec2 real_size=vec2(textureSize(art,0));
	vec2 dims=vec2(real_size.x/frame.y,real_size.y);
	vec2 footprint=dims/rect_extent;
	float lod=max(0.,log2(max(footprint.x,footprint.y))-.25);
	tc=texel_coverage(tc,dims,footprint);
	tc.x=(frame.x+tc.x)/frame.y;
	vec2 one=max(1./real_size,vec2(1./frame.y,1.)/rect_extent);
	vec4 col=textureLod(art,tc,lod);
	vec4 up=textureLod(art,tc-vec2(0.,one.y),lod);
	vec4 left=textureLod(art,tc-vec2(one.x,0.),lod);
	vec4 right=textureLod(art,tc+vec2(one.x,0.),lod);
	vec4 down=textureLod(art,tc+vec2(0.,one.y),lod);
	float edge=clamp(1.-min(up.a,min(left.a,right.a)),0.,1.);
	float outline=clamp(max(up.a,max(left.a,right.a))-col.a,0.,1.);
	vec3 ink=interior_detail(col,up,left,right,down,.15*smoothstep(.94,1.8,footprint.y))*tint*1.03+rim*edge*backlight;
	if(prop){ink=mix(vec3(dot(ink,vec3(.25,.64,.11))),ink,.53)*vec3(.925,.948,.995);}
	ALBEDO=mix(ink,vec3(.016,.033,.067),.66*outline);
	float z=textureLod(solid_depth,SCREEN_UV,0.).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc=vec3(SCREEN_UV,z)*2.-1.;
	#else
	vec3 ndc=vec3(SCREEN_UV*2.-1.,z);
	#endif
	vec4 behind=INV_PROJECTION_MATRIX*vec4(ndc,1.);
	float distance_to_set=-behind.z/behind.w;
	// An occluded party member remains readable as a restrained cool silhouette.
	float occluded=smoothstep(.085,.21,-VERTEX.z-distance_to_set);
	float visible=mix(1.,squad?.48:0.,occluded);
	if(squad)ALBEDO=mix(ALBEDO,vec3(.69,.88,.91),occluded*(.25+edge*.67));
	ALPHA=clamp((col.a+outline*.36)*opacity*visible,0.,1.);
}
