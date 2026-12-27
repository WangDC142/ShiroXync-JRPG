shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform vec3 clay : source_color = vec3(.82);
uniform int surface_kind = 0;
uniform int slice = 0;
uniform vec3 focus_point = vec3(0.,-200.,0.);
uniform vec3 floor_point = vec3(0.);
uniform vec2 span = vec2(0.);
uniform sampler2D grain : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform float strength = 0.;
uniform float luminous = 0.;
varying vec3 ws;
varying vec3 wn;
void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec3 q=ws-focus_point;
	vec3 axis=normalize(CAMERA_POSITION_WORLD-focus_point);
	float along=dot(q,axis);
	vec3 off=q-along*axis;
	float dist=length(off*vec3(.85,.82,.82));
	// Use a continuous sight line for roofs, galleries, trees and bridge soffits.
	// Lighting and walkable surfaces are never moved to the camera.
	if(along>.14 && dist<1.45 && q.z>.025 && q.y>-.55 && slice==0 && abs(off.y)<1.07){
		float fade=smoothstep(.91,1.45,dist);
		float d=mod(2.*mod(floor(FRAGCOORD.x/2.),2.)+3.*mod(floor(FRAGCOORD.y/2.),2.),4.);
		if(fade<(d+.5)*.25)discard;
	}
	vec3 f=ws-floor_point;
	if(slice==1){
		float cap=mix(3.72,.45,smoothstep(-span.y+.26,span.y-.15,f.z));
		if(f.y>cap)discard;
	}
	if(slice==2 && f.y>.42)discard;
	if(slice==3 && f.y>1.72)discard;
	vec3 color=clay;
	if(surface_kind==1){
		color=mix(COLOR.rgb,COLOR.rgb*vec3(.98,1.,1.035),.65);
		color*=.93+.07*smoothstep(.03,.64,ws.y);
	}
	if(surface_kind==5){
		float time9=floor(TIME*9.)/9.;
		float streak=sin((ws.y+time9*2.8+sin(floor(ws.x*4.12)*9.3))*4.3);
		float foam=1.-smoothstep(.0,.51,ws.y);
		color=mix(COLOR.rgb*vec3(.86,.94,.94),vec3(.80,.89,.91),.205+.215*step(.74,streak)+foam*.42);
	}
	if(strength>.001){
		vec3 nw=abs(wn);
		vec2 tc=nw.y>.65 ? ws.xz:vec2(nw.z>.57?ws.x:ws.z,-ws.y);
		if(surface_kind==2)tc=vec2(nw.x>nw.z?ws.z:ws.x,-ws.y*1.22);
		vec3 g=texture(grain,tc/(surface_kind==2?3.2:2.7)).rgb;
		color*=1.+(dot(g,vec3(.31,.52,.17))-.46)*strength;
	}
	if(surface_kind==3){
		vec2 uv=ws.xz*vec2(1./2.6,1./.31);
		uv.x+=floor(uv.y)*.37;
		vec2 seams=1.-smoothstep(vec2(.0),max(fwidth(uv)*1.4,vec2(.004,.019)),abs(fract(uv)-.5));
		color*=1.-.098*max(seams.x,seams.y);
	}
	if(slice>0 && slice<4)color*=.79+.21*smoothstep(0.,.67,f.y);
	ALBEDO=color*.903;
	ROUGHNESS=.96;
	EMISSION=clay*luminous;
}