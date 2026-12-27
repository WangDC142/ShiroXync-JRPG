shader_type canvas_item;
render_mode unshaded;
uniform mat4 proximal;
uniform mat4 distal;
uniform vec2 pivot;
uniform vec2 hinge;
uniform float power;
uniform float hit;
uniform float phase;
uniform float touch;
uniform vec2 end_point;

varying float depth;
void vertex(){
 vec2 pos=VERTEX;
 vec2 axis=normalize(hinge-pivot);
 float along=dot(pos-pivot,axis);
 float w=smoothstep(-83.,100.,along);
 float cut1=674.+max(pos.y-356.,0.)*.28;
 float cut2=1034.+max(pos.y-325.,0.)*.44;
 float side1=smoothstep(0.,124.,abs(pos.x-cut1));
 float side2=smoothstep(0.,104.,abs(pos.x-cut2));
 w*=max(side1,smoothstep(356.,427.,pos.y))*max(side2,smoothstep(325.,389.,pos.y));
 float nail=smoothstep(-56.,42.,dot(pos-hinge,axis));
 vec4 original=vec4(pos,0.,1.);
 vec3 joint=mix((proximal*original).xyz,(distal*original).xyz,nail);
 vec3 point=mix(original.xyz,joint,w);
 depth=point.z;
 VERTEX=point.xy;
}
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 vec2 pos=UV*vec2(1672.,941.);
 float glint=pow(max(0.,cos(pos.x*.009+pos.y*.007-phase*2.+depth*.012)),16.);
 float tip=exp(-length(pos-end_point)*.006);
 float sheen=smoothstep(.23,.65,UV.y);
 c.rgb*=.80+.17*power+depth*.00065;
 c.rgb+=vec3(1.,.66,.29)*(.15*power+.33*hit)*sheen;
 c.rgb+=vec3(1.,.89,.58)*glint*(.06+.25*sheen)*(.35+.65*power);
 c.rgb+=vec3(1.,.66,.21)*tip*touch*.68;
 COLOR=c;
}

