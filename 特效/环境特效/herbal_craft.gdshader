shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled, fog_disabled;
#include "res://特效/环境特效/herbal_light.gdshaderinc"
uniform sampler2D paint: source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 academy_origin;
uniform bool hearth=false;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-academy_origin;}
void fragment(){
 vec3 n=normalize(NORMAL);
 if(dot(n,VIEW)<0.)n=-n;
 NORMAL=n;
 vec3 world=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz);
 float up=max(0.,world.y);
 float sun=max(0.,dot(world,normalize(vec3(-.6,.78,.43))));
 float f=round(UV2.x);
 vec3 col=COLOR.rgb*COLOR.a;
 vec3 oak=texture(paint,UV).rgb;
 if(f==10.||f==12.){
  col*=clamp(vec3(1.)+.89*(oak-vec3(.39,.28,.205)),vec3(.73),vec3(1.23));
  col*=.76+.24*smoothstep(.03,.36,p.y);
 }
 if(f==8.)col*=.91+.23*sun+.09*up;
 if(f==4.||f==1.)col*=.95+.11*oak.r;
 if(f==2.){
  float level=UV2.y;
  col*=.63+.29*smoothstep(.015,.23,level)+.21*smoothstep(.52,.57,level);
  col+=vec3(.058,.043,.022)*exp(-abs(level-.55)*104.);
 }
 float rear=exp(-.32*dot(vec3(abs(p.x)-5.55,p.y-4.26,p.z+2.974),vec3(abs(p.x)-5.55,p.y-4.26,p.z+2.974)));
 float front=exp(-.34*dot(vec3(abs(p.x)-6.24,p.y-3.92,p.z-1.9),vec3(abs(p.x)-6.24,p.y-3.92,p.z-1.9)));
 float lamps=front+rear;
 vec3 soft=col*(.54+.205*sun+.092*up)*mix(vec3(1.,.978,.934),vec3(.51,.58,.72),night_mix);
 soft+=col*vec3(.46,.23,.062)*lamps*(1.+night_mix);
 if(f==2.||f==13.){
  vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
  float glint=pow(max(0.,dot(world,normalize(eye+vec3(-.64,.64,.28)))),16.);
  float edge=pow(1.-clamp(dot(n,VIEW),0.,1.),3.);
  soft+=vec3(.26,.251,.214)*(glint+.45*edge)*(.95-.39*night_mix);
 }
 if(f==2.){
  vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
  vec3 side=reflect(-eye,world);
  float pane=pow(max(0.,dot(normalize(side.xz),normalize(vec2(-.83,.56)))),63.);
  soft+=vec3(.136,.171,.16)*pane*(.74+.26*world.y)*(1.-night_mix*.54);
 }
 float wash=herb_lamps(p);
 soft+=col*vec3(.71,.473,.223)*night_mix*herb_counter(p);
 soft+=col*vec3(.173,.126,.069)*herb_sun(p)*(.56+.44*up);
 soft+=col*vec3(.49,.32,.141)*night_mix*wash;
 soft+=col*vec3(.26,.183,.09)*night_mix*exp(-.31*dot(p-vec3(1.4,1.3,-1.1),p-vec3(1.4,1.3,-1.1)));
 vec3 pool=vec3(abs(p.x)-4.81,p.y-1.1,p.z+3.29);
 soft+=col*vec3(.232,.147,.067)*night_mix*exp(-.38*dot(pool,pool));
 ALBEDO=col*(f==6.?.175:.29);
 EMISSION=soft;
 ROUGHNESS=.89;
}



