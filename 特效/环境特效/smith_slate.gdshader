shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,fog_disabled;
uniform sampler2D paint : source_color, filter_linear_mipmap,repeat_enable;
uniform float heat;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
 vec2 q=point.xz-vec2(-4.09,-3.16);
 float run=max(0.,q.y);
 float width=.81+.29*run;
 float reach=exp(-1.14*q.x*q.x/(width*width)-.61*run*run);
 float beam=smoothstep(-.15,.17,q.y)*(1.-smoothstep(1.9,2.65,run));
 float grain=texture(paint,UV).r;
 ALBEDO=vec3(.241,.084,.021)*(.51+grain)*heat;
 ALPHA=reach*beam*smoothstep(-.016,-.002,point.y);
}
