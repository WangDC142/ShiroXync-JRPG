shader_type canvas_item;
render_mode unshaded;
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 c.a*=smoothstep(.064,.158,c.r-c.g);
 COLOR=c;
}
