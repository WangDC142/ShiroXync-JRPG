shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, blend_mix, fog_disabled;
uniform float seconds;
uniform bool chilled=false;
varying vec3 at;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float jitter(float a){ return fract(sin(a*127.1)*4375.5453); }
float wire_noise(float p){
	float r=floor(p);
	return mix(jitter(r),jitter(r+1.),fract(p))-.5;
}
void fragment(){
	float t=seconds;
	float u=UV.x;
	float h=UV.y;
	float angle=abs(dot(normalize(NORMAL),normalize(VIEW)));
	float edge=pow(max(0.,1.-angle),2.1);
	float line=pow(.5+.5*cos(u*75.398),24.);
	float glow=pow(abs(2.*h-1.),6.);
	float rail=pow(.5+.5*cos(u*43.982+sin(7.*h)*.16),12.);
	float arc=0.;
	vec3 tint=vec3(.24,.59,.78);
	float a=.10+.27*edge+.13*line+.045*rail+.13*glow;
	if(chilled){
		tint=vec3(.41,.74,.85);
		float b=fract(t*.26+at.x*.23-h);
		float scan=smoothstep(.94,.99,b)*(1.-smoothstep(.99,1.,b));
		a+=.06;
		arc=scan*.5;
	}else{
		for (int i=0;i<5;i++){
			float seed=float(i)*81.139;
			float n=wire_noise(h*16.+floor(t*12.3)*83.+seed)*.017+wire_noise(h*5.+floor(t*8.)*71.+seed)*.045;
			float path=.20*float(i)+sin(t*1.72+seed)*.015+sin(h*6.+t+seed)*.014+n;
			float dist=abs(fract(u-path+.5)-.5);
			float pulse=.51+.27*sin(t*5.+seed)+.22*cos(t*9.+seed);
			arc+=pulse*(exp(-dist*325.)+exp(-dist*89.)*.67);
		}
	}
	a+=arc*.72;
	vec3 col=tint*(.69+.17*line+.68*edge+.33*rail+.38*glow)+vec3(.49,.67,.76)*arc;
	ALBEDO=col;
	ALPHA=clamp(a,0.,.96);
}