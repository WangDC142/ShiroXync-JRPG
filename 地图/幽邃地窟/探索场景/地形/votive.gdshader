shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "grotto_light.gdshaderinc"
uniform sampler2D bronze : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D timber : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D brocade : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ashlar : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D phyllite : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D lichen : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D metal_normal : filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 here;
varying vec3 local_p;
varying vec3 facing;
varying flat float species;
void vertex(){
	species=floor(UV.x*32.+.01);
	local_p=VERTEX;
	if(species==4.0){
		float loose=clamp((1.-UV.y)*.7+.05,0.,.26);
		VERTEX.z+=sin(TIME*1.24+VERTEX.y*2.93+MODEL_MATRIX[3].x)*.028*loose;
	}
	here=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	vec3 n=normalize(facing);
	if(!FRONT_FACING)n=-n;
	vec3 w=cave_plane(n);
	vec3 tex=mottled(bronze,here/2.24,w);
	vec3 stone=mottled(phyllite,here/2.86,w);
	vec3 lamp=vigil(here);
	vec3 base=stone;
	vec3 halo=vec3(0.);
	float gloss=.83;
	float iron=0.;
	float phase=dot(MODEL_MATRIX[3].xz,vec2(.75,.34));
	float breath=.92+.07*sin(TIME*1.56+phase)+.04*sin(TIME*2.75+phase);
	int kind=int(species+.1);
	if(kind==0)base=mottled(ashlar,here/2.59,w)*vec3(.87,.89,.93);
	else if(kind==1 || kind==2 || kind==12){
		base=tex*(kind==2 ? vec3(1.54,1.34,.89) : (kind==1 ? vec3(.82,.90,.93):vec3(.39,.48,.53)));
		gloss=.48;iron=.24;
		vec2 m=texture(metal_normal,vec2(here.x,-here.y)/2.24).rg*2.-1.;
		n=normalize(n+vec3(m,.0)*.49);
		if(kind==2)halo+=vec3(.105,.055,.018);
	}else if(kind==3 || kind==9){
		base=mottled(timber,here/2.14,w)*(kind==3?vec3(1.1,.94,.81):vec3(.52,.61,.6));
	}else if(kind==4){
		base=texture(brocade,vec2(local_p.x,-local_p.y)/1.73).rgb*vec3(1.46,.85,.82);
		halo=base*vec3(.23,.12,.12);
	}else if(kind==5){
		base=vec3(.95,.62,.22);halo=vec3(1.,.56,.18)*breath+vec3(.12,.046,.003);
	}else if(kind==6 || kind==7 || kind==11 || kind==14){
		float facet=clamp(dot(n,vec3(.54,.51,.51))*.51+.61,.15,1.);
		float v=clamp(local_p.y*.53+.36,.16,1.);
		vec3 hue=kind==7?vec3(.26,1.,.76):(kind==11?vec3(.18,.48,.53):vec3(.28,.77,.84));
		base=hue*(.28+.49*facet)+stone*.42;
		float bright=kind==11?.22:(kind==14?.31:.68);
		halo=hue*(.36+.64*facet)*v*bright*breath;
		gloss=.24;
	}else if(kind==8)base=vec3(.49,.445,.33)+stone*.41;
	else if(kind==10)base=mottled(lichen,here/1.95,w)*vec3(.62,1.34,1.08);
	base*=max(.24,UV.y);
	ALBEDO=base;
	EMISSION=halo+(base+.018)*lamp*1.41+base*vec3(.065,.089,.125);
	NORMAL=mat3(VIEW_MATRIX)*n;
	METALLIC=iron;
	ROUGHNESS=gloss;
	SPECULAR=.32;
}
