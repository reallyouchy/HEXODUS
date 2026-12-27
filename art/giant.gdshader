shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_disabled;
// The face of a gas or ice giant. There is no ground here: the mesh is only the top of a layer of cloud, and every ray
// that enters it is followed down until it meets a billow. Heads stand up out of the haze, the gaps between them fall
// away into darker air, and at the edge of the world the clouds make the outline.
uniform vec3 bright : source_color=vec3(.95,.85,.7);
uniform vec3 middle : source_color=vec3(.85,.7,.5);
uniform vec3 dark : source_color=vec3(.55,.42,.3);
uniform sampler2D deck : repeat_enable, filter_linear; // how far the bands wander, over the whole world
uniform vec4 whirls[6]; // the great storms: the middle of each, and how wide it is
uniform float detail_level=2.;
uniform float night;
global uniform sampler3D lattice : repeat_enable, filter_linear;
const float DEEP=.5;
varying vec3 at;
varying flat vec3 eye;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
// Heads of cloud: a round dome over each point strewn through space, meeting its neighbours in a crease.
float puff(vec3 q){
	vec3 o=floor(q-.5);
	float d=9.;
	for(int i=0;i<8;i++){
		vec3 c=o+vec3(float(i&1),float((i>>1)&1),float(i>>2));
		vec3 to=c+.2+.6*texelFetch(lattice,ivec3(c)&ivec3(63),0).gba-q;
		d=min(d,dot(to,to));
	}
	return max(0.,1.-d*1.15);
}
// Each size of billow lies at an angle to the one before, so that no lines of the noise show.
const mat3 TURN=mat3(vec3(.0,.8,.6),vec3(-.8,.36,-.48),vec3(-.6,-.48,.64));
// The bright zones are banked high with cloud and the belts between them lie open.
float cloud(vec3 q,float fine,float zone){
	q=TURN*q;
	float a=vnoise(q*.62+3.);
	a=smoothstep(.45-.45*zone,1.05-.25*zone,a);
	float b=puff(TURN*q*1.15+7.);
	// While the ray is still on its way down the small heads are only guessed at.
	float c=fine<0.?.55:puff(TURN*(TURN*q)*2.7+21.);
	float h=a*.36+b*.4*(.35+.65*a)+c*.17*(.3+.7*b);
	if(fine>.01)h+=(puff(TURN*q*6.3+43.)*.08+vnoise(TURN*(TURN*q)*17.+11.)*.04*fine)*fine*(.4+.6*c);
	return h;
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
		storm=max(storm,1.-smoothstep(.55,1.15,r));
		core=max(core,1.-smoothstep(.0,.3,r));
	}
	// Winds blow along the bands, so the edges between them curl over one another.
	vec3 e=w*10.;
	float c1=vnoise(e*vec3(.55,1.5,.55)+vec3(0.,TIME*.006,0.))-.5;
	float c2=vnoise(e*vec3(1.5,3.6,1.5)+c1*3.+31.)-.5;
	float c3=vnoise(e*vec3(3.3,9.,3.3)+c2*3.+57.)-.5;
	float reach=textureLod(deck,vec2(atan(w.x,w.z)/6.2831853+.5,.5-asin(clamp(w.y,-1.,1.))/3.1415927),0.).r*2.-1.;
	float band=asin(clamp(w.y,-1.,1.))*7.+reach*1.6+c1*.75+c2*.42+c3*.2;
	float b=mod(band,3.),step_=fract(b);
	float soft=smoothstep(.72,1.,step_);
	vec3 tone=b<1.?mix(bright,dark,soft):b<2.?mix(dark,middle,soft):mix(middle,bright,soft);
	float zone=b<1.?1.-soft:b<2.?soft*.7:mix(.7,1.,soft);
	zone=max(zone,storm*.8);
	// Thin streaks drawn out within each band.
	float streak=vnoise(vec3(band*5.5,c1*4.+3.,c2*3.+9.))-.5;
	tone=mix(tone,streak>0.?bright:dark,abs(streak)*.7);
	tone=mix(tone,mix(bright,vec3(1.),.35),storm*.45);
	tone=mix(tone,dark*.9,core*.6);
	// The cloud is drawn out along the wind and leans into the storms. It boils slowly where it stands.
	vec3 lay=w-d;
	vec3 grow=vec3(1.,1.45,1.);
	vec3 drift=lay*7.+vec3(c1,c2*.5,c1)*.45+vec3(0.,TIME*.012,0.);
	float fine=1.-smoothstep(.02,.09,wide);
	int steps=detail_level>1.5?12:(detail_level>.7?9:6);
	float slope=max(.2,-dot(view,d));
	float leap=DEEP/slope/float(steps);
	float shake=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
	float t=leap*shake*.6,last=0.,h=0.,gap=0.,was=0.;
	vec3 p=at;
	bool met=false;
	for(int i=0;i<steps;i++){
		p=at+view*t;
		float r=length(p);
		if(r>top+.002)break;
		h=cloud(p*grow+drift,-1.,zone);
		gap=r-(top-DEEP*(1.-h));
		if(gap<0.){met=true;break;}
		was=gap;last=t;
		t+=leap;
	}
	if(met){t=mix(last,t,was/max(.0001,was-gap));p=at+view*t;}
	else if(length(p)>top+.002&&slope<=.2001)discard;
	vec3 q=p*grow+drift;
	h=cloud(q,fine,zone);
	float s=max(.05,wide*1.2);
	vec3 u1=normalize(cross(d,vec3(.13,.97,.2))),u2=cross(d,u1);
	vec3 lean=u1*(cloud(q+u1*grow*s,fine,zone)-h)+u2*(cloud(q+u2*grow*s,fine,zone)-h);
	float far=smoothstep(.12,.4,wide);
	vec3 n=normalize(d-lean/s*DEEP*mix(1.9,.8,far));
	float low=smoothstep(.1,.86,h);
	// Heads catch the light. Between them the air is deep, dim and full of the colour of the belts.
	vec3 deep_=mix(tone*mix(tone,vec3(1.),.25),dark,.45)*.86;
	vec3 col=mix(deep_,mix(tone,vec3(1.),.12+.32*low),low);
	// Light seeps through thin edges, and the air itself hazes over toward the rim of the world.
	float rim=pow(1.-clamp(-dot(view,n),0.,1.),2.5);
	col=mix(col,mix(tone,vec3(1.),.45),rim*.35*low);
	float haze=pow(1.-clamp(-dot(view,d),0.,1.),3.);
	col=mix(col,mix(middle,vec3(1.),.35),haze*.55);
	ALBEDO=min(col*1.04,vec3(.97));
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(n,0.)).xyz);
	ROUGHNESS=1.;
	EMISSION=tone*tone*(.06+.07*low)*(1.-.8*night);
}
