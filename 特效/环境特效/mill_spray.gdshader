shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled;
global uniform float night_mix;
uniform float flow;
float noise(vec2 cell){
	return fract(sin(dot(cell,vec2(13.387,83.161)))*21751.913);
}
float cascade(vec2 p,float scale,float seed){
	float lane=floor(p.x*scale);
	float s=noise(vec2(lane,seed));
	float height=fract(flow*(.94+.36*s)+s*7.91);
	float y=.065+.86*height*height;
	float x=fract(p.x*scale)-.19-.58*s+.13*sin(11.*height+seed*s);
	vec2 d=vec2(x*4.4,(p.y-y)*mix(85.,18.,height));
	return (1.-smoothstep(.15,1.,length(d)))*(.31+.69*s);
}
void fragment(){
	vec2 p=UV;
	// Water sheets break up at the lip of each of the twelve descending boards.
	float h=clamp((p.y-.445)*1.63,-.96,.96);
	float lip=fract((1.570796+asin(h)-flow*.43)*1.909859-.5);
	float x=p.x-.50+.17*sin(3.14159*p.y)-.12*pow(p.y,3.);
	float channel=1.-smoothstep(.23,.341,abs(x));
	float strand=x*68.+sin(p.y*15.-flow*4.)*.64+sin(p.y*29.-flow*9.)*.36;
	float streak=sin(x*39.+p.y*5.+flow*1.7)+.54*sin(x*98.-p.y*12.+flow*2.6);
	float thread=pow(.5+.5*cos(strand+streak),4.)*(.57+.43*cos(2.8*streak+p.y*19.-flow*12.));
	float film=.52+.22*sin(strand*.48)+.26*sin(strand*.91+p.y*24.-flow*14.);
	float breakup=smoothstep(.01,.19,p.y)*(1.-smoothstep(.67,.95,p.y));
	float water=channel*breakup*(.084+.21*film+thread*.47)*(.28+.72*smoothstep(.03,.31,lip));
	float gate=smoothstep(.01,.19,p.x)*(1.-smoothstep(.81,1.,p.x));
	float drops=cascade(p,31.,1.)+cascade(p,23.,7.)+cascade(p,27.,4.)+cascade(p,19.,11.);
	float chute=smoothstep(.02,.28,p.y)*(1.-smoothstep(.85,1.,p.y));
	float ripple=sin(p.x*31.+flow*5.)*.023+cos(p.x*53.-flow*3.4)*.018;
	float foam=exp(-pow(abs(p.y-.908+ripple)*19.,2.))*(.37+.3*noise(floor(vec2(p.x*68.,p.y*24.-flow*7.))));
	ALBEDO=mix(vec3(.69,.96,1.),vec3(.23,.55,.81),night_mix);
	ALPHA=gate*min(.96,chute*(.032+.73*drops)+foam+water);
}
