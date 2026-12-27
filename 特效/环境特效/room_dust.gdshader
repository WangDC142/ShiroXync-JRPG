shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled;
uniform float elapsed;
void vertex(){
	float t=elapsed*INSTANCE_CUSTOM.x+INSTANCE_CUSTOM.y;
	VERTEX*=.53+.46*sin(t*1.38);
	VERTEX+=vec3(.24*sin(t),.38*cos(t*.81),.09*sin(t*.63))/max(.01,INSTANCE_CUSTOM.z);
}
void fragment(){
	ALBEDO=vec3(1.,.82,.49);
	ALPHA=.54*(1.-smoothstep(.0,.5,length(UV-.5)));
}
