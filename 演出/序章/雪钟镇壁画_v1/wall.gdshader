shader_type canvas_item;
render_mode unshaded;
uniform sampler2D original : source_color, filter_linear;
uniform float phase;
void fragment(){
 vec2 p=UV*vec2(1672.,941.);
 vec3 old=texture(original,UV).rgb;
 vec3 clean=texture(TEXTURE,UV).rgb;
 float mask=1.-smoothstep(.91,1.06,length((p-vec2(307.,511.))/vec2(154.,164.)));
 mask=max(mask,1.-smoothstep(.87,1.1,length((p-vec2(530.,366.))/vec2(110.,112.))));
 mask=max(mask,(1.-smoothstep(10.,21.,abs(p.x-313.)))*smoothstep(156.,167.,p.y)*(1.-smoothstep(370.,390.,p.y)));
 mask=max(mask,(1.-smoothstep(6.,14.,abs(p.x-535.)))*smoothstep(167.,175.,p.y)*(1.-smoothstep(285.,316.,p.y)));
 mask=max(mask,1.-smoothstep(.91,1.05,length((p-vec2(1463.,305.))/vec2(62.,83.))));
 vec3 col=mix(old,clean,mask);
 float flurry=.5+.5*sin(phase*2.-UV.x*4.+UV.y*2.);
 col=mix(col,col*vec3(.84,.923,1.036),.22+.64*flurry);
 float gleam=exp(-pow(abs(p.x-1463.)/113.,2.)-pow(abs(p.y-311.)/126.,2.));
 col+=vec3(.127,.079,.018)*gleam*pow(abs(sin(phase*3.)),4.);
 COLOR=vec4(col,1.);
}
