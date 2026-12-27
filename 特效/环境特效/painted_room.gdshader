shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 hearth;
uniform vec4 lamp_a;
uniform vec4 lamp_b;
uniform vec4 near_a;
uniform vec4 near_b;
uniform bool loft;
uniform float exit_glow;
uniform vec4 window_area;
uniform float dusk;
uniform float time_s;
uniform float near_blur;
uniform vec4 sunbeam;
uniform bool mill;
uniform bool casement;
uniform bool flames;
uniform bool celestial;
varying vec3 projected;
void vertex(){
	// Projective texture coordinates keep the painted grain continuous over folds.
	float depth = 22.0 - (VERTEX.y - 1.42)*0.41469324 - VERTEX.z*0.90996127;
	projected = vec3(VERTEX.x / 1.12, (1.42 - VERTEX.y)*0.90996127/0.63 + VERTEX.z*0.41469324/0.63,depth);
}
float pool(vec2 p, vec4 lamp){
	vec2 q=(p-lamp.xy)/max(lamp.zw,vec2(0.1));
	return exp(-dot(q,q));
}
void fragment(){
	vec2 uv = projected.xy/projected.z + 0.5;
	if(any(lessThan(uv,vec2(0.0)))||any(greaterThan(uv,vec2(1.0))))discard;
	vec2 p=uv*vec2(560.,315.);
	float fire=pool(p,hearth);
	float warm=pool(p,lamp_a)+pool(p,lamp_b);
	float nearby=pool(p,near_a)+pool(p,near_b);
	warm+=nearby*(.24+.59*dusk);
	float sky=pool(p,window_area);
	float pulse=.55*sin(time_s*5.1)+.25*sin(time_s*8.7+.6)+.2*sin(time_s*13.4);
	float near_edge=smoothstep(.64,1.,uv.y)*smoothstep(.24,.47,abs(uv.x-.5));
	float coc=near_blur*near_edge;
	vec3 c=texture(paint,uv,coc).rgb;
	if(coc>.08){
		vec2 delta=vec2(1./1672.,1./941.)*coc*1.22;
		vec3 ring=vec3(0.);
		for(int i=0;i<6;i++){
			float a=float(i)*1.04719755;
			ring+=textureLod(paint,uv+delta*vec2(cos(a),sin(a)),coc*.83).rgb;
		}
		c=mix(c,ring/6.,.68*smoothstep(.08,1.15,coc));
	}
	// Continue the diamond lattice behind the swinging tubes and pendant.
	if(casement && p.x>255. && p.x<268. && p.y>70. && p.y<94.){
		vec2 d=uv*vec2(1672.,941.)-vec2(780.,212.);
		float width=d.y<34.?14.8:13.1;
		float pane=(1.-smoothstep(width-1.8,width,abs(d.x)))*smoothstep(-1.,1.3,d.y)*(1.-smoothstep(63.,66.,d.y));
		vec3 glass=textureLod(paint,uv+vec2(35./1672.,0.),2.1).rgb;
		glass=mix(glass,textureLod(paint,uv-vec2(35./1672.,0.),2.3).rgb,.24);
		vec2 lines=abs(mod(d.y-34.+vec2(-.87,.89)*(d.x-8.)+17.6,35.2)-17.6);
		float lead=1.-smoothstep(.84,2.85,min(lines.x,lines.y));
		c=mix(c,mix(glass,vec3(.064,.031,.029),lead*.93),pane);
	}
	// The mill race continues under the rotating paddles. Keep the stone sill and shaft.
	if(mill && p.x>126. && p.x<170. && p.y>69. && p.y<148.){
		vec2 v=uv*vec2(1672.,941.);
		float top=213.+.015*pow(max(0.,463.-v.x),2.);
		float bottom=439.-max(0.,v.x-455.)*.32;
		float start=379.+.0018*(v.y-358.)*(v.y-358.);
		float opening=smoothstep(start,start+5.,v.x)*(1.-smoothstep(498.,502.,v.x));
		opening*=smoothstep(top-3.,top+3.,v.y)*(1.-smoothstep(bottom-5.,bottom,v.y));
		vec2 bank=vec2(373.-(v.x-380.)*.48, v.y+6.*sin(v.x*.057));
		vec3 river=textureLod(paint,bank/vec2(1672.,941.),1.25).rgb;
		float shade=smoothstep(386.,480.,v.x);
		river*=mix(vec3(.78,.91,.96),vec3(.26,.29,.33),shade);
		c=mix(c,river,opening);
	}
	float lum=dot(c,vec3(.25,.6,.15));
	vec3 cool=mix(c,vec3(lum),.37)*vec3(.36,.49,.73);
	cool=mix(cool,vec3(.35,.59,.86)*lum,.78*min(1.,sky));
	float light=min(1.,fire*1.8+warm*1.42);
	float sunset=4.*dusk*(1.-dusk);
	vec3 afternoon=c*vec3(1.08,.85,.68);
	c=mix(c,afternoon,sunset*(.26+.54*sky+.2*lum));
	c=mix(c,mix(cool,c*vec3(1.1,.91,.72),light),dusk);
	c+=vec3(1.,.52,.16)*((.06+.045*pulse)*fire+(.031+.008*sin(time_s*3.2))*warm)*(1.+dusk);
	if(loft && p.x>121. && p.x<192. && p.y<107.){
		vec2 stars[4]=vec2[4](vec2(156.8,71.6),vec2(148.3,86.8),vec2(165.2,80.4),vec2(171.8,76.3));
		for(int i=0;i<4;i++){
			vec2 d=p-stars[i];
			float sparkle=pow(max(0.,cos(.96*time_s+float(i)*1.92)),9.);
			c+=vec3(.26,.18,.071)*sparkle*exp(-dot(d,d)*.061)*(.61+.57*dusk);
		}
	}
	if(loft && dusk>.01){
		vec2 moon=(p-vec2(278.,175.))/vec2(61.,22.);
		float embroidery=smoothstep(.48,.75,lum)*(1.-smoothstep(.82,1.,length(moon)));
		c+=vec3(.38,.29,.15)*embroidery*dusk*(.84+.16*sin(time_s*.92));
	}
	if(flames && fire>.17){
		vec2 q=p-hearth.xy;
		float tongue=sin(q.x*1.6+1.1*sin(q.y*.6+time_s*6.))+sin(q.x*.59-time_s*4.+q.y*.23);
		float mask=exp(-dot(q*vec2(.09,.18),q*vec2(.09,.18)));
		c+=vec3(.41,.18,.028)*mask*smoothstep(-.9,1.8,tongue)*smoothstep(.36,.84,c.r);
		for(int i=0;i<7;i++){
			float n=float(i);
			float t=fract(time_s*(.43+.037*n)+n*.618);
			vec2 sparks=vec2(sin(n*46.71)*7.+sin(t*5.+n)*1.4,2.-t*14.);
			vec2 d=(q-sparks)*vec2(2.4,1.46);
			c+=vec3(1.,.51,.07)*exp(-dot(d,d))*sin(t*3.14159);
		}
	}
	if(celestial && fire>.3){
		vec2 q=p-vec2(280.,50.);
		float radius=length(q);
		float ripple=.5+.5*sin(radius*.76-time_s*1.6);
		c+=vec3(.06,.15,.18)*ripple*exp(-radius*radius/358.)*smoothstep(.18,.73,c.g);
	}
	if(mill){
		// Keep lamplight on the timber arch, off the distant autumn canopy.
		float arch=length((p-vec2(132.7,94.))/vec2(34.7,40.));
		float outdoors=(1.-smoothstep(.91,1.02,arch))*(1.-smoothstep(76.,93.,p.y));
		c=mix(c,cool*vec3(.87,1.,1.17),outdoors*dusk);
		vec2 q=p-vec2(141.,114.);
		float flow=sin((q.y-time_s*39.)*1.07+q.x*8.73+sin(q.y*.6+time_s*2.));
		float foam=smoothstep(.36,.86,c.b)*smoothstep(1.,8.,q.y+28.)*(1.-smoothstep(24.,33.,q.y));
		float fall=(1.-smoothstep(6.,14.,abs(q.x+q.y*.19)))*foam;
		c+=vec3(.32,.47,.55)*fall*(.2+.8*flow);
		float glint=sin(p.y*2.8+time_s*4.+sin(p.x*.69))*sin(p.x*.42+time_s*1.8);
		c+=vec3(.13,.18,.21)*max(0.,glint)*sky*smoothstep(.49,.87,lum);
	}
	// Cooler skylight on distant timber separates the actor layer from the joinery.
	float rear=(1.-smoothstep(.37,.68,uv.y))*(1.-smoothstep(.23,.5,abs(uv.x-.5)));
	float timber=(1.-smoothstep(.4,.91,lum))*(1.-clamp(fire+warm*.54,0.,1.));
	vec3 air=mix(vec3(.56,.58,.615),vec3(.16,.245,.38),dusk);
	c=mix(c,air,rear*(.04+.093*timber));
	c=mix(c,vec3(dot(c,vec3(.25,.6,.15))),(.048+.044*rear)*(1.-dusk));
	// Soft shafts only occupy the wedge between the window and its floor projection.
	float travel=(p.y-sunbeam.y)/max(sunbeam.w,.1);
	float span=(p.x-sunbeam.x-travel*sunbeam.z)/(21.+23.*clamp(travel,0.,1.));
	float beam=exp(-span*span*1.55)*smoothstep(.0,.21,travel)*(1.-smoothstep(.59,1.,travel));
	float stripes=.58+.22*cos(span*8.)+.16*cos(span*17.+.38);
	c+=mix(vec3(.14,.093,.04),vec3(.024,.046,.091),dusk)*beam*stripes;
	if(!loft && p.y>284.){
		// A narrow brass sill marks the same 1.78-metre opening as the walk trigger.
		float x=abs(p.x-280.);
		float y=p.y-293.;
		float bevel=1.-smoothstep(26.5,27.5,x-.17*y);
		float lip=smoothstep(-.8,.35,y)*bevel*(celestial?.0:1.);
		float edge=1.-smoothstep(.24,.87,abs(y-.7));
		float inset=1.-smoothstep(.21,.8,abs(x-.17*y-24.3));
		float bolt=1.-smoothstep(.62,1.2,length(vec2(x-22.4,y-3.4)));
		vec3 brass=mix(vec3(.53,.31,.15),vec3(1.,.79,.42),.48+exit_glow*.47);
		vec3 sill=c*vec3(.56,.45,.41)+vec3(.081,.045,.028);
		sill=mix(sill,brass,clamp(.79*edge+.77*inset+bolt,0.,1.));
		float arrow=1.-smoothstep(.52,1.22,abs(y+abs(x)*.47-6.3));
		arrow*=1.-smoothstep(6.7,7.8,x);
		sill=mix(sill,brass,arrow);
		c=mix(c,sill,lip);
		if(celestial)c=mix(c,brass,arrow);
		c+=vec3(.33,.17,.044)*exit_glow*exp(-.015*y*y-.0019*x*x);
	}
	float border=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
	c*=.82+.18*smoothstep(0.,.075,border);
	ALBEDO=c;
}
