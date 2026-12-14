shader_type canvas_item;
render_mode unshaded;
// Coordinates are in the same 1600 x 900 space as the creature's mouth.
// Fire is discretized in screen space. A shared clock is also used by QA,
// hit-stop and pause, so the plume cannot continue while the actors freeze.
uniform vec2 extent;
uniform vec2 vent;
uniform vec2 aim;
uniform float spread;
uniform float age;
uniform float intensity;
uniform float flow_time=-1.;

float hash21(vec2 p) {
	vec3 q=fract(p.xyx * vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float cloud(vec2 p) {
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.0-2.0*u);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),u.x),
		mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),u.x),u.y);
}
void fragment(){
	vec2 ray=aim-vent;
	float len=max(length(ray),1.);
	vec2 dir=ray/len;
	vec2 side=vec2(-dir.y,dir.x);
	vec2 q=floor(UV*extent/3.0)*3.0-vent;
	float x=dot(q,dir)/len;
	float y=dot(q,side);
	float tick=flow_time<0.?floor((age+.21)*30.0)/30.0:floor(flow_time*24.)/42.;
	float front=smoothstep(-.203,.008,age)*1.11;
	float tail=smoothstep(.033,.268,age)*1.2;
	float f=clamp(x,0.,1.);
	float radius=9.+spread*pow(f,1.32);
	float bend=sin(f*3.141593)*25.+f*10.0*sin(f*13.0-tick*25.0);
	float pt=(y+bend)/radius;
	vec2 uv=vec2(x*5.7-tick*22.,pt*2.45+tick*2.45);
	float flow=cloud(uv+vec2(.17,1.9));
	float knots=cloud(uv*vec2(2.37,2.73)+vec2(-tick*5.3,flow*1.87));
	float sparks=cloud(uv*vec2(6.79,5.37)+vec2(2.24,0.));
	float turbulence=(flow-.5)*.95+(knots-.5)*.69+(sparks-.5)*.23;
	float in_front=front-x+.25*turbulence*f;
	float behind=x-tail+.11*turbulence*smoothstep(.0,.15,tail);
	float travel=smoothstep(-.034,.054,in_front)*smoothstep(-.011,.048,behind);
	float lateral=abs(pt+f*(flow-.5)*.85);
	float rim=1.-lateral+turbulence*(.31+.86*f);
	float density=rim-.29*f-.77*(1.-travel);
	density+=.2*(1.-smoothstep(.06,.37,f));
	vec3 pigment=vec3(.62,.19,.18);
	float a=.27;
	if (density>.07) {pigment=vec3(.83,.286,.178);a=.61;}
	if (density>.30) {pigment=vec3(.974,.459,.201);a=.77;}
	if (density>.55) {pigment=vec3(1.,.686,.286);a=.89;}
	if (density>.78) {pigment=vec3(1.,.839,.468);a=.96;}
	if (density>.977) {pigment=vec3(1.,.957,.738);a=1.;}
	float mask=smoothstep(-.2,.012,density)*travel;
	float plume=a*mask*(1.-.79*smoothstep(.46,1.055,f));
	float haze=exp(-lateral*lateral*1.17)*.236*travel*(1.-.36*f);
	COLOR=vec4(mix(vec3(.974,.352,.18),pigment,mask),clamp(plume+haze,0.,1.)*intensity);
}
