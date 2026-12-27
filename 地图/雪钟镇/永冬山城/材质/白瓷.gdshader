shader_type spatial;
render_mode cull_disabled,diffuse_lambert,specular_disabled;
uniform vec3 tint : source_color = vec3(.84);
uniform float glow=0.;
uniform int finish=0;
uniform int section=0;
uniform vec4 cut=vec4(0.);
uniform vec3 eye=vec3(0.,-220.,0.);
uniform float dark=0.;
uniform bool street=true;
uniform vec4 mass=vec4(0.);
varying vec3 house_origin;
varying vec3 wp;
varying vec3 wn;
void vertex(){
 house_origin=MODEL_MATRIX[3].xyz;
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float hash2(vec2 a){return fract(sin(dot(mod(a,201.),vec2(19.79,81.345)))*1248.62);}
float dither(vec2 loc){vec2 p=mod(floor(loc),4.);return (mod(3.*p.x+5.*p.y+2.*mod(p.x+p.y,2.),16.)+.5)/16.;}
void fragment(){
 vec3 d=wp-eye;
 float depth=dot(d,normalize(CAMERA_POSITION_WORLD-eye));
 vec3 off=d-depth*normalize(CAMERA_POSITION_WORLD-eye);
 float metric=length(off*vec3(.8,.9,.84));
 if(abs(PROJECTION_MATRIX[3][3])<.5&&eye.y>-50.&&depth>.115&&d.z>.045&&metric<1.62&&d.y>-.72&&street){
  if(smoothstep(1.05,1.62,metric)<dither(FRAGCOORD.xy)) discard;
 }
 if(abs(PROJECTION_MATRIX[3][3])<.5 && mass.w>.01 && eye.y>-50.){
  vec3 rel=eye-house_origin;
  vec3 line=normalize(CAMERA_POSITION_WORLD-eye);
  float dx=max(mass.x-rel.x,rel.x-mass.y);
  float near_z=mass.z-rel.z;
  float ray_y=rel.y+max(0.,-rel.z)*line.y/max(.09,line.z);
  float press=(1.-smoothstep(-.8,2.1,dx))*smoothstep(-.72,1.71,near_z)*(1.-smoothstep(mass.w-1.23,mass.w+.88,ray_y));
  float limit=mix(mass.w+.12,.86,press);
  if(wp.y>house_origin.y+limit) discard;
 }
 if(section==1){
  float cap=mix(3.2,.48,smoothstep(-cut.w*.52,cut.w*.72,wp.z-cut.z));
  if(wp.y>cut.y+cap) discard;
 }
 if(section==2&&wp.y>cut.y+.55)discard;
 if(section==3&&wp.y>cut.y+1.53)discard;
 vec3 c=tint;
 vec2 uv=wp.xz;
 if(finish==1){
  vec2 grid=uv/vec2(1.21,.79);
  grid.x+=mod(floor(grid.y),2.)*.5;
  vec2 fw=max(fwidth(grid),vec2(.003));
  vec2 e=smoothstep(vec2(.003),fw*1.53+.008,.5-abs(fract(grid)-.5));
  float seam=1.-min(e.x,e.y);
  c*=.977+.048*hash2(floor(grid))-.114*seam;
 }else if(finish==2){
  float grain=sin(uv.x*1.9+sin(uv.y*.8)*2.)*.5+sin(uv.y*2.6-uv.x*.74)*.2;
  c+=.027*grain;
 }else if(finish==3){
  float layer=sin(uv.x*.63+cos(uv.y*1.24))+sin(uv.y*.81+.41*cos(uv.x*1.33));
  c+=.022*layer;
 }else if(finish==4){
  float fac=clamp(wn.y+.04,0.,1.);
  c=mix(c,c*1.081,fac);
 }
 ALBEDO=c*.875;
 ROUGHNESS=.946;
 EMISSION=tint*glow*(.53+dark*1.25);
}
