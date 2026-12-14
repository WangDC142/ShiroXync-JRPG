shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D plate : source_color, filter_linear_mipmap, repeat_disable;
uniform bool floor_layer=false;
uniform int area=0;
uniform float exposure=1.0;
uniform float blur_strength=1.0;
uniform float pulse=0.0;
uniform float clock_s=0.0;
varying vec3 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
float hash12(vec2 p){
	return fract(52.982*fract(dot(p,vec2(0.06711,0.00584))));
}
void fragment(){
	const float s=0.34202014;
	const float c=0.93969262;
	float dep=24.0-pos.z*c-pos.y*s;
	vec2 uv=vec2(.5)+vec2(pos.x, pos.z*s-pos.y*c)*vec2(1.125,2.0)/dep;
	vec2 p=uv;
	float t=clock_s;
	if(floor_layer){
		float wet=smoothstep(.45,.60,uv.y);
		float n=hash12(floor(uv*vec2(96.0,620.0)));
		p.x+=wet*0.00016*sin(t*2.7+uv.y*485.0+n*1.4);
	}
	vec3 base=texture(plate,p).rgb;
	float blur;
	if (area<0){
		blur=(1.0-smoothstep(.18,.64,p.y))*.20;
	}else{
		blur=(1.0-smoothstep(.15,.52,p.y))*.96+smoothstep(.76,1.0,p.y)*1.48;
	}
	vec2 q=vec2(.00075,.00133)*blur*blur_strength;
	vec3 soft=(2.0*base+texture(plate,p+q).rgb+texture(plate,p-q).rgb+texture(plate,p+vec2(-q.x,q.y)).rgb+texture(plate,p+vec2(q.x,-q.y)).rgb)/6.0;
	// A restrained high-frequency lift on the native plate. No moving dither.
	vec2 tx=1.0/vec2(textureSize(plate,0));
	vec3 neighbors=texture(plate,p+vec2(tx.x,0)).rgb+texture(plate,p-vec2(tx.x,0)).rgb+texture(plate,p+vec2(0,tx.y)).rgb+texture(plate,p-vec2(0,tx.y)).rgb;
	vec3 col=clamp(soft+(base-neighbors*.25)*.22,vec3(0.),vec3(1.));
	float hi=pow(max(max(col.r,col.g),col.b),4.0);
	if(area>=0 && !floor_layer){
		float phi=smoothstep(.14,.50,p.y);
		col=mix(col,vec3(.036,.068,.138),.038+.045*phi);
	}
	if(area==0 || area==4){
		float flash=pow(max(0.0,sin(t*.752)*sin(t*1.314+3.0)),9.0);
		col+=vec3(.08,.13,.19)*flash*(1.0-uv.y);
	}
	if(area==6&&!floor_layer){
		float flicker=pow(max(0.,sin(t*3.11)*cos(t*1.44)),8.);
		col+=vec3(.052,.14,.24)*flicker*exp(-length(p-vec2(.64,.28))*6.);
	}
	if(area==2&&!floor_layer){
		float d=distance((p-vec2(.50,.245))*vec2(1.77,1.),vec2(0.0));
		col+=vec3(.07,.018,.084)*exp(-d*6.)*(1.0+sin(t*1.5));
	}
	col+=hi*col*(.052+.04*sin(t*2.7+p.x*13.));
	float vign=1.-.145*smoothstep(.38,.78,length((uv-.50)*vec2(.98,1.)));
	ALBEDO=col*exposure*vign+vec3(.12,.19,.20)*pulse;
}