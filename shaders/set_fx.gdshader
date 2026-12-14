shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix,fog_disabled;
uniform int mode=0;
uniform float seconds=0.;
uniform float strength=.7;
uniform float seed=0.;
uniform vec3 tint:source_color;
void fragment(){
	vec2 q=UV-.5;
	float d=length(q)*2.;
	float t=seconds;
	float a=1.-smoothstep(.0,1.,d);
	vec3 c=tint;
	if(mode==0){
		a=(1.-smoothstep(.16,1.,d))*.74+pow(max(0.,1.-d*d),3.)*.26;
	}else if(mode==1){
		float h=1.-UV.y;
		float w=sin(8.*h+t*1.7+seed)*.088+.049*cos(15.*h-2.7*t);
		float n=.5+.5*sin(h*13.-t*4.9+seed+sin(19.*q.x+t));
		float z=(q.x+w*min(1.,h*3.))/max(.034,.125+h*.285);
		a=exp(-z*z*2.26)*smoothstep(.0,.11,h)*(1.-smoothstep(.33,1.,h))*(.34+.63*n);
	}else if(mode==2){
		a*=.75+.12*sin(t*2.+seed);
	}else if(mode==3){
		float rip=sin(d*21.-t*3.5+seed)*.08;
		a=smoothstep(.52,.98,.52+rip+.42*cos(q.x*25.+t*.5))*(1.-smoothstep(.1,1.,d));
	}
	ALBEDO=c;
	ALPHA=a*strength;
}
