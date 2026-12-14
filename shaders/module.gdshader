shader_type spatial;
render_mode cull_disabled,fog_disabled,ambient_light_disabled,specular_disabled;
#include "res://shaders/palette.gdshaderinc"
#include "res://shaders/lumen.gdshaderinc"
uniform sampler2D tiles : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D frontages : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float depth_blur=1.;
void fragment(){
	float kind=round(UV2.x);
	float bulb=UV2.y;
	vec3 pigment=COLOR.rgb;
	float blur=clamp(.18*max(0.,abs(-VERTEX.z-24.)-5.),0.,1.48)*depth_blur;
	if(kind>=24.){
		vec2 cell=vec2(mod(kind,4.),floor((kind-24.)*.25));
		vec2 st=(cell+.014+clamp(UV,vec2(0.),vec2(1.))*.972)*.25;
		vec3 detail=texture(frontages,st,blur-.31).rgb;
		pigment*=detail;
		if(kind<=28. || kind==37. || kind==30.){
			bulb+=smoothstep(.48,.94,max(detail.r,detail.b))*.72;
		}
	}else if(kind>=16.){
		vec2 cell=vec2(mod(kind,4.),floor((kind-16.)*.25));
		vec2 at=(cell+.015+UV*vec2(.97,.966))/vec2(4.,2.);
		vec4 leaf=texture(leaves,at,blur-.17);
		if(leaf.a<.49){discard;}
		pigment*=leaf.rgb;
	}else if(kind>=0.){
		vec2 q=vec2(mod(kind,4.),floor(kind*.25));
		vec2 st=(q+.019+UV*.962)*.25;
		pigment*=texture(tiles,st,blur-.34).rgb;
		if(kind==7.){bulb=max(bulb,.52);}
	}
	vec3 n=normalize(normal_w);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
	if(dot(n,eye)<0.){n=-n;}
	vec3 c=surface_colour(pigment,n,bulb,.12,-VERTEX.z,SCREEN_UV,eye);
	if(bulb>1.15){
		float band=fract(world.y*.53-seconds*.47);
		c+=smoothstep(.82,1.,band)*vec3(.10,.23,.21)+.04*sin(5.*seconds+world.x*8.);
	}
	float glow=clamp(bulb,0.,1.);
	ALBEDO=c*(1.-glow);
	EMISSION=c*(.54+.46*glow);
}
void light(){DIFFUSE_LIGHT+=vec3(.49)*ATTENUATION;}
