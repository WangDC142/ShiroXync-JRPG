shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled,shadows_disabled;
varying vec2 local_xz;
void vertex(){
 local_xz=VERTEX.xz;
}
void fragment(){
 // Reuse the single contact plane and its rotation for all four feet.
 vec2 d=max(abs(abs(local_xz)-vec2(.208))-vec2(.034),vec2(0.));
 float feet=1.-smoothstep(.002,.094,length(d));
 float under=1.-smoothstep(.09,.545,length(local_xz));
 ALBEDO=vec3(.06,.037,.034);
 ALPHA=.31*under+.49*feet;
}
