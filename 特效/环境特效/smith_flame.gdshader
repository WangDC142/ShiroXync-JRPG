shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,fog_disabled;
uniform sampler2D paint : filter_linear_mipmap,repeat_enable;
uniform float phase;
uniform float layer;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
 float x=point.x;
 float h=max(point.y-1.055,0.);
 float t=phase*(1.13+.137*layer)+layer*4.71;
 float eddy=texture(paint,vec2(x*.64+t*.047,h*.59-t*.34)).r-.5;
 float drift=.092*eddy*h+h*(.116*sin(4.6*h-3.5*t+1.8*x)+.054*sin(7.1*h-4.3*t));
 float u=x+drift+.046*sin(2.5*t+3.*x);
 float body=1.-smoothstep(.46,1.02,abs(x));
 float curl=sin(9.5*u+1.7*sin(3.2*h-2.4*t)+1.1*t);
 float lick=sin(15.3*u+1.5*sin(4.3*h-3.8*t)-2.3*t);
 float wave=.5+.113*eddy+.24*curl+.16*lick+.10*sin(28.*u+3.*h+3.1*t);
 float plume=.79+.19*cos(4.1*u-1.9*t)+.09*sin(7.3*u+2.6*t);
 float crest=(.38+wave*1.16+.12*sin(3.*t+4.*u))*(.33+.67*body)*(1.12-.289*layer)*plume;
 crest=min(1.66,crest);
 float f=h/max(.12,crest);
 float alpha=(1.-smoothstep(.61,1.025,f))*(1.-smoothstep(.78,1.036,abs(x)))*(.91-.06*layer);
 float core=clamp(1.-f+.13*wave-.12,0.,1.);
 vec3 col=mix(vec3(.83,.135,.012),vec3(1.,.55,.038),smoothstep(.01,.58,core));
 col=mix(col,vec3(1.,.938,.494),smoothstep(.33,.886,core));
 ALBEDO=col;
 ALPHA=alpha;
}
