shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// The face of a gas or ice giant. There is no ground here and no surface either: the mesh is only the top of the air.
// Every ray that enters is followed down through vapour that thickens little by little, gathering colour and light on
// the way, so edges are feathers, thin places let the depths through, and nothing has a side or a slope to it.
uniform vec3 bright : source_color=vec3(.95,.85,.7);
uniform vec3 middle : source_color=vec3(.85,.7,.5);
uniform vec3 dark : source_color=vec3(.55,.42,.3);
uniform sampler2D deck : repeat_enable, filter_linear; // how far the bands wander, over the whole world
uniform sampler3D billow : repeat_enable, filter_linear; // heads of cloud: 1 in the middle of each, 0 between
uniform vec4 whirls[6]; // the great storms: the middle of each, and how wide it is
uniform vec3 sun_local=vec3(.5,.5,.7);
uniform float detail_level=2.;
uniform float night;
global uniform sampler3D lattice : repeat_enable, filter_linear;
const float DEEP=.8;
varying vec3 at;
varying flat vec3 eye;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
const mat3 TURN=mat3(vec3(.0,.8,.6),vec3(-.8,.36,-.48),vec3(-.6,-.48,.64));
float head(vec3 q){return clamp(textureLod(billow,q,0.).r*1.75-.75,0.,1.);}
// How high the cloud stands at a point, from 0 at the bottom of the air to 1 at its top: heads heaped upon heads.
float heap(vec3 q,float zone,float fine,float calm){
	float big=head(q*.075);
	float h=.12+.16*zone+.34*big+.24*head(TURN*q*.2+.37)*(.5+.5*big);
	if(fine>-.5){
		float small=head(TURN*(TURN*q)*.5+.71);
		h+=.15*small;
		if(fine>.01)h+=(head(TURN*q*1.25+.13)-.4)*.15*fine*(.4+.6*small)+(vnoise(TURN*q*11.)-.5)*.09*fine;
	}
	// Seen from afar the heads sink into the bands they belong to.
	return mix(h,.22+.36*zone+(h-.42)*.4,calm);
}
void vertex(){
	at=VERTEX;
	eye=(inverse(MODELVIEW_MATRIX)*vec4(0.,0.,0.,1.)).xyz;
}
void fragment(){
	vec3 d=normalize(at);
	float top=length(at);
	vec3 view=normalize(at-eye);
	float wide=length(fwidth(at));
	// Storms wind the cloud round themselves, faster toward the middle.
	vec3 w=d;
	float storm=0.,core=0.;
	for(int i=0;i<6;i++){
		if(whirls[i].w<=0.)continue;
		float r=distance(w,whirls[i].xyz)/whirls[i].w;
		if(r>1.5)continue;
		float turn=(1.-smoothstep(0.,1.5,r));
		float a=turn*turn*5.5;
		vec3 k=whirls[i].xyz;
		w=w*cos(a)+cross(k,w)*sin(a)+k*dot(k,w)*(1.-cos(a));
		storm=max(storm,1.-smoothstep(.35,1.2,r));
		core=max(core,1.-smoothstep(.0,.35,r));
	}
	// The winds blow along the bands: everything is drawn out from west to east and curls where two of them meet.
	float lat=asin(clamp(w.y,-1.,1.));
	vec3 e=vec3(w.x*3.,w.y*13.,w.z*3.);
	float c1=vnoise(e+vec3(TIME*.004,0.,0.))-.5;
	float c2=vnoise(e*vec3(2.6,2.2,2.6)+vec3(c1*4.,c1*1.5,31.))-.5;
	float c3=vnoise(e*vec3(6.,5.,6.)+vec3(c2*5.,c2*2.,57.))-.5;
	float c4=vnoise(e*vec3(12.,13.,12.)+vec3(c3*4.,c3*3.,83.))-.5;
	float wander=textureLod(deck,vec2(atan(w.x,w.z)/6.2831853+.5,.5-lat/3.1415927),0.).r*2.-1.;
	float y=lat+wander*.05+c1*.075+c2*.05+c3*.024+c4*.01;
	// Many bands of unequal width, each running into the next.
	float zone=.5+.27*sin(y*13.+.6)+.17*sin(y*23.7+2.1)+.1*sin(y*47.+c1*2.);
	zone=clamp((zone-.5)*1.5+.5+c2*.12+c3*.22+c4*.16,0.,1.);
	float hue=.5+.5*sin(y*8.3+1.9+c2);
	vec3 tone=mix(mix(dark,middle,.12)*.92,middle,smoothstep(.1,.55,zone));
	tone=mix(tone,bright,smoothstep(.5,.95,zone));
	tone=mix(tone,mix(middle,bright,.5)*vec3(1.03,.98,.95),hue*.3);
	tone=mix(tone,mix(bright,vec3(1.),.4),storm*.5);
	tone=mix(tone,mix(dark,middle,.5),core*.45);
	zone=max(zone,storm*.85);
	// The cloud leans with the wind and boils slowly where it stands.
	vec3 grow=vec3(1.,1.35,1.);
	vec3 drift=(w-d)*7.+vec3(c1,c2*.5,c1)*.6+vec3(TIME*.01,0.,TIME*.006);
	float fine=1.-smoothstep(.03,.12,wide);
	float calm=smoothstep(.011,.027,wide);
	int steps=detail_level>1.5?16:(detail_level>.7?11:7);
	float slope=max(.13,-dot(view,d));
	float leap=DEEP/slope/float(steps);
	float shake=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
	float t=leap*shake;
	float clear=1.;
	vec3 sum=vec3(0.);
	// Down in the deck the air is dim and full of the colour of the belts.
	vec3 deep_=mix(tone,dark,.5)*mix(.56,.68,calm);
	vec3 crown=mix(tone,vec3(1.),.36);
	vec3 sunward=normalize(sun_local-d*dot(sun_local,d)*.8);
	for(int i=0;i<steps;i++){
		vec3 p=at+view*t;
		float up=1.-(top-length(p))/DEEP;
		if(up>1.02)break;
		vec3 q=p*grow+drift;
		float h=heap(q,zone,fine,calm);
		float thick=smoothstep(-.03,.24,h-up);
		if(thick>.004){
			float gone=exp(-thick*leap*17.);
			// The side of a head that faces the sun is bright and the far side dim. Hollows get little light at all.
			float side=h-heap(q+sunward*.2,zone,-1.,calm)-.07;
			float lit=clamp(.42+side*2.1,0.,1.)*.62+smoothstep(.15,.85,up)*.5;
			vec3 c=mix(deep_,crown,smoothstep(.12,.95,lit));
			sum+=clear*(1.-gone)*c;
			clear*=gone;
			if(clear<.02)break;
		}
		t+=leap;
	}
	// Toward the rim one looks through ever more air, until only its glow is left.
	float haze=pow(1.-clamp(-dot(view,d),0.,1.),2.4);
	vec3 col=sum+clear*mix(deep_*.92,crown*.9,haze);
	col=mix(col,mix(middle,vec3(1.),.38),haze*.5);
	ALBEDO=min(col*1.02,vec3(.95));
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(d,0.)).xyz);
	ROUGHNESS=1.;
	EMISSION=tone*col*.05*(1.-.8*night);
}
