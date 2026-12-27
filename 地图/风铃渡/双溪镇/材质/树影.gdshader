shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D card : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 focus_point=vec3(0.,-100.,0.);
global uniform float night_mix;
uniform float leaf_gain=1.;
varying vec3 ws;
varying float conceal;
void vertex(){
	vec3 axis=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
	vec3 up=vec3(0.,1.,0.);
	vec3 center=MODEL_MATRIX[3].xyz;
	float height=length(MODEL_MATRIX[1].xyz);
	vec3 ray=normalize(CAMERA_POSITION_WORLD-focus_point);
	float ahead=center.z-focus_point.z;
	vec3 to_card=center-focus_point-ray*max(.001,ahead/max(.08,ray.z));
	float cross_fade=1.-smoothstep(.20*height+.25,.45*height+.58,abs(to_card.x));
	float tall_fade=1.-smoothstep(.36*height,.52*height+.42,abs(to_card.y));
	conceal=cross_fade*tall_fade*smoothstep(.02,.56,ahead);
	float gust=sin(dot(center.xz,vec2(.54,.25))+floor(TIME*8.)*.21);
	ws=center+up*(VERTEX.y*length(MODEL_MATRIX[1].xyz))+axis*((VERTEX.x+.008*gust*pow(1.-UV.y,2.))*length(MODEL_MATRIX[0].xyz));
	VERTEX=(inverse(MODEL_MATRIX)*vec4(ws,1.)).xyz;
}
void fragment(){
	vec4 tex=texture(card,UV);
	if(tex.a<.48)discard;
	vec3 ray=normalize(CAMERA_POSITION_WORLD-focus_point);
	vec3 q=ws-focus_point;
	float offset=dot(ray,q);
	if(conceal>.01){
		float d=mod(2.*mod(floor(FRAGCOORD.x),2.)+3.*mod(floor(FRAGCOORD.y),2.),4.);
		if(conceal>(d+.5)*.25)discard;
	}
	if(offset>.12 && length(q-offset*ray)<.99)discard;
	vec3 c=tex.rgb*(.76+.225*(1.-UV.y))*mix(leaf_gain,1.,night_mix*.84);
	ALBEDO=c;
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.08,.85,.49));
	EMISSION=c*(.115-.047*night_mix);
	ROUGHNESS=1.;
}
