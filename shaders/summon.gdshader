shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/stable_texel.gdshaderinc"
// All summons share the party's pixel coverage, including fractional window
// sizes. A second texture holds the foreground actor, where required.
uniform sampler2D occluder : filter_linear_mipmap, repeat_disable;
uniform vec4 silhouette=vec4(0.);
uniform vec4 glint : source_color=vec4(1.);
uniform float shine=0.;
uniform float reveal=1.;
uniform float unravel=0.;
uniform float seed=0.;
void fragment(){
	vec2 dim=1./TEXTURE_PIXEL_SIZE;
	vec2 footprint=fwidth(UV)*dim;
	float level=max(0.,log2(max(.001,max(footprint.x,footprint.y)))-.42);
	vec4 pix=textureLod(TEXTURE,texel_coverage(UV,dim,footprint),level);
	vec2 cell=floor(UV*dim);
	float band=(1.-UV.y)*.75+abs(UV.x-.5)*.35;
	float noise=fract(sin(dot(floor(cell/3.),vec2(91.31,17.23))+seed)*873.24);
	float k=reveal*1.18-band-noise*.14;
	float envelope=smoothstep(-.025,.03,k);
	float edge=1.-smoothstep(.01,.07,abs(k));
	vec2 fissure=UV-.5;
	float cut=unravel*1.6-.48*length(fissure)-noise-.04;
	float rim=unravel>.0 ? 1.-smoothstep(.0,.27,abs(cut)) : 0.;
	pix.a*=envelope*(1.-smoothstep(.0,.037,cut));
	pix.rgb+=glint.rgb*(edge*.72+shine*.56+rim*.81);
	if(silhouette.z>0.){
		vec2 coord=(SCREEN_UV*vec2(1600.,900.)-silhouette.xy)/silhouette.zw;
		if(min(coord.x,coord.y)>=0. && max(coord.x,coord.y)<=1.){
			pix.a*=1.-textureLod(occluder,coord,0.).a;
		}
	}
	COLOR=vec4(pix.rgb,pix.a*glint.a);
}
