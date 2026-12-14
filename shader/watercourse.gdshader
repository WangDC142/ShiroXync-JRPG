shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
uniform float clock;
uniform float level = 0.0;
uniform float channel = 5.6;
uniform float origin = 0.0;
uniform bool cascade=false;
uniform vec3 tone : source_color=vec3(.52,.82,.87);
varying vec3 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
float hash(vec2 p){
	vec3 k=fract(p.xyx*vec3(.1021,.11369,.13787));
	k+=dot(k,k.zyx+19.19);
	return fract((k.x+k.y)*k.z);
}
float n2(vec2 v){
	vec2 p=floor(v),u=fract(v);u=u*u*(3.-2.*u);
	return mix(mix(hash(p),hash(p+vec2(1.,0.)),u.x),mix(hash(p+vec2(0.,1.)),hash(p+vec2(1.,1.)),u.x),u.y);
}
// The stone, ice and moving water share a pixel grid in world space.
// Only the colour changes within a cell as a wave passes through it.
float tone_step(float f,float levels){return floor(clamp(f,0.,1.)*levels+.5)/levels;}
void fragment(){
	vec3 pos=(floor(world*18.)+.5)/18.;
	float t=floor(clock*14.)/14.;
	vec3 col;
	if(cascade){
		vec2 p=vec2(pos.x,-pos.y);
		float slope=n2(p*vec2(1.43,.47));
		float depth=n2(vec2(p.x*1.34,origin*.137));
		float course=p.x+.26*(slope-.5)+.13*(n2(p*1.4-vec2(.0,2.31*t))-.5);
		float edge=n2(vec2(course*3.14,p.y*.512));
		float dash=n2(vec2(course*6.53,p.y*1.73-4.49*t));
		float run=n2(vec2(course*2.51,p.y*1.14-3.32*t)+dash*.28);
		float tiny=n2(vec2(course*12.9,p.y*4.17-8.29*t));
		float bright=.21*depth+.317*edge+.28*run+.193*dash;
		float f=tone_step(smoothstep(.255,.779,bright),6.);
		float crests=step(.669,.39*dash+.46*run+.15*tiny)*(.36+.64*step(.342,edge));
		float splash=smoothstep(.741,1.08,UV.y+.14*run);
		float wash=tone_step(splash*(.42+.32*dash+.29*tiny),5.);
		col=mix(vec3(.062,.102,.187),vec3(.322,.437,.525),f);
		col+=vec3(.124,.15,.158)*crests;
		col=mix(col,vec3(.43,.543,.651),wash*.78);
		col+=vec3(.059,.075,.091)*step(.72,tiny)*step(.637,run);
		col*=.84+.16*smoothstep(.04,.41,UV.y);
	}else{
		vec2 p=vec2(pos.x-origin,pos.z);
		float shoal=smoothstep(channel*.46,channel*1.018,abs(p.x)+.68*n2(p*.906));
		float deep=n2(p*vec2(.53,.74)-vec2(.0,.31*t));
		float curl=n2(p*vec2(.98,1.48)-vec2(.0,.49*t));
		vec2 race=vec2(p.x+.304*curl,p.y+.137*deep+.116*curl);
		float wave=n2(race*vec2(1.23,5.54)+vec2(.16*t,-1.33*t));
		float ripple=n2(race*vec2(2.194,9.457)-vec2(.38*t,1.963*t));
		float tint=tone_step(.341*deep+.203*curl+.253*wave+.23*ripple+.038*shoal,8.);
		float pool=1.-smoothstep(.874,4.49,abs(p.x+.92-1.45*curl));
		float glint=.26*wave+.57*ripple+.17*deep;
		float strand=step(.672,glint)+.47*step(.773,glint);
		float ice=1.-smoothstep(.0,.784,abs(abs(p.x)-channel+.702*deep));
		col=mix(vec3(.039,.067,.132),vec3(.125,.228,.305),tint);
		col+=vec3(.091,.123,.147)*pool*tone_step(.68*wave+.32*ripple,4.);
		col+=vec3(.127,.16,.177)*strand*(.43+.69*pool);
		col+=vec3(.18,.238,.277)*ice*step(.532,wave);
		col*=1.-.22*shoal;
	}
	col=mix(col,col*tone,.056);
	col=mix(col,vec3(.16,.235,.391),smoothstep(34.,56.,-VERTEX.z)*.66);
	ALBEDO=col*(1.+level);
}
