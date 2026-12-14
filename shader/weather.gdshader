shader_type canvas_item;
render_mode unshaded,blend_mix;
uniform float tick;
uniform vec2 offset;
uniform float intensity=1.;
uniform bool inside=false;
uniform float density=1.;
uniform float chime=0.;
float rng(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1931,.1707,.2131));
	q+=dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
vec4 layer(vec2 uv,float rate,float size,float speed,float strength,float fuzz,float id){
	vec2 q=uv*vec2(1.777778,1.)+offset*(.021+.013*id);
	float t=tick*speed*(inside?.212:1.);
	q+=vec2(t*.466+sin(t*4.19+id*7.)*.043,inside?t:-t);
	q*=rate;
	vec2 cell=floor(q);
	vec2 drift=fract(q)-.5;
	float a=rng(cell+vec2(81.5*id,4.2));
	float b=rng(cell*1.25+17.+id);
	float c=rng(cell*3.41+197.15);
	vec2 target=vec2(a,b)*.69-.345;
	target.x+=sin(t*6.+87.*c)*.081;
	float radius=size*(.37+c*.86)*rate/900.;
	float k=length(drift-target)/radius;
	float v=1.-smoothstep(1.-fuzz,1.+fuzz,k);
	float light=.56+.37*sin(7.15*t+b*19.18+id)+.19*a;
	vec3 base=mix(vec3(.46,.598,1.),vec3(.951,.977,1.),a*.77+.21);
	if(inside){base=mix(vec3(.82,.459,.221),vec3(1.,.864,.51),a);}
	float opacity=v*strength*light*step(a*.71+b*.29,density);
	return vec4(base*opacity,opacity);
}
void fragment(){
	vec4 c=vec4(.0);
	c+=layer(UV,14.4,1.91,.028,.818,.32,0.);
	c+=layer(UV,9.6,2.83,.053,.944,.37,1.);
	c+=layer(UV,6.87,4.31,.079,.91,.49,2.);
	c+=layer(UV,4.58,6.71,.092,.57,.81,3.);
	c+=layer(UV,3.79,9.81,.119,.369,.898,4.);
	c+=layer(UV,2.87,14.1,.108,.217,.899,5.);
	if(inside && chime>.0){
		vec4 motes=layer(UV,10.5,4.7,.55,1.,.69,6.);
		c+=vec4(motes.a*vec3(.47,.84,1.),motes.a)*chime*2.8;
	}
	float u=inside?.293+.474*chime:1.057;
	COLOR=vec4(c.rgb/max(.001,c.a),clamp(c.a*intensity*u,0.,1.));
}


