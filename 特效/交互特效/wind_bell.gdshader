shader_type spatial;
render_mode unshaded, cull_disabled, specular_disabled, fog_disabled, ambient_light_disabled;
global uniform float night_mix;
global uniform float trip_focus;
instance uniform bool lane_occluder = false;
uniform float toll_age=40.;
varying vec3 c;
varying float bright;
varying float far_side;
#include "res://特效/环境特效/travel_projection.gdshaderinc"
void vertex(){
 travel_projection(PROJECTION_MATRIX,CAMERA_VISIBLE_LAYERS);

 float line=clamp(-VERTEX.y,.0,1.13);
 float wind=INSTANCE_CUSTOM.r;
 float course=INSTANCE_CUSTOM.g*4.;
 float wave=max(.0,toll_age-.41*course-.62*INSTANCE_CUSTOM.b);
 float gust=sin(wave*2.96)*exp(-.44*wave)*smoothstep(.0,.17,wave);
 float breeze=sin(TIME*2.16+wind*6.28)+.35*sin(TIME*2.97+course*3.14);
 float roll=(.088*breeze+.38*gust*sin(10.6*wave+2.*wind))*(.84+.32*wind);
 float tail=smoothstep(.49,1.13,line);
 VERTEX.x+=line*sin(roll)+tail*.12*sin(TIME*3.17+wind*13.+course*1.7);
 VERTEX.z+=line*(.069*breeze+.258*gust)+tail*.055*sin(TIME*4.7+wind*5.);
 VERTEX.y+=line*(1.-cos(roll));
 vec3 copper=mix(vec3(.47,.188,.063),vec3(1.,.722,.247),smoothstep(.19,.29,line));
 copper*=.84+.16*cos(line*26.+wind*2.);
 if(line>.445 && line<.505)copper=vec3(1.,.91,.48);
 vec3 ribbon=mix(vec3(.09,.47,.57),vec3(.91,.341,.18),step(.46,INSTANCE_CUSTOM.a));
 if(INSTANCE_CUSTOM.a>.77)ribbon=vec3(.972,.77,.38);
 c=mix(copper,ribbon,step(.61,line));
 bright=.075+.19*smoothstep(.19,.45,line)*(1.-step(.52,line))+.58*abs(gust);
 far_side=smoothstep(trip_focus+14.,trip_focus+88.,distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz));
}
void fragment(){
 if(lane_occluder && CAMERA_VISIBLE_LAYERS==262147u && abs(PROJECTION_MATRIX[3][3])<.5) discard;
 vec3 haze=mix(vec3(.46,.69,.87),vec3(.057,.142,.21),night_mix);
 ALBEDO=mix(c*(vec3(.92,.86,.83)-night_mix*vec3(.24,.31,.36)+bright*vec3(1.,.79,.51)),haze,.43*far_side);

 ROUGHNESS=.86;
}
