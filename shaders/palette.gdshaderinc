// Muted industrial paint and luminous, localized neon. Operations use the
// compatibility renderer's display-space albedo. No correction on UI or actors.
vec3 print_grade(vec3 c, int area, float light_source) {
	vec3 weights=vec3(.246,.667,.087);
	float y=dot(c,weights);
	float top=max(max(c.r,c.g),c.b);
	float chroma=top-min(min(c.r,c.g),c.b);
	float base=.56;
	if(area==1){base=.392;}
	if(area==3 || area==5 || area==6 || area==7){base=.458;}
	if(area==4 || area==8 || area==9){base=.502;}
	float bulb=smoothstep(.705,1.04,y)*smoothstep(.805,1.,top);
	float sat=base-.08*smoothstep(.22,.76,chroma)+.14*bulb+.16*light_source;
	vec3 v=mix(vec3(y),c,clamp(sat,.22,.79));
	// Slightly cool shadows and a soft shoulder retain visible pools of light.
	v=v*vec3(.966,.979,1.012)+vec3(.006,.012,.022)*(1.-smoothstep(.08,.43,y));
	v+=vec3(.022,.011,.001)*smoothstep(.43,.94,y);
	v-=max(v-vec3(.68),vec3(0.))*(.25-.17*light_source);
	return clamp(v,vec3(.004),vec3(1.));
}
float frame_falloff(vec2 xy){
	return 1.-.155*smoothstep(.34,.747,length((xy-.5)*vec2(.97,1.04)));
}
