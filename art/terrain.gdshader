shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Continuous planet surface. COLOR carries the blended biome color and river wetness in alpha.
// UV holds (cell, neighbor across this wedge's edge); UV2.x is 1 at a cell center, 0 on its edge.
uniform float foreign=0.;
uniform float season;
uniform float cell_width=.7;
uniform float land_scale=1.;
uniform float night;
uniform float grid=.35;
uniform float reveal=0.;
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
uniform sampler2D wood_tex : filter_nearest;
uniform sampler2D life_tex : filter_nearest, hint_default_white;
uniform sampler2D flags_tex : filter_nearest;
// Levelled building ground per cell: height, firmness, built-up share, cleared share.
uniform sampler2D pads : filter_nearest;
// Cut and filled ground under buildings: lift, yard, paving and footprint, one layer for each built tile, with
// that tile's centre and axis beside it. src/grading.gd writes both.
uniform highp sampler2DArray plot_maps : filter_linear, repeat_disable;
uniform sampler2D plot_frames : filter_nearest;
uniform float plot_half=.62;
varying vec3 plot_at;
uniform sampler2DArray ground : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray ground_n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 owners[64];
varying vec3 place;
varying vec3 up_v;
varying vec3 mn;
varying float edge;
varying float warmth;
varying vec2 vent_xy;
varying flat float volcanic;
varying vec4 facies;
varying float mere;
// White rock and red rock laid down by the named wonders: they ride below zero in two channels of CUSTOM0.
varying float chalk;
varying float redrock;
uniform float detail_level=2.;
uniform float cloud_cover=.4;
uniform float damp=0.;

