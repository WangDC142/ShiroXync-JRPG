shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
global uniform float night_mix;
uniform sampler2D paint:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 dye:source_color=vec3(1.);
uniform int family=0;
uniform float repeat_m=2.15;
uniform float relief_weight=.36;
uniform float pigment=1.;
uniform float gain=1.;
uniform float luminous=0.;
uniform int slice=0;
uniform vec3 focus_point=vec3(0.,-200.,0.);
uniform vec3 floor_point=vec3(0.);
uniform vec2 span=vec2(0.);
varying vec3 ws;
varying vec3 wn;
varying vec3 local_pos;
varying vec3 local_n;
varying vec3 scale_m;
void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	scale_m=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	local_pos=VERTEX*scale_m;
	local_n=normalize(NORMAL);
}

void fragment(){
	vec3 q=ws-focus_point;
	vec3 axis=normalize(CAMERA_POSITION_WORLD-focus_point);
	float along=dot(q,axis);
	vec3 off=q-along*axis;
	float dist=length(off*vec3(.85,.82,.82));
	// Only clear foreground geometry in the shared off-axis pass. The main
	// image, shadow casters and reflected roofs must stay intact.
	if(CAMERA_VISIBLE_LAYERS==262147u && abs(PROJECTION_MATRIX[3][3])<.5 &&
	   slice==0 && q.z>.24 && q.y>-.77 && along>.18 && dist<6.1) discard;
	vec3 f=ws-floor_point;
	if(slice==1 && f.y>mix(3.72,.45,smoothstep(-span.y+.26,span.y-.15,f.z)))discard;
	if(slice==2 && f.y>.42)discard;
	if(slice==3 && f.y>1.72)discard;
	vec3 n=abs(local_n);
	vec2 pos=n.y>.65?local_pos.xz:vec2(n.z>n.x?local_pos.x:local_pos.z,-local_pos.y);
	// Pitch-aligned metres: the tile courses end at the eave, including hipped ends.
	if(family==1){
		vec2 run=local_n.xz;
		if(length(run)>.12){
			run=normalize(run)*sign(local_n.y+.0001);
			vec2 ridge=vec2(run.y,-run.x);
			pos=vec2(dot(local_pos.xz,ridge),dot(local_pos.xz,run)*n.y-local_pos.y*length(local_n.xz));
		}
	}
	if(family==2 || family==3){pos=n.y>.65?local_pos.xz:vec2(-local_pos.y,n.z>n.x?local_pos.x:local_pos.z);}
	if(family==4 || family==15 || family==16){pos=n.y>.65?ws.xz:vec2(n.z>n.x?ws.x:ws.z,-ws.y);}
	vec2 uv=pos/repeat_m;
	vec2 dx=dFdx(uv),dy=dFdy(uv);
	vec2 texsize=vec2(textureSize(paint,0));
	vec2 fp=(abs(dx)+abs(dy))*texsize;
	vec2 px=uv*texsize;
	vec2 crisp=(floor(px)+clamp((fract(px)-.5)/max(fp,vec2(.24))+.5,0.,1.))/texsize;
	vec2 read_uv=mix(crisp,uv,smoothstep(.48,1.15,max(fp.x,fp.y)));
	vec3 src=textureGrad(paint,read_uv,dx,dy).rgb;
	vec3 nm=textureGrad(relief,uv,dx*1.45,dy*1.45).xyz*2.-1.;
	float lum=dot(src,vec3(.265,.61,.125));
	vec3 c=mix(vec3(.78+.42*lum),src,pigment)*dye*gain;
	if(family==3){
		float seam=abs(fract(pos.y/.196)-.5);
		c*=1.-.18*(1.-smoothstep(.006,max(fwidth(pos.y)*5.1,.04),seam));
	}
	if(family==4 || family==15 || family==16 || family==6 || family==7){
		float value=dot(COLOR.rgb,vec3(.27,.59,.14));
		c*=clamp(.65+.75*value,.73,1.18);
		c*=mix(vec3(.55,.68,.60),vec3(1.),smoothstep(.03,1.08,ws.y));
		if(family==15){
			// Pale stone nosings and worn, shaded risers on the exterior steps.
			c*=n.y>.66?vec3(1.04,1.01,.97):vec3(.73,.77,.79);
			c=mix(c,vec3(.21,.30,.23),.28*(1.-smoothstep(.48,1.94,ws.y)));
		}
		if(family==16 && n.y>.62){
			float bank=ws.x<0.?abs(ws.z+12.)-1.9:(ws.z<0.?abs(ws.z+9.)-2.175:abs(ws.z-15.)-1.925);
			float trim=smoothstep(-.45,-.41,bank)*(1.-smoothstep(-.15,-.11,bank));
			c=mix(c,c*vec3(.63,.73,.79),trim);
			c*=1.+.15*smoothstep(-.13,-.09,bank);
		}
		if(family==6){
			float phase=floor(TIME*9.)/9.;
			float streak=sin((ws.y+phase*2.7+sin(floor(ws.x*4.12)*9.3))*4.3);
			c=mix(vec3(.22,.56,.59),vec3(.83,.93,.83),.32+.22*smoothstep(.3,.85,streak)+.4*(1.-smoothstep(.01,.64,ws.y)));
		}
	}
	if(family==8){
		float glint=.5+.5*sin((ws.x+ws.z)*2.2+ws.y*3.72);
		c=mix(vec3(.075,.195,.24),vec3(.17,.37,.41),glint*.65+lum*.27);
		c=mix(c,vec3(.94,.55,.20)*(.8+.22*glint),night_mix*.93);
	}
	if(family==9){
		float tick=floor(TIME*7.)/7.;
		vec2 w=local_pos.xz;
		vec3 wave=texture(paint,w*.48+vec2(.021,-.094)*tick).rgb;
		vec3 crosswave=texture(paint,w*.79+vec2(-.065,.033)*tick).rgb;
		vec2 impact=abs(w);
		float d=length(vec2(max(impact.x,impact.y)-1.49,min(impact.x,impact.y)));
		float ring=1.-smoothstep(.014,.048,abs(d-.46*fract(tick*1.3)));
		float froth=(1.-smoothstep(.05,.25,d))*(.28+.6*wave.b)+ring*.26;
		float sparkle=smoothstep(.16,.63,wave.g+crosswave.b)*smoothstep(.15,.46,crosswave.r);
		c=mix(vec3(.056,.245,.26),vec3(.22,.54,.49),.19+.61*wave.r+.42*crosswave.g);
		c=mix(c,vec3(.66,.835,.78),clamp(froth+.32*sparkle+.28*step(1.09,local_pos.y),0.,.89));
		c*=1.-.34*smoothstep(1.36,1.76,length(w));
		nm=vec3(0.,0.,1.);
	}
	if(family==10){
		float cells=sin(38.*local_pos.x+7.*local_pos.z)*sin(11.*local_pos.y);
		c*=.97+.026*cells;
	}
	if(family==11){
		c=mix(vec3(.16,.36,.37),vec3(.055,.22,.24),lum)*1.48;
		c*=.62+.86*lum;
	}
	if(family==12){
		vec2 grid=vec2(local_pos.x+local_pos.z,local_pos.y);
		vec2 diamond=abs(fract(vec2(grid.x+grid.y,grid.x-grid.y)*3.6+.5)-.5);
		float lead=1.-smoothstep(.026,.078,min(diamond.x,diamond.y));
		c=mix(vec3(.065,.245,.37)*(.62+1.21*lum),vec3(.89,.64,.27),lead*.87);
	}
	if(family==13){
		vec2 cell=floor((local_pos.xz+vec2(3.1,.72))/.173);
		float seed=fract(sin(dot(cell,vec2(14.5,43.7)))*4028.1);
		if(local_pos.y<1.37 && local_pos.y>.89)c=mix(c,c*vec3(.83+.25*seed,.68+.38*seed,.68+.23*seed),.8);
	}
	if(family==14){
		if(local_pos.y<1.35){
			float seed=fract(sin(dot(floor(local_pos.xz/.173),vec2(25.35,16.12)))*4157.);
			c=mix(vec3(.43,.043,.032),vec3(.8,.19,.052),seed)*(.71+.42*lum);
		}else{
			float border=1.-smoothstep(.014,.032,abs(local_pos.y-1.89));
			c*=.95-.23*border;
		}
	}
	if(slice>0 && slice<4)c*=.76+.24*smoothstep(.0,.64,f.y);
	// Reconstruct a tangent frame from metre-space UVs, including moving leaves of doors.
	vec3 v1=dFdx(VERTEX),v2=dFdy(VERTEX);
	vec3 bt=cross(v2,NORMAL),bs=cross(NORMAL,v1);
	vec3 a=bt*dx.x+bs*dy.x;
	vec3 b=bt*dx.y+bs*dy.y;
	float inv=inversesqrt(max(1e-12,max(dot(a,a),dot(b,b))));
	NORMAL=normalize(NORMAL+(a*nm.x-b*nm.y)*inv*relief_weight);
	ALBEDO=c*1.03;
	float light_amt=luminous;
	if(family==8 || family==12)light_amt+=night_mix*.85;
	if(family==9 || family==6)light_amt+=.063;
	if(luminous>.25 && family==0)light_amt+=night_mix*.77;
	EMISSION=c*(light_amt+mix(.075,.035,night_mix));
	ROUGHNESS=.94;
}
void light(){
	float nd=max(0.,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT+=(.09+.91*nd)*LIGHT_COLOR*ATTENUATION*(1./PI);
}
