// Street lighting, measured in metres in world space. A limited array of
// practical sources accompanies the mesh; no baked views or screen-space UV.
uniform vec4 light_pos[24];
uniform vec4 light_color[24];
uniform int light_count=0;
uniform int district=0;
uniform float seconds=0.;
uniform float warmth=.5;
uniform vec3 air : source_color=vec3(.38,.48,.61);
varying vec3 world;
varying vec3 normal_w;
void vertex(){
	normal_w=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float grain2(vec2 v) {
	return fract(sin(dot(v,vec2(57.33,14.77)))*1378.1927);
}
float noise2(vec2 v) {
	vec2 p=floor(v);vec2 t=fract(v);t=t*t*(3.-2.*t);
	return mix(mix(grain2(p),grain2(p+vec2(1,0)),t.x),mix(grain2(p+vec2(0,1)),grain2(p+vec2(1)),t.x),t.y);
}
vec3 light_paint(vec3 pos,vec3 n,vec3 eye,float rough,float gloss){
	vec3 c=vec3(0.);
	for(int j=0;j<24;j++){
		if(j>=light_count){break;}
		vec3 d=light_pos[j].xyz-pos;
		float l2=max(.00001,dot(d,d));
		float fall=max(0.,1.-l2*light_pos[j].w);
		if(fall>.005){
			vec3 dir=d*inversesqrt(l2);
			float lambert=.16+max(0.,dot(dir,n))*.84;
			float spec=pow(max(0.,dot(normalize(dir+eye),n)),rough);
			c+=light_color[j].rgb*(fall*fall/(.38+.62*l2)*light_color[j].a)*(lambert+spec*gloss)*.54;
		}
	}
	return c;
}
vec3 surface_colour(vec3 base,vec3 n,float lit,float wet,float dep,vec2 screen,vec3 eye) {
	float noon=0.;
	if(district==0 || district==3){noon=.22;}
	float warm=warmth;
	float exposed=max(0.,dot(n,normalize(vec3(-.43,.66,.45))));
	float grazing=pow(1.-clamp(dot(eye,n),.0,1.),4.);
	float room=clamp(n.y*.37+.49,.14,1.);
	vec3 sky=mix(vec3(.26,.36,.54),vec3(.45,.56,.76),room)+.13*warm;
	vec3 key=mix(vec3(.46,.61,.77),vec3(.86,.70,.52),warm);
	vec3 bounce=sky*(.56+noon)+key*(.54+noon)*exposed;
	vec3 c=base*(bounce+vec3(.065,.067,.07))*.91;
	c+=grazing*vec3(.049,.063,.081)*(.66+wet);
	vec3 local=light_paint(world,n,eye,mix(18.,47.,wet),.09+wet*.85);
	c+=(base*.89+vec3(.122,.135,.16))*local;
	c=mix(c,base*1.28,clamp(lit,0.,1.));
	vec3 surplus=max(vec3(.0),c-.48);
	c=min(c,vec3(.48))+surplus/(vec3(1.)+surplus*1.53);
	c=print_grade(c,district,clamp(lit,0.,1.));
	if(lit>.38){c=mix(c,base*1.13,.52*min(lit,1.));}
	c=mix(c,air,smoothstep(27.9,48.,dep)*.83);
	return c;
}
