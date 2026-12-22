shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Continuous planet surface. COLOR carries the blended biome color and river wetness in alpha.
// UV holds (cell, neighbor across this wedge's edge); UV2.x is 1 at a cell center, 0 on its edge.
uniform float season;
uniform float night;
uniform float grid=.35;
uniform float reveal=0.;
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
uniform sampler2D wood_tex : filter_nearest;
uniform sampler2D flags_tex : filter_nearest;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D ground : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D ground_n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 owners[8];
varying vec3 place;
varying vec3 up_v;
varying vec3 mn;
varying float edge;
varying float warmth;
varying vec2 vent_xy;
varying flat float volcanic;
varying vec4 facies;
uniform float detail_level=2.;
uniform float cloud_cover=.4;
uniform float damp=0.;

uniform bool alien=false;
varying flat ivec2 cells;
float hash3(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);vec2 b=vec2(0.,1.);return mix(mix(mix(hash3(a),hash3(a+b.yxx),f.x),mix(hash3(a+b.xyx),hash3(a+b.yyx),f.x),f.y),mix(mix(hash3(a+b.xxy),hash3(a+b.yxy),f.x),mix(hash3(a+b.xyy),hash3(a+b.yyy),f.x),f.y),f.z);}
vec3 tri(vec3 p,vec3 n){vec3 w=pow(abs(n),vec3(4.));w/=w.x+w.y+w.z;return texture(brush,p.yz).rgb*w.x+texture(brush,p.xz).rgb*w.y+texture(brush,p.xy).rgb*w.z;}
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec4 trig(sampler2D t,vec3 p,vec3 w){return texture(t,p.yz)*w.x+texture(t,p.xz)*w.y+texture(t,p.xy)*w.z;}
// Detail normal from a packed normal map: xy in two channels, applied per projection plane.
vec3 trin(vec3 p,vec3 w,bool rock){
	vec4 a=texture(ground_n,p.yz),b=texture(ground_n,p.xz),c=texture(ground_n,p.xy);
	vec2 na=(rock?a.ba:a.rg)*2.-1.,nb=(rock?b.ba:b.rg)*2.-1.,nc=(rock?c.ba:c.rg)*2.-1.;
	return vec3(0.,na.x,na.y)*w.x+vec3(nb.x,0.,nb.y)*w.y+vec3(nc.x,nc.y,0.)*w.z;
}
vec4 cell_data(sampler2D tex,int id){return texelFetch(tex,ivec2(id%64,id/64),0);}
void vertex(){
	place=VERTEX;
	up_v=normalize((MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz);
	mn=NORMAL;
	edge=UV2.x;
	volcanic=step(2.,UV2.y);
	warmth=UV2.y-volcanic*3.;
	vent_xy=(UV-floor(UV+vec2(.5)))*2.;
	facies=CUSTOM0;
	cells=ivec2(int(UV.x+.5),int(UV.y+.5));
	// Unexplored land lies flat under the level cloud deck.
	if(reveal<.5 && texelFetch(state,ivec2(cells.x%64,cells.x/64),0).r<.5)VERTEX=normalize(VERTEX)*10.02;
}
void fragment(){
	float puddle=0.;
	vec3 dir=normalize(place);
	vec3 nm=normalize(mn);
	// Carved rock (natural arches, UV2.x 2) keeps its true normals, overhangs and undersides included.
	float carved=step(1.5,edge);
	if(dot(nm,dir)<0. && carved<.5)nm=-nm;
	vec3 outward=carved>.5?nm:dir;
	float alt=length(place)-10.;
	// Heights are drawn compressed; color by the geological altitude so snow and treelines hold.
	if(alt>.025)alt=.025+(alt-.025)/(.92-.6*(alt-.025));
	vec3 face=normalize(cross(dFdx(place),dFdy(place)));
	if(dot(face,outward)<0.)face=-face;
	nm=normalize(mix(nm,face,.16*smoothstep(.18,.54,alt)));
	// Preserve some planar rock facets without breaking smooth lowland lighting.
	vec3 facet=normalize(cross(dFdx(place),dFdy(place)));
	if(dot(facet,outward)<0.)facet=-facet;
	float steep_face=1.-clamp(dot(facet,dir),0.,1.);
	nm=normalize(mix(nm,facet,.2*smoothstep(.11,.62,steep_face)));
	float slope=1.-clamp(dot(nm,dir),0.,1.);
	vec3 tw=pow(abs(nm),vec3(4.));tw/=tw.x+tw.y+tw.z;
	float near_d=1.-smoothstep(5.,16.,length(VERTEX));
	vec4 gd=trig(ground,place*1.5,tw)*.55+trig(ground,place*.45,tw)*.45;
	float rocky=smoothstep(.2,.4,slope)+smoothstep(.3,.5,alt)*.5;
	vec3 bump=vec3(0.);
	if(detail_level>0. && near_d>.05)bump=mix(trin(place*1.1,tw,false)*.6,trin(place*1.5,tw,true),clamp(rocky,0.,1.));
	if(alt>0.)nm=normalize(nm+bump*(.055+.125*near_d)*(1.-.75*smoothstep(.7,.88,alt)));
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(nm,0.)).xyz);
	float lat=abs(dir.y);
	float grain=hash(floor(place*38.));
	vec3 col=COLOR.rgb*(.97+.04*grain);
	float lava=0.;
	float winter=(-sin(season)*sign(place.y));
	if(alt<0. && !alien){
		float depth=-alt;
		vec3 shelf=mix(vec3(.82,.76,.56),col,.35);
		col=mix(shelf,vec3(.13,.24,.36),smoothstep(.02,.22,depth));
		col=mix(col,vec3(.05,.09,.18),smoothstep(.25,.5,depth));
	}else{
		float dry=smoothstep(.26,.96,facies.x);
		// Permanent ice only on true ice caps; tundra (mid values) gets its own living palette.
		float ice=smoothstep(.7,.96,facies.y);
		float tund=smoothstep(.38,.5,facies.y)*(1.-smoothstep(.66,.84,facies.y));
		float rain=facies.z;
		float basalt=facies.w;
		vec3 ink=tri(place*.53,nm);
		float f1=vnoise(place*3.2);
		float f2=vnoise(place*12.7+2.);
		float f3=mix(ink.r,gd.g,.5);
		float relief=gd.g-.5;
		float grit=gd.r-.5;
		float grass=clamp((col.g-col.b)*3.,0.,1.);
		float meadow=(1.-dry)*(1.-ice)*(1.-basalt)*grass;
		float ochre=smoothstep(.32,.88,f1*.6+f2*.32+gd.r*.24);
		col=mix(col,col*vec3(1.2,1.05,.84)+vec3(.05,.025,.012),meadow*ochre*(1.-.62*rain));
		col*=.85+.20*f1+.10*f2+mix(grit,gd.b-.5,dry)*.34;
		col=mix(col,vec3(.86,.68,.44)*(.72+.44*gd.b+.16*f2),dry*.69);
		// Desert floor: wind ripples on open sand, darker gravel pavement and pale pans.
		float ripples=sin(dot(place,vec3(97.,31.,57.))+f1*7.+f2*3.)*.5+.5;
		col*=1.+dry*(1.-smoothstep(.1,.3,slope))*((ripples-.5)*.1*near_d+(smoothstep(.6,.8,f1)-.5)*.12);
		col=mix(col,vec3(.55,.42,.3)*(.8+.4*gd.r),dry*smoothstep(.7,.85,vnoise(place*4.1+7.))*.35);
		// Interleaved patches of upland heather, sunlit grass and wetter hollows.
		float pasture=meadow*(1.-smoothstep(.10,.30,slope))*(1.-smoothstep(.24,.55,alt));
		float stems=smoothstep(.31,.73,f2*.52+gd.r*.34+ink.r*.23);
		col=mix(col,col*vec3(.66,.84,.84),pasture*(1.-stems));
		col=mix(col,col*vec3(1.16,1.08,.88),pasture*stems);
		if(near_d>.01 && detail_level>=1.){
			float flecks=hash(floor(place*174.));
			float field=smoothstep(.57,.76,.63*f2+.25*gd.g+.17*ink.r);
			vec3 bloom=mix(vec3(.92,.31,.56),vec3(.99,.78,.28),smoothstep(.47,.58,f1));
			col=mix(col,bloom,field*pasture*near_d*smoothstep(.82,.99,flecks)*.74);
		}
		float range_lat=smoothstep(.06,.53,lat);
		float spring=max(0.,cos(season)*sign(place.y))*range_lat;
		float arid=max(0.,-winter)*range_lat*(1.-rain);
		// Seasonal palettes. Temperate grass runs fresh green in spring, deep green in summer
		// (sun-cured gold where dry), russet and straw in autumn, tawny in winter. Tropical
		// grass follows the rains instead: green-gold in the wet months, straw in the dry.
		float hemi=sign(place.y);
		float ph=season+(hemi<0.?PI:0.);
		vec4 sw=vec4(max(0.,cos(ph)),max(0.,cos(ph-PI*.5)),max(0.,cos(ph-PI)),max(0.,cos(ph-PI*1.5)));
		sw*=sw;
		sw/=max(.001,sw.x+sw.y+sw.z+sw.w);
		float tempr=smoothstep(.2,.48,lat);
		vec3 spring_c=vec3(.42,.57,.24);
		vec3 summer_c=mix(vec3(.34,.47,.2),vec3(.68,.6,.31),smoothstep(.15,.6,dry+(.4-rain)*.5));
		vec3 autumn_c=mix(vec3(.62,.5,.27),vec3(.56,.36,.2),smoothstep(.45,.75,f1));
		vec3 winter_c=vec3(.47,.42,.32);
		vec3 temperate=spring_c*sw.x+summer_c*sw.y+autumn_c*sw.z+winter_c*sw.w;
		float wet_m=sin(season)*hemi;
		vec3 tropic=mix(vec3(.74,.62,.34),vec3(.47,.53,.23),smoothstep(-.6,.6,wet_m)*(.5+.5*rain)+rain*.35);
		vec3 grass_pal=mix(tropic,temperate,tempr);
		grass_pal*=mix(vec3(.93,1.03,.97),vec3(1.07,.98,.9),smoothstep(.3,.75,f1));
		grass_pal*=.84+.3*gd.b+(f2-.5)*.18;
		col=mix(col,grass_pal,meadow*(.72-.2*rain)*(1.-smoothstep(.3,.6,slope)));
		// The same seasonal shift, gentler, on forest floors, taiga moss and scrub.
		col=mix(col,col*grass_pal/max(.12,dot(grass_pal,vec3(.333)))*.42,(1.-meadow)*(1.-dry)*(1.-ice)*(1.-basalt)*.22*tempr);
		// Broad, slow variation so plains never read as one flat swatch: drifts of sage,
		// olive and straw, patches of bare earth on gentle ground and moss in hollows.
		float macro=vnoise(place*.38+3.7)*.6+vnoise(place*1.1-1.3)*.4;
		col*=mix(vec3(.9,.95,.86),vec3(1.07,1.02,.92),macro);
		float soil=smoothstep(.66,.8,vnoise(place*6.3+9.)*.7+gd.r*.3)*(1.-smoothstep(.12,.3,slope))*meadow*(1.-rain*.7);
		col=mix(col,vec3(.43,.34,.24)*(.8+.4*gd.b),soil*.55*(1.-ice));
		// Forest floor: under woodland the ground darkens and turns mossy in uneven pools of shade,
		// so canopies sit in their own shadow instead of on a bright lawn.
		float wood_own=texelFetch(wood_tex,ivec2(cells.x%64,cells.x/64),0).r;
		float wood_nb=texelFetch(wood_tex,ivec2(cells.y%64,cells.y/64),0).r;
		float woods=mix(wood_own,wood_nb,.5*(1.-smoothstep(.0,.55,edge)));
		float pools=smoothstep(.3,.75,vnoise(place*9.5)*.6+vnoise(place*27.)*.4);
		col=mix(col,col*vec3(.6,.68,.55),woods*(.35+.45*pools)*(1.-smoothstep(.25,.6,slope)));
		// Living ground state, blended across the shared edge like the woods above.
		vec4 fl_own=texelFetch(flags_tex,ivec2(cells.x%64,cells.x/64),0);
		vec4 fl_nb=texelFetch(flags_tex,ivec2(cells.y%64,cells.y/64),0);
		vec4 fl=mix(fl_own,fl_nb,.5*(1.-smoothstep(.0,.55,edge)));
		float wet_own=1.-texelFetch(wood_tex,ivec2(cells.x%64,cells.x/64),0).a;
		float wet_nb=1.-texelFetch(wood_tex,ivec2(cells.y%64,cells.y/64),0).a;
		float marsh=mix(wet_own,wet_nb,.5*(1.-smoothstep(.0,.55,edge)));
		float pool=smoothstep(.56,.68,vnoise(place*8.3)*.6+vnoise(place*23.)*.4+.1*COLOR.a);
		// Wetlands: dark peaty ground, sedge greens and scattered standing water with sky in it.
		col=mix(col,col*vec3(.78,.86,.76),marsh*.5);
		col=mix(col,mix(vec3(.12,.19,.2),vec3(.42,.52,.58),.35+.3*f2),marsh*pool*.85*(1.-smoothstep(.12,.3,slope)));
		puddle=marsh*pool*(1.-smoothstep(.12,.3,slope));
		// Floodplains: lush green meadows along the river; in a flood, muddy sheets of water.
		col=mix(col,vec3(.31,.47,.2)*(.85+.3*gd.g),fl.r*(.3+.45*clamp(COLOR.a*3.,0.,1.))*(1.-dry)*(1.-sw.w*.6));
		float sheet=fl.g*smoothstep(.25,.55,vnoise(place*6.)*.6+.4*fl.r+.3*clamp(COLOR.a*3.,0.,1.));
		col=mix(col,mix(vec3(.36,.32,.22),vec3(.3,.38,.4),f2),sheet*.9);
		puddle=max(puddle,sheet);
		// Wildfire scars: black ash and charcoal fading back to green in stages; volcanic ash grey.
		col=mix(col,vec3(.08,.075,.07)+vec3(.06)*f2,fl.b*.82*(1.-smoothstep(.4,.7,slope)));
		col=mix(col,col*vec3(.75,.85,.6),(1.-fl.b)*step(.01,fl.b)*.3);
		col=mix(col,vec3(.4,.39,.37)*(.8+.3*gd.b),fl.a*.78);
		// Leaf litter under temperate woods in autumn.
		col=mix(col,vec3(.52,.35,.19)*(.8+.4*gd.b),woods*sw.z*tempr*.4*(1.-rain*.5));
		// Fine grain close to the camera: a third, tighter texture octave.
		if(near_d>.05){
			vec4 gd2=trig(ground,place*4.7,tw);
			col*=mix(1.,.9+.2*gd2.g,near_d*.8);
		}
		float beach=(1.-smoothstep(.002,.034,alt+relief*.016))*(1.-smoothstep(.06,.28,slope));
		// River beds and their damp banks stay green, not beach sand.
		beach*=1.-smoothstep(.005,.03,COLOR.a);
		if(!alien)col=mix(col,vec3(.86,.76,.57)*(.74+.48*gd.b),beach*(1.-ice)*.9);
		if(tund>.01 && !alien){
			// Tundra in the warm months: a mosaic of moss and sedge in summer that turns
			// crimson, orange and gold in autumn, cream lichen patches, and yellow-green
			// willow scrub along wet ground. Scree and snow are handled below.
			float hemi=sign(place.y);
			float summer=max(0.,sin(season)*hemi);
			float fall_t=clamp(max(0.,-cos(season)*hemi)*1.3,0.,1.);
			float m1=vnoise(place*7.3+1.7);
			float m2=vnoise(place*19.+4.);
			float m3=vnoise(place*2.6-3.);
			vec3 moss=mix(vec3(.42,.45,.24),vec3(.6,.58,.32),m2);
			// Autumn colour comes in patches, not a sheet: crimson bearberry, orange dwarf birch
			// and golden sedge scattered through brown-olive moss.
			vec3 red=mix(vec3(.52,.2,.12),vec3(.68,.38,.16),smoothstep(.3,.7,m1));
			red=mix(red,vec3(.74,.6,.3),smoothstep(.55,.8,m2));
			float patches=smoothstep(.35,.65,m1*.6+m3*.4);
			vec3 tc=mix(moss,red,clamp(max(fall_t,.45*(1.-summer)+.2),0.,1.)*(.5+.5*patches));
			tc=mix(tc,vec3(.82,.79,.64),smoothstep(.66,.84,m2*.55+m3*.45)*.75);
			tc=mix(tc,vec3(.6,.64,.24),clamp(COLOR.a*1.5,0.,1.)*.8);
			tc*=.86+.28*gd.b;
			col=mix(col,tc,tund*.95);
		}
		// Monsoon forest floor: green under the rains, golden leaf litter in the dry months.
		float mon=1.-texelFetch(wood_tex,ivec2(cells.x%64,cells.x/64),0).a;
		if(mon>.5){
			float wetm=sin(season)*sign(place.y);
			float dryness=smoothstep(-.1,.7,-wetm);
			col=mix(col,col*vec3(.82,1.12,.78),(1.-dryness)*.45);
			col=mix(col,vec3(.62,.47,.25)*(.8+.4*gd.b),dryness*.5*(1.-smoothstep(.3,.6,slope)));
		}
		float mask=slope+relief*.11+(f2-.5)*.085;
		float strata=sin(alt*104.+f1*3.+relief*3.+f2*1.6)*.5+.5;
		vec3 stone=mix(vec3(.3,.3,.32),vec3(.66,.6,.52),clamp(.63*f1+.39*f3+.15*strata,0.,1.));
		vec3 sandstone=mix(vec3(.56,.26,.15),vec3(.91,.63,.38),strata*.46+f2*.54);
		stone=mix(stone,sandstone,dry);
		stone=mix(stone,vec3(.36,.38,.36)*(.65+.6*f1),rain*.7);
		stone=mix(stone,vec3(.18,.31,.44)+vec3(.26,.32,.34)*f2,ice);
		float cracks=smoothstep(.26,.45,-relief)*ice;
		float beds=sin(alt*255.+f1*4.+4.3*relief+2.*grit);
		float fissures=smoothstep(.73,.95,abs(beds))*(1.-smoothstep(.32,.66,gd.r));
		stone*=1.-.35*cracks-.24*fissures+.12*beds;
		stone=mix(stone,stone*vec3(.72,.81,1.04),smoothstep(.05,.41,-relief));
		stone=mix(stone,vec3(.18,.17,.205)*(.66+.58*f2),basalt);
		// Treeline: moist ranges keep green, scrubby lower slopes; bare rock takes the crests.
		float treeline=.36+.22*rain-.18*dry;
		float crags=smoothstep(.13,.36,mask)+smoothstep(treeline,treeline+.38,alt+grit*.28+(f1-.5)*.14)*.84;
		crags*=1.-rain*.8*(1.-smoothstep(.14,.37,mask));
		col=mix(col,stone*(.91+.68*relief+.18*ink.g),clamp(crags+basalt*.59,0.,1.));
		if(!alien)col=mix(col,col*vec3(.52,.8,.68)+vec3(.015,.04,.02),COLOR.a*(.42+.2*dry));
		// Climate sets the snow line. Wind exposure breaks up drifts on steep faces.
		float freeze=max(0.,winter)*smoothstep(.22,.74,lat);
		// Snow line: lower overall, and winter pulls it down further on mountains even at
		// fairly low latitudes, so modest peaks and warm-biome ranges still wear caps.
		float freeze_m=max(0.,winter)*smoothstep(.08,.6,lat);
		float line=.4+warmth*.82+dry*.95+rain*.12-.73*ice-.34*freeze_m;
		float pack=alt+relief*.41+(f2-.45)*.21-.34*mask;
		float snow=max(smoothstep(line-.06,line+.045,pack),ice*.92);
		snow*=1.-.97*smoothstep(.125+.096*ice,.34+.085*ice,mask);
		float cover=freeze*(1.-smoothstep(.29,.68,warmth))*(1.-dry*.78);
		snow=max(snow,smoothstep(.26,.76,cover+relief*.31+.18*(f2-.5))*(1.-smoothstep(.17,.54,mask)));
		if(alien)snow*=ice;
		vec3 frost=mix(vec3(.53,.66,.78),vec3(.88,.87,.86),.23+.52*f2+.2*gd.a);
		col=mix(col,frost*(.85+.28*gd.a-.25*cracks),snow);
		// Glaciers: blue ice tongues filling the hollows of cold ranges, with crevasse bands.
		float cold=max(ice,tund)*smoothstep(.12,.3,alt);
		if(cold>.01 && !alien){
			float tongue=smoothstep(.5,.72,vnoise(place*5.2+vec3(alt*9.,0.,0.))*.7+(.5-relief)*.6)*smoothstep(.06,.2,mask)*(1.-smoothstep(.45,.75,mask));
			float crev=smoothstep(.82,.96,abs(sin(alt*310.+f1*9.+f2*4.)));
			vec3 glacier=mix(vec3(.62,.76,.86),vec3(.82,.9,.95),f2)*(1.-.35*crev);
			col=mix(col,glacier,tongue*cold*.85);
		}
		float rim=smoothstep(.38,.87,basalt)*(1.-smoothstep(.035,.18,abs(ink.r-.41)));
		if(volcanic>.5){
			float r=length(vent_xy);
			float angle=atan(vent_xy.y,vent_xy.x+.000001);
			float bend=angle+.08*sin(25.*r+3.*angle)+.08*(f2-.5);
			float vein=abs(sin(3.*bend+float(cells.x)*.71));
			float flow=(1.-smoothstep(.023,.115,vein))*(1.-smoothstep(.27,.49,r));
			float pool=1.-smoothstep(.072,.103,r+.016*(f2-.5));
			float ember=.76+.24*sin(58.*r-3.5*TIME+ink.g*7.);
			float activity=cell_data(state,cells.x).a;
			lava=max(pool,flow)*ember*smoothstep(.02,.64,activity);
			vec3 rock=mix(vec3(.105,.094,.113),vec3(.28,.15,.095),dry);
			rock=mix(rock,vec3(.13,.23,.19),rain*.48);
			rock=mix(rock,vec3(.72,.84,.96),ice*smoothstep(.13,.29,r));
			col=mix(col,rock*(.59+.64*f2+.39*strata),1.-smoothstep(.12,.45,r));
			col+=vec3(.62,.095,.008)*activity*rim*(1.-smoothstep(.11,.25,r));
			col=mix(col,vec3(1.,.26,.015),lava);
		}
		col*=1.-.18*damp;
	}
	float shade=vnoise(place*.87+vec3(TIME*.018,0.,0.));
	col*=1.-.24*cloud_cover*smoothstep(.33,.69,shade);
	// Thin atmospheric perspective toward the limb of the globe.
	float air=pow(1.-clamp(dot(-normalize(VERTEX),up_v),0.,1.),3.);
	col=mix(col,vec3(.50,.63,.77),.1*air*(1.-night));
	vec4 st=cell_data(state,cells.x);
	vec4 lens=cell_data(lens_tex,cells.x);
	col=mix(col,lens.rgb,lens.a*.62);
	int own=int(st.b*255.+.5);
	int other=int(cell_data(state,cells.y).b*255.+.5);
	float far=1.-smoothstep(9.,24.,length(VERTEX));
	col=mix(col,vec3(.95,.88,.66),grid*far*.82*(1.-smoothstep(.002,.014+min(.045,fwidth(edge)),edge)));
	if(own>0){
		vec3 civ=owners[min(own-1,7)].rgb;
		col=mix(col,civ,.07);
		if(other!=own)col=mix(col,civ,(1.-smoothstep(.004,.053,edge))*.65);
	}
	float visibility=(reveal<.5 && st.g<.5)?0.:1.;
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	if(alt>=0.){
		float luma=dot(col,vec3(.3,.59,.11));
		// From orbit the planet reads as one image: calmer, slightly cooler color.
		float orbit=smoothstep(7.,22.,length(VERTEX));
		col=mix(vec3(luma),col,.84-.16*orbit)*mix(vec3(1.),vec3(.95,.98,1.03),orbit);
	}
	// Cavity shading (web-safe ambient occlusion): darken concave hollows and creases,
	// catch a little light on convex crests, from the surface's screen-space curvature.
	if(alt>-.01 && detail_level>0.){
		vec3 dpx=dFdx(place),dpy=dFdy(place);
		vec3 n0=normalize(mn);
		float kx=dot(dFdx(n0),dpx)/max(1e-7,dot(dpx,dpx));
		float ky=dot(dFdy(n0),dpy)/max(1e-7,dot(dpy,dpy));
		float k=clamp(kx+ky,-60.,60.);
		col*=1.-.24*smoothstep(3.,30.,-k)+.06*smoothstep(3.,30.,k);
	}
	ALBEDO=col*.88;
	ROUGHNESS=.92-damp*.32;
	float wired=own>0?owners[min(own-1,7)].a:0.;
	float speck=hash(floor(place*(60.+wired*50.)));
	float lights=(1.-volcanic)*st.a*night*step(.81-st.a*.24-wired*.12,speck)*smoothstep(.03,.65,edge)*smoothstep(3.,9.,length(VERTEX));
	lights*=.75+.25*sin(TIME*(1.3+speck*2.)+speck*40.)*(1.-wired);
	EMISSION=mix(vec3(1.,.6,.26),vec3(1.,.88,.66),wired)*lights*(1.5+wired*.6);
	EMISSION+=vec3(.05,.07,.09)*puddle*(1.-night);
	if(reveal>.5 || st.r>.5)EMISSION+=vec3(1.95,.29+.38*lava,.024)*lava*(1.-lens.a*.75);
}
