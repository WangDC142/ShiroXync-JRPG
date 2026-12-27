shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled,shadows_disabled;
uniform float age;
uniform float density;
global uniform float night_mix;
void fragment(){
	float h=1.-UV.y;
	float life=smoothstep(.01,.13,h)*(1.-smoothstep(.52,1.,h));
	float time=age*.69;
	float fog=.0;
	for(int k=0;k<3;k++){
		float seed=float(k)*2.09439;
		float phase=h*6.5-time*2.3+seed;
		float drift=(.022+.132*h)*sin(phase)+.09*sin(h*3.8-time*.83)+.055*sin(phase*1.57)*h;
		float width=.034+.069*h+.01*sin(phase+1.2);
		float x=(UV.x-.5-drift-.093*(float(k)-1.))/width;
		float billow=.42+.31*cos(phase*1.9)+.14*sin(phase*2.8+seed);
		fog+=exp(-x*x)*billow;
	}
	ALBEDO=mix(vec3(1.,.93,.78),vec3(.87,.83,.8),night_mix);
	ALPHA=min(.56,density*life*fog)*smoothstep(.0,.12,UV.x)*(1.-smoothstep(.88,1.,UV.x));
}
