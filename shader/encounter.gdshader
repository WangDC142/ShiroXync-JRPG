shader_type canvas_item;
render_mode unshaded;
// Two ink strokes follow the slope used by active command tabs.
// 0 and 2 are transparent. Both directions overlap fully at 1.
uniform float slide : hint_range(0.,2.) = 0.;
uniform vec3 vermilion : source_color = vec3(.935,.286,.231);
uniform vec3 frost : source_color = vec3(.936,.934,.842);
void fragment(){
	vec2 uv=UV;
	float opening=step(1.,slide);
	float t=slide-opening;
	float axis=(uv.x+uv.y*.188)/1.188;
	float wedge=mix(axis,1.-axis,opening);
	float progress=mix(t,1.-t,opening);
	float edge=progress*1.28-.14-wedge;
	float facets=sin(uv.y*15.7)*.0023+floor(uv.y*11.)*.00131;
	edge+=facets;
	float aa=max(fwidth(edge),.00073);
	float a=smoothstep(-aa,aa,edge+.033);
	float stencil=smoothstep(.0,.32,uv.x)*(1.-smoothstep(.44,.82,uv.x));
	float strip=step(.652,fract((uv.x+uv.y*.188)*15.));
	vec3 col=mix(vec3(.019,.034,.069),vec3(.047,.073,.103),(.5+.5*(1.-uv.y))*strip*stencil);
	float red=(1.-smoothstep(.035,.035+aa,edge))*smoothstep(-.009,-.009+aa,edge);
	float dart=(1.-smoothstep(-.012,-.012+aa,edge))*smoothstep(-.017,-.017+aa,edge);
	float fine=(1.-smoothstep(.058,.058+aa,edge))*smoothstep(.055,.055+aa,edge);
	float nib=1.-smoothstep(-.027,-.027+aa,edge);
	col=mix(col,vermilion,clamp(red+dart+fine*.54,0.,1.));
	col=mix(col,frost,nib*.92);
	COLOR=vec4(col,a);
}
