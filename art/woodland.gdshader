shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float leafy=1.;
uniform float foreign=0.;
uniform vec3 glow_tone : source_color=vec3(.3,.9,.8);
varying float wood_part;
global uniform sampler3D lattice : repeat_enable, filter_linear;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
// Leaves drawn by tools/foliage.py, cut out where a corner carries a place in UV2.
uniform sampler2D leaves : filter_linear_mipmap, hint_default_white;
// What grows under another star keeps the detail of what grows here and takes another build. `form` picks it: caps on
// stalks, twisted columns, strings of beads, weeping crowns, plumes and flat fans. Stone and dead wood stand as spires.
vec3 strange(vec3 v,float form,float s){
	float r=length(v.xz);
	if(leafy<.5){
		float turn=floor(atan(v.z,v.x)*1.6)*.9+s*6.;
		v.y*=1.35+.9*fract(sin(turn*12.99)*437.5);
		v.xz*=mix(1.,.45,smoothstep(.0,.9,v.y));
		v.xz+=vec2(cos(s*40.),sin(s*40.))*v.y*.3;
		return v;
	}
	// Low growth takes the same shapes at its own size.
	if(form<1.){
		float up=smoothstep(.32,.62,v.y);
		v.xz*=mix(.62,1.75-.35*s,up);
		v.y=mix(v.y*1.25,.78+(v.y-.5)*.34-r*r*.32,up);
	}else if(form<2.){
		float a=v.y*3.4;
		v.xz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*(v.xz*vec2(1.25,.55));
		v.xz+=.16*vec2(sin(v.y*5.+s*6.),cos(v.y*5.+s*6.))*smoothstep(.05,.5,v.y);
		v.y*=1.25;
	}else if(form<3.){
		v.y*=1.5;
		v.xz*=.32+1.05*pow(abs(sin(v.y*5.6+.4)),.7);
	}else if(form<4.){
		v.y=v.y*1.55-1.25*pow(r,1.35)*smoothstep(.2,.7,v.y);
		v.xz*=1.3;
	}else if(form<5.){
		v.y*=1.85;
		v.xz*=mix(.42,1.55,smoothstep(1.05,1.9,v.y));
	}else{
		float a=s*6.283;
		vec2 d=vec2(cos(a),sin(a));
		float along=dot(v.xz,d);
		float across=dot(v.xz,vec2(-d.y,d.x));
		v.xz=d*along*1.75+vec2(-d.y,d.x)*across*.22;
		v.y*=1.3+.25*sin(along*9.);
	}
	return v;
}
uniform float autumn;
uniform float frost;
uniform float breeze=1.;
uniform float deciduous;
uniform float graze;
uniform float bird;
uniform float pole;
uniform float season;
uniform sampler2D site_tex : filter_nearest;
uniform sampler2D wood_tex : filter_nearest;
uniform sampler2D life_tex : filter_nearest, hint_default_white;
varying float worn;
uniform sampler2D flags_tex : filter_nearest;
varying float snow;
varying vec3 ground;
varying float trop;
varying float seasonal;
varying float site_w;
varying flat int site_id;
varying float wood_lat;
varying vec3 local_pos;
uniform float night;
varying float tip;
varying float seed;
varying float visibility;
uniform float brightness=1.;
void vertex(){
	// Per-instance variation must stay fixed as the globe rotates.
	// Instance data: r = tropical flag, seed and high cell bits; g = remembered (dimmed);
	// b = low cell bits; a = how far below the snow line this spot sits. The snow test is the
	// one the terrain uses, so snow on boughs starts exactly where it starts on the ground.
	float r=INSTANCE_CUSTOM.r+.5;
	trop=mod(floor(r/2.),2.);
	seed=mod(floor(r/4.),16.)/15.;
	int id=int(INSTANCE_CUSTOM.b+.5)+2048*int(floor(r/64.));
	site_id=id;
	vec4 site=texelFetch(site_tex,ivec2(id%64,id/64),0);
	vec4 wood=texelFetch(wood_tex,ivec2(id%64,id/64),0);
	ground=site.rgb;
	float cover=site.a;
	visibility=brightness*(1.-INSTANCE_CUSTOM.g);
	wood_part=1.-smoothstep(.0,.03,COLOR.g-COLOR.r);
	if(foreign>.5&&bird<.5&&graze<.5&&UV.x<30.&&INSTANCE_CUSTOM!=vec4(0.)){
		// One build to each kind of country and each height of plant, the same all over that world.
		float kind=fract(dot(site.rgb,vec3(7.13,11.7,5.31))+float(int(foreign))*.37+(leafy<.5?0.:deciduous*.29));
		VERTEX=strange(VERTEX,floor(fract(kind+.21*floor(seed*2.99))*6.),seed);
	}
	// Where nature fails, plants, birds and small creatures grow fewer, and what stands turns dull and brown.
	float life=INSTANCE_CUSTOM==vec4(0.)?1.:texelFetch(life_tex,ivec2(id%64,id/64),0).r;
	worn=1.-smoothstep(.2,.86,life);
	float draw_=fract(sin(INSTANCE_CUSTOM.a*917.3+seed*37.1+float(id)*1.7)*4375.85);
	if((leafy>.5||bird>.5||UV.x>70.)&&draw_>mix(.16,1.01,smoothstep(.08,.8,life)))VERTEX=vec3(0.);
	else if(UV.x>78.9){
		// A school of fish goes round and round, each at its own pace, with its tail at work.
		float a_=TIME*(.22+.20*UV.y)+seed*6.;
		VERTEX.x+=(UV.x-79.)*sin(TIME*9.+UV.y*40.);
		VERTEX.xz=mat2(vec2(cos(a_),sin(a_)),vec2(-sin(a_),cos(a_)))*VERTEX.xz;
		VERTEX.y+=.02*sin(TIME*.8+UV.y*30.);
	}else if(UV.x>77.5){
		float ph=UV.y*6.283+seed*3.;
		VERTEX.y+=step(78.2,UV.x)*abs(VERTEX.x)*1.1*sin(TIME*15.+ph*7.)*breeze;
		float way=TIME*.5+ph*3.;
		VERTEX+=vec3(.55*sin(way)+.2*sin(way*2.3+ph),.3+.14*sin(way*1.7+ph*2.),.55*cos(way*.8+ph)+.2*cos(way*1.9));
	}else if(UV.x>76.5)VERTEX.z-=UV.y*(fract(TIME*.22)-.5)/6.;
	local_pos=VERTEX;
	float lat=wood.g*2.-1.;
	wood_lat=lat;
	float winter=-sin(season)*sign(lat);
	float freeze=max(0.,winter)*smoothstep(.5,.9,abs(lat));
	float freeze_m=max(0.,winter)*smoothstep(.34,.82,abs(lat));
	snow=max(max(smoothstep(-.06,.045,-INSTANCE_CUSTOM.a+.34*freeze_m),smoothstep(.26,.76,freeze*cover)),wood.b*.92);
	// Single meshes (buildings) carry no site data.
	site_w=INSTANCE_CUSTOM==vec4(0.)?0.:1.;
	snow*=site_w*(UV.x>70.?0.:1.);
	seasonal=-cos(season)*sign(lat)*smoothstep(.22,.5,abs(lat))*(1.-trop);
	if(bird>.5){
		float flight=TIME*.61*breeze+seed*6.283;
		VERTEX.y+=.43*abs(VERTEX.x)*sin(TIME*7.4+seed*50.)*breeze;
		VERTEX+=vec3(sin(flight)*5.,cos(flight*3.)*.74,cos(flight)*4.);
	}
	tip=smoothstep(.02,1.2,VERTEX.y);
	float t=TIME*1.3+seed*6.283;
	VERTEX.x+=tip*tip*breeze*leafy*(.026*sin(t)+.013*sin(t*2.3+seed*6.));
	VERTEX.y+=graze*breeze*.02*sin(TIME*.7+seed*6.)*smoothstep(.05,.49,VERTEX.x);
	// Rounded canopy shading: bend facet normals toward a soft volume around the trunk,
	// so crowns read as clustered foliage instead of hard low-poly facets.
	vec3 crown=normalize(VERTEX*vec3(1.,.62,1.)-vec3(0.,.06,0.));
	NORMAL=normalize(mix(NORMAL,crown,.3*leafy)+vec3(0.,.25*leafy,0.));
	// Near the ground, shade like the ground: bend normals toward the terrain's up.
	NORMAL=normalize(mix(NORMAL,vec3(0.,1.,0.),(1.-smoothstep(.0,.35,VERTEX.y))*.6));
}
void fragment(){
	vec3 col=pow(max(vec3(.001),COLOR.rgb),vec3(.64));
	bool leafy_card=UV2.x>.001,twiggy=false;
	if(leafy_card){
		// In winter a broadleaf shows its twigs, card by card, where its leaves were.
		vec2 cell=floor(UV2*vec2(3.,4.));
		float wi=-sin(season)*sign(wood_lat),bare_=smoothstep(.15,.6,wi)*deciduous*(1.-trop)*smoothstep(.25,.45,abs(wood_lat))*site_w;
		vec4 cut=texture(leaves,UV2);
		if(bare_*1.15>fract(dot(floor(local_pos*5.),vec3(.37,.71,.53))+seed)&&(cell.y+cell.x*.1<.05||cell.y+cell.x*.1>1.15&&cell.y<1.5)){
			cut=textureGrad(leaves,(fract(UV2*vec2(3.,4.))+vec2(0.,3.))/vec2(3.,4.),dFdx(UV2),dFdy(UV2));twiggy=true;
		}
		// From afar the picture blurs; what is left of each leaf then counts for more, so that a wood keeps its fullness.
		vec2 far=fwidth(UV2)*vec2(768.,1024.);
		if(cut.a*(1.+.16*max(0.,log2(max(far.x,far.y))))<.45)discard;
		col*=.34+1.12*cut.r;
		if(!FRONT_FACING)NORMAL=-NORMAL;
	}
	else if(foreign<.5&&bird<.5){
		// Grain in stone, furrows in bark.
		vec3 g_=local_pos+seed*7.;
		if(leafy<.5)col*=(.6+.36*vnoise(g_*vec3(9.,17.,9.))+.44*vnoise(g_*41.));
		else col*=.74+.5*vnoise(vec3(local_pos.x*70.,local_pos.y*7.,local_pos.z*70.));
	}
	// Natural foliage: pull saturated greens toward sage and olive.
	float luma=dot(col,vec3(.3,.59,.11));
	col=mix(vec3(luma),col,.82)*vec3(.97,1.,.93);
	col=mix(col,mix(vec3(dot(col,vec3(.3,.59,.11))),vec3(.40,.31,.20),.5)*(.75+.5*luma),worn*.72*leafy);
	col*=mix(.81,1.15,seed);
	col*=mix(vec3(.86,.96,1.05),vec3(1.09,1.03,.91),seed);
	float low_=step(COLOR.a,.75);
	col*=mix(mix(.64,1.04,smoothstep(.015,.5,local_pos.y)*leafy+(1.-leafy)),1.,low_);
	col*=1.+leafy*(tip-.5)*.38*(1.-low_);
	col=mix(col,col*vec3(1.18,1.,.76),max(0.,seasonal)*deciduous*tip);
	float fall=max(0.,seasonal)*deciduous;
	// Every tree turns to a colour of its own: crimson, scarlet, burnt orange, amber, gold or lemon, and whole woods lean one way.
	float leaning=.11*float(site_id%7);
	float turn=fract(seed*4.37+leaning)*5.999;
	vec3 turned=turn<1.?vec3(.52,.05,.07):turn<2.?vec3(.80,.13,.06):turn<3.?vec3(.86,.33,.05):turn<4.?vec3(.90,.50,.08):turn<5.?vec3(.93,.68,.12):vec3(.90,.80,.24);
	// Real leaves are duller than paint: most of the pure colour is taken out and the light brought down.
	turned=mix(vec3(dot(turned,vec3(.3,.59,.11))),turned,.56)*.8;
	// A few stay green longest.
	col=mix(col,turned*mix(.8,1.12,tip),fall*smoothstep(.0,.35,tip+.15)*mix(.45,.9,step(.16,fract(seed*9.1+leaning))));
	// Acadia burns: maples in scarlet, birches in gold, oaks in copper, and the greenest of springs before it.
	float woods=texelFetch(wood_tex,ivec2(site_id%64,site_id/64),0).a;
	float blaze=step(.72,woods)*step(woods,.88)*site_w*leafy*deciduous;
	float pick=fract(seed*7.31+.13*float(site_id%5));
	vec3 flame=mix(mix(vec3(.86,.09,.05),vec3(.97,.36,.04),smoothstep(.2,.5,pick)),vec3(1.,.74,.08),smoothstep(.6,.8,pick));
	flame=mix(vec3(dot(flame,vec3(.3,.59,.11))),flame,.44)*.74;
	col=mix(col,flame*(.75+.45*tip)*visibility,blaze*smoothstep(.02,.4,max(0.,seasonal))*.62);
	col=mix(col,col*vec3(.98,1.3,.72),blaze*max(0.,-seasonal)*.7);
	// Yoshino: cloud-pink flower on bare boughs for the heart of spring, then green leaf, then russet.
	float cherry=step(.9,woods)*step(woods,.97)*site_w*leafy*deciduous;
	float phase=mod(season+(wood_lat<0.?0.:PI),6.28319)-PI;
	float bloom=cherry*smoothstep(-.8,-.35,phase)*(1.-smoothstep(.35,.8,phase));
	col=mix(col,mix(vec3(.50,.22,.15),vec3(.64,.41,.23),pick)*(.75+.45*tip)*visibility,cherry*smoothstep(.02,.4,max(0.,seasonal))*.75);
	// Stems stand in shade but are never black.
	if(!leafy_card)col*=1.+1.7*leafy*smoothstep(1.,1.25,COLOR.r/max(.001,COLOR.g));
	// Snow settles on evergreen boughs; broadleaves go bare and grey in deep winter.
	float settle=snow;
	// Deciduous trees beyond the tropics drop their leaves through winter and leaf out again
	// in spring; wildfire strips and chars a stand until it regrows; volcanic ash greys it.
	vec4 fl=texelFetch(flags_tex,ivec2(site_id%64,site_id/64),0)*site_w;
	float leafm=leafy_card?leafy:smoothstep(.0,.03,COLOR.g-COLOR.r)*leafy;
	float wint=-sin(season)*sign(wood_lat);
	float bare=smoothstep(.15,.6,wint)*deciduous*(1.-trop)*smoothstep(.25,.45,abs(wood_lat))*site_w*(1.-bloom);
	float gone=max(bare*.93,fl.b*.97);
	if(twiggy){col=vec3(.34,.28,.22)*(.75+.5*seed);leafm=0.;gone=0.;}
	if(leafm>.5 && fract(sin(dot(floor(local_pos*26.)+seed*13.,vec3(12.9898,78.233,37.719)))*43758.5453)<gone)discard;
	col=mix(col,vec3(.3,.26,.22),bare*leafm*.6);
	col=mix(col,vec3(.06,.055,.05),fl.b*.85);
	col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.9+vec3(.14),fl.a*.65);
	// Monsoon (dry deciduous) forest: lush under the rains, golden-brown and half bare
	// through the dry season.
	float mon=1.-2.*abs(texelFetch(wood_tex,ivec2(site_id%64,site_id/64),0).a-.5);
	if(mon>.5 && site_w>.5){
		float wetm=sin(season)*sign(wood_lat);
		float dryness=smoothstep(-.1,.7,-wetm);
		col=mix(col,col*vec3(.9,1.12,.82),(1.-dryness)*.35*leafy);
		col=mix(col,mix(vec3(.66,.5,.22),vec3(.52,.34,.16),seed),dryness*.75*leafy*tip);
		col=mix(col,vec3(.4,.35,.29),dryness*step(.55,seed)*.6*leafy*tip);
	}
	col=mix(col,vec3(.84,.88,.92),settle*leafy*(1.-deciduous*(1.-trop))*(.55+.4*smoothstep(.05,.6,tip+.2*seed)));
	col=mix(col,vec3(.42,.38,.33),settle*leafy*deciduous*(1.-trop)*.7*smoothstep(.2,.9,tip));
	// Rocks and dead wood take the same snow as the ground around them.
	col=mix(col,vec3(.86,.88,.9),settle*(1.-leafy)*smoothstep(.0,.3,local_pos.y+.1));
	// Spring: fresh pale green on broadleaves (no white blossom specks).
	float spring=max(0.,-seasonal)*(1.-settle);
	col=mix(col,col*vec3(1.08,1.18,.86),spring*deciduous*.6);
	float fleck=fract(sin(dot(floor(local_pos*39.),vec3(51.73,17.87,4.45)))*137.23);
	float clump=fract(sin(dot(floor(local_pos*13.+seed*7.),vec3(12.9898,78.233,37.719)))*43758.5453);
	col*=1.+(fleck-.5)*.16*(1.-smoothstep(2.8,5.,length(VERTEX)))+(clump-.5)*.14*leafy;
	vec3 petal=mix(vec3(.95,.62,.75),vec3(1.,.90,.94),smoothstep(.1,.9,seed*.5+tip*.35+(clump-.5)*.4));
	col=mix(col,petal*visibility*(.94+.12*fleck),bloom*leafm*.96);
	// Self-shadowed interior of the crown and darker understory near the ground.
	col*=mix(1.,.55+.45*smoothstep(.0,.55,tip),leafy*(1.-low_));
	// Share the ground's palette: a light overall pull toward the soil colour under the plant,
	// and a strong one at the base so trunks, rocks and stems grow out of the ground cover.
	vec3 soil=ground*(.9+.2*seed);
	col=mix(col,col*(.55+.9*soil/max(.08,dot(soil,vec3(.333)))),.12*site_w);
	float base=1.-smoothstep(.0,.22,local_pos.y+.04*sin(local_pos.x*40.+seed*9.));
	col=mix(col,soil*.8,base*mix(leafy>.5?.7-.35*wood_part:.6,.25,low_)*site_w);
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	float gleam=0.;
	vec3 lift=vec3(0.);
	if(foreign>.5){
		// Leaves lean away from the colour of the soil they stand in, so a wood reads against its ground. Boughs are
		// darker and turned further round, and the tips of about a third of the plants carry another colour again.
		float light=dot(col,vec3(.3,.59,.11));
		light=mix(light,max(light,.13+light*.9),leafy*(1.-.5*wood_part));
		vec3 hue=mix(soil,soil.gbr,(.3+.3*seed)*leafy);
		hue=mix(hue,soil.brg*.7,wood_part*leafy*.55);
		vec3 leaf=hue*(light/max(.06,dot(hue,vec3(.3,.59,.11))));
		leaf=mix(vec3(dot(leaf,vec3(.3,.59,.11))),leaf,1.18);
		float flush=step(.62,fract(seed*5.3))*smoothstep(.45,1.1,tip+.3*(clump-.5))*leafy*(1.-wood_part);
		leaf=mix(leaf,glow_tone*(.55+.5*light+.2*fleck),flush*.62);
		col=mix(col,max(leaf,vec3(0.)),(leafy>.5?.92:.6)*site_w);
		gleam=flush*site_w;
		float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		col*=1.+.16*leafy;
		lift=col*(.09+.34*edge*edge*leafy)*(1.-.9*night);
	}
	ALBEDO=col*.88;
	EMISSION=lift+col*.012*(1.-night*.84)+glow_tone*gleam*(.05+.5*night)*(.75+.25*sin(TIME*1.1+seed*20.));
	ROUGHNESS=1.;
}

void light(){
	// Wrapped diffuse plus a little light through the leaves when backlit.
	float ndl=dot(NORMAL,LIGHT);
	float wrap=clamp((ndl+.22*leafy)/(1.+.22*leafy),0.,1.);
	vec3 base=LIGHT_COLOR*ATTENUATION/PI;
	DIFFUSE_LIGHT+=wrap*base;
	float back=pow(clamp(dot(VIEW,-LIGHT),0.,1.),3.)*leafy*tip;
	DIFFUSE_LIGHT+=back*base*vec3(.35,.4,.15);
}
