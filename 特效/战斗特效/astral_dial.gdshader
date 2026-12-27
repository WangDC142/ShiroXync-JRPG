shader_type canvas_item;
render_mode unshaded;
uniform sampler2D actor : filter_nearest, repeat_disable;
uniform vec2 silhouette_origin;
uniform vec2 silhouette_size;
uniform vec2 extent;
uniform vec3 ink : source_color;
uniform float amount;
uniform float tick;
uniform float closed;
uniform float eclipse;
uniform float mask_alpha;
const float REV=6.283185307;
float band(float x,float width) {
	return 1.0-smoothstep(width-.0035,width+.0045,abs(x));
}
float gate(float x,float from,float to) {
	return smoothstep(from-.005,from,x)*(1.0-smoothstep(to,to+.005,x));
}
float rail(float r,float r0,float w) { return band(r-r0,w); }
float hash21(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float needle(vec2 p,float angle,float len,float w) {
	vec2 a=vec2(sin(angle),-cos(angle));
	float f=dot(p,a);
	return gate(f,-.092,len)*band(dot(p,vec2(a.y,-a.x)),w*(1.-max(.0,f)/len)+.005);
}
void fragment(){
	vec2 px=(floor(UV*extent/3.)+.5)*3.;
	vec2 p=(px/extent-.5)*2.36;
	float t=floor(tick*28.)/28.;
	float a=atan(p.y,p.x+.00001);
	float r=length(p);
	float arc=a/REV;
	float clock_r=arc+floor(t*5.)/300.;
	float mark=abs(fract(clock_r*60.+.5)-.5);
	float hour=abs(fract(clock_r*12.+.5)-.5);
	float blocks=abs(fract((arc-.01*t)*8.)-.5);
	float gap=step(.067,blocks);
	float detail=gate(r,.873,.951)*step(mark,.084);
	detail+=gate(r,.795,.961)*step(hour,.028);
	detail+=gate(r,.819,.931)*step(hour,.055)*.42;
	detail+=rail(r,.99,.008)+rail(r,1.033,.003)*gap+rail(r,.763,.005)*gap;
	detail+=rail(r,.721,.004)*step(.13,hour);
	detail+=rail(r,.659,.012)*step(.31,abs(fract(arc*3.+t*.16)-.5));
	float rune=abs(r-.85)*1.7+hour*.98;
	detail+=band(rune-.082,.012);
	float c=cos(t*.13),s=sin(t*.13);
	vec2 q=p*mat2(vec2(c,s),vec2(-s,c));
	float oct=max(max(abs(q.x),abs(q.y)),(abs(q.x)+abs(q.y))*.707107);
	detail+=rail(oct,.595,.005)*.68;
	detail+=rail(oct,.566,.004)*.37;
	float hands=needle(p,mix(-t*1.27,.0,closed),.717,.012)+needle(p,mix(1.6+t*.42,.0,closed),.48,.022);
	hands+=rail(r,.108,.013)+rail(r,.14,.004);
	float flash=pow(max(.0,cos(a*4.+t*1.7)),32.)*.7;
	float energy=exp(-abs(r-.95)*15.)*.22+exp(-abs(r-.72)*19.)*.096+exp(-r*4.)*.34;
	float rim=.398+.022*sin(a*9.+t*3.3)+.019*sin(a*17.-t*7.);
	float disc=(1.-smoothstep(rim-.018,rim+.006,r))*eclipse;
	float corona=(exp(-abs(r-rim)*26.)*(.93+.29*flash)+exp(-abs(r-rim)*6.)*.42)*eclipse;
	float bright=(detail*.76+hands*.84)*(1.-disc)+corona*1.18;
	float opacity=clamp((bright+energy)*.97+disc*.95,.0,1.);
	vec3 tint=mix(ink,vec3(1.,.975,.868),clamp(bright-.47,0.,.89));
	tint=mix(tint,vec3(.05,.039,.105),disc*clamp(1.-corona*.74,.0,1.));
	vec2 coords=(px-silhouette_origin)/max(silhouette_size,vec2(1.));
	float within=step(0.,coords.x)*step(coords.x,1.)*step(0.,coords.y)*step(coords.y,1.);
	float behind=1.-texture(actor,coords).a*within*mask_alpha;
	float air=1.-smoothstep(1.081,1.167,r);
	COLOR=vec4(tint,opacity*amount*behind*air);
}
