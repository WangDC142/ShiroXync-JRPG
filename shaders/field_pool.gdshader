shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform float seconds=0.;
uniform float alpha=.72;
uniform float kind=0.;
uniform vec3 tint:source_color=vec3(.14,.96,.90);
void fragment(){
	vec2 xy=UV-.5;
	float d=2.*length(xy);
	float a=pow(max(0.,1.-d*d),3.);
	if(kind<.5){
		ALBEDO=vec3(.006,.013,.035);
		ALPHA=alpha*(.67*a+.25*(1.-smoothstep(.38,.81,d)));
	}else{
		float ring=1.-smoothstep(.011,.047,abs(d-.71));
		float theta=atan(xy.y,xy.x);
		float seam=step(.75,cos(3.*theta+seconds*2.7));
		float band=1.-smoothstep(.008,.028,abs(d-.83));
		ALBEDO=tint;
		ALPHA=(.58*ring+band*seam*.95+.22*a)*alpha;
	}
}