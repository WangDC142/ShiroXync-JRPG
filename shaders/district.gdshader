shader_type spatial;
render_mode cull_disabled,fog_disabled,ambient_light_disabled,specular_disabled;
#include "res://shaders/palette.gdshaderinc"
#include "res://shaders/lumen.gdshaderinc"
uniform sampler2D paving : source_color, filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D facades : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform float motion=1.;
uniform float evening=0.;
vec3 stone(vec2 uv, float code) {
	vec2 cell=vec2(mod(code,3.),floor(code/3.));
	vec2 tile=fract(uv);
	vec2 at=(cell+.009+tile*.982)/3.;
	vec3 tint=textureGrad(paving,at,dFdx(uv)*.3273,dFdy(uv)*.3273).rgb;
	float edge=max(abs(tile.x-.5),abs(tile.y-.5));
	float dark=1.-smoothstep(.485,.5,edge)*.165;
	return tint*dark;
}
void fragment(){
	float kind=round(UV2.x);
	vec3 n=normalize(normal_w);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
	if(dot(n,eye)<0.){n=-n;}
	vec2 st=UV;
	vec3 pigment=COLOR.rgb;
	float wet=.14;
	float glow=0.;
	if(kind<9.){
		vec3 tile=stone(st,kind);
		float a=noise2(world.xz*.86);
		float b=noise2(world.xz*2.7+10.1);
		float variation=.84+.21*a+.09*b;
		float shiny=smoothstep(.34,.67,a+.14*b);
		if(district==1 || district==4 || district==3 || district==7){wet=.31+.59*shiny;}
		else if(district==0 || district==9 || district==5){wet=.43+.22*shiny;}
		float grain=dot(tile,vec3(.29,.56,.15));
		vec2 tangent=vec2(dFdx(grain),dFdy(grain));
		n=normalize(n-vec3(tangent.x,.0,tangent.y)*.92);
		pigment*=tile*variation;
		pigment+=vec3(.05,.072,.102)*wet*max(.0,n.y);
		if(kind==0. || kind==3. || kind==7.){pigment*=.73;}
	}else if(kind<25.){
		float i=kind-9.;
		vec2 cell=vec2(mod(i,4.),floor(i*.25));
		pigment*=textureGrad(facades,(cell+.018+fract(st)*.964)*.25,dFdx(st)*.241,dFdy(st)*.241).rgb;
	}else if(kind==25.){
		// Canal. The wave field is stationary in world coordinates and follows the channel.
		float t=seconds*motion*.3;
		vec2 r=world.xz;
		float a=noise2(r*vec2(5.,12.)+t);
		float z=noise2(r*vec2(11.,27.)-vec2(t*.4,t));
		float caustic=smoothstep(.59,.9,(a*.7+z*.45));
		n=normalize(n+vec3(.14*z,.0,.18*a));
		pigment*=mix(vec3(.08,.20,.28),vec3(.42,.83,.87),a*.58+caustic*.67);
		wet=1.;glow=.32;
	}
	vec3 c=surface_colour(pigment,n,glow,wet,-VERTEX.z,SCREEN_UV,eye);
	c*=mix(vec3(1.),vec3(1.05,.95,.86),.42*evening);
	ALBEDO=c;
	EMISSION=c*.51;
}
void light(){DIFFUSE_LIGHT+=vec3(.52)*ATTENUATION;}
