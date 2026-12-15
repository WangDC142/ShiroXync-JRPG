shader_type canvas_item;
render_mode unshaded,blend_mix;

// A rising column curls in a current of hot air. The advection clock is the
// animation clock, so pausing, double speed and a broken shield stay in sync.
uniform float tick;
uniform float scale_y;
uniform float amount;
uniform float drift;
uniform vec2 cells;

float embers(vec2 p) {
	vec3 v=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float heat(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(embers(i),embers(i+vec2(1,0)),f.x),
		mix(embers(i+vec2(0,1)),embers(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
	vec2 uv=(floor(UV*cells)+.5)/cells;
	float x=(uv.x-.5)*2.;
	float t=floor(tick*30.)/30.;
	float arch=sqrt(max(.001,1.-x*x));
	float lip=.785+.105*arch;
	float y=(lip-uv.y)/max(.09,scale_y);
	float swirl=x+.062*sin(8.*x+10.*y-11.*t)+.072*sin(9.*y+13.*t)*y;
	vec2 wind=vec2(swirl*5.8+drift,y*3.2-t*5.);
	float g=heat(wind);
	float fine=heat(wind*2.42+vec2(12.,t*2.7));
	float flick=heat(wind*4.33+vec2(-t*2.4,2.7));
	float jet=.13+.22*arch+.285*pow(abs(sin(swirl*9.+t*2.59)),2.);
	float f=(g-.44)*.587+(fine-.5)*.307+(flick-.5)*.123+jet-y;
	f-=smoothstep(.63,1.,abs(x))*.55;
	f-=smoothstep(-.02,.1,-y)*.62;
	f-=max(0.,y-.51)*.54;
	float spark=step(.8,flick)*step(.7,fine)*step(.52,g);
	float mask=step(.0,f)*smoothstep(-.07,-.004,y)*(1.-smoothstep(.86,.98,abs(x)));
	vec3 col=vec3(.61,.152,.15);
	if(f>.063) col=vec3(.86,.22,.105);
	if(f>.153) col=vec3(1.,.408,.129);
	if(f>.265) col=vec3(1.,.66,.188);
	if(f>.375) col=vec3(1.,.844,.39);
	if(f>.532) col=vec3(1.,.948,.729);
	float rim=step(.0,-f)*spark*step(.0,y)*(1.-smoothstep(.48,.778,y));
	COLOR=vec4(mix(col,vec3(1.,.76,.264),rim),max(mask,rim)*amount);
}
