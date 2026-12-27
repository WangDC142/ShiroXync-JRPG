global uniform float night_mix;
float herb_lamps(vec3 p){
 vec3 rear=(vec3(abs(p.x),p.y,p.z)-vec3(5.05,3.52,-2.974))*vec3(.58,.36,.52);
 vec3 front=(vec3(abs(p.x),p.y,p.z)-vec3(5.74,3.16,1.9))*vec3(.48,.39,.51);
 return exp(-dot(rear,rear))+exp(-dot(front,front));
}
float herb_counter(vec3 p){
 vec3 delta=(p-vec3(.33,1.05,-1.18))*vec3(.354,.487,.348);
 return exp(-dot(delta,delta));
}
float herb_worklight(vec3 p){
 vec3 delta=(vec3(abs(p.x),p.y,p.z)-vec3(4.35,1.73,1.09))*vec3(.56,.61,.51);
 return exp(-dot(delta,delta));
}
uniform sampler2D herb_cast:filter_linear_mipmap,repeat_disable;
vec3 herb_shade(vec3 p){
 return texture(herb_cast,p.xz/vec2(15.,10.)+.5).rgb;
}
float herb_sun(vec3 p){
 float travel=p.x+6.78;
 vec2 pane=vec2(p.z-.18-.278*travel,p.y+.627*travel-2.98);
 vec2 border=vec2(1.136,1.39)-abs(pane);
 float blur=.048+.046*max(travel,0.);
 float beam=smoothstep(-blur,blur,min(border.x,border.y));
 vec2 lead=abs(fract(pane/vec2(.38,.47)+.5)-.5)*vec2(.38,.47);
 float grid=smoothstep(.005,.075+.012*travel,min(lead.x,lead.y));
 float mullion=smoothstep(.018,.096+.012*travel,abs(pane.x));
 vec3 cast_mask=herb_shade(p);
 float block=cast_mask.r*(1.-smoothstep(.015,.11,p.y));
 block+=cast_mask.g*(1.-smoothstep(.015,.051,abs(p.y-.913)))*(1.-smoothstep(-2.85,-2.68,p.x));
 return beam*(.46+.54*grid)*(.37+.63*mullion)*(1.-.91*block)*(1.-night_mix);
}
vec2 herb_sample(vec2 uv,vec2 size){
 vec2 fp=fwidth(uv)*size;
 vec2 px=uv*size;
 vec2 crisp=(floor(px)+clamp((fract(px)-.5)/max(fp,vec2(.24))+.5,0.,1.))/size;
 return mix(crisp,uv,smoothstep(.48,1.15,max(fp.x,fp.y)));
}
