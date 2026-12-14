shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never,blend_add,fog_disabled;
uniform float seconds;
uniform float force=1.;
varying vec3 location;
void vertex(){location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float phase=fract(location.y*.78-seconds*.36);
	float sweep=smoothstep(.83,.985,phase);
	float light_bar=smoothstep(.82,1.,fract(location.y*7.));
	vec2 edges=min(UV,1.-UV);
	float lip=1.-smoothstep(.0,.105,min(edges.x,edges.y));
	float a=.073+.079*sweep+.042*light_bar+.163*lip;
	if(UV2.y>1.4){a=.38+.14*sweep;}
	ALBEDO=COLOR.rgb*(.69+.19*sweep+.075*light_bar);
	ALPHA=COLOR.a*a*force;
}
