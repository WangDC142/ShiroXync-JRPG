shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;
#include "res://shaders/stable_texel.gdshaderinc"
uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tint:source_color=vec3(.42,.84,1.);
uniform float light=0.0;
uniform float hit=0.0;
uniform float fade=1.0;
uniform float ko=0.0;
uniform float crack=0.0;
uniform bool beast=false;
uniform float cast=0.0;
// Signed armour-growth front. Zero in every ordinary/idle frame.
uniform float mantle=0.0;
// Snap the projected pivot and relative vertex offsets separately in *physical*
// framebuffer pixels. Rounding two absolute edges would make width/height swim.
varying flat vec2 rect_min;
varying flat vec2 rect_extent;
void vertex(){
	mat4 mvp = PROJECTION_MATRIX * MODELVIEW_MATRIX;
	vec4 origin = mvp * vec4(0.,0.,0.,1.);
	vec4 clip = mvp * vec4(VERTEX,1.);
	vec2 grid = VIEWPORT_SIZE * .5;
	vec2 pivot = origin.xy / origin.w;
	vec2 radii = (mvp*vec4(VERTEX,0.)).xy/origin.w*grid;
	vec2 half_extent = sign(radii)*floor(abs(radii)+vec2(.5006));
	vec2 pivot_px = round((pivot+vec2(1.))*grid);
	vec2 new_xy = pivot_px + half_extent;
	rect_min = pivot_px - abs(half_extent);
	rect_extent = max(2.0*abs(half_extent),vec2(1.0));
	clip.xy = (new_xy/grid - vec2(1.))*clip.w;
	POSITION = clip;
}
void fragment(){
	// A fixed integer local coordinate avoids even sub-texel interpolation drift.
	vec2 tc=(FRAGCOORD.xy-rect_min)/rect_extent;
	// Godot screen coordinates and QuadMesh UV both increase downward.
	if(crack>.5 && !beast){
		vec2 q=(tc-.5)*rect_extent;
		float s=sin(.052),c=cos(.052);
		tc=vec2(c*q.x-s*q.y,s*q.x+c*q.y)*1.13/rect_extent+.5;
	}
	vec2 texel_count=vec2(textureSize(sprite_tex,0));
	vec2 footprint=texel_count/rect_extent;
	float level=max(0.0,log2(max(footprint.x,footprint.y))-.35);
	if(crack>.5){level+=.17;}
	tc=texel_coverage(tc,texel_count,footprint);
	vec4 px=textureLod(sprite_tex,tc,level);
	vec2 step_px=max(1.22/rect_extent,1./texel_count);
	vec4 right=textureLod(sprite_tex,tc+vec2(step_px.x,0),level);
	vec4 left=textureLod(sprite_tex,tc-vec2(step_px.x,0),level);
	vec4 up=textureLod(sprite_tex,tc-vec2(0,step_px.y),level);
	vec4 down=textureLod(sprite_tex,tc+vec2(0,step_px.y),level);
	float outline=max(max(right.a,left.a),max(up.a,down.a));
	vec3 col=interior_detail(px,up,left,right,down,.16*smoothstep(.94,1.7,footprint.y))*1.015;
	col+=vec3(.035,.045,.075)*pow(max(0.,1.-tc.y),2.);
	col=mix(col,vec3(.56,.34,.52)*dot(col,vec3(.3,.56,.14)),ko*.86);
	col=mix(col,vec3(.58,.69,.83)*dot(col,vec3(.3,.56,.14)),crack*.58);
	col=mix(col,tint,.032*light);
	col=mix(col,vec3(1.),hit*.91);
	if(abs(mantle)>.001){
		// Build the facets in sprite coordinates, so neither the ice line
		// nor the hot seams on the new plates can slide when the camera moves.
		vec2 cell=floor(tc*texel_count);
		float facet=abs(fract(cell.x/15.+floor(cell.y/10.)*.5)-.5);
		float v=(1.-tc.y)*.79+.31*facet+.055*sin(cell.x*.163);
		float k=abs(mantle)*1.18-v;
		float shard=smoothstep(-.056,.056,k);
		float line=1.-smoothstep(.015,.09,abs(k));
		vec3 rune=mantle>0.?vec3(.12,.67,1.):vec3(1.,.18,.045);
		col=mix(col,rune*(.51+facet*.56)+vec3(dot(col,vec3(.30,.55,.15))),.60*shard);
		col+=line*(rune+vec3(.31,.32,.32))*.76;
	}
	float edge=outline*(1.-px.a);
	// The new cels already carry a hand-weighted dark edge. Keep the ink
	// through selection and use the same ground marker for both teams.
	float intensity=beast?.06:.36;
	ALBEDO=mix(col,tint,edge*intensity)+cast*tint*(beast?.13:.24);
	ALPHA=(px.a+edge*(beast?.03:(.115+light*.32+cast*.11)))*fade;
}
