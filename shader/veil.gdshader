shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,depth_draw_never,blend_mix;
uniform sampler2D scene_depth:hint_depth_texture,filter_nearest,repeat_disable;
uniform int type_id;
uniform vec3 ink:source_color;
uniform float level;
uniform float phase;
uniform float clock=0.;
uniform float focal=30.;
uniform float weather=1.;
uniform float lens=1.;
uniform float chime=0.;
void vertex(){
	if(type_id!=0 && type_id!=4){
		vec4 anchor=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.);
		VERTEX=anchor.xyz+VERTEX;
		MODELVIEW_MATRIX=mat4(1.);
	}
}
float hash21(vec2 p){
	vec3 h=fract(vec3(p.xyx)*vec3(.11369,.13787,.09987));
	h+=dot(h,h.yzx+19.19);return fract((h.x+h.y)*h.z);
}
float fog_noise(vec2 v){
	vec2 p=floor(v),t=fract(v);t=t*t*(3.-2.*t);
	return mix(mix(hash21(p),hash21(p+vec2(1.,0.)),t.x),mix(hash21(p+vec2(0.,1.)),hash21(p+vec2(1.)),t.x),t.y);
}
// Tapered tongues share the same basin but have independent tips. The
// round underside and the gap above it keep the rim of the burner in view.
float tongue(float x,float y,float low,float high,float width){
	float v=(y-low)/max(.01,high-low);
	float u=clamp(v,0.,1.);
	float w=sqrt(max(.0,u*(1.-u)))*(2.91-2.2*u);
	return (w*width-abs(x))*4.1-min(1.,7.*abs(v-u));
}
void fragment(){
	vec2 q=UV-.5;
	float r=length(q)*2.;
	vec3 rgb=ink;
	float t=clock;
	float a=0.;
	float far=smoothstep(1.46,5.94,abs(-VERTEX.z-focal))*lens;
	if(type_id==0){a=pow(max(.0,1.-r*r),2.3);}
	else if(type_id==4){a=pow(max(.0,1.-r*r),3.3);}
	else if(type_id==1 || type_id==5){
		// Sample in lamp-local pixels. No screen-anchored dither or temporal
		// noise: even a paused frame retains the same edges during a pan.
		vec2 pixels=vec2(30.,38.);
		vec2 p=(floor(UV*pixels)+.5)/pixels;
		float h=1.-p.y;
		float time=floor(t*14.+phase)*.245+phase*.29;
		float x=p.x-.5;
		float v=clamp((h-.085)*1.24,.0,1.);
		float bend=(.091*sin(8.*v-time*1.64)+.061*sin(13.*v-time*.94+1.7))*v;
		float noise=fog_noise(vec2(x*6.+phase,v*5.5-time*1.147))-.5;
		float winding=x-bend+noise*(.027+.071*v);
		float high=.858+.076*sin(time*1.39)+.047*sin(time*2.337);
		float low=.082+.016*sin(time*1.19);
		float large=tongue(winding,h,low,high,.209);
		float side1=tongue(x-.169-.032*sin(h*13.-time*1.36)-.071*v,h,low+.047,.529+.105*cos(time*1.4),.102);
		float side2=tongue(x+.161+.05*sin(h*14.-time*1.4)+.06*v,h,low+.039,.451+.106*sin(time*1.61),.097);
		float ragged=max(large,max(side1,side2))+(.055+.071*v)*noise;
		float heart=tongue(winding+.03*sin(time+.9)-.017,h,low+.013,.518+.085*sin(time*1.68-1.37),.138);
		float split=tongue(x+.101-.039*sin(h*14.-time*1.53),h,low+.042,.377+.053*sin(time*2.18),.07);
		float gold=max(heart,split)+noise*.066;
		vec3 rim=vec3(.836,.259,.11);
		vec3 red=vec3(1.,.431,.141);
		vec3 yellow=vec3(1.,.675,.25);
		vec3 pearl=vec3(1.,.889,.571);
		vec3 white=vec3(1.,.974,.812);
		if(type_id==5){
			rim=vec3(.23,.36,.819);red=ink;yellow=vec3(.386,.732,.999);
			pearl=vec3(.686,.896,1.);white=vec3(.921,.991,1.);
		}
		float heat=max(.578*ragged+.188*(.39-h),gold+.168);
		rgb=mix(rim,red,step(.047,heat));
		rgb=mix(rgb,yellow,step(.165,heat));
		rgb=mix(rgb,pearl,step(.326,heat));
		rgb=mix(rgb,white,step(.547,heat));
		a=smoothstep(-.011,.033+far*.052,ragged)*(.773+.217*smoothstep(.023,.146,ragged));
		// Two intermittent, stepped flecks peel off the higher curls.
		float age=fract(time*.247);
		vec2 mote=vec2(-.197+.087*sin(time+age*3.7),.452+age*.504);
		float fleck=1.-smoothstep(.024,.044,length((vec2(x,h)-mote)*vec2(1.27,.83)));
		fleck*=smoothstep(0.,.19,age)*(1.-smoothstep(.64,1.,age));
		rgb=mix(rgb,yellow,fleck);
		a=max(a,fleck*.89);
		float halo=pow(max(.0,1.-length(vec2(winding*2.3,(h-.351)*1.907))),1.57);
		a=mix(a,halo*1.31,far*.76);
		rgb=mix(rgb,yellow,far*.37);
	}else if(type_id==2 || type_id==7){
		float k=max(0.,1.-r);
		a=k*k*(.85+1.24*k)*(.93+.052*sin(t*3.83+phase));
		if(type_id==7){a=k*k;}
	}else if(type_id==3){
		vec2 st=vec2(q.x*3.7,q.y*2.9);
		float fog=fog_noise(st+vec2(phase-t*.19,.15*t+phase))*.68+.32*fog_noise(st*2.+vec2(-t*.39,phase));
		a=pow(max(0.,1.-r*r),1.72)*(.39+1.157*fog)*weather;
		// Fade the veil into the first opaque surface. In particular, the
		// slope below a stair must not leave a hard line through the mist.
		float buffer_z=textureLod(scene_depth,SCREEN_UV,0.).r;
		float ndc_z=mix(CLIP_SPACE_FAR,1.,buffer_z);
		vec4 contact=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,ndc_z,1.);
		float gap=VERTEX.z-contact.z/max(contact.w,.000001);
		a*=smoothstep(.01,1.51,gap);
		rgb=mix(ink,vec3(.831,.891,.978),.52);
	}else if(type_id==8){
		// A defocused pin light in the far valley. Large soft discs only at depth.
		float disc=1.-smoothstep(.45,.73+far*.18,r);
		float edge=smoothstep(.28,.62,r)*disc;
		a=(disc*.62+edge*.23+pow(max(0.,1.-r),3.))*(.91+.088*sin(phase+clock*.63));
	}else if(type_id==9){
		vec2 st=UV*vec2(5.,1.);
		float v=hash21(vec2(floor(st.x)+phase,phase));
		float pulse=fract(t*(.398+v*.7)+v*3.);
		vec2 pos=vec2(fract(st.x)-.5-.28*sin(v*43.+pulse*3.),(1.-st.y)-pulse);
		float point=length(vec2(pos.x*1.35,pos.y*7.1));
		a=(1.-smoothstep(.021,.109+v*.054+far*.096,point))*sin(pulse*3.14159);
	}else if(type_id==6){
		float h=UV.y;
		float slope=q.x-.255*(h-.5);
		float band=exp(-25.*slope*slope)*(1.-smoothstep(.12,.51,abs(q.y)));
		a=band*(.72+.22*sin(slope*67.))*(.719+.26*fog_noise(vec2(slope*5.,h+t*.191)));
	}
	ALBEDO=rgb;ALPHA=clamp(a*level,0.,1.);
}