uniform bool alien=false;
// What the ground of a world under another star is made of, by its number in src/aliens.gd, and four colours that run
// through every country there. -1 at home.
uniform int weave=-1;
uniform vec3 tone_0 : source_color=vec3(.3,.4,.2);
uniform vec3 tone_1 : source_color=vec3(.5,.5,.3);
uniform vec3 tone_2 : source_color=vec3(.8,.6,.4);
uniform vec3 tone_3 : source_color=vec3(.4,.38,.35);
uniform vec3 glow_tone : source_color=vec3(.3,.9,.8);
// Wet earth at the edge of water, and the dry sand above it. Every world has its own.
uniform vec3 bank_tone : source_color=vec3(.3,.26,.18);
uniform vec3 strand_tone : source_color=vec3(.86,.76,.57);
varying flat ivec2 cells;
varying float urban;
varying flat float era;
varying flat float mark;
varying flat float mark_nb;
float hash3(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
// Ready-made random values, 64 to a side; the card blends between them for us.
global uniform sampler3D lattice : repeat_enable, filter_linear;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
// Broken rock: sharp crests between hollows at three scales.
float crag(vec3 q){
	float a=1.-abs(vnoise(q*3.1)*2.-1.);
	float b=1.-abs(vnoise(q*7.3+a*.8)*2.-1.);
	float c=1.-abs(vnoise(q*17.1+b*.6)*2.-1.);
	return a*a*.55+b*b*.3+c*c*.15;
}
// The nearest of the points strewn through space: how far it is, how far the next one is, and a number of its own.
vec3 cells3(vec3 p){
	vec3 ip=floor(p);float d1=9.,d2=9.,id=0.;
	for(int i=0;i<27;i++){
		vec3 o=ip+vec3(float(i%3)-1.,float((i/3)%3)-1.,float(i/9)-1.);
		vec4 r=texelFetch(lattice,ivec3(o)&ivec3(63),0);
		vec3 d=o+.15+.7*r.gba-p;float dd=dot(d,d);
		if(dd<d1){d2=d1;d1=dd;id=r.r;}else d2=min(d2,dd);
	}
	return vec3(sqrt(d1),sqrt(d2),id);
}
// The mean colour of each of the eight grounds: tools/soil.py paints them to it. What a picture adds to a country is
// how far it strays from its mean, so grass keeps the green of its season and sand the tone of its desert.
const vec3 MEANS[8]={vec3(.350,.335,.190),vec3(.470,.345,.205),vec3(.888,.817,.659),vec3(.854,.650,.386),vec3(.496,.500,.487),vec3(.663,.372,.251),vec3(.551,.504,.436),vec3(.816,.880,.923)};
// Seven flat sheets round the globe: along each axis, and across each corner between them. The ground takes the sheets
// that lie flattest to it, on a hillside too, so nothing is drawn out anywhere.
const vec3 SHEETS[7]={vec3(1.,0.,0.),vec3(0.,1.,0.),vec3(0.,0.,1.),vec3(.57735),vec3(-.57735,.57735,.57735),vec3(.57735,-.57735,.57735),vec3(.57735,.57735,-.57735)};
const vec3 ACROSS[7]={vec3(0.,0.,1.),vec3(1.,0.,0.),vec3(1.,0.,0.),vec3(.70711,0.,-.70711),vec3(.70711,0.,.70711),vec3(.70711,0.,-.70711),vec3(.70711,0.,.70711)};
// One of the grounds. Two copies set differently come and go across the land, and no eye finds the repeat.
void lay_ground(float id,vec3 p,vec3 px,vec3 py,float[7] side,float drift,bool twice,out vec3 tone,out vec3 form){
	tone=vec3(0.);form=vec3(0.);
	float n=floor(drift),f=fract(drift);
	vec2 o1=sin(vec2(3.,7.)*n)*.5,o2=sin(vec2(3.,7.)*(n+1.))*.5;
	for(int i=0;i<7;i++){
		if(side[i]<=0.)continue;
		vec3 s=ACROSS[i],t=cross(SHEETS[i],s);
		vec2 at=vec2(dot(p,s),dot(p,t)),gx=vec2(dot(px,s),dot(px,t)),gy=vec2(dot(py,s),dot(py,t));
		vec3 c=textureGrad(ground,vec3(at+o1,id),gx,gy).rgb,d=textureGrad(ground_n,vec3(at+o1,id),gx,gy).rgb;
		if(twice&&f>.3){
			vec3 d2=textureGrad(ground_n,vec3(at+o2,id),gx,gy).rgb;
			float m=smoothstep(.35,.65,smoothstep(.3,1.,f)+.5*(d2.b-d.b));
			c=mix(c,textureGrad(ground,vec3(at+o2,id),gx,gy).rgb,m);
			d=mix(d,d2,m);
		}
		tone+=c*side[i];form+=d*side[i];
	}
}
// Long low dunes with a crest, where sand lies open.
float dune_field(vec3 q){
	vec3 w=q+.55*vec3(vnoise(q*.7+4.),vnoise(q*.7-9.),vnoise(q*.7+17.));
	float a=1.-abs(vnoise(w*vec3(1.,1.6,1.))*2.-1.);
	return a*a*.75+.25*vnoise(q*2.9+31.);
}
void vertex(){
	place=VERTEX;
	up_v=normalize((MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz);
	mn=NORMAL;
	edge=UV2.x;
	vent_xy=(UV-floor(UV+vec2(.5)))*2.;
	facies=CUSTOM0;
	// Two is added to the first number beside a lake, whose shore is the plain ground of its country and never a beach.
	mere=step(1.5,facies.x);
	facies.x=min(facies.x-2.*mere,1.);
	chalk=max(0.,-facies.x)*(1.-mere);
	redrock=max(0.,-facies.z);
	facies.x=max(0.,facies.x);
	facies.z=max(0.,facies.z);
	cells=ivec2(int(UV.x+.5),int(UV.y+.5));
	// Built ground is levelled toward one height and eases back to the natural slope at the rim.
	urban=0.;
	era=0.;
	mark=0.;
	mark_nb=0.;
	float fine=step(50.,UV2.y);
	volcanic=step(2.,UV2.y-100.*fine);
	warmth=UV2.y-100.*fine-volcanic*3.;
	{
		vec4 pad=texelFetch(pads,ivec2(cells.x%64,cells.x/64),0);
		vec4 pad_nb=texelFetch(pads,ivec2(cells.y%64,cells.y/64),0);
		plot_at=vec3(0.,0.,-1.);
		if(pad.g>1.5&&!alien){
			int lay=int(pad.g-1.5);
			vec3 p=texelFetch(plot_frames,ivec2(lay,0),0).xyz;
			vec3 bx=texelFetch(plot_frames,ivec2(lay,1),0).xyz;
			vec3 bz=cross(bx,p);
			vec3 up=normalize(VERTEX);
			vec3 q=up/dot(up,p)-p;
			plot_at=vec3(vec2(dot(q,bx),dot(q,bz))*10./cell_width/(2.*plot_half)+.5,float(lay));
			// At a border the maps of the two tiles meet halfway, so the ground runs on without a seam.
			float rim=smoothstep(0.,.1,edge);
			bool twin=pad_nb.g>1.5&&edge<.1;
			float own=twin?.5+.5*rim:rim;
			float cell=1./64.;
			float lift=textureLod(plot_maps,plot_at,0.).r*own;
			if(twin){
				int lay_=int(pad_nb.g-1.5);
				vec3 p_=texelFetch(plot_frames,ivec2(lay_,0),0).xyz;
				vec3 bx_=texelFetch(plot_frames,ivec2(lay_,1),0).xyz;
				vec3 q_=up/dot(up,p_)-p_;
				lift+=textureLod(plot_maps,vec3(vec2(dot(q_,bx_),dot(q_,cross(bx_,p_)))*10./cell_width/(2.*plot_half)+.5,float(lay_)),0.).r*(1.-own);
			}
			vec2 lean=vec2(textureLod(plot_maps,plot_at+vec3(cell,0.,0.),0.).r-textureLod(plot_maps,plot_at-vec3(cell,0.,0.),0.).r,
				textureLod(plot_maps,plot_at+vec3(0.,cell,0.),0.).r-textureLod(plot_maps,plot_at-vec3(0.,cell,0.),0.).r)/(4.*plot_half*cell*cell_width);
			VERTEX+=up*lift;
			mn=normalize(mn/max(.12,dot(mn,up))-bx*lean.x-bz*lean.y);
			NORMAL=mn;
			place=VERTEX;
		}
		float share=.5*(1.-smoothstep(.0,.6,edge));
		urban=mix(pad.b,pad_nb.b,share);
		era=floor(max(pad.r,pad_nb.r)*16.-.5);
		mark=mod(pad.a,128.);
		mark_nb=mod(pad_nb.a,128.);
		// Where a finer copy of this tile is on show, the everyday mesh folds away.
		if(pad.a>=128.&&fine<.5)VERTEX=vec3(0.);
	}
	// Unexplored land lies flat under the level cloud deck.
	if(reveal<.5 && texelFetch(state,ivec2(cells.x%64,cells.x/64),0).r<.5)VERTEX=normalize(VERTEX)*10.02;
}
void fragment(){
	float puddle=0.;
	float soak=COLOR.a*(1.-mere);
	vec3 dir=normalize(place);
	vec3 nm=normalize(mn);
	// Carved rock (natural arches, UV2.x 2) keeps its true normals, overhangs and undersides included.
	float carved=step(1.5,edge);
	if(dot(nm,dir)<0. && carved<.5)nm=-nm;
	vec3 outward=carved>.5?nm:dir;
	float alt=(length(place)-10.)/land_scale;
	// Heights are drawn compressed; color by the geological altitude so snow and treelines hold.
	// Pits may go below the level of the sea and still be dry land.
	float cut=(mark>99.5||mark>19.5&&mark<29.5)?clamp(facies.w,0.,1.):0.;
	if((mark>99.5||mark>19.5&&mark<29.5))alt=max(alt,.03);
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
	vec4 st=texelFetch(state,ivec2(cells.x%64,cells.x/64),0);
	vec4 neighbor=texelFetch(state,ivec2(cells.y%64,cells.y/64),0);
	vec4 lens=texelFetch(lens_tex,ivec2(cells.x%64,cells.x/64),0);
	vec4 wood0=texelFetch(wood_tex,ivec2(cells.x%64,cells.x/64),0);
	vec4 wood1=texelFetch(wood_tex,ivec2(cells.y%64,cells.y/64),0);
	float packed0=round(wood0.r*255.);
	float packed1=round(wood1.r*255.);
	float base=floor(packed0/32.);
	float adjacent=floor(packed1/32.);
	float near_d=1.-smoothstep(5.,16.,length(VERTEX));
	float warp=vnoise(place*3.8);
	float side[7];
	float most=0.,sum_=0.;
	for(int i=0;i<7;i++){side[i]=abs(dot(nm,SHEETS[i]));most=max(most,side[i]);}
	for(int i=0;i<7;i++){side[i]=max(0.,side[i]-most+.07);side[i]*=side[i];sum_+=side[i];}
	for(int i=0;i<7;i++)side[i]/=sum_;
	float drift=vnoise(place*1.35+5.)*9.;
	// Hillsides keep their turf on slopes that would be bare rock on a mountain or a sea cliff.
	float turf=smoothstep(.05,.1,alt)*(1.-smoothstep(.36,.52,alt))*(1.-facies.x)*(1.-smoothstep(.3,.7,max(chalk,redrock)));
	float rocky=smoothstep(.12+.13*turf,.21+.25*turf,slope);
	float rock_id=facies.x>.48?5.:4.;
	// Only the height above the sea makes a beach. A damp desert tile is sand or turf by its own dryness.
	if(base==2.)base=0.;
	if(adjacent==2.)adjacent=0.;
	if(rocky>.85)base=rock_id;
	else if(alt<.026 && facies.y<.68 && soak<.02 && mere<.5 && facies.w>-.3)base=2.;
	float boundary=.5*(1.-smoothstep(.0,.44,edge));
	float secondary=base,share=0.;
	// Grass, forest floor and sand give way to stony ground in places of its own, never everywhere a little.
	float stony=smoothstep(.60,.80,vnoise(place*2.3+13.)*.72+vnoise(place*8.1)*.28);
	bool soil_=base==0.||base==1.||base==3.||base==6.;
	bool beyond=adjacent==0.||adjacent==1.||adjacent==3.||adjacent==6.;
	// Rock, snow or beach comes over the top as a third ground, so sand and turf still meet softly at its foot.
	float third=rock_id,cap_=rocky;
	if(rocky<=.01&&boundary>.0&&soil_!=beyond){third=soil_?adjacent:base;cap_=soil_?boundary:1.-boundary;soil_=true;}
	if(soil_){
		// What lies underfoot follows the country itself, which is blended already, and not the tile.
		float fray=.30*(warp-.5)+.22*(vnoise(place*13.)-.5);
		float sandy=smoothstep(.30,.74,facies.x+fray);
		float leafy=clamp(mix(step(.5,base)*step(base,1.5),step(.5,adjacent)*step(adjacent,1.5),boundary)+fray*(boundary>.01?1.:0.),0.,1.);
		float heap=mix(step(5.5,base),step(5.5,adjacent)*step(adjacent,6.5),boundary);
		// By a lake the sand is that of a beach, without the ripples of open dunes.
		float sand_=mere>.5?2.:3.;
		base=sandy>.5?sand_:(leafy>.5?1.:0.);
		float s0=min(sandy,1.-sandy),s1=min(leafy,1.-leafy)*(1.-smoothstep(0.,.3,sandy)),s2=min(.5,.42*stony+.20*heap*smoothstep(.4,.7,vnoise(place*5.3)))*(1.-smoothstep(0.,.3,max(s0,s1)));
		if(s0>=s1&&s0>=s2){secondary=sandy>.5?(leafy>.5?1.:0.):sand_;share=s0-max(s1,s2);}
		else if(s1>=s2){secondary=leafy>.5?0.:1.;share=s1-max(s0,s2);}
		else{secondary=6.;share=s2-max(s0,s1);}
	}else if(boundary>.04){secondary=adjacent;share=boundary;}
	bool twice=detail_level>=1.;
	vec3 lay_p=place*1.3,lay_x=dFdx(lay_p),lay_y=dFdy(lay_p);
	vec3 a_tex,b_tex,a_detail,b_detail;
	lay_ground(base,lay_p,lay_x,lay_y,side,drift,twice,a_tex,a_detail);
	vec3 usual=MEANS[int(base)];
	float blend=0.;
	if(share>.01){
		float fit=secondary==6.?1.9:1.;
		lay_ground(secondary,lay_p*fit+.37,lay_x*fit,lay_y*fit,side,drift,false,b_tex,b_detail);
		blend=smoothstep(.06,.94,share+(b_detail.b-a_detail.b)*.7*smoothstep(0.,.2,share)+(warp-.5)*.3*smoothstep(0.,.2,share)*(soil_?0.:1.));
	}else{b_tex=a_tex;b_detail=a_detail;}
	vec3 mineral=mix(a_tex,b_tex,blend);
	usual=mix(usual,MEANS[int(secondary)],blend);
	float stones_=secondary==6.?blend:0.;
	vec3 detail=mix(a_detail,b_detail,blend);
	if(cap_>.01){
		vec3 c_tex,c_detail;
		lay_ground(third,lay_p,lay_x,lay_y,side,drift,false,c_tex,c_detail);
		float over=smoothstep(.06,.94,cap_+(c_detail.b-detail.b)*.7*smoothstep(0.,.2,cap_)*smoothstep(1.,.8,cap_));
		mineral=mix(mineral,c_tex,over);
		usual=mix(usual,MEANS[int(third)],over);
		detail=mix(detail,c_detail,over);
		stones_*=1.-over;
	}
	// Steep faces: project rock from the side as well as from above, so cliffs carry real texture
	// instead of a stretched smear, with a finer layer that appears as the camera comes close.
	float near_f=1.-smoothstep(1.4,4.2,length(VERTEX));
	if(rocky>.01&&alt>-.02&&detail_level>0.){
		vec3 tw=pow(abs(facet),vec3(4.));
		tw/=tw.x+tw.y+tw.z;
		vec3 tq=place*2.3+warp*.25;
		vec3 rk=vec3(0.),rd=vec3(0.);
		vec2 planes[3]={tq.zy,tq.xz,tq.xy};
		for(int i=0;i<3;i++){
			if(tw[i]<.04)continue;
			vec3 ra=vec3(planes[i],rock_id);
			vec2 rx=dFdx(planes[i]),ry=dFdy(planes[i]);
			vec3 c0=textureGrad(ground,ra,rx,ry).rgb;
			vec3 d0=textureGrad(ground_n,ra,rx,ry).rgb;
			if(near_f>.01){
				vec3 rb=vec3(planes[i].yx*3.7+.31,rock_id);
				c0=mix(c0,c0*(.55+.9*textureGrad(ground,rb,rx.yx*3.7,ry.yx*3.7).g),near_f*.7);
				d0+=(textureGrad(ground_n,rb,rx.yx*3.7,ry.yx*3.7).rgb-.5)*near_f*.7;
			}
			rk+=c0*tw[i];
			rd+=d0*tw[i];
		}
		mineral=mix(mineral,rk,rocky);
		usual=mix(usual,MEANS[int(rock_id)],rocky);
		detail=mix(detail,rd,rocky);
	}
	// How the painted ground differs from its own mean, in light and in hue.
	vec3 stray=clamp(mineral/usual,vec3(.35),vec3(1.9));
	vec3 smooth_nm=nm;
	vec4 gd=vec4(mix(detail.bbb,mineral,.35),detail.b);
	vec3 tangent=normalize(cross(abs(dir.y)>.94?vec3(0.,0.,1.):vec3(0.,1.,0.),dir));
	vec3 bump=tangent*(detail.r-.5)+cross(dir,tangent)*(detail.g-.5);
	if(alt>0.)nm=normalize(nm+bump*near_d*.42);
	float craggy=smoothstep(.06+.14*turf,.2+.22*turf,slope)*smoothstep(.05,.16,alt)*(1.-smoothstep(9.,18.,length(VERTEX)));
	// Sea cliffs are bare rock right down to the water.
	float seacliff=smoothstep(.2,.42,slope)*smoothstep(-.03,.0,alt)*(1.-smoothstep(.2,.4,alt));
	craggy=max(craggy,seacliff*(1.-smoothstep(9.,18.,length(VERTEX))));
	float hollow=.5;
	if(craggy>.02&&detail_level>=1.){
		float e=.012;
		hollow=crag(place);
		vec3 g=vec3(crag(place+vec3(e,0.,0.)),crag(place+vec3(0.,e,0.)),crag(place+vec3(0.,0.,e)))-hollow;
		nm=normalize(nm-(g-nm*dot(g,nm))/e*.095*craggy);
	}
	if(seacliff>.02&&detail_level>=1.&&near_f>.01){
		// A second, finer set of fractures for close views of the rock.
		float e=.004;
		vec3 pq=place*2.9+7.;
		float c0=crag(pq);
		vec3 g=vec3(crag(pq+vec3(e*2.9,0.,0.)),crag(pq+vec3(0.,e*2.9,0.)),crag(pq+vec3(0.,0.,e*2.9)))-c0;
		nm=normalize(nm-(g-nm*dot(g,nm))/e*.02*seacliff*near_f);
		hollow=mix(hollow,hollow*.55+c0*.5,seacliff*near_f);
	}
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(nm,0.)).xyz);
	float lat=abs(dir.y);
	float grain=vnoise(place*38.);
	vec3 col=COLOR.rgb*(.97+.04*grain);
	float lava=0.;
	float winter=(-sin(season)*sign(place.y));
	if(alt<0. && !alien && mark!=67. && mark!=64.){
		float depth=-alt;
		// Under the shallows of another world lies the sand and the wet earth of that world.
		vec3 shelf=foreign>.5?mix(strand_tone,bank_tone,.7+.25*smoothstep(.0,.05,depth))*.85:mix(vec3(.82,.76,.56),col,.35);
		col=mix(shelf,foreign>.5?bank_tone*.42:vec3(.13,.24,.36),smoothstep(.02,.22,depth));
		col=mix(col,foreign>.5?bank_tone*.16:vec3(.05,.09,.18),smoothstep(.25,.5,depth));
	}else{
		// Where green ground meets sand the two mingle in tufts and patches, rather than along a line.
		float tufts=.55*(vnoise(place*19.+3.)-.5)+.45*(vnoise(place*47.)-.5)+.35*(gd.g-.5);
		float dry=smoothstep(.26,.96,facies.x+(alien?0.:tufts*1.5*smoothstep(.2,.5,facies.x)*(1.-smoothstep(.8,1.,facies.x))));
		// Permanent ice only on true ice caps; tundra (mid values) gets its own living palette.
		float ice=smoothstep(.7,.96,facies.y);
		float tund=smoothstep(.38,.5,facies.y)*(1.-smoothstep(.66,.84,facies.y));
		float rain=facies.z;
		float basalt=(mark>99.5||mark>19.5&&mark<29.5)?0.:max(0.,facies.w)*(mark==47.?smoothstep(0.,.34,edge):1.);
		float bog=(mark>99.5||mark>19.5&&mark<29.5)?0.:max(0.,-facies.w);
		vec3 ink=mix(mineral,detail.bbb,.46);
		float crags_soon=rocky;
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
		if(dry>0.){
		// The slow swell of the sand in paler and deeper tones, and dunes that turn one side to the light.
		float calm_=dry*(1.-smoothstep(.1,.3,slope))*(1.-rocky);
		col*=1.+calm_*(.16*(f1-.5)+.12*(vnoise(place*1.3-6.)-.5));
		col=mix(col,col*vec3(1.04,.90,.76),calm_*smoothstep(.45,.75,vnoise(place*1.9+7.))*.6);
		if(calm_>.05&&near_d>.01&&detail_level>=1.&&base==3.){
			float e=.02;
			vec3 dq=place*2.1;
			float d0=dune_field(dq);
			vec3 g=(vec3(dune_field(dq+vec3(e*2.1,0.,0.)),dune_field(dq+vec3(0.,e*2.1,0.)),dune_field(dq+vec3(0.,0.,e*2.1)))-d0)/e;
			nm=normalize(nm-(g-nm*dot(g,nm))*.052*calm_*near_d*(1.-.7*stony));
			NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(nm,0.)).xyz);
			col*=1.+(d0-.42)*.26*calm_;
		}
		}
		// Interleaved patches of upland heather, sunlit grass and wetter hollows.
		float pasture=meadow*(1.-smoothstep(.10,.30,slope))*(1.-smoothstep(.24,.55,alt));
		float stems=smoothstep(.31,.73,f2*.52+gd.r*.34+ink.r*.23);
		col=mix(col,col*vec3(.66,.84,.84),pasture*(1.-stems));
		col=mix(col,col*vec3(1.16,1.08,.88),pasture*stems);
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
		if(meadow>0.){
		float soil=smoothstep(.66,.8,vnoise(place*6.3+9.)*.7+gd.r*.3)*(1.-smoothstep(.12,.3,slope))*meadow*(1.-rain*.7);
		col=mix(col,vec3(.43,.34,.24)*(.8+.4*gd.b),soil*.55*(1.-ice));
		}
		// Forest floor: under woodland the ground darkens and turns mossy in uneven pools of shade,
		// so canopies sit in their own shadow instead of on a bright lawn.
		float wood_own=mod(packed0,32.)/31.;
		float wood_nb=mod(packed1,32.)/31.;
		float woods=mix(wood_own,wood_nb,.5*(1.-smoothstep(.0,.55,edge)));
		if(woods>0.){
		float pools=smoothstep(.3,.75,vnoise(place*9.5)*.6+vnoise(place*27.)*.4);
		col=mix(col,col*vec3(.6,.68,.55),woods*(.35+.45*pools)*(1.-smoothstep(.25,.6,slope)));
		}
		// Living ground state, blended across the shared edge like the woods above.
		vec4 fl_own=texelFetch(flags_tex,ivec2(cells.x%64,cells.x/64),0);
		vec4 fl_nb=texelFetch(flags_tex,ivec2(cells.y%64,cells.y/64),0);
		float field_code=mod(round(fl_own.g*255.),128.);
		// Under six tenths the first channel tells how dry the ground is, and at one that it is a floodplain.
		float parched=mix(fl_own.r*step(fl_own.r,.6),fl_nb.r*step(fl_nb.r,.6),.5*(1.-smoothstep(.0,.55,edge)))*2.;
		fl_own.r=step(.6,fl_own.r);
		fl_nb.r=step(.6,fl_nb.r);
		fl_own.g=step(.5,fl_own.g);
		fl_nb.g=step(.5,fl_nb.g);
		vec4 fl=mix(fl_own,fl_nb,.5*(1.-smoothstep(.0,.55,edge)));
		// Burnt and ash-covered ground ends in ragged tongues, never along the side of a tile.
		vec2 most=max(fl_own.ba,fl_nb.ba);
		if(most.x+most.y>.01){
			float fray=clamp(.5+1.5*(vnoise(place*11.)-.5)+.7*(f2-.5),.24,.76);
			fl.ba=most*smoothstep(vec2(fray-.22),vec2(fray+.22),fl.ba/max(most,vec2(.001)));
		}
		// Wetness comes with the ground itself, blended from every tile around, and frays at its edge.
		float marsh=0.;
		if(bog>0.){
		marsh=smoothstep(.08,.88,bog+(.34*(f1-.5)+.22*(f2-.5)+.12*(vnoise(place*31.)-.5))*smoothstep(0.,.2,bog)*smoothstep(1.,.75,bog));
		// The water itself is cut into the land (planet.gd, landscape), so the ground only darkens into a trodden wet brim.
		col=mix(col,col*vec3(.78,.86,.76),marsh*.5);
		col=mix(col,col*vec3(.55,.57,.47),smoothstep(.03,.4,soak)*marsh*.75);
		}
		// Floodplains: lush green meadows along the river; in a flood, muddy sheets of water.
		col=mix(col,vec3(.31,.47,.2)*(.85+.3*gd.g),fl.r*(.3+.45*clamp(soak*3.,0.,1.))*(1.-dry)*(1.-sw.w*.6));
		// Small irregular parcels on the actual land surface. Fade the drill
		// lines before they alias, leaving broad washes of colour at distance.
		float pixel=max(length(dFdx(place)),length(dFdy(place)))/cell_width;
		if(field_code>=32. && !alien){
			float style=floor(field_code/32.);
			float axis=floor(mod(field_code,32.)/8.);
			float vigor=mod(field_code,8.)/7.;
			vec2 plane=axis<.5?place.yz:(axis<1.5?place.xz:place.xy);
			float theta=mod(float(cells.x)*2.4,6.283185);
			vec2 along=vec2(cos(theta),sin(theta));
			vec2 plot=vec2(dot(plane,along),dot(plane,vec2(-along.y,along.x)))/cell_width;
			plot+=vec2(.045*warp,.034*f1);
			float dense=step(1.5,style)*(1.-step(2.5,style));
			vec2 parcel=plot*vec2(3.6+dense,2.75);
			parcel.y+=.46*floor(parcel.x);
			float wash=hash(vec3(floor(parcel),float(cells.x)));
			vec2 gap=abs(fract(parcel)-.5);
			float hedge=smoothstep(.425,.49,max(gap.x,gap.y)+.025*(f2-.5));
			float rows=sin((plot.x+plot.y*.06)*(138.+dense*48.))*(1.-smoothstep(.009,.025,pixel));
			vec3 shoots=mix(vec3(.38,.48,.17),vec3(.62,.67,.25),wash);
			vec3 straw=mix(vec3(.72,.52,.20),vec3(.86,.72,.38),wash);
			vec3 crop=mix(shoots,straw,clamp(sw.z+.4*sw.y+.42*(1.-vigor),0.,1.));
			crop=mix(crop,vec3(.46,.33,.21),sw.w*tempr);
			crop*=.78+.25*vigor+.14*rows+.20*grit;
			crop=mix(crop,vec3(.23,.32,.13)*(.8+.4*f2),hedge*.83);
			if(style>2.5)crop=mix(vec3(.42,.30,.2),vec3(.56,.58,.34),clamp(.52*vigor+.7*f2+.24*grit,0.,1.));
			float land=smoothstep(.016,.042,alt)*(1.-smoothstep(.065,.19,steep_face))*(1.-ice);
			float extent=smoothstep(.06,.29,edge+.10*(f1-.5)+.045*(f2-.5));
			col=mix(col,crop,land*extent*(.73+.12*dense)*(1.-puddle));
		}
		float street=0.;
		float lane_=0.;
		// Trodden earth, yards and paving under towns, fraying outward into the grass.
		if(urban>.01){
			float worn=smoothstep(.32,.62,urban*(.72+.3*edge)+.34*(vnoise(place*13.)-.5)+.22*(f2-.5))*(1.-smoothstep(.2,.45,slope));
			vec3 yard=mix(vec3(.5,.42,.31),vec3(.62,.56,.46),gd.b)*(.84+.26*f2);
			yard=mix(yard,col,.22);
			col=mix(col,yard,worn*.8*(1.-smoothstep(.02,.0,alt)));
			street=worn*smoothstep(0.,.02,alt);
		}
		// About each building the ground is trodden bare, swept at the threshold and shaded at the foot of the wall.
		if(plot_at.z>-.5){
			vec4 lot=texture(plot_maps,vec3(plot_at.xy,floor(plot_at.z+.5)));
			float ragged=.5*(vnoise(place*31.)-.5)+.34*(f2-.5);
			float trod=smoothstep(.38,.86,lot.g+ragged*.8)*(1.-smoothstep(.3,.6,slope));
			vec3 soil=mix(vec3(.43,.35,.25),vec3(.60,.53,.42),gd.b)*(.82+.3*f2);
			soil=mix(soil,col,.34+.3*(1.-lot.a));
			col=mix(col,soil,trod*.78);
			// Fresh banks show the earth under the turf, with stones where they are steep.
			float bank=smoothstep(.02,.35,lot.g)*(1.-smoothstep(.55,.95,lot.g))*smoothstep(.1,.32,slope);
			col=mix(col,mix(vec3(.36,.30,.21),vec3(.52,.48,.41),smoothstep(.5,.75,vnoise(place*90.)))*(.8+.3*f2),bank*.5);
			// Lanes between doors and streets are beaten hard and a little hollow.
			float lane=smoothstep(.3,.75,lot.b+.3*(vnoise(place*60.)-.5));
			col=mix(col,mix(vec3(.47,.38,.27),vec3(.58,.50,.39),vnoise(place*140.))*(.84+.26*f2),lane*.72);
			street=max(street*urban,trod*step(.01,urban));
			lane_=lane*step(.01,urban);
			col*=1.-.3*smoothstep(.45,1.,lot.a);
		}
		// Each age paves its streets in its own way: flags, setts, sooty brick, asphalt between lawns, then pale shell.
		if(era>4.5&&street+lane_>.01){
			float sett=vnoise(place*230.);
			vec3 pave=era<6.5?vec3(.60,.55,.46):era<8.5?vec3(.52,.48,.42):era<9.5?vec3(.66,.61,.52):era<10.5?vec3(.50,.44,.39):era<11.5?vec3(.60,.61,.63):era<12.5?vec3(.74,.76,.73):era<13.5?vec3(.60,.65,.72):vec3(.55,.54,.70);
			vec3 way_=era<9.5?pave*.88:era<10.5?vec3(.33,.30,.28):era<11.5?vec3(.27,.28,.30):pave*1.14;
			float firm=era<6.5?.3:era<8.5?.5:era<9.5?.66:.8;
			// Lawns and squares are kept between the blocks once towns are laid out for it.
			float lawn=era>10.5?smoothstep(.56,.66,vnoise(place*21.)):0.;
			col=mix(col,pave*(.84+.18*sett+.14*f2),smoothstep(.12,.62,street)*firm*(1.-.85*lawn));
			col=mix(col,way_*(.9+.16*sett),smoothstep(.2,.7,lane_)*firm);
		}
		float sheet=fl.g<=0.?0.:fl.g*smoothstep(.25,.55,vnoise(place*6.)*.6+.4*fl.r+.3*clamp(COLOR.a*3.,0.,1.));
		col=mix(col,mix(vec3(.36,.32,.22),vec3(.3,.38,.4),f2),sheet*.9);
		puddle=max(puddle,sheet);
		// Drought: the green goes out of the ground, and the bare places crack.
		parched*=1.-smoothstep(.22,.5,slope);
		if(parched>.01){
			vec3 straw_=mix(vec3(.62,.50,.29),vec3(.74,.63,.42),vnoise(place*11.))*(.8+.35*gd.b);
			float crack=1.-smoothstep(.0,.06,abs(vnoise(place*34.)-.5));
			col=mix(col,straw_*(1.-.35*crack),clamp(parched,0.,1.)*(.55+.3*vnoise(place*5.)));
		}
		// Where nature fails the turf goes thin and dull, then bare earth and gullies show through it. Untouched land is at its greenest.
		float life_=mix(texelFetch(life_tex,ivec2(cells.x%64,cells.x/64),0).r,texelFetch(life_tex,ivec2(cells.y%64,cells.y/64),0).r,.5*(1.-smoothstep(.0,.55,edge)));
		if(!alien){
			float green_=(1.-dry)*(1.-ice)*(1.-rocky);
			col=mix(col,col*vec3(.90,1.06,.86),green_*smoothstep(.86,1.,life_)*.55);
			float hurt=1.-smoothstep(.18,.84,life_);
			if(hurt>.01){
				float patch_=vnoise(place*4.7+21.)*.6+vnoise(place*15.)*.4;
				vec3 thin=mix(vec3(dot(col,vec3(.3,.59,.11))),vec3(.52,.45,.29),.6)*(.8+.35*gd.b);
				col=mix(col,thin,green_*hurt*.9);
				float gully=1.-smoothstep(.0,.05,abs(vnoise(place*23.+9.)-.5));
				vec3 earth=mix(vec3(.42,.31,.20),vec3(.60,.47,.32),gd.b)*(.85+.3*f2);
				col=mix(col,earth*(1.-.3*gully),green_*smoothstep(.66-.62*hurt,.80-.55*hurt,patch_)*smoothstep(.2,.7,hurt)*.92);
			}
		}
		// Wildfire scars: black ash and charcoal fading back to green in stages; volcanic ash grey.
		col=mix(col,vec3(.08,.075,.07)+vec3(.06)*f2,fl.b*.82*(1.-smoothstep(.4,.7,slope)));
		col=mix(col,col*vec3(.75,.85,.6),(1.-fl.b)*step(.01,fl.b)*.3);
		col=mix(col,vec3(.4,.39,.37)*(.8+.3*gd.b),fl.a*.78);
		// Fallout: pale grey-green ash in drifts over scorched ground, with a sick glow in the cracks.
		float hot=smoothstep(.45,.95,fl.a*fl.b);
		if(hot>.01){
			float drift=vnoise(place*8.)*.65+.35*f2;
			vec3 ashes=mix(vec3(.13,.13,.12),vec3(.47,.48,.42),smoothstep(.3,.72,drift));
			float seam=1.-smoothstep(.0,.045,abs(vnoise(place*17.+4.)-.5));
			ashes=mix(ashes,vec3(.55,.85,.18),seam*.55);
			col=mix(col,ashes,hot*.9);
		}
		// Leaf litter under temperate woods in autumn.
		col=mix(col,vec3(.52,.35,.19)*(.8+.4*gd.b),woods*sw.z*tempr*.4*(1.-rain*.5));
		// Dark loam between stems. Pebbles catch light above the finer soil.
		float gaps=(1.-smoothstep(.32,.67,detail.b))*(1.-woods*.55);
		col=mix(col,mineral,(.05+.12*gaps+.16*dry)*near_d);
		col=mix(col,mineral*mix(vec3(1.),col/max(.08,dot(col,vec3(.333))),.35)*.8,stones_*.6*near_d*(1.-ice));
		col*=mix(vec3(1.),stray,mix(.62,.55,dry)*near_d*(1.-ice)*(1.-.5*crags_soon));
		// Small marks of life and weather, each in its own country.
		if(!alien&&near_d>.01){
			float open_=(1.-ice)*(1.-marsh)*(1.-smoothstep(.1,.4,COLOR.a))*(1.-smoothstep(.14,.3,slope))*near_d;
			// Paths beaten by herds wander from tile to tile, forking and fading.
			float path=abs(vnoise(place*3.1+vec3(7.,2.,5.))-.5+.05*(vnoise(place*12.)-.5));
			path=(1.-smoothstep(.006,.016,path+.006*f3))*smoothstep(.4,.6,vnoise(place*1.7+3.));
			col=mix(col,mix(vec3(.47,.38,.25),vec3(.66,.52,.35),dry)*(.85+.3*gd.b),path*.42*open_*(1.-rain*.6));
			// Drifts of clover, buttercup and daisy through open grass.
			float bloom=smoothstep(.56,.7,vnoise(place*9.+11.))*(1.-woods)*(1.-dry)*(1.-tund)*open_;
			if(bloom>0.){
			// Single flowers, each a small round head, white, gold or lilac by the drift it stands in.
			vec3 fl_=cells3(place*96.);
			float petal=smoothstep(.30,.17,fl_.x)*step(.45,fl_.z)*(1.-smoothstep(3.,8.,length(VERTEX)));
			vec3 hue=mix(vec3(.93,.90,.80),mix(vec3(.93,.75,.22),vec3(.70,.45,.72),step(.6,vnoise(place*5.-6.))),step(.45,vnoise(place*6.+2.)));
			hue*=.8+.3*fl_.z;
			col=mix(col,hue,bloom*petal*.85*clamp(1.-sw.w-.5*sw.z,0.,1.));
			}
			// Moss and needles in patches under trees.
			if(woods*open_>0.)col=mix(col,mix(vec3(.24,.33,.10),vec3(.40,.29,.16),smoothstep(.42,.6,vnoise(place*21.+5.)))*(.8+.4*gd.b),woods*.38*open_);
		}
		// Mud and wet sand round a lake, dark at the water and drying out up the bank.
		if(mere>.5&&!alien){
			float damp_=smoothstep(.0,.9,COLOR.a+.5*(f2-.5)+.35*(vnoise(place*29.)-.5));
			col=mix(col,col*vec3(.56,.55,.50),damp_*(1.-ice)*.85);
		}
		float beach=(1.-smoothstep(.002,.034,alt+relief*.016))*(1.-smoothstep(.06,.28,slope));
		// River beds and their damp banks stay green, not beach sand.
		beach*=(1.-smoothstep(.005,.03,soak))*(1.-mere);
		// The green banks of a river through a desert are only wet and dark right at the water.
		if(!alien){
			// The strip itself is in the colour of the ground: this only darkens the wet edge, and softly, or a coarse mesh would show its facets.
			float silt=dry*smoothstep(.01,.5,soak)*(1.-smoothstep(.2,.5,slope))*(1.-ice);
			col=mix(col,col*mix(vec3(.60,.53,.45),vec3(.80,.75,.68),clamp(f2*.7+gd.g*.5,0.,1.)),silt*.8);
		}
		// Nor is there any sand where the land stands in water.
		beach*=1.-smoothstep(.04,.4,bog);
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
			float m4=vnoise(place*61.+9.);
			float m5=vnoise(place*148.-5.);
			// Summer: deep green sedge meadow in the hollows, olive moss, grey-green willow on rises.
			vec3 sedge=mix(vec3(.2,.29,.1),vec3(.4,.45,.17),m4);
			vec3 moss=mix(vec3(.33,.35,.15),vec3(.53,.5,.24),m2);
			vec3 warm=mix(moss,sedge,smoothstep(.34,.66,m1*.6+m3*.4-relief*.25));
			// Autumn arrives plant by plant: bearberry reddens first on dry ground, dwarf birch
			// burns orange along the slopes, and sedge fades to straw in the wet.
			vec3 birch=mix(vec3(.6,.25,.07),vec3(.77,.44,.12),m5);
			vec3 berry=mix(vec3(.38,.08,.07),vec3(.6,.17,.1),m4);
			vec3 straw=mix(vec3(.55,.44,.19),vec3(.74,.62,.32),m5);
			float turnp=smoothstep(.3,.62,m2*.5+m4*.35+m1*.15);
			vec3 burn=mix(straw,birch,turnp);
			burn=mix(burn,berry,smoothstep(.55,.72,m1*.45+m4*.4+m5*.15));
			vec3 dead=mix(vec3(.4,.33,.2),vec3(.56,.48,.33),m4);
			float thaw=clamp(summer*1.4,0.,1.);
			vec3 tc=mix(dead,warm,thaw);
			tc=mix(tc,burn,fall_t*(.62+.38*smoothstep(.2,.5,m4)));
			// Frost-heaved polygons: raised pale lichen rims round darker, wetter centres.
			float poly=abs(vnoise(place*34.+m2*2.)*2.-1.);
			float rim=1.-smoothstep(.03,.17,poly);
			tc=mix(tc,vec3(.67,.66,.52),rim*.34*(1.-.5*thaw));
			tc=mix(tc,vec3(.76,.74,.6),smoothstep(.7,.86,m2*.5+m5*.5)*.55);
			// Meltwater stands in the low centres while the ground below stays frozen.
			float pool=smoothstep(.71,.76,m1*.4+m4*.6)*smoothstep(.12,.03,slope)*max(thaw,fall_t*.6);
			tc=mix(tc,vec3(.1,.15,.17),pool*.75);
			tc=mix(tc,vec3(.36,.43,.14),clamp(soak*1.5,0.,1.)*.7*thaw);
			tc*=.8+.24*gd.b+.16*m5;
			col=mix(col,tc,tund*.95);
		}
		float mask=slope-.12*turf+relief*.11+(f2-.5)*.085;
		// Treeline: moist ranges keep green, scrubby lower slopes; bare rock takes the crests.
		float treeline=.36+.22*rain-.18*dry;
		float crags=smoothstep(.10,.25,mask)+smoothstep(treeline,treeline+.38,alt+grit*.28+(f1-.5)*.14)*.84;
		crags*=1.-rain*.7*(1.-smoothstep(.12,.27,mask));
		crags=clamp(crags+basalt*.59,0.,1.);
		// Bare rock is worked out only where some of it shows.
		float strata=0.;
		vec3 stone=vec3(0.);
		float cracks=smoothstep(.26,.45,-relief)*ice;
		if(crags>0.||seacliff>.01||volcanic>.5){
		strata=vnoise(place*vec3(5.,9.,6.)+relief*1.7);
		stone=mix(vec3(.3,.3,.32),vec3(.66,.6,.52),clamp(.63*f1+.39*f3+.15*strata,0.,1.));
		vec3 sandstone=mix(vec3(.56,.26,.15),vec3(.91,.63,.38),strata*.46+f2*.54);
		stone=mix(stone,sandstone,dry);
		stone=mix(stone,vec3(.36,.38,.36)*(.65+.6*f1),rain*.7);
		stone=mix(stone,vec3(.18,.31,.44)+vec3(.26,.32,.34)*f2,ice);
		float beds=2.*vnoise(place*15.+f1*2.+relief)-1.;
		float fissures=smoothstep(.73,.95,abs(beds))*(1.-smoothstep(.32,.66,gd.r));
		stone*=1.-.35*cracks-.24*fissures+.12*beds;
		stone=mix(stone,stone*vec3(.72,.81,1.04),smoothstep(.05,.41,-relief));
		stone=mix(stone,vec3(.18,.17,.205)*(.66+.58*f2),basalt);
		col=mix(col,stone*(.91+.68*relief+.18*ink.g),crags);
		}
		if(!alien)col=mix(col,mix(col*vec3(.52,.8,.68)+vec3(.015,.04,.02),col*vec3(.74,.70,.64),smoothstep(.2,.6,dry)),soak*(.42+.2*dry));
		float white=0.;
		if(!alien&&(chalk>.02||redrock>.02)){
			float red=smoothstep(.08,.75,redrock+.3*(f2-.5)+.2*(f1-.5));
			float beds3=fract(alt*34.+f1*2.2+f2*.4);
			vec3 rust=mix(vec3(.60,.28,.16),vec3(.86,.54,.33),f2*.55+.45*gd.b);
			rust*=mix(1.,.78+.3*smoothstep(0.,.3,beds3),smoothstep(.06,.2,slope));
			col=mix(col,rust,red*.88);
			// A light hand leaves the turf on level ground and shows white only where the land is cut.
			white=max(smoothstep(.62,.92,chalk+.16*(f2-.5)),smoothstep(.08,.45,chalk)*smoothstep(.13,.27,slope));
			float flint=smoothstep(0.,.1,fract(alt*58.+f1*1.3))*smoothstep(1.,.86,fract(alt*58.+f1*1.3));
			vec3 lime=mix(vec3(.80,.78,.71),vec3(.96,.95,.90),f2*.5+gd.b*.5);
			lime*=mix(1.,(mark==18.?.95+.05*flint:.84+.16*flint),smoothstep(.2,.4,slope))*(.9+.2*gd.g);
			col=mix(col,lime,white);
		}
		// Climate sets the snow line. Wind exposure breaks up drifts on steep faces.
		float freeze=max(0.,winter)*smoothstep(.5,.9,lat);
		// Snow line: lower overall, and winter pulls it down further on mountains even at
		// fairly low latitudes, so modest peaks and warm-biome ranges still wear caps.
		float freeze_m=max(0.,winter)*smoothstep(.34,.82,lat);
		float line=.46+warmth*.86+dry*.95+rain*.12-.73*ice-.34*freeze_m;
		float pack=alt+relief*.41+(f2-.45)*.21-.34*mask;
		float snow=max(smoothstep(line-.06,line+.045,pack),ice*.92);
		snow*=1.-.97*smoothstep(.125+.096*ice,.34+.085*ice,mask);
		float cover=freeze*(1.-smoothstep(.2,.5,warmth))*(1.-dry*.78);
		snow=max(snow,smoothstep(.26,.76,cover+relief*.31+.18*(f2-.5))*(1.-smoothstep(.17,.54,mask)));
		if(mark==5.||mark==10.||mark==14.||mark==17.||mark==30.||mark>=35.&&mark<=51.||mark==54.||mark==58.||mark>=59.&&mark<=64.)snow=0.;
		if(alien)snow*=ice;
		vec3 frost=mix(vec3(.53,.66,.78),vec3(.88,.87,.86),.23+.52*f2+.2*gd.a);
		if(snow>.01&&detail_level>0.){
			// Snow lies over the grass and stones: it has its own soft drifts and hides theirs.
			vec3 s_tone,s_form;
			lay_ground(7.,lay_p*.8,lay_x*.8,lay_y*.8,side,drift,false,s_tone,s_form);
			frost=mix(frost,s_tone*(.92+.12*f1),.6);
			vec3 east_=normalize(cross(abs(dir.y)>.94?vec3(0.,0.,1.):vec3(0.,1.,0.),dir));
			vec3 lie_=normalize(smooth_nm+(east_*(s_form.r-.5)+cross(dir,east_)*(s_form.g-.5))*near_d*.5);
			nm=normalize(mix(nm,lie_,snow*(1.-.6*rocky)));
			NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(nm,0.)).xyz);
		}
		col=mix(col,frost*(.85+.28*gd.a-.25*cracks),snow);
		// Glaciers: blue ice tongues filling the hollows of cold ranges, with crevasse bands.
		float cold=max(ice,tund)*smoothstep(.12,.3,alt);
		if(cold>.01 && !alien){
			float tongue=smoothstep(.5,.72,vnoise(place*5.2+vec3(alt*9.,0.,0.))*.7+(.5-relief)*.6)*smoothstep(.06,.2,mask)*(1.-smoothstep(.45,.75,mask));
			float crev=smoothstep(.82,.96,abs(sin(alt*310.+f1*9.+f2*4.)))*(1.-smoothstep(.0008,.003,fwidth(alt)));
			vec3 glacier=mix(vec3(.62,.76,.86),vec3(.82,.9,.95),f2)*(1.-.35*crev);
			col=mix(col,glacier,tongue*cold*.85);
		}
		// Sea ice lies flat and low: white plates with fine winding cracks between them, blue where they have just opened.
		float pack_=alien?0.:ice*smoothstep(-.06,-.04,alt)*(1.-smoothstep(.040,.060,alt));
		if(pack_>.01){
			// Plates with straight broken sides, of two sizes, a little worn: how near each point is to the edge of its own.
			vec3 wp_=place*7.+.22*vec3(vnoise(place*19.),vnoise(place*19.+7.),vnoise(place*19.+14.));
			float split=0.,rim_=0.;
			for(int s_=0;s_<2;s_++){
				vec3 sp=wp_*(s_==0?1.:2.7),ip=floor(sp);
				float e1=9.,e2=9.;
				for(int i=0;i<27;i++){
					vec3 o=vec3(float(i%3)-1.,float((i/3)%3)-1.,float(i/9)-1.);
					vec3 cp=ip+o+texelFetch(lattice,ivec3(ip+o)&ivec3(63),0).gba-sp;
					float d_=length(cp);
					if(d_<e1){e2=e1;e1=d_;}else e2=min(e2,d_);
				}
				float w_=s_==0?.035+.10*smoothstep(.45,.75,vnoise(place*3.+5.)):.03;
				float in_2=e2-e1;
				split=max(split,(1.-smoothstep(w_,w_+.03,in_2))*(s_==0?1.:.55));
				rim_=max(rim_,(1.-smoothstep(w_,w_+.16,in_2))*(s_==0?1.:.4));
			}
			vec3 plate=mix(vec3(.80,.89,.94),vec3(.95,.97,.985),smoothstep(.35,.7,vnoise(place*6.+11.)));
			plate=mix(plate,vec3(.62,.82,.90),rim_*.55);
			plate=mix(plate,vec3(.07,.24,.34),split);
			plate=mix(vec3(.26,.58,.68),plate,smoothstep(-.004,.014,alt));
			col=mix(col,plate,pack_);
			snow*=1.-pack_;
		}
		// A river of solid ice: white and faintly blue on top, deep blue where it breaks or cracks open.
		float solid_ice=alien?0.:smoothstep(1.02,1.3,facies.y);
		if(solid_ice>.01){
			float broad=vnoise(place*2.4);
			vec3 top_ice=mix(vec3(.66,.82,.92),vec3(.90,.95,.98),smoothstep(.25,.75,broad*.8+f2*.2));
			float wall_=smoothstep(.10,.42,slope);
			vec3 deep_ice=mix(vec3(.16,.47,.74),vec3(.46,.74,.90),smoothstep(.0,.2,alt)*.7+.3*f2);
			vec3 glacier_=mix(top_ice,deep_ice,wall_);
			glacier_=mix(glacier_,vec3(.33,.35,.37)*(.8+.4*f2),.75*smoothstep(.1,.7,facies.w));
			// Wind has laid soft drifts over the top, and fine blue cracks run through them.
			float drift_=vnoise(place*9.+vec3(0.,vnoise(place*3.)*3.,0.));
			glacier_*=mix(1.,.84+.24*smoothstep(.2,.8,drift_),1.-wall_);
			float seam_=abs(vnoise(place*13.)-.5)+.35*abs(vnoise(place*31.)-.5);
			float split_=(1.-smoothstep(.012,.05,seam_))*(1.-wall_)*near_d;
			glacier_=mix(glacier_,vec3(.24,.52,.74),.62*split_);
			// Layers of old snow show in the broken front.
			glacier_*=mix(1.,.86+.2*smoothstep(.3,.7,vnoise(vec3(place.x*4.,alt*60.,place.z*4.))),wall_*wall_*(1.-smoothstep(.002,.008,fwidth(alt))));
			col=mix(col,glacier_,solid_ice);
			snow=max(snow*(1.-solid_ice),0.);
		}
		// Named landmarks wear their own ground, blended over the shared edge into the country around.
		if((mark>1.5||mark_nb>1.5)&&!alien){
			float sh=.5*(1.-smoothstep(.0,.5,edge+.12*(f2-.5)));
			float r0=length(vent_xy);
			if((mark==6.||mark_nb==6.)&&chalk>.02){
				float w=chalk;
				// Salt polygons: raised white seams round faintly blue, sky-holding pans.
				vec3 sp=place*13.;
				vec3 ip=floor(sp);
				float d1=9.,d2=9.;
				for(int i=0;i<27;i++){
					vec3 o=vec3(float(i%3)-1.,float((i/3)%3)-1.,float(i/9)-1.);
					vec3 cp=ip+o+texelFetch(lattice,ivec3(ip+o)&ivec3(63),0).gba-sp;
					float dd=dot(cp,cp);
					if(dd<d1){d2=d1;d1=dd;}else d2=min(d2,dd);
				}
				float seam=1.-smoothstep(.02,.13,sqrt(d2)-sqrt(d1));
				vec3 salt=mix(vec3(.80,.86,.92),vec3(1.,.985,.95),clamp(seam+.4*f1,0.,1.))*(.93+.1*gd.b);
				col=mix(col,salt,smoothstep(.3,.75,w+.3*(f2-.5)));
				snow=0.;
			}
			// The meteor crater: walls of sand and buff stone in level beds, like the desert round it.
			if((mark==33.||mark_nb==33.)&&redrock>.02){
				vec3 buff=mix(vec3(.62,.44,.26),vec3(.76,.59,.38),f2);
				buff=mix(buff,vec3(.55,.35,.21),smoothstep(.35,.65,fract(alt*26.+f1*2.))*smoothstep(.12,.3,slope)*.7);
				col=mix(col,buff,smoothstep(.02,.6,redrock)*.9);
			}
			if(mark==8.||mark_nb==8.){
				float w=(mark==8.?1.-sh:0.)+(mark_nb==8.?sh:0.);
				float lay=alt*46.+f1*1.6;
				float bed=hash(vec3(floor(lay),3.,1.));
				vec3 strat=mix(vec3(.55,.24,.15),vec3(.92,.68,.46),bed);
				strat=mix(strat,vec3(.86,.78,.66),step(.82,bed));
				strat*=.8+.3*smoothstep(.0,.35,fract(lay))+.25*(gd.r-.5);
				col=mix(col,mix(vec3(.74,.46,.29)*(.85+.3*f2),strat,smoothstep(.06,.2,slope)),w);
				snow*=1.-w;
			}
			if(mark==4.||mark==5.||mark==10.){
				// Summits hold their snow all year; fingers of it run down the gullies.
				// These two are drawn larger than their own tile, with the same bands and streaks.
				float big_=mark==5.?1.45:(mark==10.?1.5:1.);
				float r0=length(vent_xy)/big_;
				float alt_=alt/(mark==4.?1.:1.33);
				float cap=mark==4.?.44:(mark==5.?.325:.47);
				float gully=mark==4.?.2*(vnoise(vec3(place.x*21.,alt_*2.,place.z*21.))-.5):.09*sin(atan(vent_xy.y,vent_xy.x)*(mark==10.?11.:7.)+f1*5.);
				float hold=smoothstep(cap-.03,cap+.05,alt_+gully+.12*(f2-.5)-(mark==4.?1.5*max(0.,slope-.16+.12*(f1-.5)):0.));
				if(mark==5.){
					// Kibo's ice lies on the flat top and hangs a little way over the rim in uneven tongues.
					// Below it the snow streams down between the ribs, farther on one side than the other.
					vec2 way=normalize(vent_xy+1e-5);
					float tongue2=vnoise(vec3(normalize(vent_xy+1e-5)*2.3,2.))*.75+vnoise(vec3(normalize(vent_xy+1e-5)*4.7,5.))*.25;
					float rib=vnoise(vec3(way*11.,r0*2.5))*.6+vnoise(vec3(way*25.,r0*4.+7.))*.4;
					hold=1.-smoothstep(-.012,.016,r0-.155-.13*smoothstep(.2,.8,tongue2)-.2*(rib-.45)+.03*(f2-.5));
					// Bare ash about the crater, and a dark rim where the wind keeps the rock clean.
					hold*=1.-.9*smoothstep(.02,.0,abs(r0-.05+.05*(rib-.5))-.006)*smoothstep(.36,.56,vnoise(vec3(way*2.2,9.)));
					hold*=1.-.85*smoothstep(.5,.62,f1*.6+rib*.4)*smoothstep(.07,.1,r0);
				}
				if(mark==10.){
					// Fuji's white cap: whole at the crown, then long clean streaks with bare cinder between them.
					vec2 way=normalize(vent_xy+1e-5);
					float streak=vnoise(vec3(way*8.,r0*1.6))*.6+vnoise(vec3(way*19.,r0*2.5+3.))*.4;
					hold=1.-smoothstep(-.012,.012,r0-.165-.24*(streak-.45)+.02*(f2-.5));
					hold*=1.-.8*smoothstep(.62,.7,streak*.55+vnoise(vec3(way*31.,r0*3.))*.45)*smoothstep(.08,.16,r0);
				}
				vec3 was_=col;
				vec3 bare_rock=mark==4.?mix(vec3(.3,.31,.35),vec3(.55,.52,.47),f2):(mark==5.?mix(vec3(.17,.155,.17),vec3(.33,.28,.27),f2):mix(vec3(.23,.23,.28),vec3(.37,.34,.37),f2));
				float up_high=mark==5.?smoothstep(.2,.3,alt_):smoothstep(.14,.3,alt_);
				if(mark==5.){
					// Rainforest girdles the mountain, then heath, then bare cinder.
					col=mix(col,mix(vec3(.13,.21,.08),vec3(.27,.35,.14),f2)*(.8+.4*gd.b),.8*smoothstep(.02,.42,edge+.35*(f1-.5)+.2*(f2-.5))*smoothstep(.09,.13,alt_+.05*(f1-.5))*(1.-smoothstep(.17,.23,alt_+.06*(f2-.5))));
					col=mix(col,vec3(.45,.41,.27)*(.85+.3*gd.b),.6*smoothstep(.17,.22,alt_+.05*(f2-.5)));
				}
				col=mix(col,bare_rock*(.75+.5*gd.b),up_high*.8);
				if(mark==4.)col=mix(col,vec3(.74,.62,.44),up_high*.6*smoothstep(.05,.0,abs(alt_-.92+.05*(f2-.5))));
				col=mix(col,vec3(.9,.93,.97)*(.9+.12*gd.a),hold);
				// The cone wears the colours of the country at its foot.
				if(mark!=4.)col=mix(was_,col,smoothstep(.08,.55,edge+.4*(f1-.5)+.25*(f2-.5)));
			}
			if(mark==39.){
				// The Matterhorn: grey gneiss in tilted beds, a warm glow on the crown, and snow caught on every ledge.
				vec3 rock_=mix(vec3(.25,.25,.28),vec3(.56,.53,.50),f2*.5+gd.b*.5);
				rock_*=.76+.34*smoothstep(0.,.45,fract(alt*26.+place.x*3.+f1*1.6));
				rock_=mix(rock_,vec3(.66,.50,.36),.3*smoothstep(.46,.66,alt+.12*(f1-.5)));
				vec3 was_=col;
				float high_=smoothstep(.12,.2,alt+.08*(f2-.5));
				// Russet heath on the lower spurs.
				col=mix(col,mix(vec3(.30,.24,.13),vec3(.46,.33,.18),f2)*(.8+.4*gd.b),.75*smoothstep(.07,.11,alt+.04*(f1-.5)));
				col=mix(col,rock_,max(high_,smoothstep(.3,.45,slope)*smoothstep(.05,.1,alt)));
				float dust_=smoothstep(.40,.62,vnoise(vec3(place.x*30.,alt*44.+f1*3.,place.z*30.))*.55+gd.a*.2+f2*.3);
				float field_=1.-smoothstep(.26,.42,slope+.16*(f2-.5));
				col=mix(col,vec3(.90,.93,.97)*(.88+.16*gd.a),smoothstep(.17,.25,alt+.1*(f1-.5)+.06*(f2-.5))*max(field_,dust_*.95));
				// It gives way to the country round it in ragged tongues, never along the edge of the hex.
				col=mix(was_,col,smoothstep(.02,.4,edge+.4*(f1-.5)+.25*(f2-.5)));
			}
			if(mark==12.){
				// Heat bands of a hot spring: deep blue throat, turquoise, green, yellow, orange. Beyond the brim
				// mats of rust and ochre follow the runoff in thin branching streams and fade into the turf.
				// The lesser springs first, so that the great one lies over them.
				for(int k=2;k>=0;k--){
					vec3 spring_=k==0?vec3(0.,0.,1.):(k==1?vec3(.33,-.2,.5):vec3(-.25,.33,.4));
					vec2 from_=(vent_xy-spring_.xy)/spring_.z;
					float from0=length(from_);
					float ang=atan(from_.y,from_.x);
					float r=from0+(.02*(f2-.5)+.035*(f1-.5))*mix(1.,.7,step(.5,float(k)));
					vec3 ring_=vec3(cos(ang),sin(ang),0.);
					float ray=vnoise(ring_*3.4+vec3(f1*1.4,0.,from0*4.))*.5+vnoise(ring_*9.+vec3(0.,f1,from0*9.))*.3+f2*.2;
					vec3 hot=k==1?vec3(.02,.30,.42):vec3(.02,.13,.40);
					hot=mix(hot,vec3(.05,.42,.68),smoothstep(.05,.11,r));
					hot=mix(hot,vec3(.22,.70,.62),smoothstep(.115,.145,r));
					hot=mix(hot,vec3(.90,.80,.28),smoothstep(.15,.18,r));
					hot=mix(hot,vec3(.84,.44,.13),smoothstep(.185,.22,r));
					hot=mix(hot,vec3(.52,.27,.15),smoothstep(.23,.33,r));
					float reach_=.24+(k==0?.30:.16)*smoothstep(.42,.72,ray);
					float fade=1.-smoothstep(reach_-.12,reach_+.06,r);
					col=mix(col,hot,fade*mix(1.,.8,smoothstep(.2,.4,r)));
					puddle=max(puddle,1.-smoothstep(.13,.2,r));
				}
				snow=0.;
			}
			if(mark==13.){
				// Jungle on the crowns of the drowned hills; bare lime where they fall sheer to the water.
				float crown=smoothstep(.016,.045,alt)*(1.-smoothstep(.34,.62,slope+.3*(f2-.5)));
				col=mix(col,mix(vec3(.13,.25,.08),vec3(.30,.42,.15),f2)*(.75+.5*gd.b),crown);
				col*=mix(1.,.5,smoothstep(.022,.008,alt)*smoothstep(.0,.006,alt));
			}
			if(mark==11.||mark_nb==11.){
				// Columns of basalt: pale worn heads, dark sides, weed and wet stone near the sea.
				float col_=smoothstep(.45,.75,facies.w);
				vec3 head=mix(vec3(.31,.29,.27),vec3(.55,.50,.42),f2*.6+gd.b*.4);
				head=mix(head,vec3(.36,.36,.20),.4*smoothstep(.5,.7,f1));
				head=mix(head,vec3(.13,.13,.12),1.-smoothstep(.004,.022,alt));
				head=mix(head,vec3(.17,.16,.155),smoothstep(.07,.3,steep_face));
				col=mix(col,head,col_);
			}
			if(mark==19.&&chalk>.02){
				// Travertine as white as cotton, thinning out into the grass.
				vec3 lime=mix(vec3(.84,.83,.79),vec3(.97,.97,.95),f2*.6+gd.a*.4);
				lime=mix(lime,vec3(.80,.72,.58),.3*smoothstep(.6,.78,f1));
				col=mix(col,lime,smoothstep(.12,.6,chalk+.35*(f2-.5)+.3*(f1-.5)));
				// Water the colour of the sky stands in every basin of the travertine.
				float flat_=1.-smoothstep(.035,.10,slope);
				float brim=smoothstep(.42,.6,vnoise(place*31.)*.4+vnoise(place*11.)*.6+.12*flat_);
				vec3 poolc=mix(vec3(.38,.74,.80),vec3(.68,.88,.90),f2);
				col=mix(col,poolc,flat_*smoothstep(.55,.85,chalk)*(.15+.5*brim));
				puddle=max(puddle,.6*flat_*smoothstep(.55,.85,chalk)*brim);
				snow=0.;
			}
			if(mark==2.||mark==35.||mark==36.){
				// The faces of the great falls: brown basalt or grey dolomite in level courses, wet and mossed.
				float cut_=smoothstep(.16,.34,slope)*smoothstep(.0,.04,alt);
				vec3 face_=mark!=36.?mix(vec3(.22,.15,.11),vec3(.40,.27,.19),f2):mix(vec3(.30,.28,.25),vec3(.52,.48,.42),f2);
				face_*=.7+.45*smoothstep(0.,.4,fract(alt*34.+f1));
				face_=mix(face_,vec3(.16,.27,.09),(mark==2.?.2:.55)*smoothstep(.5,.72,vnoise(place*19.)));
				// Cut from the very rock of the country around: its colour rules, and the more so toward the border.
				float level_=.74+.4*smoothstep(0.,.4,fract(alt*34.+f1));
				col=mix(col,mix(col*level_,face_,.3*smoothstep(.05,.45,edge)),cut_*smoothstep(.0,.2,edge));
			}
			if(mark==37.||mark_nb==37.||mark==61.||mark_nb==61.){
				// Yosemite: pale granite, polished and streaked black where water runs, over deep green meadow.
				float w=(mark==37.||mark==61.?1.-sh:0.)+(mark_nb==37.||mark_nb==61.?sh:0.);
				float wall_=smoothstep(.10,.30,slope);
				float drip=vnoise(vec3(place.x*31.,alt*3.,place.z*31.))*.6+vnoise(vec3(place.x*67.,alt*5.,place.z*67.))*.4;
				vec3 gran=mix(vec3(.62,.60,.57),vec3(.90,.87,.81),f2*.6+gd.b*.4);
				gran=mix(gran,vec3(.66,.56,.45),.5*smoothstep(.5,.7,f1));
				gran=mix(gran,vec3(.25,.25,.26),.6*smoothstep(.56,.74,drip)*smoothstep(.2,.45,slope));
				float bald=max(wall_,smoothstep(.16,.24,alt)*smoothstep(.44,.60,f1*.7+f2*.3));
				bald=max(bald,smoothstep(.42,.5,alt));
				col=mix(col,gran,w*bald*.95);
			}
			if((mark==38.||mark_nb==38.)&&alt>.001){
				// Galápagos: mossy uplands in the mist, dry scrub below, bare black lava at the shore and in the craters.
				vec3 dry_=mix(mix(vec3(.46,.41,.27),vec3(.62,.55,.37),f2),vec3(.42,.27,.18),.55*smoothstep(.5,.7,f1));
				dry_=mix(dry_,vec3(.33,.40,.17),.6*smoothstep(.5,.66,f2*.6+(1.-f1)*.4));
				vec3 wet_=mix(vec3(.15,.31,.10),vec3(.38,.51,.18),f2*.6+gd.a*.4);
				vec3 up_=mix(dry_,wet_,smoothstep(.03,.062,alt+.03*(f1-.5)))*(.8+.4*gd.b);
				up_=mix(up_,vec3(.36,.28,.22)*(.8+.4*gd.b),.7*smoothstep(.4,.65,slope));
				vec3 flow_=mix(vec3(.10,.095,.095),vec3(.27,.23,.20),f2*.5+gd.b*.5);
				up_=mix(up_,flow_,smoothstep(.3,.65,facies.w+.3*(f2-.5)));
				up_=mix(up_,mix(vec3(.88,.80,.64),vec3(.82,.60,.46),smoothstep(.55,.7,f1)),smoothstep(.25,.7,chalk)*(1.-smoothstep(.014,.022,alt)));
				up_=mix(up_,flow_*.8,(1.-smoothstep(.004,.016,alt))*(1.-smoothstep(.1,.4,chalk))*.8);
				col=mix(col,up_,smoothstep(.001,.008,alt));
			}
			if(mark==40.){
				float high=mark==39.?.17:.13;
				// Alpine rock: slate and gneiss in slanting beds on the Matterhorn, pale rose granite in Paine.
				float tilt=alt*24.+dot(place,vec3(3.1,1.7,-2.3))+f1*2.2;
				vec3 rock_=mark==39.?mix(vec3(.30,.28,.28),vec3(.52,.47,.41),f2*.62+.16*smoothstep(.2,.7,fract(tilt*.4))+.22*vnoise(place*23.))
					:mix(vec3(.44,.42,.41),vec3(.74,.67,.61),f2*.6+.4*vnoise(vec3(place.x*43.,alt*4.,place.z*43.)));
				if(mark==40.)rock_=mix(rock_,mix(vec3(.10,.10,.12),vec3(.22,.21,.22),f2),smoothstep(.25,.6,facies.w));
				float bare_=max(smoothstep(high,high+.10,alt+.10*(f1-.5)),smoothstep(.22,.4,slope));
				col=mix(col,rock_*(.78+.42*gd.b),bare_);
				// Snow lies wherever a ledge or a couloir will hold it, and spreads into glaciers below the walls.
				float ledge_=mark==39.?1.-smoothstep(.36,.56,slope+.30*(f2-.5)+.16*(f1-.5)):1.-smoothstep(.16,.34,slope+.16*(f2-.5));
				float hold=ledge_*smoothstep(high+.06,high+.17,alt+.10*(f1-.5));
				if(mark==40.)hold=max(hold,smoothstep(.78,.92,facies.y+.08*(f2-.5))*(1.-.8*smoothstep(.50,.66,slope+.30*(f2-.5)+.16*(f1-.5))));
				if(mark==39.)hold=max(hold,.8*smoothstep(.5,.72,vnoise(vec3(vent_xy*24.,alt*5.))*.6+f2*.4)*smoothstep(.28,.45,alt));
				col=mix(col,vec3(.90,.93,.97)*(.9+.12*gd.a),hold*(1.-.7*smoothstep(.25,.6,facies.w)));
			}
			if(mark==41.){
				// Li: woods down to the water on every hill, grey limestone where they are too steep to root.
				float hill_=smoothstep(.075,.12,alt);
				float bare_=.8*smoothstep(.70,.88,slope+.40*(f2-.5));
				vec3 lime=mix(vec3(.44,.44,.40),vec3(.70,.67,.58),f2)*(.75+.35*vnoise(vec3(place.x*37.,alt*3.,place.z*37.)));
				vec3 leaf=mix(vec3(.12,.27,.10),vec3(.30,.45,.17),f2)*(.72+.55*gd.b);
				col=mix(col,mix(leaf,lime,bare_),hill_);
			}
			if(mark==42.){
				// Lysefjord: grey gneiss in long horizontal joints, stained dark by rain, with heather in the hollows on top.
				float wall_=smoothstep(.16,.34,slope);
				float drip=vnoise(vec3(place.x*33.,alt*2.,place.z*33.));
				vec3 gneiss=mix(vec3(.46,.45,.45),vec3(.76,.73,.69),f2*.6+gd.b*.4)*(.74+.34*smoothstep(0.,.3,fract(alt*17.+f1*1.3)));
				gneiss=mix(gneiss,vec3(.20,.20,.21),.55*smoothstep(.52,.72,drip)*wall_);
				float top_=(1.-wall_)*smoothstep(.10,.18,alt);
				col=mix(col,gneiss,max(wall_,top_*smoothstep(.36,.54,f2*.4+f1*.6)));
				col*=mix(1.,.55,wall_*smoothstep(.03,.0,alt));
			}
			if(mark==43.&&chalk<.02){
				// The floor of the grove: moss and fallen leaves in green shade.
				col=mix(col,mix(vec3(.16,.24,.08),vec3(.34,.33,.14),f2)*(.8+.4*gd.b),.75*(1.-smoothstep(.40,.60,r0+.10*(f1-.5))));
			}
			if(mark==44.){
				// Crater Lake: grey and rust pumice in bedded walls, old snow under the rim, woods lower down.
				float in_=1.-smoothstep(.34,.38,r0);
				vec3 pum=mix(vec3(.36,.32,.29),vec3(.60,.53,.45),f2)*(.75+.4*smoothstep(0.,.35,fract(alt*30.+f1*1.5)));
				pum=mix(pum,vec3(.50,.27,.19),.45*smoothstep(.58,.72,f1));
				float bare_=max(in_*smoothstep(.14,.17,r0),smoothstep(.27,.36,alt+.10*(f2-.5)));
				col=mix(col,pum,bare_);
				float old=smoothstep(.28,.35,alt+.16*(f1-.5)+.08*(f2-.5))*(1.-smoothstep(.18,.34,slope));
				col=mix(col,vec3(.90,.93,.97)*(.9+.12*gd.a),old*.92);
			}
			if(mark==31.||mark_nb==31.){
				// The Eye of the Sahara: cream quartzite on the ridges, blue-grey and rust in the hollows, sand over all of it.
				vec3 crest_=mix(vec3(.74,.62,.46),vec3(.93,.85,.70),f2*.7+gd.b*.3);
				vec3 hollow=mix(mix(vec3(.38,.41,.42),vec3(.55,.53,.48),f2),vec3(.62,.38,.24),smoothstep(.45,.7,f1));
				col=mix(col,hollow*(.85+.25*gd.b),.8*smoothstep(.15,.5,facies.w));
				col=mix(col,crest_,.9*smoothstep(.2,.7,chalk));
				col=mix(col,vec3(.86,.66,.42)*(.9+.2*gd.b),.55*smoothstep(.55,.75,f1*.6+f2*.4)*(1.-smoothstep(.06,.16,slope)));
			}
			if(mark==45.){
				// Kiama: dark latite in upright columns, wet and black near the water, turf on the headland behind.
				float dark_=max(smoothstep(.14,.32,slope),smoothstep(.45,.75,facies.w))*smoothstep(-.05,.3,edge+.25*(f1-.5)+step(alt,.05));
				float rib=vnoise(vec3(place.x*58.,alt*3.,place.z*58.));
				vec3 lat_=mix(vec3(.15,.145,.15),vec3(.40,.37,.34),f2*.5+rib*.5)*(.8+.35*gd.b);
				lat_=mix(lat_,vec3(.45,.33,.20),.35*smoothstep(.55,.75,f1));
				lat_*=mix(.5,1.,smoothstep(.005,.04,alt));
				col=mix(col,lat_,dark_);
				puddle=max(puddle,.35*dark_*(1.-smoothstep(.04,.12,slope))*smoothstep(.5,.7,f1));
			}
			if(mark==46.){
				float into=smoothstep(.0,.55,edge+.35*(f1-.5)+.12*(f2-.5));
				// Rio: bald granite streaked with dark lichen where it is too steep for trees, forest elsewhere, pale beaches.
				float bare_=smoothstep(.42,.66,slope+.22*(f2-.5));
				float drip=vnoise(vec3(place.x*37.,alt*2.5,place.z*37.));
				vec3 gran=mix(vec3(.47,.42,.38),vec3(.76,.69,.61),f2*.6+gd.b*.4);
				gran=mix(gran,vec3(.20,.19,.18),.65*smoothstep(.5,.72,drip));
				vec3 leaf=mix(vec3(.15,.27,.08),vec3(.36,.46,.17),f2)*(.74+.5*gd.b);
				col=mix(col,leaf,.72*into*smoothstep(.02,.045,alt));
				col=mix(col,gran,bare_*smoothstep(.03,.06,alt));
				col=mix(col,vec3(.93,.86,.70)*(.92+.12*gd.b),smoothstep(.0,.004,alt)*(1.-smoothstep(.013,.022,alt+.006*(f2-.5)))*(1.-bare_));
			}
			if(mark==66.||mark_nb==66.){
				// Acadia: a forest floor that turns with the year, blueberry barrens like embers on the domes, and granite pink as salmon.
				float near_=(mark==66.?1.-sh:0.)+(mark_nb==66.?sh:0.);
				float in_=smoothstep(.12,.95,near_+.55*(f1-.5)+.25*(f2-.5));
				float hemi_=sign(place.y);
				float fall_=clamp(-cos(season)*hemi_*1.4,0.,1.);
				float spring_=max(0.,cos(season)*hemi_);
				vec3 floor_=mix(vec3(.13,.25,.09),vec3(.32,.42,.15),f2)*(.8+.4*gd.b);
				floor_=mix(floor_,floor_*vec3(1.05,1.35,.8),spring_*.6);
				vec3 ember=mix(mix(vec3(.42,.17,.10),vec3(.56,.32,.14),smoothstep(.3,.6,f1)),vec3(.60,.50,.22),smoothstep(.55,.8,f2));
				floor_=mix(floor_,ember*(.8+.35*gd.b),fall_*.6);
				vec3 rock_=mix(vec3(.56,.46,.41),vec3(.78,.67,.60),f2*.5+gd.b*.5);
				rock_=mix(rock_,vec3(.40,.38,.37),.45*smoothstep(.55,.75,f1));
				rock_*=.82+.25*vnoise(vec3(place.x*55.,alt*70.,place.z*55.));
				float bald=smoothstep(.19,.25,alt+.06*(f1-.5))*smoothstep(.35,.6,f2*.6+gd.a*.4);
				float ledge=max(max(smoothstep(.36,.58,slope+.12*(f2-.5)),smoothstep(.2,.6,facies.w)),bald*.85);
				vec3 land_=mix(floor_,rock_,ledge);
				land_=mix(land_,mix(vec3(.15,.13,.11),vec3(.40,.31,.12),f2),(1.-smoothstep(.012,.026,alt+.01*(f2-.5)))*ledge*.85);
				col=mix(col,land_,in_*.94*smoothstep(-.004,.004,alt));
			}
			if(mark==68.){
				// Yoshino: a woodland floor with the seasons in it, and in spring a snow of fallen petals.
				float in_=smoothstep(-.05,.4,edge+.4*(f1-.5)+.2*(f2-.5));
				float side_=place.y<0.?0.:PI;
				float phase_=mod(season+side_,6.28319)-PI;
				vec3 floor_=mix(vec3(.16,.27,.10),vec3(.38,.46,.18),f2)*(.8+.4*gd.b);
				floor_=mix(floor_,mix(vec3(.50,.26,.10),vec3(.70,.45,.17),f2)*(.8+.35*gd.b),clamp(-cos(season)*sign(place.y)*1.4,0.,1.)*.75);
				float fallen_=smoothstep(-.4,.15,phase_)*(1.-smoothstep(.7,1.15,phase_));
				floor_=mix(floor_,mix(vec3(.90,.62,.72),vec3(.98,.86,.90),gd.a),fallen_*smoothstep(.38,.62,f2*.6+gd.b*.4)*.8);
				col=mix(col,floor_,in_*.92*smoothstep(-.004,.004,alt));
			}
			if(mark==67.){
				// The cenote: honeyed limestone, wet and black in long streaks, with green spilling over the brink.
				float hole_=smoothstep(.2,.7,facies.w);
				vec3 lime_=mix(vec3(.50,.44,.34),vec3(.84,.77,.62),f2*.5+gd.b*.5)*(.75+.35*vnoise(vec3(place.x*20.,alt*40.,place.z*20.)));
				float drip_=vnoise(vec3(place.x*75.,alt*4.,place.z*75.));
				lime_=mix(lime_,vec3(.20,.19,.16),.7*smoothstep(.52,.72,drip_));
				lime_=mix(lime_,mix(vec3(.10,.26,.07),vec3(.30,.50,.14),f2),.95*smoothstep(.45,.6,drip_*.6+f1*.4+.35*smoothstep(.03,.13,alt)-.04));
				float flat_=1.-smoothstep(.15,.4,slope);
				lime_=mix(lime_,vec3(.22,.68,.66),flat_*(1.-smoothstep(-.03,.0,alt)));
				col=mix(col,lime_,hole_);
			}
			if(mark==65.||mark_nb==65.){
				// Iceland: the tundra of the far north with its seasons, broken by basalt, black lava and blue-white ice.
				float in_=smoothstep(.002,.01,alt)*(mark==65.?1.:.9);
				// About the volcano the ground is green pasture on old ash.
				vec3 lawn_=mix(vec3(.19,.33,.08),vec3(.41,.53,.17),f2*.6+gd.b*.4)*(.85+.3*gd.a);
				lawn_=mix(lawn_,vec3(.52,.47,.25),.5*max(0.,winter));
				vec3 land_=mix(lawn_,col,mark==65.?smoothstep(.15,.5,facies.y):1.);
				float bed_=.55+.6*vnoise(vec3(place.x*18.,alt*48.,place.z*18.));
				land_=mix(land_,mix(vec3(.20,.19,.19),vec3(.42,.39,.36),f2)*bed_,smoothstep(.42,.7,slope+.15*(f2-.5))*.92);
				vec3 lava_=mix(vec3(.06,.06,.065),vec3(.20,.19,.19),f2*.5+gd.b*.5);
				land_=mix(land_,mix(lava_,land_,.75*smoothstep(.45,.62,f1)*smoothstep(.03,.05,alt)),smoothstep(.2,.6,facies.w));
				// In winter snow covers the whole island. Only the steepest rock and the wet black sand stay bare.
				float white_=smoothstep(.1,.6,max(0.,winter)+.3*(f1-.5)+.15*(f2-.5))*(1.-smoothstep(.34,.6,slope+.12*(f2-.5)))*smoothstep(.006,.022,alt);
				land_=mix(land_,vec3(.89,.92,.96)*(.9+.12*gd.a),white_*.94);
				float frost_=smoothstep(1.,1.2,facies.y);
				vec3 ice_=mix(vec3(.90,.95,.99),vec3(.62,.80,.90),smoothstep(.12,.4,slope)*.8+.2*f2);
				ice_=mix(ice_,vec3(.40,.44,.48),.35*smoothstep(.62,.75,vnoise(place*70.))*smoothstep(1.3,1.1,facies.y));
				col=mix(col,mix(land_,ice_,frost_),in_);
			}
			if(mark==69.||mark_nb==69.){
				// Hawaii: rain forest below, brown cinder uplands above, black lava running down through both.
				float in_=smoothstep(.001,.008,alt);
				// The low ground is the same as under any jungle.
				vec3 lush_=mix(vec3(.13,.25,.07),vec3(.33,.45,.15),f2*.6+gd.b*.4)*(.85+.3*gd.a);
				vec3 tan_=mix(vec3(.38,.37,.17),vec3(.36,.26,.18),smoothstep(.06,.17,alt+.03*(f1-.5)))*(.8+.35*f2);
				vec3 land_=mix(lush_,tan_,smoothstep(.15,.75,redrock+.35*(f1-.5)+.15*(f2-.5)));
				land_=mix(land_,mix(vec3(.16,.14,.13),vec3(.33,.28,.24),f2),smoothstep(.45,.75,slope+.15*(f2-.5))*.85);
				land_=mix(land_,mix(vec3(.085,.075,.075),vec3(.22,.18,.165),f2*.5+gd.b*.5),smoothstep(.25,.7,facies.w+.25*(f2-.5)));
				// Snow lies on Mauna Kea in winter.
				land_=mix(land_,vec3(.92,.94,.97),smoothstep(.45,.75,chalk*max(0.,winter)+.3*(f2-.5)));
				col=mix(col,land_,in_);
			}
			if(mark==53.||mark_nb==53.){
				// The islands of the Amazon's mouth are mud under jungle.
				vec3 isle_=mix(vec3(.13,.22,.07),vec3(.27,.36,.12),f2*.6+gd.b*.4);
				col=mix(col,isle_,smoothstep(.006,.016,alt)*(1.-smoothstep(.05,.09,alt))*.85);
			}
			if(mark==63.){
				// Old Faithful: pale sinter that frays into the grass, darker where the water runs away.
				vec3 sinter=mix(vec3(.70,.67,.61),vec3(.91,.89,.85),f2*.55+gd.b*.45);
				sinter=mix(sinter,vec3(.55,.52,.42),.5*smoothstep(.5,.7,f1));
				float fray=smoothstep(.12,.55,chalk+.5*(f2-.5)+.25*(gd.b-.5));
				// Grass yellowed by the steam, then the pan, bleached at its rim and wet and grey about the vent.
				col=mix(col,mix(vec3(.60,.54,.26),vec3(.72,.65,.38),f2)*(.85+.3*gd.a),.8*smoothstep(.0,.12,chalk));
				float wet_=1.-smoothstep(.1,.3,r0+.14*(f1-.5)+.1*(f2-.5));
				sinter=mix(sinter,mix(vec3(.40,.40,.41),vec3(.74,.74,.74),smoothstep(.3,.7,f2*.6+gd.b*.4)),.75*wet_);
				col=mix(col,sinter,fray*.92);
				// The threads of run-off are wet stone, grey and tan. Colour belongs to the prismatic spring.
				vec3 mat_=mix(vec3(.47,.43,.37),vec3(.62,.55,.45),f2);
				col=mix(col,mat_,smoothstep(.12,.5,redrock)*.7);
			}
			if(mark==64.||mark_nb==64.){
				// The Dead Sea: the desert itself runs down to it. Bright teal rims the deep water, and salt lies white along the edge.
				vec3 lake_=mix(vec3(.10,.86,.80),vec3(.02,.33,.47),smoothstep(.38,.8,redrock));
				col=mix(col,lake_,smoothstep(.04,.2,redrock));
				col=mix(col,vec3(.97,.97,.95)*(.9+.12*gd.a),smoothstep(.2,.7,chalk));
			}
			if(mark==62.||mark_nb==62.){
				// The Okavango: papyrus green along the water, gold grass away from it, and salt-white hearts to the islands.
				float in_=mark==62.?smoothstep(-.02,.3,edge+.25*(f1-.5)):0.;
				vec3 reed_=mix(vec3(.17,.31,.08),vec3(.40,.52,.15),f2)*(.8+.4*gd.b);
				vec3 straw_=mix(vec3(.55,.49,.22),vec3(.72,.63,.33),f2)*(.85+.3*gd.a);
				vec3 bank_=mix(reed_,straw_,smoothstep(.5,.72,f1*.75+f2*.25));
				bank_=mix(bank_,vec3(.86,.82,.72),.75*smoothstep(.3,.8,chalk));
				col=mix(col,bank_,in_*.85);
			}
			if(mark==61.||mark_nb==61.){
				// Thor wears Yosemite's granite, with old snow lying on the heights.
				float near_=(mark==61.?1.-sh:0.)+(mark_nb==61.?sh:0.);
				// The great face is dark, streaked and bare; snow lies unbroken on the long back.
				float sheer_=smoothstep(.36,.6,slope+.16*(f2-.5))*smoothstep(.06,.16,alt);
				float seam_=vnoise(vec3(place.x*95.,alt*7.,place.z*95.));
				col=mix(col,mix(vec3(.27,.28,.31),vec3(.47,.46,.46),f2*.4+seam_*.6),near_*sheer_*.88);
				float drift_=smoothstep(.17,.28,alt+.12*(f1-.5)+.08*(f2-.5))*(1.-smoothstep(.3,.45,slope+.14*(f2-.5)));
				col=mix(col,vec3(.88,.92,.96)*(.86+.2*gd.a),near_*drift_);
			}
			if((abs(mark-60.)<.4||abs(mark_nb-60.)<.4)&&alt>.001){
				// Krakatoa: green again on the old rim, bands of ash and lava in the great cut, bare black on the child.
				vec3 leaf_=mix(vec3(.10,.22,.08),vec3(.27,.38,.13),f2)*(.78+.45*gd.b);
				float cut_=max(smoothstep(.2,.6,redrock),smoothstep(.5,.75,slope+.15*(f2-.5)));
				float band_=fract(alt*34.+f1*1.2);
				vec3 wall_=mix(vec3(.24,.20,.18),mix(vec3(.55,.40,.31),vec3(.42,.38,.35),f1),smoothstep(.25,.6,band_))*(.75+.4*f2);
				col=mix(col,leaf_,smoothstep(.008,.02,alt));
				col=mix(col,vec3(.20,.19,.19)*(.8+.4*gd.a),1.-smoothstep(.006,.016,alt));
				col=mix(col,wall_,cut_*.92);
				float new_=smoothstep(.2,.55,facies.w);
				vec3 clinker=mix(vec3(.055,.052,.055),vec3(.20,.18,.17),f2*.6+gd.b*.4);
				clinker=mix(clinker,vec3(.42,.24,.13),.55*smoothstep(.085,.125,alt)*smoothstep(.35,.6,f1));
				col=mix(col,clinker,new_);
			}
			if(abs(mark-59.)<.4||abs(mark_nb-59.)<.4){
				// Bromo: a grey sea of sand, pale fluted ash on the cones, brown clinker, green only up the outer walls.
				float in_=smoothstep(.15,.6,facies.w);
				vec3 ash_=mix(vec3(.40,.375,.35),vec3(.60,.565,.52),f2*.6+gd.b*.4)*(.88+.2*sin(dot(place,vec3(160.,40.,130.))+f1*9.)*.5);
				vec3 cone_=mix(vec3(.27,.24,.22),vec3(.52,.47,.42),f2*.5+.5*vnoise(vec3(place.x*66.,alt*4.,place.z*66.)));
				// Grass and fern climb the ribs right up to the caps; only the gullies and the mouths stay ash.
				vec3 fern_=mix(vec3(.15,.28,.08),vec3(.36,.47,.17),f2)*(.8+.4*gd.b);
				cone_=mix(cone_,fern_,.78*smoothstep(.30,.50,f1*.55+f2*.3+.7*max(0.,alt-.08))*smoothstep(.04,.075,alt));
				col=mix(col,mix(ash_,cone_,max(smoothstep(.1,.24,slope),smoothstep(.1,.15,alt))),in_);
				// The caldera wall: bare grey bluffs inside, fern and grass over its crest and down its back.
				float wall_=(1.-in_)*(mark==59.?smoothstep(.0,.2,edge+.1*(f1-.5)):0.)*smoothstep(.1,.35,slope+.2*(f2-.5));
				col=mix(col,mix(vec3(.19,.28,.10),vec3(.38,.46,.19),f2),wall_*.7);
			}
			if(abs(mark-47.)<.4||abs(mark_nb-47.)<.4){
				// Parícutin: soot-black ash and clinker, rusted and yellowed round the vent.
				float ash=smoothstep(.18,.55,facies.w+.15*(f2-.5));
				vec3 cinder=mix(vec3(.075,.07,.07),vec3(.23,.20,.185),f2*.6+gd.b*.4);
				cinder=mix(cinder,vec3(.40,.20,.12),mark==47.?.75*(1.-smoothstep(.09,.30,r0+.07*(f1-.5))):0.);
				cinder=mix(cinder,vec3(.70,.62,.36),mark==47.?.5*(1.-smoothstep(.03,.15,r0+.05*(f2-.5))):0.);
				cinder=mix(cinder,vec3(.24,.30,.14),.35*smoothstep(.62,.8,f1)*smoothstep(.67,.9,r0));
				col=mix(col,cinder,ash);
			}
			if(mark==48.||mark_nb==48.){
				// Chocolate Hills: dry grass, brown as cocoa, over limestone. The flats between stay green.
				float hill_=smoothstep(.03,.24,redrock);
				vec3 choc=mix(vec3(.30,.215,.115),vec3(.45,.35,.20),f2*.45+gd.b*.3);
				choc=mix(choc,vec3(.38,.40,.17),.55*smoothstep(.42,.75,f1));
				col=mix(col,choc,hill_*.9);
				col=mix(col,mix(vec3(.17,.33,.09),vec3(.38,.52,.18),f2)*(.8+.4*gd.b),(1.-hill_)*.75*(mark==48.?smoothstep(.0,.4,edge+.2*(f1-.5)):0.));
			}
			if(mark==49.&&alt>.003){
				// Socotra: buff limestone and thin scrub, rose granite in the needles, snow-white sand in the south.
				vec3 lime=mix(vec3(.58,.49,.37),vec3(.82,.74,.60),f2*.6+gd.b*.4)*(.82+.25*smoothstep(0.,.3,fract(alt*40.+f1)));
				lime=mix(lime,mix(vec3(.27,.34,.15),vec3(.45,.48,.24),f2),.6*smoothstep(.46,.64,f1)*(1.-smoothstep(.2,.4,slope)));
				vec3 needle=mix(vec3(.42,.34,.31),vec3(.70,.60,.55),f2);
				col=mix(col,lime,smoothstep(.003,.010,alt));
				col=mix(col,needle*(.75+.45*gd.b),smoothstep(.12,.16,alt));
				col=mix(col,vec3(.97,.94,.86),smoothstep(.6,.85,chalk));
			}
			if(mark==52.&&alt>.003){
				// Jeju: canola in flower behind black stone walls, tangerine groves, autumn woods and pine above, bare crags, black shores.
				vec3 field=mix(vec3(.30,.41,.13),vec3(.50,.55,.22),f2)*(.82+.35*gd.b);
				vec3 cell_=place*31.+vec3(f1,f2,f1)*1.4;
				float lot=hash(floor(cell_));
				vec3 wall_=abs(fract(cell_)-.5);
				float low_=1.-smoothstep(.045,.075,alt+.03*(f1-.5));
				field=mix(field,vec3(.93,.76,.09)*(.86+.3*gd.b),low_*step(.58,lot)*smoothstep(.35,.5,f1+.25*f2));
				field=mix(field,vec3(.17,.16,.15),low_*.75*near_d*smoothstep(.455,.49,max(wall_.x,wall_.z)));
				vec3 wood=mix(vec3(.08,.20,.08),vec3(.20,.33,.13),f2);
				float turn_=vnoise(place*21.);
				wood=mix(wood,mix(vec3(.58,.24,.09),vec3(.72,.50,.13),f2),.8*smoothstep(.46,.68,turn_)*smoothstep(.07,.12,alt));
				wood*=.78+.45*gd.b;
				col=mix(col,field,.95*smoothstep(.008,.018,alt));
				col=mix(col,wood,.93*smoothstep(.055,.085,alt+.04*(f1-.5)));
				col=mix(col,mix(vec3(.28,.38,.13),vec3(.46,.52,.22),f2)*(.85+.3*gd.b),.85*smoothstep(.15,.18,alt+.03*(f1-.5)));
				float stone_=smoothstep(.34,.6,slope+.22*(f2-.5))*smoothstep(.03,.05,alt);
				col=mix(col,mix(vec3(.27,.25,.24),vec3(.62,.58,.53),f2*.6+gd.b*.4)*(.6+.55*vnoise(vec3(place.x*61.,alt*5.,place.z*61.))),stone_*.9);
				float post_=smoothstep(.25,.6,facies.w);
				col=mix(col,mix(vec3(.10,.10,.105),vec3(.30,.29,.28),f2*.5+.5*vnoise(vec3(place.x*90.,alt*3.,place.z*90.)))*mix(.6,1.,smoothstep(.0,.03,alt)),post_*(1.-smoothstep(.054,.07,alt)));
			}
			if(mark==54.&&alt>.003){
				// Komodo: lion-coloured grass on every ridge, green only in the gullies, and a beach stained by red coral.
				vec3 grass_=mix(vec3(.50,.38,.16),vec3(.80,.66,.34),f2*.6+gd.b*.4);
				grass_=mix(grass_,vec3(.30,.36,.13),.75*smoothstep(.5,.68,f1)*(1.-smoothstep(.05,.11,alt)));
				grass_=mix(grass_,vec3(.40,.30,.22)*(.8+.4*gd.b),smoothstep(.45,.8,slope)*.7);
				col=mix(col,grass_,smoothstep(.006,.016,alt));
				col=mix(col,vec3(.96,.70,.66)*(.92+.12*gd.a),smoothstep(.35,.7,chalk)*(1.-smoothstep(.016,.028,alt)));
			}
			if(mark==55.&&alt>.003){
				// Palawan: rain forest down to white sand, grey karst where the forest cannot hold.
				vec3 wood=mix(vec3(.08,.22,.07),vec3(.24,.42,.14),f2)*(.8+.45*gd.b);
				vec3 karst_=mix(vec3(.30,.31,.30),vec3(.68,.67,.62),f2*.55+gd.b*.45)*(.7+.45*vnoise(vec3(place.x*60.,alt*6.,place.z*60.)));
				col=mix(col,wood,smoothstep(.008,.02,alt));
				col=mix(col,karst_,max(smoothstep(.55,.95,slope)*.75,smoothstep(.2,.5,facies.w)*smoothstep(.2,.5,slope)));
				col=mix(col,vec3(.97,.94,.85),smoothstep(.3,.7,chalk)*(1.-smoothstep(.014,.024,alt)));
			}
			if(mark==56.||mark_nb==56.){
				// Moher: thin beds of flagstone and dark shale, ledges green with thrift, wet black feet.
				float wall_=smoothstep(.08,.35,facies.w)*smoothstep(.08,.26,slope+.1*(f2-.5));
				// The beds differ in thickness and tone, pinch out along the cliff, and are cut by joints and falls of rock.
				float lay_=alt*27.+1.5*vnoise(place*7.)+.5*f1;
				float bed0=hash(vec3(floor(lay_),7.,2.));
				float line_=smoothstep(0.,.3,fract(lay_))*smoothstep(1.,.75,fract(lay_));
				float joint_=vnoise(vec3(place.x*75.,alt*9.,place.z*75.));
				float scar_=vnoise(place*vec3(17.,9.,17.));
				vec3 bed_=mix(vec3(.17,.155,.145),vec3(.50,.45,.37),clamp(.16+.26*bed0+.42*joint_+.3*(scar_-.5)+.2*(f2-.5),0.,1.));
				bed_*=mix(1.,.72+.28*line_,smoothstep(.35,.65,vnoise(place*vec3(23.,41.,23.))));
				bed_=mix(bed_,vec3(.29,.38,.16),.7*smoothstep(.52,.72,f1*.6+scar_*.4)*(1.-smoothstep(.5,1.1,slope))*smoothstep(.05,.1,alt));
				bed_*=mix(.5,1.,smoothstep(.0,.05,alt))*(.8+.35*gd.b);
				vec3 turf=mix(vec3(.24,.38,.13),vec3(.45,.56,.23),f2)*(.85+.3*gd.b);
				col=mix(col,turf,.6*(1.-wall_)*smoothstep(.0,.5,mark==56.?edge+.3*(f1-.5):0.));
				col=mix(col,bed_,wall_);
			}
			if(mark==57.||mark_nb==57.){
				// Milford: beech and fern on anything short of sheer, dark wet gneiss streaked by water, snow above.
				float in_=mark==57.?smoothstep(-.05,.35,edge+.3*(f1-.5)):0.;
				vec3 wood=mix(vec3(.07,.17,.08),vec3(.21,.33,.14),f2)*(.8+.4*gd.b);
				vec3 wall_=mix(vec3(.20,.21,.22),vec3(.46,.46,.45),f2*.5+.5*vnoise(vec3(place.x*70.,alt*5.,place.z*70.)));
				wall_=mix(wall_,vec3(.75,.78,.80),.35*smoothstep(.72,.85,vnoise(vec3(place.x*90.,alt*2.,place.z*90.))));
				float sheer=smoothstep(.9,1.7,slope+.5*(f1-.5));
				float high_=smoothstep(.20,.27,alt+.05*(f2-.5));
				col=mix(col,mix(wood,wall_,max(sheer,high_)),in_*(1.-smoothstep(.4,.8,facies.x)));
			}
			if(mark==58.){
				// Land's End: honey and rose granite, split and rounded, over white-gold sand.
				float crag_=smoothstep(.12,.4,redrock);
				vec3 gran=mix(vec3(.50,.36,.25),vec3(.88,.72,.54),f2*.55+gd.b*.45)*(.72+.42*vnoise(place*40.));
				gran=mix(gran,vec3(.93,.90,.84),.35*smoothstep(.62,.8,f1)*smoothstep(.06,.1,alt));
				gran*=mix(.55,1.,smoothstep(.004,.03,alt));
				col=mix(col,vec3(.93,.83,.64)*(.94+.1*gd.a),.85*smoothstep(.2,.6,chalk)*(1.-crag_));
				col=mix(col,gran,crag_);
			}
			if(mark==53.){
				// The Amazon: leaf mould and fern under the trees, red-brown mud where the flood has been.
				col=mix(col,mix(vec3(.10,.22,.07),vec3(.26,.40,.13),f2)*(.8+.4*gd.b),.7*smoothstep(.0,.5,edge+.3*(f1-.5)));
			}
			if(abs(mark-50.)<.4||abs(mark_nb-50.)<.4){
				// Vesuvius: ash grey and rose cinders on the cone, old lava streaks, woods and vines up to its foot.
				float up_=smoothstep(.2,.5,facies.w);
				vec3 ash=mix(vec3(.27,.23,.215),vec3(.52,.44,.39),f2*.6+gd.b*.4);
				ash=mix(ash,vec3(.44,.27,.21),.5*smoothstep(.5,.7,f1));
				ash=mix(ash,vec3(.16,.15,.15),.5*smoothstep(.58,.74,vnoise(place*vec3(29.,5.,29.))));
				col=mix(col,ash,up_);
			}
			if(mark==51.||mark_nb==51.){
				// Table Mountain: grey sandstone in level courses, fynbos on the slopes and on the flat top.
				float w=(mark==51.?1.-sh:0.)+(mark_nb==51.?sh:0.);
				float wall_=smoothstep(.20,.42,slope+.12*(f2-.5))*smoothstep(.07,.12,alt);
				float bed_=fract(alt*31.+f1*1.2);
				vec3 sand=mix(vec3(.40,.34,.27),vec3(.78,.67,.50),f2*.55+gd.b*.45)*(.70+.42*smoothstep(0.,.3,bed_));
				sand=mix(sand,vec3(.24,.24,.24),.5*smoothstep(.55,.75,vnoise(vec3(place.x*41.,alt*3.,place.z*41.))));
				vec3 fyn=mix(vec3(.25,.33,.17),vec3(.47,.50,.30),f2)*(.8+.4*gd.b);
				fyn=mix(fyn,vec3(.50,.36,.19),.55*smoothstep(.52,.7,f1));
				fyn=mix(fyn,vec3(.63,.60,.53),.4*smoothstep(.62,.76,f2));
				col=mix(col,mix(fyn,sand,wall_),w*smoothstep(.03,.09,alt));
			}
			if(mark==17.||mark_nb==17.){
				float in17=(mark==17.?1.-sh:0.)+(mark_nb==17.?sh:0.);
				// Tepui walls: pink-grey sandstone streaked dark by seeping water, over a wet green top.
				float wall_=smoothstep(.24,.42,slope)*smoothstep(.04,.1,alt);
				float drip=vnoise(vec3(place.x*64.,alt*3.,place.z*64.));
				vec3 face_=mix(vec3(.66,.48,.38),vec3(.84,.70,.58),f2)*(.62+.3*vnoise(vec3(place.x*9.,alt*26.,place.z*9.))+.3*vnoise(vec3(place.x*90.,alt*8.,place.z*90.)));
				face_=mix(face_,vec3(.25,.23,.22),.6*smoothstep(.55,.75,drip));
				col=mix(col,face_,wall_*in17);
				// Bare black rock and bog on the summit, cloud forest on the aprons.
				vec3 crown_=mix(mix(vec3(.20,.29,.13),vec3(.38,.42,.27),f2),vec3(.27,.26,.25),smoothstep(.45,.65,f1))*(.8+.4*gd.b);
				col=mix(col,crown_,in17*(1.-wall_)*smoothstep(.27,.36,alt));
				col=mix(col,mix(vec3(.08,.19,.06),vec3(.22,.35,.11),f2)*(.8+.4*gd.b),.8*in17*(1.-wall_)*(1.-smoothstep(.24,.3,alt))*smoothstep(.09,.13,alt));
			}
		}
		// Tilted beds and joints on sea cliffs, a dark wet foot and a band of weed at the tide line.
		if(seacliff>.01&&!alien&&mark<1.5){
			float bedh=alt*15.+f1*3.4+f2*.5+dot(place,vec3(.9,.3,-.7));
			float beds2=fract(bedh);
			float seam=mix(1.,smoothstep(.0,.16,beds2)*smoothstep(1.,.7,beds2),smoothstep(.3,.6,f1+.2*f3));
			vec3 rockc=stone*(.72+.4*seam)*(.84+.42*hash3(vec3(floor(bedh),3.,2.)));
			float crk=smoothstep(.0,.07,abs(vnoise(place*vec3(13.,13.,13.)+f2)-.5));
			rockc*=.84+.16*crk;
			float tide=1.-smoothstep(.006,.034,alt+.012*(f2-.5));
			rockc=mix(rockc,rockc*vec3(.42,.46,.44),tide);
			rockc=mix(rockc,vec3(.16,.21,.09),.55*smoothstep(.012,.02,alt)*(1.-smoothstep(.022,.036,alt))*f3);
			col=mix(col,rockc,seacliff*(1.-snow)*(1.-white));
		}
		// Swash leaves the lowest sand dark and shining.
		float wetsand=(1.-smoothstep(.004,.011,alt+.004*(f2-.5)))*(1.-smoothstep(.1,.2,slope))*(1.-(step(19.5,mark)*(1.-step(29.5,mark))+step(99.5,mark)));
		col*=1.-.3*wetsand;
		puddle=max(puddle,.22*wetsand);
		// Ground cut or built up by people wears the stone it was cut from.
		if((mark>99.5||mark>19.5&&mark<29.5)){
			float inl=smoothstep(.02,.16,edge+.08*(f2-.5));
			float steep=smoothstep(.1,.32,slope);
			float grit2=.8+.4*gd.b;
			vec3 green=mix(vec3(.27,.38,.15),vec3(.42,.5,.22),f2)*(.8+.4*gd.b);
			vec3 wallstone=mix(vec3(.42,.39,.34),vec3(.63,.59,.51),vnoise(place*90.))*(.75+.5*gd.g);
			float bed=hash(vec3(floor(alt*52.+f1*1.2),3.,1.));
			vec3 red=mix(mix(vec3(.55,.27,.17),vec3(.86,.55,.36),bed),vec3(.80,.62,.47),step(.8,bed));
			red*=.82+.3*smoothstep(0.,.3,fract(alt*52.+f1*1.2))+.3*(gd.r-.5);
			if(mark>99.5){
				// The stone a wonder stands in: its court is paved with it, paths are worn to it, crags show it.
				vec3 st=mark<100.5?vec3(.70,.65,.55):(mark<101.5?vec3(.80,.66,.45):(mark<102.5?vec3(.66,.38,.26):(mark<103.5?vec3(.47,.46,.43):(mark<104.5?vec3(.27,.26,.26):(mark<105.5?vec3(.64,.47,.34):(mark<106.5?vec3(.82,.80,.75):(mark<107.5?vec3(.62,.57,.46):vec3(.70,.49,.34))))))));
				// Where the working changes quickly the ground is at an edge, not on a lawn or a bank.
				float still_=1.-smoothstep(6.,20.,length(vec2(dFdx(cut),dFdy(cut)))/max(1e-5,length(fwidth(place))));
				// The tile's own ground runs right up to the walls. It is only worn, a little more the nearer one comes.
				float patch_=smoothstep(.38,.72,f2*.7+f1*.3+.2*(gd.g-.5));
				vec3 track=mix(col,st*vec3(.94,.88,.78)*grit2,.62);
				vec3 worn=mix(col,st*vec3(.92,.88,.80)*grit2,(mark>106.5&&mark<107.5?.12:.24)+(mark>106.5&&mark<107.5?.34:.42)*patch_);
				vec3 lawn=mix(col,mix(vec3(.24,.40,.13),vec3(.38,.52,.20),f2)*(.8+.4*gd.b),.6-.3*dry);
				vec3 bank=mix(col,st*.62*grit2,.5);
				vec3 crag=mix(st*.62,st*1.08,f1*.45+f2*.55)*(.66+.68*gd.g)*(.93+.07*step(.3,fract(alt*30.+f1*3.4+f2)));
				// Rain has drawn dark and pale streaks down the face of the lion rock.
				if(mark>107.5)crag*=mix(.62,1.2,smoothstep(.25,.75,vnoise(place*90.)*.6+vnoise(place*210.)*.4));
				col=mix(col,crag,(mark>107.5?.95:.8)*smoothstep(.3,.55,slope+.3*(f2-.5)+.15*(f1-.5))*(1.-snow));
				col=mix(col,lawn,smoothstep(.12,.36,cut)*still_*(1.-steep));
				col=mix(col,bank,smoothstep(.42,.54,cut)*still_);
				col=mix(col,track,smoothstep(.6,.78,cut)*(1.-smoothstep(.8,.95,cut)));
				col=mix(col,worn,smoothstep(.45,1.,cut)*(1.-.8*steep));
				if(cut>.3)snow*=.5;
			}else if(mark<20.5){
				vec3 pale=mix(vec3(.66,.61,.53),vec3(.82,.78,.69),f2);
				pale=mix(pale,pale*vec3(1.05,.86,.7),dry*.7);
				// Drill lines down the faces, pale dust and wheel tracks on the benches.
				vec3 cutface=pale*(.72+.28*step(.35,fract(vnoise(place*22.)*4.)))*(.85+.35*hash3(floor(vec3(place.xz*70.,alt*30.))));
				col=mix(col,mix(pale*vec3(.93,.88,.8)*grit2,cutface,steep),cut);
			}else if(mark<22.5){
				float flat_=smoothstep(.72,.9,cut);
				float zone=smoothstep(.2,.45,cut);
				float turn=.5+.5*sin(season*1.)*sign(place.y);
				vec3 field=mix(col,mix(vec3(.46,.36,.22),vec3(.42,.50,.2),.35+.5*turn),.6)*grit2;
				if(mark>21.5){
					vec3 water=mix(vec3(.33,.46,.50),vec3(.62,.74,.78),.5*f1+.3*f2);
					field=mix(water,vec3(.37,.52,.18),.35*smoothstep(.35,.7,f2+.3*(gd.g-.5)));
					puddle=max(puddle,.55*flat_*zone);
				}
				vec3 riser=mix(wallstone*.9,green,.3+.4*smoothstep(.4,.7,f2));
				col=mix(col,mix(riser,field,flat_),zone);
			}else if(mark<23.5||(mark>24.5&&mark<25.5)){
				vec3 sand=vec3(.80,.56,.37)*(.86+.22*f2)*grit2;
				vec3 rockc=mark<23.5?mix(red,vec3(.80,.46,.33),.35):mix(red,vec3(.62,.42,.31),.4);
				rockc=mix(rockc,mix(vec3(.72,.42,.30),vec3(.85,.58,.42),fract(alt*31.+f1*3.)),cut*.8*float(mark<23.5));
				float river=smoothstep(.02,.1,COLOR.a);
				col=mix(col,mix(sand,rockc,steep),inl*(1.-.6*river));
			}else if(mark<24.5){
				vec3 jungle=mix(vec3(.16,.26,.10),vec3(.33,.43,.17),f2)*(.7+.6*gd.b);
				vec3 granite=mix(vec3(.38,.38,.36),vec3(.62,.60,.55),f1*.5+f2*.5)*(.7+.6*gd.g);
				vec3 wild=mix(jungle,granite,smoothstep(.55,.72,slope+.35*(f2-.5)+.2*(f1-.5)));
				vec3 lawn=mix(vec3(.36,.50,.17),vec3(.50,.60,.26),f2)*grit2;
				col=mix(col,mix(wild,mix(lawn,wallstone,smoothstep(.12,.3,slope)),smoothstep(.2,.6,cut)),inl);
				snow=0.;
			}else{
				vec3 lime=mix(vec3(.50,.47,.42),vec3(.75,.71,.62),f1*.5+f2*.5)*(.7+.6*gd.g);
				vec3 top=mark<26.5?vec3(.74,.68,.56)*grit2:mix(green,vec3(.62,.57,.48)*grit2,.6);
				vec3 side=mix(green,lime,smoothstep(.2,.42,slope+.2*(f2-.5)));
				col=mix(col,mix(side,top,cut),inl*max(cut,smoothstep(.08,.25,slope)));
			}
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
			float activity=st.a;
			lava=max(pool,flow)*ember*smoothstep(.02,.64,activity);
			vec3 rock=mix(vec3(.105,.094,.113),vec3(.28,.15,.095),dry);
			rock=mix(rock,vec3(.13,.23,.19),rain*.48);
			rock=mix(rock,vec3(.72,.84,.96),ice*smoothstep(.13,.29,r));
			col=mix(col,rock*(.59+.64*f2+.39*strata),1.-smoothstep(.12,.45,r));
			col+=vec3(.62,.095,.008)*activity*rim*(1.-smoothstep(.11,.25,r));
			col=mix(col,vec3(1.,.26,.015),lava);
		}
		float soaked=clamp(.75*damp+soak+.6*puddle,0.,1.);
		col*=mix(vec3(1.),vec3(.69,.79,.82),soaked);
	}
	col*=mix(1.,.62+.62*hollow,craggy);
	if(cloud_cover>0.)col*=1.-.24*cloud_cover*smoothstep(.33,.69,vnoise(place*.87+vec3(TIME*.018,0.,0.)));
	// Thin atmospheric perspective toward the limb of the globe.
	float air=pow(1.-clamp(dot(-normalize(VERTEX),up_v),0.,1.),3.);
	col=mix(col,vec3(.50,.63,.77),.1*air*(1.-night));
	float visibility=reveal<.5?st.g:1.;
	// A map lens lies over the greying of ground out of sight, so its colour is the same everywhere.
	if(lens.a>0.)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45*(1.-visibility));
	col=mix(col,lens.rgb,lens.a*.62);
	int own=int(st.b*255.+.5);
	int other=int(neighbor.b*255.+.5);
	float far=1.-smoothstep(9.,24.,length(VERTEX));
	// The outline of the tiles is not drawn across the beds of lakes and rivers, where water would show it bent.
	col=mix(col,vec3(.95,.88,.66),grid*(1.-smoothstep(.1,.4,COLOR.a))*far*.82*(1.-smoothstep(.002,.014+min(.045,fwidth(edge)),edge)));
	if(own>0){
		vec3 civ=owners[min(own-1,63)].rgb;
		// The border itself is drawn as one smooth line by ribbon.gd. The tint stops short of it, so no straight edge shows.
		col=mix(col,civ,.07*(other!=own?smoothstep(.05,.5,edge):1.));
	}
	if(lens.a<=0.)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45*(1.-visibility));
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
	// Another star's country keeps the light and shade of the ground and takes its hue from its own palette.
	if((foreign>.5||alien)&&alt>=-.02){
		const vec3 w3=vec3(.3,.59,.11);
		vec3 own_hue=COLOR.rgb;
		float light=dot(col,w3),was=max(.05,dot(own_hue,w3));
		// Where the paint of home turns redder, paler or greener than its country, so does this ground, only less.
		vec3 stray=clamp(col/max(.04,light)-vec3(1.),vec3(-.34),vec3(.34));
		// A pale place on dark ground stays that ground: the light is held in, or snow and salt would burn out.
		float lift=light/was;lift=lift>1.?1.+.75*(1.-exp(-(lift-1.)*1.15)):lift;
		vec3 painted=own_hue*(1.+.45*stray)*mix(lift,1.,weave>=0?.3:.45)*(.8+.55*light);
		// No colour fills a whole country at full strength.
		float grey=dot(painted,w3);painted=mix(vec3(grey),painted,1.-.3*smoothstep(.45,.95,(max(painted.r,max(painted.g,painted.b))-min(painted.r,min(painted.g,painted.b)))/max(.04,max(painted.r,max(painted.g,painted.b)))));
		col=mix(col,painted,.88);
		// The water's edge: a strand by the sea, damp earth by rivers and lakes, both in the colours of this world.
		float flat_=1.-smoothstep(.06,.28,slope),cold_=smoothstep(.7,.96,facies.y);
		float strand=(1.-smoothstep(.002,.03,alt+.007*(vnoise(place*12.)-.5)))*flat_*(1.-smoothstep(.005,.03,soak))*(1.-mere)*(1.-cold_);
		col=mix(col,strand_tone*(.5+.8*light),strand*.75);
		float wet=max(smoothstep(.12,.75,soak),mere*smoothstep(.1,.9,COLOR.a))*flat_*(1.-cold_);
		col=mix(col,mix(col,bank_tone,.6)*(.6+.5*light),wet*.6);
		// Airless ground is dust and rock, struck over and over.
		float bare=alien?1.-smoothstep(1.0,1.12,own_hue.g/max(.02,max(own_hue.r,own_hue.b))):0.;
		if(bare>.01){
			float grain=dot(texture(ground,vec3(place.xz*1.7,4.)).rgb,w3);
			col=mix(col,own_hue*(.62+.42*light+.12*grain),.8*bare);
			for(int s=0;s<3;s++){
				float size=s==0?1.6:(s==1?4.3:11.);
				vec3 q=place*size;vec3 c=floor(q-.5);
				float dip=0.;
				for(int k=0;k<8;k++){
					vec3 g=c+vec3(float(k&1),float((k>>1)&1),float(k>>2));
					float h=hash(g+float(s)*7.);
					if(h<.45)continue;
					vec3 at=g+.5+.4*vec3(hash(g+1.3)-.5,hash(g+5.1)-.5,hash(g+9.7)-.5);
					float r=.16+.3*fract(h*17.);
					float d=length(q-at)/r;
					if(d>1.5)continue;
					vec3 dir=normalize(q-at+1e-4);
					// A lit wall, a shaded wall and a bright rim.
					dip+=dot(dir,normalize(vec3(.6,.3,-.5)))*smoothstep(.45,.95,d)*smoothstep(1.06,.95,d)*.5+.16*smoothstep(.9,1.02,d)*smoothstep(1.45,1.02,d)-.1*smoothstep(.95,.6,d);
				}
				col*=1.+dip*(s==2?.45:.75)*bare;
			}
		}
	}
	float lit=0.;
	if(weave>=0&&alt>=-.02){
		const vec3 w3=vec3(.3,.59,.11);
		vec3 q=place/cell_width;
		float px=length(fwidth(q));
		float lean=1.-clamp(dot(normalize(mn),normalize(place)),0.,1.);
		float dry_=1.-smoothstep(.02,.2,COLOR.a);
		float keep=smoothstep(-.005,.02,alt)*(1.-smoothstep(.9,1.2,facies.y));
		float m1=vnoise(q*1.7+3.),m2=vnoise(q*4.9-7.),m3=vnoise(q*15.+2.),m4=vnoise(q*47.);
		float lum=max(.04,dot(col,w3));
		// Four colours of this world drift through every country, broad and then fine, as grass, clover and bare earth do at home.
		vec3 t0=tone_0*(lum/max(.05,dot(tone_0,w3))),t1=tone_1*(lum/max(.05,dot(tone_1,w3))),t2=tone_2*(lum/max(.05,dot(tone_2,w3))),t3=tone_3*(lum/max(.05,dot(tone_3,w3)));
		col=mix(col,t1*1.08,smoothstep(.45,.8,m1+.35*(m2-.5))*.42*keep);
		col=mix(col,t0*.88,smoothstep(.48,.78,m2+.4*(m3-.5))*.4*keep);
		col=mix(col,t2*1.12,smoothstep(.62,.74,m3*.6+m1*.4)*smoothstep(.55,.8,m4)*.38*keep*(1.-smoothstep(.01,.05,px)));
		col=mix(col,t3*(.78+.5*m3),smoothstep(.1,.32,lean)*.7*keep);
		col*=.86+.28*mix(m3,m4,.5*(1.-smoothstep(.005,.03,px)));
		// Such ground comes and goes, with plain soil between.
		float seen=(1.-smoothstep(.06,.2,px))*keep*dry_*mix(.12,1.,smoothstep(.4,.62,vnoise(q*.9+21.)+.25*(m2-.5)));
		if(seen>.01){
			if(weave==1||weave==8){
				// Stone columns seen from above, or a crust of crystal whose faces catch the light one by one.
				vec3 c=cells3(q*(weave==1?7.5:5.));
				float seam=1.-smoothstep(.01,.01+max(.06,px*8.),c.y-c.x);
				col*=mix(1.,(.84+.32*c.z)*(1.-.4*seam),seen*(weave==1?.9:.6));
				if(weave==8){
					float face=pow(vnoise(vec3(c.z*91.,c.z*37.,dot(normalize(VIEW),vec3(3.,5.,2.))*2.)),3.);
					col=mix(col,mix(t2,vec3(lum*2.2),.5),face*.8*seen);lit+=face*.12*seen;
				}
			}else if(weave==2){
				float step_=fract(alt/.045+.15*(m2-.5));
				col=mix(col,t3*.8,smoothstep(.55,.7,step_)*(1.-smoothstep(.92,1.,step_))*.5*seen);
				col*=1.+.16*sin(alt*420.+m2*4.)*seen*(1.-smoothstep(.01,.05,px));
			}else if(weave==3){
				// Cracks with light in them, each brightening and fading in its own time.
				vec3 c=cells3(q*1.15+.32*vec3(m2,m3,m1));
				float net=c.y-c.x,w=max(.012,px*1.4)*(.5+1.1*m2);
				float seam=1.-smoothstep(w*.4,w*2.,net);
				col=mix(col,vec3(lum*.42),(1.-smoothstep(.0,.13,net))*.55*seen);
				col=mix(col,glow_tone*(.5+lum),seam*.6*seen);
				lit+=seam*seen*(.35+.35*sin(TIME*.6+m1*19.));
			}else if(weave==4){
				// Rings of old coral, one grown into the next.
				vec3 c=cells3(q*3.4);
				float r=sin(c.x*34.+c.z*6.)*.5+.5;
				col=mix(col,mix(t2,t3,c.z),(1.-smoothstep(.02,.16,c.y-c.x))*.55*seen);
				col*=1.+(r-.5)*.34*seen;
			}else if(weave==5){
				// Fairy rings, and threads that run between them.
				vec3 c=cells3(q*1.9);
				float ring_=smoothstep(.05,.0,abs(c.x-.2-.22*c.z)-.012);
				float web=1.-smoothstep(.0,.03+px,abs(vnoise(q*9.)-.5));
				col=mix(col,t2*1.15,ring_*.75*seen);
				col=mix(col,vec3(lum*1.5),web*.28*seen);
				lit+=ring_*.1*seen*step(.6,c.z);
			}else if(weave==6){
				float flow=dot(q,vec3(9.,5.,-7.))+7.*m1+2.*m2;
				float rib=sin(flow*1.6),fine=sin(flow*7.);
				col=mix(col,t1*1.12,smoothstep(.1,.9,rib)*.55*seen);
				col*=1.+(.13*rib+.08*fine*(1.-smoothstep(.01,.04,px)))*seen;
			}else if(weave==7){
				vec3 c=cells3(q*4.2);
				float dome_=1.-smoothstep(.0,.62,c.x);
				col=mix(col,mix(t0,t1,c.z),.6*seen);
				col*=mix(1.,.62+.6*dome_,seen*.85);
			}else if(weave==9){
				float v=vnoise(q*1.3+vec3(m2*1.6,m1*2.,m3*.4));
				float band=sin(v*46.);
				col=mix(col,t1*1.1,smoothstep(.2,.8,band)*.45*seen);
				col=mix(col,t3*.8,smoothstep(.4,.9,-band)*.45*seen);
			}else{
				// Short pile, brushed one way and then another by the wind.
				float nap=vnoise(q*vec3(38.,11.,38.)+m2*9.);
				col*=1.+(nap-.5)*.5*seen*(1.-smoothstep(.01,.05,px));
				col=mix(col,t1,smoothstep(.45,.7,vnoise(q*2.7+vec3(TIME*.04,0.,0.)))*.25*seen);
			}
		}
	}
	ALBEDO=col*.88;
	ROUGHNESS=.92-damp*.32;
	float wired=own>0?owners[min(own-1,63)].a:0.;
	// Light from doors and windows lies softly on the ground right round the houses, and nowhere else.
	float lights=0.;
	if(urban>.01&&plot_at.z>-.5&&volcanic<.5&&night>.01){
		vec4 near_=textureLod(plot_maps,vec3(plot_at.xy,floor(plot_at.z+.5)),1.);
		lights=smoothstep(.15,.95,near_.g)*urban*night*(.75+.25*vnoise(place*9.));
	}
	EMISSION=mix(vec3(1.,.58,.27),vec3(1.,.86,.66),wired)*lights*(.16+.1*wired);
	EMISSION+=vec3(.05,.07,.09)*puddle*(1.-night);
	EMISSION+=glow_tone*lit*(alien?1.3:.3+1.1*night);
	if(reveal>.5 || st.r>.5)EMISSION+=vec3(1.95,.29+.38*lava,.024)*lava*(1.-lens.a*.75);
}
