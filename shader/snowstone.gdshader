shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,fog_disabled,specular_disabled;
uniform sampler2D joinery:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D village:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D sanctuary:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D pines:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D details:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D winter_brush:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D stores:source_color,filter_linear_mipmap,repeat_disable;
uniform bool interior=false;
uniform vec4 pos_lut[40];
uniform vec4 rgb_lut[40];
uniform int count;
uniform float clock=0.;
uniform vec3 hero;
uniform float sky_power=1.;
varying vec3 world;
varying vec3 surface_n;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	surface_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float cell_noise(vec2 v){
	vec3 p=fract(v.xyx*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float weathering(vec2 v){
	vec2 p=floor(v),t=fract(v);t=t*t*(3.-2.*t);
	return mix(mix(cell_noise(p),cell_noise(p+vec2(1.,0.)),t.x),mix(cell_noise(p+vec2(0.,1.)),cell_noise(p+vec2(1.)),t.x),t.y);
}
// Stable pixel centres in local coordinates. The phase never tracks the camera.
// Smooth the transition across a single screen pixel, independent of zoom.
vec2 pixeluv(vec2 st,vec2 dim){
	vec2 q=st*dim;
	vec2 d=q-floor(q)-.5;
	vec2 df=clamp(fwidth(q)*.77,vec2(.001),vec2(1.));
	vec2 ratio=sign(d)*max(vec2(.0),.5+(abs(d)-.5)/df);
	return (floor(q)+.5+ratio)/dim;
}
vec3 pavement(vec2 st,float dex,vec2 grid){
	float k=mod(dex,16.);
	vec2 origin=vec2(mod(k,4.),floor(k/4.));
	vec2 coord=fract(pixeluv(st,grid));
	vec2 within=clamp(coord,vec2(.015),vec2(.985));
	vec2 at=(origin+.022+within*.956)*.25;
	vec2 foot=fwidth(st);
	float lod=clamp(log2(max(max(foot.x,foot.y)*305.,284./grid.x))-.22,0.,4.);
	vec3 s=(dex<16.)?textureLod(village,at,lod).rgb:textureLod(sanctuary,at,lod).rgb;
	return s;
}
void fragment(){
	float kind=round(UV2.x);
	float lit=max(0.,UV2.y);
	vec3 base=COLOR.rgb;
	vec3 normal=normalize(surface_n);
	vec3 toward=normalize(CAMERA_POSITION_WORLD-world);
	if(dot(normal,toward)<-.01){normal=-normal;}
	vec3 space=world;
	vec3 marks=floor(space*24.)/24.;
	float mask=1.;
	if(kind>=64.){
		// Physical fixtures have a fixed world-space pixel pitch. UVs are
		// source texels, shared by the face and its extruded contour.
		vec2 dim=vec2(textureSize(joinery,0));
		vec2 pos=pixeluv(UV/dim,dim);
		vec2 span=fwidth(UV);
		float lod=clamp(log2(max(max(span.x,span.y),1.))-.28,0.,3.);
		vec4 detail=textureLod(joinery,pos,lod);
		if(detail.a<.46){discard;}
		vec3 pigment=detail.rgb;
		float idx=kind-64.;
		float hue=dot(pigment,vec3(.24,.64,.12));
		float fire=smoothstep(.43,.83,pigment.r)*smoothstep(.083,.27,pigment.r-pigment.b);
		if(idx==1. || idx==19. || idx==15.){
			// Only the glass is self-lit. Blue and amber trail lights are
			// equal in brightness and keep the same snow and rope colours.
			float glass=fire*smoothstep(.36,.76,pigment.g);
			if(UV2.y<-.01){
				pigment=mix(pigment,vec3(.54,.87,.99)*(.54+.64*hue),glass);
				lit=.076;
			}
			lit=max(lit,glass*.953);
		}
		if(idx==9. || idx==2. || idx==3.){
			lit=max(lit,fire*.72);
		}
		if(idx==0. || idx==14.){lit=max(lit,.36*smoothstep(.11,.28,pigment.b-pigment.r));}
		base=mix(base,vec3(1.),.22)*mix(vec3(hue),pigment,interior?.86:.99);
		if(idx==6.){base*=vec3(1.124,1.023,.975);}
		if(idx==7.){base*=vec3(1.04,1.09,1.148);}
		if(idx==25. || idx==26.){base*=vec3(.79,.716,.646);}
		if(!interior){base=base*vec3(.952,.999,1.047)+vec3(.013,.023,.045);}
	}else if(kind==63.){
		// The bridge's coarse, waxed hemp is measured along the cable.
		// A dark and a light lay are broken up by frost on its upper face.
		vec3 p=floor(world*34.)/34.;
		float runs=(p.x+.46*p.z)*8.6+(p.y*5.8);
		float flax=weathering(vec2(runs*.53,p.y*8.));
		float braid=fract(runs+.187*flax);
		float cord=.674+.205*step(.22,braid)+.166*step(.49,braid)+.19*flax;
		base*=cord*vec3(.929,.893,.829);
		float rime=smoothstep(.473,.712,weathering(p.xz*2.06+p.y)+.139*flax);
		base=mix(base,vec3(.745,.827,.927),rime*smoothstep(.15,.86,normal.y));
	}else if(kind==62.){
		// Vertical scars and short exposed grain on the hewn bridge posts.
		vec2 p=marks.xy+marks.zy*vec2(.817,.0);
		float rings=weathering(p*vec2(7.,2.7));
		float grain=weathering(p*vec2(25.,3.)+vec2(rings*.81,.0));
		float cleft=step(.752,grain);
		float fleck=weathering(p*17.);
		base*=.74+.408*grain+.223*rings-.43*cleft;
		base+=.093*step(.671,fleck)*step(.533,rings);
	}else if(kind>=57.){
		// Facet shading and hammered edges for the close-up joinery.
		// Quantize in local scene units so grain never follows the camera.
		vec2 p=marks.xy+vec2(.67*marks.z,.54*marks.z);
		float coarse=weathering(p*5.1);
		float fleck=cell_noise(floor(p*24.));
		float grain=.794+.256*coarse+.139*fleck;
		if(kind==57. || kind==58.){
			float nick=step(.891,fleck);
			float verdigris=smoothstep(.61,.83,coarse+.059*fleck);
			base=mix(base,base*vec3(.826,.943,1.052),verdigris);
			base*=grain+nick*.10;
			float key=dot(normal,normalize(vec3(-.62,.71,.34)));
			float glint=step(.73,key)*(.045+.064*step(.36,fleck));
			base+=vec3(.97,.855,.711)*glint*(kind==58.?.54:1.);
			base*=.81+.152*step(-.17,key)+.108*step(.39,key);
		}else if(kind==59.){
			base*=.767+.259*coarse+.128*fleck-.18*step(.943,fleck);
		}else if(kind==60.){
			float bark=weathering(vec2(p.x*22.,p.y*3.1));
			base*=.61+.393*bark+.204*fleck+.129*coarse;
			base+=vec3(.076,.052,.045)*step(.793,fleck);
		}else{
			vec2 roof=pixeluv(UV,vec2(31.));
			float row=floor(roof.y*7.94);
			float seam=fract(roof.x*5.91+row*.50);
			float tip=fract(roof.y*7.94)+.41*abs(seam-.5);
			float pat=cell_noise(vec2(floor(roof.x*5.91+row*.5),row));
			base*=.593+.29*coarse+.182*fleck+.217*pat-.22*(1.-step(.145,seam));
			base+=vec3(.121,.111,.095)*step(.735,tip);
			base-=vec3(.113,.105,.098)*step(.984,tip);
		}
	}else if(kind>=43.){
		float k=kind-43.;
		vec2 cell=vec2(mod(k,3.),mod(floor(k/3.),2.));
		float pitch=k<3.?110.:(k==3.?56.:(k<6.?46.:(k==9.?76.:42.)));
		vec2 uv=pixeluv(UV,vec2(pitch));
		vec2 at=(cell+clamp(uv,vec2(.008),vec2(.992)))/vec2(3.,2.);
		vec2 fp=fwidth(UV)*512.;
		float lod=clamp(log2(max(max(fp.x,fp.y)*.72,374./pitch)),1.5,4.);
		vec4 paint=k<6.?textureLod(winter_brush,at,lod):textureLod(stores,at,lod);
		if(paint.a<(k<3.?.384:.484)){discard;}
		vec3 dye=paint.rgb;
		float value=dot(dye,vec3(.22,.67,.11));
		dye=mix(vec3(value),dye,k<6.?.82:.73);
		base*=dye*vec3(.97,1.,1.038);
		if(k<6.){base+=vec3(.01,.021,.035);}
	}else if(kind==40.){
		// Hooves, shallow ruts and broken shale. Every mark lives on the
		// ground in metres so the snow keeps the same pixel pitch on bends.
		vec2 p=marks.xz;
		float sides=2.*abs(UV.x-.5);
		float chips=weathering(p*11.1);
		float loose=weathering(p*2.6);
		float worn=weathering(p*.86);
		float edge=sides+.37*(loose-.5)+.33*(chips-.5)+.185*(worn-.5);
		if(edge>1.){discard;}
		float ruts=(1.-smoothstep(.13,.24,abs(sides-.436)+.116*(loose-.5)));
		float coat=smoothstep(.24,.96,edge+.23*loose-.105*chips);
		vec3 shale=pavement(p/2.04,8.,vec2(33.));
		vec3 cobble=pavement(p/1.71,2.,vec2(35.));
		vec3 rock=mix(vec3(.276,.304,.339)+shale*.29,cobble*.57+.103,.36);
		rock+=.145*(loose-.2)+.086*(worn-.5)-ruts*.067;
		vec3 snow=vec3(.64,.71,.794)*(.83+.137*loose+.091*chips);
		base*=mix(rock,snow,clamp(coat+smoothstep(.61,.748,chips)*.269,.0,1.));
	}else if(kind==41.){
		vec2 p=marks.xy+marks.zy*vec2(.69,.0);
		// Broken sediment bands, little ice shelves and recesses in the rock.
		float coarse=weathering(p*1.71);
		float frost=coarse+weathering(p*6.57)*.188;
		float flakes=weathering(p*vec2(5.9,13.1));
		float seam=fract(p.y*2.68+coarse*.63+flakes*.113);
		float bands=smoothstep(.025,.139,seam)*.19+.84;
		vec3 stone=pavement(p/1.81,8.,vec2(34.));
		vec3 basalt=(stone*.64+vec3(.061,.072,.111))*bands*(.728+.47*flakes);
		float ledge=smoothstep(.843,.958,seam)*smoothstep(.412,.69,flakes);
		float coating=smoothstep(.59,.83,frost)*clamp(normal.y+.13,.13,.89)+ledge*.43;
		base*=mix(basalt,vec3(.533,.621,.749),clamp(coating,.0,.94));
	}else if(kind==42.){
		float veins=weathering(marks.xz*3.61+marks.yy);
		float glint=smoothstep(.94,.999,abs(sin(marks.y*2.3+marks.x*3.1+veins*.48)));
		base*=vec3(.386,.661,.826)*(.83+.234*veins)+vec3(.198,.203,.22)*glint;
		lit+=.083;
	}else if(kind>=36.){
		vec2 cell=vec2(mod(kind,2.),floor((kind-36.)/2.));
		vec2 at=(cell+.01+.98*pixeluv(UV,vec2(77.,83.)))*.5;
		vec4 cut=textureLod(details,at,2.31);
		if(cut.a<.50){discard;}
		base*=cut.rgb;
		lit=.24;
	}else if(kind>=32.){
		vec2 cell=vec2(mod(kind,2.),floor((kind-32.)/2.));
		vec2 coords=pixeluv(UV,vec2(88.,101.));
		vec2 at=(cell+.012+.976*coords)*.5;
		vec4 leaves=textureLod(pines,at,1.96);
		if(leaves.a<.52){discard;}
		base*=leaves.rgb;
		base=mix(base,vec3(dot(base,vec3(.23,.68,.09))),.30);
	}else if(kind>=0.){
		float res=41.;
		if(kind==0.||kind==1.){res=39.;}
		if(kind==3.){res=47.;}
		if(kind==10. || kind==11. || kind==14. || kind==12. || kind==23.){res=32.;}
		if(kind==2. || kind==4. || kind==5. || kind==8.){res=37.;}
		if(kind==26. || kind==24. || kind==25. || kind==13.){res=55.;}
		if(kind==7. || kind==21. || kind==22.){res=23.;}
		vec3 tile=pavement(UV,kind,vec2(res));
		base*=tile;
		if(kind==10. || kind==13. || (kind>=24. && kind<=26.)){
			float glow=max(max(tile.r,tile.b),tile.g);
			lit=max(lit,smoothstep(.57,.89,glow)*.92);
		}
		if((kind==0. || kind==1.) && abs(normal.y)>.8){base=mix(base,vec3(.78,.872,.97),.245);}
		if(kind==2.){
			float frost=smoothstep(.40,.91,weathering(marks.xz*1.2)+.23*weathering(marks.xz*5.2));
			base=mix(base,vec3(.66,.745,.84),.135+.37*frost);
		}
		if(kind==3.){
			float drifts=weathering(marks.xz*1.39);
			float grains=weathering(marks.xz*vec2(4.7,8.3)+marks.yy*3.);
			float ice=smoothstep(.51,.79,grains*.54+drifts*.56);
			base=mix(base,vec3(.79,.86,.97),.39)*(.823+.147*drifts+.087*ice);
		}
		if(kind==6.){base*=vec3(.93,.961,.926);}
		if(kind==0. || kind==1. || kind==7. || kind==20. || kind==21.){
			float grain=weathering((marks.xy+marks.zy*vec2(.62,.04))*2.24);
			base*=.903+.191*grain;
		}
		if((kind==4. || kind==5.) && normal.y>.33){
			float slate=weathering(marks.xz*1.38+marks.y);
			float bank=pow(smoothstep(.24,.77,slate),1.43);
			float speck=weathering(marks.xz*8.+marks.yy*5.);
			float snow_cap=smoothstep(.55,.77,slate*.71+speck*.29);
			base=mix(base,vec3(.59,.72,.86),clamp(bank*(kind==5.?.396:.226)+snow_cap*.24,0.,.71));
		}
	}
	// The same small family of shadow, middle and light colours ties scenery to sprites.
	float lume=dot(base,vec3(.24,.64,.12));
	base=mix(vec3(lume),base,.77);
	base=floor(base*25.+.5)/25.;
	if(kind==2.){base=base*.676+vec3(.084,.092,.108);}
	if(kind==3. || kind==5.){base=base*.755;}
	if(kind==0. || kind==1.){base=base*.891+vec3(.053,.055,.067);}
	if(kind==16.){base=mix(base,vec3(lume),.325);base+=vec3(.104,.116,.112);}
	if(kind==18.){base=vec3(.108,.104,.223)+base*.727;}
	float nkey=max(0.,dot(normal,normalize(vec3(-.39,.74,.53))));
	float sky=max(0.,normal.y);
	float facing=pow(1.-max(.0,dot(normal,toward)),3.);
	vec3 lamp=vec3(.0);
	float t=clock;
	for(int i=0;i<40;i++){
		if(i>=count){break;}
		vec3 ray=pos_lut[i].xyz-space;
		float dd=max(.00001,dot(ray,ray));
		float fade=1.-dd*pos_lut[i].w;
		if(fade>.0){
			float diffuse=.35+.65*max(.0,dot(normal,ray*inversesqrt(dd)));
			float flutter=.975+.016*sin(t*4.5+float(i))+.009*sin(t*8.9+float(i)*23.);
			lamp+=rgb_lut[i].rgb*(flutter*fade*fade*rgb_lut[i].w*diffuse/(.58+dd*.4));
		}
	}
	float hero_d=length(hero-space);
	vec3 illumination;
	if(!interior){
		illumination=(vec3(.28,.36,.506)+vec3(.142,.161,.179)*sky+vec3(.165,.206,.206)*nkey)*sky_power;
		illumination+=vec3(.218,.224,.226)*(1.-smoothstep(.5,4.7,hero_d));
	}else{
		illumination=vec3(.366,.335,.326)+vec3(.107,.075,.057)*nkey+vec3(.036,.025,.02)*sky;
		illumination+=vec3(.366,.318,.288)*(1.-smoothstep(.47,3.2,hero_d));
		if(kind==16. || kind==18.){illumination+=vec3(.194,.179,.203);}
	}
	vec3 result=base*illumination+(base*.649+.066)*lamp*(interior?.721:.727);
	if(kind>=64.){
		// Protect the ink in incised lines from direct light and avoid
		// bleaching a nearby bell, iron lantern or timber trestle white.
		vec3 spill=lamp/(1.+lamp*.63);
		vec3 daylight=illumination*(interior?1.035:1.103)+vec3(.04,.034,.023);
		result=base*daylight+(base*.572+.011)*spill*.596;
	}
	if(kind>=57. && kind<=61.){
		vec3 bounce=lamp/(1.+lamp*.52);
		result=base*(illumination+vec3(.036,.028,.029))+(base*.693+.021)*bounce*.746;
	}
	if(kind==6.){
		// Limewash takes a cool pool of moonlight but holds its texture
		// where the front door and the little bell share overlapping light.
		result=base*illumination+(base*.49+.039)*(lamp/(1.+.731*lamp))*.667;
	}
	if(!interior && (kind==1. || kind==13.)){
		result+=vec3(.014,.034,.057)*max(0.,normal.z);
	}
	if(interior && kind==28.){result+=vec3(.093,.018,.031)*.86;}
	if(!interior && kind==6.){result+=vec3(.019,.033,.014);}
	if(!interior && kind==7. && normal.z>.43){result+=vec3(.027,.023,.018);}
	result+=vec3(.03,.04,.06)*facing;
	if(kind==7. || kind==22. || kind==21.){result=result*vec3(.886,.908,.946)+vec3(.033,.026,.033);}
	if(kind==6.){result+=vec3(.028,.061,.034);}
	if(kind==10.){base=mix(base,vec3(lume*1.09,lume*1.03,lume*.85),.48);}
	result=mix(result,base*1.19,min(1.,lit));
	vec3 high=max(result-.60,vec3(.0));
	result=min(result,vec3(.60))+high/(1.+high*1.34);
	float shade=clamp(lit,0.,1.);
	if(lit>.85){result=mix(result,clamp(base*1.27,0.,1.),.65);}
	if(!interior){
		float silver=dot(result,vec3(.229,.644,.127));
		result=mix(vec3(silver),result,.75);
	}else{
		float brown=dot(result,vec3(.271,.618,.111));
		result=mix(vec3(brown),result,.82);
	}
	float distance_fog=smoothstep(35.,58.,-VERTEX.z);
	if(!interior)result=mix(result,vec3(.195,.285,.488),distance_fog*.79);
	else result=mix(result,vec3(.087,.038,.025),distance_fog*.74);
	ALBEDO=result*(1.-shade);
	EMISSION=result*(.65+.35*shade);
}
void light(){ DIFFUSE_LIGHT+=vec3(.35)*ATTENUATION; }
