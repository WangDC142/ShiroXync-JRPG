shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never, fog_disabled;
uniform vec3 tint : source_color=vec3(.24,.95,1.0);
uniform float active=0.0;
uniform float strength=1.0;
uniform float clock_s=0.0;
void fragment(){
	vec2 xy=UV-.5;
	float d=length(xy)*2.0;
	float theta=atan(xy.y,xy.x);
	float aura=exp(-d*d*3.2);
	float edge=1.-smoothstep(.012,.03,abs(d-.74));
	float arc=step(.34,sin(theta*3.+clock_s*2.))*(1.-smoothstep(.006,.02,abs(d-.86)));
	float noise=.5+.5*sin(theta*60.0);
	float ticks=step(.82,noise)*step(.79,d)*(1.-step(.825,d));
	float shine=(.16*aura+.46*edge+.35*arc+ticks*.16)*active;
	ALBEDO=mix(vec3(.003,.009,.028),tint,clamp(shine*1.23,0.,1.));
	ALPHA=clamp(strength*(.84*exp(-d*d*5.)+shine),0.,.98);
}
