shader_type canvas_item;
render_mode unshaded,blend_add;
uniform vec4 tone : source_color;
uniform float tick;
uniform float beams;
// Reproject the nearest actor. The light is cast on the set, with only a
// small rim contribution on skin, hair and clothes.
uniform sampler2D actor_mask : filter_linear_mipmap, repeat_disable;
uniform vec4 actor_rect=vec4(0.);
void fragment(){
	vec2 v=(floor(UV*vec2(168.,144.))+.5)/vec2(168.,144.)*2.-1.;
	float r=length(v);
	float pulse=.0;
	if(beams>0. && r>.018){
		float a=atan(v.y,v.x);
		float streak=pow(abs(cos(8.*a+tick)),15.)*.53+pow(abs(sin(13.*a-tick*.69)),37.)*.35;
		pulse=streak*beams;
	}
	float k=pow(max(0.,1.-r),2.38);
	float haze=(.22+1.13*pulse)*max(0.,1.-r*r);
	vec3 rgb=tone.rgb*(.81*k+haze);
	float transmission=1.;
	if(actor_rect.z>0.){
		vec2 uv=(SCREEN_UV*vec2(1600.,900.)-actor_rect.xy)/actor_rect.zw;
		if(min(uv.x,uv.y)>=0. && max(uv.x,uv.y)<=1.){
			transmission=1.-.962*smoothstep(.07,.93,textureLod(actor_mask,uv,0.).a);
		}
	}
	COLOR=vec4(rgb,tone.a*transmission);
}
