shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, specular_schlick_ggx, shadows_disabled;
// Sea and lakes. Everything that colours the water is blended across cells before it gets here:
// COLOR = reef, weed, silt, lake; UV.y = sheer coast; UV2 = depth, warmth.
uniform float foreign=0.;
uniform vec3 sea_tone : source_color=vec3(.1,.2,.4);
// The sky over this world, as the water gives it back.
uniform vec3 air_tone=vec3(1.);
uniform vec3 shoal_tone : source_color=vec3(.2,.5,.5);
uniform vec3 glow_tone : source_color=vec3(.3,.9,.8);
// How milky, how much it shines where it breaks, how like a mirror, how dark.
uniform vec4 brew=vec4(0.);
uniform float night;
uniform float moonlit=0.;
uniform float reveal=0.;
uniform float season;
uniform float storm=0.;
uniform float golden=0.;
uniform float glory=0.;
uniform vec3 haze_tone : source_color=vec3(.7,.77,.84);
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
uniform sampler2D life_tex : filter_nearest, hint_default_white;
varying float foul;
varying flat float visibility;
varying vec3 place;
varying float depth;
varying float warm;
varying vec3 up_v;
varying float sheer;
varying vec4 mixv;
float h3w(vec3 p){p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
// Ready-made random values, 64 to a side; the card blends between them for us.
global uniform sampler3D lattice : repeat_enable, filter_linear;
float vn3(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
// Surface currents: trade winds drive the tropics west, westerlies drive the middle latitudes
// east, polar easterlies turn it back, and the gyres bend it north and south between them.
// planet.gd current() is the same formula and moves the ships.
vec3 current(vec3 d){
	vec3 east=normalize(vec3(d.z,0.,-d.x)+vec3(1e-4,0.,0.));
	vec3 north=cross(d,east);
	float lat=asin(clamp(d.y,-1.,1.)),lon=atan(d.x,d.z);
	return east*-cos(3.*lat)+north*.8*sin(2.*lon+.9*sin(2.*lat))*sin(3.*abs(lat))*sign(lat);
}
vec2 tri(vec3 q,vec3 w){return texture(ripples,q.yz).rg*w.x+texture(ripples,q.xz).rg*w.y+texture(ripples,q.xy).rg*w.z-.5;}
void vertex(){
	place=VERTEX;
	int id=int(UV.x+.5);
	visibility=reveal<.5?texelFetch(state,ivec2(id%64,id/64),0).g:1.;
	foul=1.-smoothstep(.2,.8,texelFetch(life_tex,ivec2(id%64,id/64),0).r);
	depth=UV2.x;
	warm=UV2.y;
	sheer=UV.y;
	mixv=COLOR;
	float wave=sin(dot(VERTEX,vec3(5.1,3.7,4.3))+TIME*1.1)*.5+sin(dot(VERTEX,vec3(-3.3,6.1,2.2))+TIME*1.4)*.5;
	VERTEX+=normalize(VERTEX)*wave*.004*smoothstep(.0,.05,depth);
	// Swash: each wave runs a thin sheet of water up the sand and draws it back.
	float runup=sin(TIME*.8+vn3(place*4.3)*12.);
	float open_coast=(1.-COLOR.a)*(1.-smoothstep(.015,.07,depth));
	VERTEX+=normalize(VERTEX)*open_coast*(.0016*runup+.0006);
	up_v=normalize((MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz);
}
void fragment(){
	vec3 dir=normalize(place);
	vec3 w=dir*dir;
	vec3 flow=current(dir)*(1.-.8*mixv.a);
	float t=TIME;
	// Two copies of the ripple field carried along by the current, cross-faded so neither smears.
	float a0=fract(t*.05),a1=fract(t*.05+.5);
	float swap=abs(a0*2.-1.);
	vec3 drift=flow*.55;
	vec2 fine=mix(tri(place*2.1-drift*a0,w),tri(place*2.1-drift*a1+.37,w),swap);
	vec2 chop=mix(tri(place*5.7-drift*2.4*a0+.2,w),tri(place*5.7-drift*2.4*a1+.71,w),swap);
	vec2 broad=tri(place*.47-flow*t*.004,w);
	vec2 fleck=fine*.62+chop*.38;
	// Long swell from two weather directions, bent and broken by the broad field so no ring or grid shows.
	float bendy=broad.x*9.+fine.y*2.;
	float s1=sin(dot(place,vec3(17.,9.,-13.))+bendy-t*.9);
	float s2=sin(dot(place,vec3(-11.,21.,8.))-bendy*.8-t*.7);
	float dist=length(VERTEX);
	float near=1.-smoothstep(4.,15.,dist);
	float open=smoothstep(.05,.3,depth);
	vec3 n=normalize(up_v);
	n=normalize(n+vec3(fleck,0.)*(.42+.3*storm)*(.35+.65*near)+vec3(s1,s2,0.)*.022*open*near);
	NORMAL=n;
	float patchy=vn3(place*11.)*.6+vn3(place*31.)*.4;
	// Lakes and pools, as against the sea and the standing water of a marsh.
	float still_=smoothstep(.10,.42,mixv.a)*(1.-smoothstep(.2,.5,mixv.b));
	// Their shore wanders in and out in small bays, and the water thins away over the mud instead of stopping at a line.
	float bay=.0070*(vn3(place*10.)-.5)+.0044*(vn3(place*23.)-.5)+.0026*(vn3(place*57.)-.5);
	float lap=depth-.0042+bay+.0006*sin(t*.7+vn3(place*9.)*12.);
	float tropics=smoothstep(.45,.75,warm);
	vec3 shallow=mix(vec3(.27,.45,.44),vec3(.17,.60,.56),tropics);
	vec3 mid=mix(vec3(.07,.25,.32),vec3(.02,.35,.42),tropics);
	vec3 deep=mix(vec3(.022,.095,.15),vec3(.012,.085,.185),tropics);
	float d=max(0.,depth+.05*(patchy-.5)*smoothstep(.01,.08,depth));
	vec3 col=mix(shallow,mid,smoothstep(.0,.10,d));
	col=mix(col,deep,smoothstep(.06,.34,d+.07*broad.x));
	col=mix(col,deep*vec3(.55,.62,.78),smoothstep(.3,.8,d));
	// Great slow streams of slightly warmer, clearer water.
	col*=1.+.45*broad.y+.16*fine.x;
	float reef=mixv.r*smoothstep(.42,.7,patchy+.12*mixv.r)*(1.-smoothstep(.10,.3,d));
	col=mix(col,mix(vec3(.04,.33,.34),vec3(.36,.32,.20),smoothstep(.62,.85,patchy)),reef*.62);
	col=mix(col,vec3(.05,.60,.58),mixv.r*(1.-smoothstep(.02,.16,d))*(1.-reef)*.5);
	col=mix(col,vec3(.055,.20,.15),mixv.g*smoothstep(.38,.66,patchy)*.62);
	col=mix(col,mix(vec3(.17,.29,.22),vec3(.44,.38,.24),smoothstep(.35,.7,patchy+fine.x*.5)),mixv.b*.4);
	col=mix(col,mix(vec3(.10,.28,.33),vec3(.03,.12,.18),smoothstep(.02,.16,depth)),mixv.a*.85);
	if(still_>0.){
		// Clear green over the shallows, then blue-green, then the dark of deep still water, with weed along the edge.
		float down=smoothstep(.0,.021,lap+.006*(broad.x+patchy-.5));
		vec3 rim_=mix(vec3(.21,.33,.25),vec3(.17,.42,.38),tropics);
		vec3 body_=mix(vec3(.06,.22,.26),vec3(.04,.31,.35),tropics);
		vec3 heart=mix(vec3(.028,.125,.175),vec3(.022,.165,.225),tropics);
		vec3 lake_=mix(mix(rim_,body_,smoothstep(.0,.45,down)),heart,smoothstep(.35,1.,down));
		lake_*=1.+.30*broad.y+.12*fine.x;
		lake_=mix(lake_,vec3(.13,.21,.09),smoothstep(.60,.76,patchy)*(1.-smoothstep(.1,.5,down))*.55);
		col=mix(col,lake_,still_);
	}
	// Standing marsh water: brown with peat, green with duckweed in still corners.
	float mire=smoothstep(.35,.85,min(mixv.a,1.)*mixv.b);
	vec3 peat=mix(vec3(.17,.21,.17),vec3(.075,.13,.14),smoothstep(.0,.014,depth));
	peat=mix(peat,vec3(.23,.33,.10),smoothstep(.62,.74,patchy)*.55);
	col=mix(col,peat,mire*.92);
	// Waste and washed-out soil cloud the water where nature fails.
	col=mix(col,mix(vec3(.30,.31,.19),vec3(.17,.22,.17),smoothstep(0.,.3,depth))*(.8+.4*patchy),foul*mix(.75,.5,smoothstep(.1,.4,depth)));
	// Breakers: uneven lines that roll shoreward and fall apart, with lace left behind them.
	float set=vn3(place*4.3+vec3(0.,t*.05,0.));
	float edge=depth+.010*(patchy-.5)+.012*fleck.x;
	// Every wave has a steep glassy face, a white crest falling forward and a lacy wake behind.
	float phase=edge*17.+t*.127+set*1.9;
	float wv=fract(phase);
	float height_=(1.-still_)*smoothstep(.05,.02,edge)*(1.-.75*sheer)*smoothstep(.0,.004,edge)*smoothstep(.22,.5,set+.3*patchy);
	float crest=smoothstep(.0,.05,wv)*(1.-smoothstep(.09,.2,wv));
	float wake=smoothstep(.08,.16,wv)*(1.-smoothstep(.2,.78,wv));
	float glass=smoothstep(.72,.97,wv)*height_*(1.-sheer);
	float surf=crest*height_*smoothstep(.075,.04,edge+.02*(set-.5));
	float lace=smoothstep(.52,.78,vn3(place*47.+vec3(t*.25,0.,0.))*.6+vn3(place*103.)*.4);
	col=mix(col,mix(vec3(.05,.33,.34),vec3(.10,.55,.50),tropics),glass*.55);
	float runs=.5+.5*sin(t*.8+vn3(place*4.3)*12.);
	float swash=(1.-smoothstep(.0,.007+.006*runs,edge));
	float foam=surf*(.75+.5*lace)+wake*height_*lace*.75+swash*(.25+.75*lace);
	// Against rock the swell bursts, churns white and drains away in streaks.
	float surge=pow(.5+.5*sin(t*.475+set*14.),3.);
	swash*=1.-still_;foam*=1.-still_;
	float churn=1.-smoothstep(.004,.022+.03*surge,edge);
	foam+=sheer*churn*(.12+.95*lace*(.4+.7*surge)+.3*surge);
	foam*=1.-.88*max(mixv.a,mixv.b);
	// Whitecaps only where wind and swell agree.
	float caps=smoothstep(.55,1.2,s1*.5+s2*.35+fleck.x*2.2+storm*.7)*lace;
	foam+=caps*open*(.35+.6*storm)*(1.-mixv.a);
	foam=clamp(foam,0.,1.);
	col=mix(col,vec3(.93,.96,.96),foam*.86);
	float orbit=smoothstep(7.,22.,dist);
	col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45*(1.-visibility));
	if(foreign>.5){
		float light=dot(col,vec3(.3,.59,.11));
		vec3 hue=mix(shoal_tone,sea_tone,smoothstep(.0,.16,depth));
		float deepest=dot(hue,vec3(.3,.59,.11));
		// The water keeps the light and shade it has at home, and is as deep in colour.
		hue=mix(vec3(deepest),hue,.92);
		col=mix(col,max(hue,vec3(0.))*(.34+2.5*light),.86*(1.-foam*.9));
		col=mix(col,mix(shoal_tone,vec3(.9),.45)*(.55+1.2*light),brew.x*.55*(1.-foam));
		col*=1.-.6*brew.w*(1.-foam);
		// Foam takes a breath of the colour of the air.
		col=mix(col,col*mix(vec3(1.),shoal_tone/max(.05,dot(shoal_tone,vec3(.3,.59,.11))),.22),foam);
	}
	ALBEDO=col*(1.-.2*night);
	ROUGHNESS=mix(mix(.13,.3,orbit),.7,foam);
	SPECULAR=.55*(1.-foam);
	// Clear over sand and coral, closed over deep water.
	float a=mix(.42,.97,smoothstep(.0,.13,depth));
	a=mix(a,.80,mixv.b*.6);
	a=mix(a,.88,mire);
	a=mix(a,mix(.62,.965,smoothstep(.0,.014,lap)),still_);
	ALPHA=clamp(max(a*mix(smoothstep(-.002,.004,depth+.004),smoothstep(.0,.0034,lap),still_),foam*.95*(1.-still_)),0.,1.);
	ALPHA=mix(ALPHA,mix(1.,step(.0,lap),still_),orbit*.5);
	float fres=.03+.97*pow(1.-clamp(dot(n,VIEW),0.,1.),4.5);
	vec3 sky=mix(mix(vec3(.30,.48,.68),vec3(.62,.74,.84),fres),mix(vec3(.62,.42,.46),vec3(1.,.67,.38),smoothstep(-.3,.5,VIEW.x+fleck.x)),golden);
	sky=mix(sky,vec3(.36,.41,.46),storm*.8);
	// Open sea keeps its own blue at dusk and a trace of moonlight at night.
	EMISSION=deep*(.32*golden*(1.-night)+night*mix(.20,.62,moonlit));
	// Still water takes more of the sky, in long soft bands.
	EMISSION+=still_*sky*(.035+.075*smoothstep(-.12,.2,broad.x+.35*fine.y))*(1.-night*.9)*smoothstep(.004,.016,lap);
	EMISSION+=sky*fres*.62*(1.-night*.9)*(1.-foam);
	EMISSION+=vec3(.20,.27,.31)*mire*(.35+.65*smoothstep(-.1,.15,broad.x+fleck.y))*(1.-night)*.55;
	float spark=smoothstep(.30,.46,fleck.x+fleck.y*.7)*near;
	spark*=1.-.85*still_;
	EMISSION+=mix(vec3(1.,.95,.82)*.25,vec3(1.,.62,.28)*1.1,golden)*spark*(.25+fres)*(1.-night*.92+moonlit*.62)*(1.-storm)*(1.-foam);
	if(glory>.5){
		// A broken path of light toward the sun, and the net that ripples cast on a shallow floor.
		float lane=exp(-pow((SCREEN_UV.x-mix(.60,.86,1.-SCREEN_UV.y))*3.6,2.))*smoothstep(.05,.5,fres+.35*golden);
		float glint=smoothstep(-.10,.62,fleck.x*.9+fine.y*.9+.05)*(1.-smoothstep(3.,11.,dist)*.75);
		EMISSION+=mix(vec3(1.,.96,.86)*.20,vec3(1.,.64,.34)*.62,golden)*lane*glint*(1.-night*.9+moonlit*.5)*(1.-storm)*(1.-foam)*(1.-orbit);
		float net=1.-smoothstep(.0,.09,abs(fleck.x+fine.x*.6))*1.;
		net*=1.-smoothstep(.0,.16,abs(fleck.y-fine.y*.5));
		EMISSION+=vec3(.75,.95,.85)*net*(1.-smoothstep(.02,.16,depth))*smoothstep(.0,.01,depth)*.34*near*(1.-night)*(1.-storm)*(1.-foam);
	}
	if(foreign>.5){
		EMISSION=mix(EMISSION,vec3(dot(EMISSION,vec3(.3,.59,.11)))*air_tone,.8)*(1.+1.6*brew.z);
		ROUGHNESS=mix(ROUGHNESS,.06,brew.z*.7);
		EMISSION+=glow_tone*brew.y*(foam*.5+.5*smoothstep(.55,.8,patchy))*(.03+.95*smoothstep(.4,.95,night));
	}
	EMISSION*=.45+.55*visibility;
	// Seen from low over it, the last of the sea before the horizon lies in haze.
	float stand=length(CAMERA_POSITION_WORLD);
	float haze=smoothstep(.62,1.,dist/sqrt(max(.1,stand*stand-100.)))*(1.-smoothstep(11.6,13.6,stand))*(1.-.5*foreign)*.5;
	ALBEDO*=1.-haze;
	SPECULAR*=1.-haze;
	EMISSION=mix(EMISSION,haze_tone,haze);
}
