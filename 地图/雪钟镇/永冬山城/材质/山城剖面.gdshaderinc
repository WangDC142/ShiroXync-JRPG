// Sections apply only to the entered room. Exterior silhouettes and
// shadow casters stay intact, including the roof over the player.
uniform int section=0;
uniform vec4 cut=vec4(0.);
global uniform vec3 player_world;
global uniform float cutaway;
uniform bool lane_occluder=false;
uniform bool whole_building=false;

bool hidden_section(vec3 wp){
 if(section==1){
  float cap=mix(3.48,.36,smoothstep(-cut.w*.60,cut.w*.72,wp.z-cut.z));
  return wp.y>cut.y+cap;
 }
 if(section==2)return wp.y>cut.y+.55;
 if(section==3)return wp.y>cut.y+1.53;
 return false;
}

bool in_front(vec3 wp){
 // Exterior foundations sit below the usual foot plane. The room the
 // player is in still needs its floor, as do the bridges and stairways.
 return cutaway>.5 && lane_occluder && (whole_building || (wp.z>player_world.z+.31 && wp.y>player_world.y-.78));
}
