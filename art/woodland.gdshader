shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float foreign=0.;
uniform float autumn;
uniform float frost;
uniform float breeze=1.;
uniform float leafy=1.;
uniform float deciduous;
uniform float graze;
uniform float bird;
uniform float pole;
uniform float season;
uniform sampler2D site_tex : filter_nearest;
uniform sampler2D wood_tex : filter_nearest;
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
	local_pos=VERTEX;
	float lat=wood.g*2.-1.;
	wood_lat=lat;
	float winter=-sin(season)*sign(lat);
	float freeze=max(0.,winter)*smoothstep(.5,.9,abs(lat));
	float freeze_m=max(0.,winter)*smoothstep(.34,.82,abs(lat));
	snow=max(max(smoothstep(-.06,.045,-INSTANCE_CUSTOM.a+.34*freeze_m),smoothstep(.26,.76,freeze*cover)),wood.b*.92);
	// Single meshes (buildings) carry no site data.
	site_w=INSTANCE_CUSTOM==vec4(0.)?0.:1.;
	snow*=site_w;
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
	// Natural foliage: pull saturated greens toward sage and olive.
	float luma=dot(col,vec3(.3,.59,.11));
	col=mix(vec3(luma),col,.82)*vec3(.97,1.,.93);
	col*=mix(.81,1.15,seed);
	col*=mix(vec3(.86,.96,1.05),vec3(1.09,1.03,.91),seed);
	col*=mix(.64,1.04,smoothstep(.015,.5,local_pos.y)*leafy+(1.-leafy));
	col*=1.+leafy*(tip-.5)*.38;
	col=mix(col,col*vec3(1.4,1.,.6),max(0.,seasonal)*deciduous*tip);
	float fall=max(0.,seasonal)*deciduous;
	col=mix(col,mix(vec3(.68,.24,.09),vec3(.88,.62,.16),seed),fall*tip*(.35+.45*step(.3,seed)));
	// Acadia burns: maples in scarlet, birches in gold, oaks in copper, and the greenest of springs before it.
	float woods=texelFetch(wood_tex,ivec2(site_id%64,site_id/64),0).a;
	float blaze=step(.72,woods)*step(woods,.88)*site_w*leafy*deciduous;
	float pick=fract(seed*7.31+.13*float(site_id%5));
	vec3 flame=mix(mix(vec3(.86,.09,.05),vec3(.97,.36,.04),smoothstep(.2,.5,pick)),vec3(1.,.74,.08),smoothstep(.6,.8,pick));
	flame=mix(vec3(dot(flame,vec3(.3,.59,.11))),flame,.58)*.8;
	col=mix(col,flame*(.75+.45*tip)*visibility,blaze*smoothstep(.02,.4,max(0.,seasonal))*.62);
	col=mix(col,col*vec3(.98,1.3,.72),blaze*max(0.,-seasonal)*.7);
	// Yoshino: cloud-pink flower on bare boughs for the heart of spring, then green leaf, then russet.
	float cherry=step(.9,woods)*step(woods,.97)*site_w*leafy*deciduous;
	float phase=mod(season+(wood_lat<0.?0.:PI),6.28319)-PI;
	float bloom=cherry*smoothstep(-.8,-.35,phase)*(1.-smoothstep(.35,.8,phase));
	col=mix(col,mix(vec3(.72,.16,.07),vec3(.90,.45,.13),pick)*(.75+.45*tip)*visibility,cherry*smoothstep(.02,.4,max(0.,seasonal))*.75);
	// Snow settles on evergreen boughs; broadleaves go bare and grey in deep winter.
	float settle=snow;
	// Deciduous trees beyond the tropics drop their leaves through winter and leaf out again
	// in spring; wildfire strips and chars a stand until it regrows; volcanic ash greys it.
	vec4 fl=texelFetch(flags_tex,ivec2(site_id%64,site_id/64),0)*site_w;
	float leafm=smoothstep(.0,.03,COLOR.g-COLOR.r)*leafy;
	float wint=-sin(season)*sign(wood_lat);
	float bare=smoothstep(.15,.6,wint)*deciduous*(1.-trop)*smoothstep(.25,.45,abs(wood_lat))*site_w*(1.-bloom);
	float gone=max(bare*.93,fl.b*.97);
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
	col*=mix(1.,.55+.45*smoothstep(.0,.55,tip),leafy);
	// Share the ground's palette: a light overall pull toward the soil colour under the plant,
	// and a strong one at the base so trunks, rocks and stems grow out of the ground cover.
	vec3 soil=ground*(.9+.2*seed);
	col=mix(col,col*(.55+.9*soil/max(.08,dot(soil,vec3(.333)))),.12*site_w);
	float base=1.-smoothstep(.0,.22,local_pos.y+.04*sin(local_pos.x*40.+seed*9.));
	col=mix(col,soil*.8,base*(leafy>.5?.7:.85)*site_w);
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	if(foreign>.5){
		// Leaves lean away from the colour of the soil they stand in, so a wood reads against its ground.
		float light=dot(col,vec3(.3,.59,.11));
		vec3 hue=mix(soil,soil.gbr,.45*leafy);
		col=mix(col,hue*(light/max(.06,dot(hue,vec3(.3,.59,.11)))),(leafy>.5?.85:.4)*site_w);
	}
	ALBEDO=col*.88;
	EMISSION=col*.012*(1.-night*.84);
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
