shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;
uniform float elapsed=0.0;
uniform float wet=0.0;
uniform float strength=1.;
uniform vec3 tint: source_color;
void fragment() {
	vec2 p=UV*2.-1.;
	float angle=atan(p.y,p.x);
	float radial=length(p);
	float t=clamp(elapsed,0.,1.);
	float reach=sqrt(t)*.76+.14;
	float ring=1.-smoothstep(.012,.066,abs(radial-reach));
	float dots=smoothstep(.27,.82,cos(angle*6.3+sin(angle*13.)*2.));
	float drops=1.-smoothstep(.018,.1,abs(radial-.08-(.57+.28*cos(angle*12.))*t));
	float dust=.36*(1.-smoothstep(.04,reach,radial))*(.54+.46*dots);
	ALBEDO=tint;
	ALPHA=mix(dust,ring*(.27+.63*dots)+drops*dots*.63,wet)*(1.-t)*(1.-t)*strength;
}