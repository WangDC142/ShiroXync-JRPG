shader_type canvas_item;
uniform sampler2D street : hint_screen_texture, repeat_disable, filter_linear;
uniform float amount;
void fragment(){
 vec3 day=texture(street,SCREEN_UV).rgb;
 float l=dot(day,vec3(.25,.63,.12));
 vec2 d=SCREEN_UV-.5;
 float edge=smoothstep(.08,.48,dot(d,d));
 vec3 dusk=mix(day,vec3(l),.38)*vec3(.36,.48,.63)+vec3(.007,.015,.034);
 COLOR=vec4(mix(day,dusk*(1.-.37*edge),amount),1.);
}
