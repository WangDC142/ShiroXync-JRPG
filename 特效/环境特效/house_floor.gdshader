shader_type spatial;
render_mode specular_disabled;
uniform sampler2D oak : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 board_tone : source_color;
uniform vec2 extent;
varying vec2 floor_pos;
varying vec2 offset;
void vertex(){
 floor_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz-vec2(260.,0.);
 offset=MODEL_MATRIX[3].xz;
}
void fragment(){
 vec2 uv=floor_pos*vec2(.29,.84)+fract(offset*vec2(.17,.792));
 vec3 grain=texture(oak,uv).rgb;
 vec2 gap=extent-abs(floor_pos);
 float rim=smoothstep(.0,1.78,min(gap.x,gap.y));
 float shade=.53+.47*rim;
 float stain=texture(oak,floor_pos.yx*.171).g;
 ALBEDO=grain*board_tone*shade*(.87+stain*.26);
 ROUGHNESS=.88;
}
