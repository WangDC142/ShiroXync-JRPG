shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D cliff:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D spar:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 pos;
varying vec3 norm;
varying float variation;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	variation=INSTANCE_CUSTOM.x;
}
void fragment(){
	vec2 uv=(vec2(pos.x+.41*pos.z,-pos.y)+.42*sin(pos.zy*.53))/5.15;
	vec3 stone=mix(texture(cliff,uv).rgb,texture(spar,uv*.83).rgb,variation);
	float ray=dot(norm,normalize(vec3(.79,.65,.52)))*.37+.65;
	float dist=length(VERTEX);
	float veils=smoothstep(27.,94.,dist);
	float vertical=smoothstep(-18.,7.,pos.y)*(1.-.73*smoothstep(13.,38.,pos.y));
	float streak=.5+.5*sin(.21*pos.x+.078*pos.z+.14*sin(pos.y*.72));
	vec3 wall=stone*vec3(.48,.63,.81)*(.42+.51*variation)*ray+vec3(.005,.025,.044);
	vec3 air=mix(vec3(.032,.066,.106),vec3(.102,.212,.292),streak*vertical);
	ALBEDO=mix(wall*mix(.28,1.,vertical),air,.13+.54*veils);
}
