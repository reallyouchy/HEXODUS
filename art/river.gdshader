shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, specular_schlick_ggx, shadows_disabled;
// Running water, painted with the colours and ripples of water.gdshader so that one melts into the other.
// UV: cell plus 0.4 times what it runs into (1 marsh, 0.5 lake, 0.25 the Okavango, 0 sea, -1 estuary), square of the distance from midstream in half widths (1 is the water's edge).
// NORMAL carries the way it flows. COLOR: climate, strength (0 where the sea or a lake takes over),
// depth class, white water. UV2.x: discharge.
uniform float foreign=0.;
uniform vec3 sea_tone : source_color=vec3(.1,.2,.4);
// The sky over this world, as the water gives it back.
uniform vec3 air_tone=vec3(1.);
uniform vec3 shoal_tone : source_color=vec3(.2,.5,.5);
// The wet earth of its banks, which is that of the world it runs on.
uniform vec3 bank_tone : source_color=vec3(.36,.315,.22);
uniform vec3 glow_tone : source_color=vec3(.3,.9,.8);
// How milky, how much it shines where it breaks, how like a mirror, how dark.
uniform vec4 brew=vec4(0.);
uniform float night;
uniform float moonlit=0.;
uniform float golden=0.;
uniform float season;
uniform sampler2D state : filter_nearest;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
uniform float reveal=0.;
varying float off2;
varying float into;
varying vec3 place;
varying vec3 flow;
varying vec3 up_v;
varying flat float visibility;
float h3w(vec3 p){p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
// Ready-made random values, 64 to a side; the card blends between them for us.
global uniform sampler3D lattice : repeat_enable, filter_linear;
float vn3(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
vec2 tri(vec3 q,vec3 w){return texture(ripples,q.yz).rg*w.x+texture(ripples,q.xz).rg*w.y+texture(ripples,q.xy).rg*w.z-.5;}
void vertex(){
	int id=int(UV.x+.5);
	off2=UV.y;
	into=(UV.x-float(id))*2.5;
	place=VERTEX;
	flow=NORMAL;
	vec2 info=texelFetch(state,ivec2(id%64,id/64),0).rg;
	visibility=reveal<.5?info.g:1.;
	if(reveal<.5 && info.r<.5)VERTEX=vec3(0.);
	else{
		// Nudge toward the eye: the land between two sampled points can bulge a hair above the water.
		vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz-VERTEX;
		VERTEX+=normalize(eye)*min(.03,length(eye)*.006);
	}
	up_v=normalize((MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz);
}
void fragment(){
	vec3 dir=normalize(place);
	vec3 w=dir*dir;
	float white=COLOR.a;
	float big=COLOR.b;
	float sea=1.-COLOR.g;
	float dist=length(VERTEX);
	float near=1.-smoothstep(4.,15.,dist);
	float s=sqrt(max(0.,off2));
	// How far it has already taken on the colour of the water ahead: UV2.y from 0 to .45.
	float tone=clamp(UV2.y/.45,0.,1.)*(1.-smoothstep(.46,.6,UV2.y));
	// Ripples ride downstream, quickest in the middle. Two copies cross-fade so neither smears.
	vec3 run=normalize(flow+vec3(1e-5))*(.35+.65*(1.-min(1.,off2)))*(1.+2.2*white)*(1.-.6*sea);
	float t=TIME;
	float a0=fract(t*.22),a1=fract(t*.22+.5);
	float swap=abs(a0*2.-1.);
	vec2 fine=mix(tri(place*2.1-run*.32*a0,w),tri(place*2.1-run*.32*a1+.37,w),swap);
	vec2 chop=mix(tri(place*5.7-run*.8*a0+.2,w),tri(place*5.7-run*.8*a1+.71,w),swap);
	vec2 tiny=mix(tri(place*13.-run*1.5*a0+.5,w),tri(place*13.-run*1.5*a1+.13,w),swap);
	vec2 fleck=fine*.5+chop*.42+tiny*.3*near;
	float patchy=vn3(place*11.)*.6+vn3(place*31.)*.4;
	float grit=vn3(place*61.);
	float shore=s+.13*(patchy-.5)+.05*(grit-.5);
	// Depth, in the sea's own units: a shelving edge, then a channel cut along the middle.
	float across=clamp(1.-shore*shore,0.,1.);
	float pool=.75+.5*vn3(place*7.+4.);
	float depth=across*mix(.05,.20,big)*pool;
	float still_=clamp(into*2.,0.,1.);
	// A lake is shallow and clear at its shore, and its bed shows through.
	float clear_=clamp(1.-abs(into-.5)*4.,0.,1.);
	depth=mix(depth,mix(mix(.075,.13,still_),.022,clear_),max(tone,smoothstep(.0,.6,sea)));
	float warm=COLOR.r;
	float tropics=smoothstep(.45,.75,warm);
	vec3 shallow=mix(vec3(.27,.45,.44),vec3(.17,.60,.56),tropics);
	vec3 mid=mix(vec3(.07,.25,.32),vec3(.02,.35,.42),tropics);
	vec3 deep=mix(vec3(.022,.095,.15),vec3(.012,.085,.185),tropics);
	// Fresh water is a shade greener and carries a little earth.
	float fresh=1.-smoothstep(.0,.6,sea);
	shallow=mix(shallow,vec3(.30,.42,.31),.38*fresh);
	mid=mix(mid,vec3(.07,.27,.25),.4*fresh);
	vec3 col=mix(shallow,mid,smoothstep(.0,.10,depth));
	col=mix(col,deep,smoothstep(.07,.34,depth+.04*fine.x)*.9);
	// Gravel and weed show through the shallows, wavering with the surface.
	vec2 lens=fleck*.05;
	vec3 under=place-normalize(up_v)*0.+vec3(lens,lens.x)*.6;
	float stones=vn3(under*47.)*.6+vn3(under*113.)*.4;
	vec3 bed=mix(vec3(.23,.21,.14),vec3(.56,.50,.36),stones);
	bed=mix(bed,vec3(.13,.21,.09),.6*smoothstep(.5,.7,vn3(under*17.+9.)));
	bed*=1.+.7*smoothstep(.10,.3,abs(chop.x+tiny.y))*near;
	col=mix(col,bed*vec3(.72,.95,.86),.62*exp(-depth*34.)*(1.-smoothstep(.1,.5,sea)));
	// Long slicks and seams where fast water slides past slow.
	float seam=(fine.x*1.6+chop.y)*(1.-smoothstep(.0,.6,sea))*(1.-.7*tone);
	col*=1.+.34*seam+.10*tiny.x;
	// Banks stand over the water and shade its edge.
	col*=mix(1.,mix(.62,1.,smoothstep(.0,.30,1.-shore)),1.-smoothstep(.0,.4,sea));
	// Nearing other water it takes on the colour of that water before it gives way to it: see water.gdshader.
	float join=smoothstep(.0,.5,sea+.10*(patchy-.5)*smoothstep(.0,.1,sea));
	join=max(join,smoothstep(.0,1.,tone+.18*(patchy-.5)*tone));
	vec3 open_=mix(mix(vec3(.27,.45,.44),vec3(.17,.60,.56),tropics),mix(vec3(.07,.25,.32),vec3(.02,.35,.42),tropics),smoothstep(.0,.10,depth));
	open_=mix(open_,deep,smoothstep(.06,.34,depth));
	open_=mix(open_,mix(vec3(.10,.28,.33),vec3(.03,.12,.18),smoothstep(.02,.16,depth)),.85*still_);
	open_=mix(open_,vec3(.06,.25,.19),.6*clear_);
	open_=mix(open_,mix(vec3(.17,.29,.22),vec3(.44,.38,.24),smoothstep(.35,.7,patchy+fine.x*.5)),.4*max(0.,-into));
	col=mix(col,open_*(1.+.16*fine.x),join);
	// Lakes that natural wonders hold: 1 is the ink blue of a drowned crater, 2 the milky green under a glacier.
	float tarn=smoothstep(.5,.9,UV2.y);
	float milk=smoothstep(1.4,1.8,UV2.y);
	vec3 still=mix(mix(vec3(.045,.29,.52),vec3(.010,.075,.30),smoothstep(.95,.70,s*2.857)),vec3(.16,.50,.52)*(.92+.16*patchy),milk);
	col=mix(col,still*(1.+.10*fine.x),tarn);
	// Two copies again: one that ran on for ever would be drawn out into threads by the bends.
	float lace0=vn3(place*47.-run*3.*a0)*.55+vn3(place*103.-run*6.*a0)*.45;
	float lace1=vn3(place*47.-run*3.*a1+7.3)*.55+vn3(place*103.-run*6.*a1+3.1)*.45;
	float lace=smoothstep(.46,.70,mix(lace0,lace1,swap));
	lace=mix(.42,lace,1.-smoothstep(.3,.8,length(fwidth(place))*103.));
	// From far off the foam blends into one white instead of glittering.
	lace=mix(.42,lace,1.-smoothstep(5.,13.,dist));
	float veil=smoothstep(.3,.8,white);
	float foam=lace*smoothstep(.04,.45,white)*1.1+veil*(.45+.4*lace);
	foam+=smoothstep(.17,.32,seam)*lace*(.10+.25*UV2.x)*near;
	foam+=(1.-smoothstep(.0,.05,abs(shore-.93+.03*sin(t*1.3+patchy*20.))))*lace*.35*(1.-smoothstep(.1,.5,sea));
	// Steep water that does not fall is torn into streaks, and the green of the stream shows between them.
	float torn=smoothstep(.30,.72,vn3(place*vec3(29.)-run*2.2*a0)*(1.-swap)+vn3(place*vec3(29.)-run*2.2*a1+4.7)*swap+.25*(1.-s)-.12);
	foam=clamp(foam,0.,1.)*mix(1.,.3+.6*torn,veil);
	// Falling water: long threads that break into spray on the way down.
	foam*=(1.-.92*smoothstep(.0,.4,sea))*(1.-.8*tone);
	float drop=smoothstep(-.5,-.9,UV2.y);
	float fall=length(place);
	// Threads finer than a pixel would crawl, so they melt away first.
	float px=length(fwidth(dir));
	float thread=mix(.5,vn3(dir*470.+vec3(fall*5.+t*2.6)),1.-smoothstep(.25,.6,px*470.))*.5+mix(.5,vn3(dir*1150.+vec3(fall*9.+t*4.4)),1.-smoothstep(.25,.6,px*1150.))*.5;
	thread=mix(.56,smoothstep(.22,.74,thread),1.-.75*smoothstep(4.,12.,dist));
	col=mix(col,mix(vec3(.30,.55,.60),vec3(.80,.88,.90),smoothstep(.0,.6,thread+.4*white)),drop);
	foam=mix(foam,clamp(thread*(.55+.65*white),0.,1.),drop);
	col=mix(col,vec3(.93,.96,.96),foam*.86);
	float freeze=1.-smoothstep(.075,.18,warm-.18*max(0.,(-sin(season)*sign(place.y))));
	freeze*=1.-smoothstep(.2,.7,sea);
	col=mix(col,mix(vec3(.42,.58,.68),vec3(.70,.79,.84),vn3(place*22.)*.6+.4*vn3(place*61.))*(1.-.3*smoothstep(.06,.0,abs(vn3(place*13.)-.5))),freeze);
	float bank=smoothstep(.96,1.03,shore)*(1.-smoothstep(.05,.4,sea));
	vec3 mud=bank_tone*.72*mix(.83,1.17,grit)*(.8+.3*stones);
	col=mix(col,mud,bank);
	float water=(1.-bank)*(1.-freeze*.8);
	float a=mix(.60,.97,smoothstep(.0,.07,depth));
	a=mix(a,.46,clear_*join);
	a=mix(a,1.,max(foam,freeze));
	a=mix(a,.45+.6*thread+.2*white,drop);
	// Thin enough for the ground of its own country to show through: a desert keeps banks of sand, a moor banks of peat.
	a=mix(a,.36*(1.-smoothstep(1.02,1.12+.35*patchy,shore)),bank);
	// In the mouth the edges go first and ever more softly, then the whole surface hands over to the open water.
	float soft=smoothstep(.0,.45,sea);
	float rim=mix(.95,-.25,smoothstep(.0,.8,sea));
	float hand=1.-soft*smoothstep(rim,rim+mix(.12,.95,soft),shore+.16*(patchy-.5));
	ALPHA=clamp(a*hand*(1.-smoothstep(.35,1.,sea)),0.,1.);
	col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45*(1.-visibility));
	if(foreign>.5){
		float light=dot(col,vec3(.3,.59,.11));
		vec3 hue=mix(shoal_tone,sea_tone,smoothstep(.0,.16,depth*.6));
		float deepest=dot(hue,vec3(.3,.59,.11));
		// The water keeps the light and shade it has at home, and is as deep in colour.
		hue=mix(vec3(deepest),hue,.92);
		col=mix(col,max(hue,vec3(0.))*(.34+2.5*light),.86*(1.-foam*.9)*(1.-bank));
		col=mix(col,mix(shoal_tone,vec3(.9),.45)*(.55+1.2*light),brew.x*.55*(1.-foam));
		col*=1.-.6*brew.w*(1.-foam);
		// Foam takes a breath of the colour of the air.
		col=mix(col,col*mix(vec3(1.),shoal_tone/max(.05,dot(shoal_tone,vec3(.3,.59,.11))),.22),foam);
	}
	ALBEDO=col*(1.-.2*night);
	vec3 n=normalize(normalize(up_v)+vec3(fleck,0.)*(.55+.5*white)*(.35+.65*near)*water);
	NORMAL=n;
	ROUGHNESS=mix(.9,mix(.13,.7,foam),water);
	SPECULAR=.55*(1.-foam)*water;
	float fres=.03+.97*pow(1.-clamp(dot(n,VIEW),0.,1.),4.5);
	vec3 sky=mix(mix(vec3(.30,.48,.68),vec3(.62,.74,.84),fres),mix(vec3(.62,.42,.46),vec3(1.,.67,.38),smoothstep(-.3,.5,VIEW.x+fleck.x)),golden);
	EMISSION=sky*fres*.62*(1.-night*.9)*(1.-foam);
	float spark=smoothstep(.26,.44,fleck.x+fleck.y*.7)*near;
	EMISSION+=mix(vec3(1.,.95,.82)*.25,vec3(1.,.62,.28)*1.1,golden)*spark*(.25+fres)*(1.-night*.92+moonlit*.6)*(1.-foam);
	if(foreign>.5){
		EMISSION=mix(EMISSION,vec3(dot(EMISSION,vec3(.3,.59,.11)))*air_tone,.8)*(1.+1.6*brew.z);
		ROUGHNESS=mix(ROUGHNESS,.06,brew.z*.7);
		EMISSION+=glow_tone*brew.y*(foam*.5+.5*smoothstep(.55,.8,patchy))*.8*smoothstep(.45,.95,night);
	}
	EMISSION*=water*(.45+.55*visibility);
}
