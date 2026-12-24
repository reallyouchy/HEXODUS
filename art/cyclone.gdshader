shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, depth_draw_always, shadows_disabled;
// Weather and water that turn or spread about a point on the globe. UV.x runs round it, UV.y along the cross-section.
// part 0: a cyclone, with a small clear eye, a wall of cloud round it and a roof that falls away in arms.
// part 1: a wave that runs out from its middle in every direction. Lengths are in tile widths.
uniform int part=0;
uniform float age=0.;
uniform float night=0.;
uniform float seed=0.;
uniform vec3 up_=vec3(0.,1.,0.);
uniform vec3 ax=vec3(1.,0.,0.);
uniform vec3 az=vec3(0.,0.,1.);
uniform float ball=10.;
uniform float tile=1.;
uniform float lie=0.;
uniform float ring=0.;
uniform float tall=.3;
uniform sampler2D coast : filter_linear, repeat_enable, hint_default_white;
uniform float far=1.;
uniform vec3 tone : source_color=vec3(.6);
global uniform sampler3D lattice : repeat_enable, filter_linear;
varying vec3 q_;
varying vec3 up_v;
float vn(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
float fbm(vec3 q){return vn(q)*.5+vn(q*2.1+3.)*.28+vn(q*4.7+7.)*.22;}
const float EYE=.27;
float arms(float a,float r){return .5+.5*sin(2.*a+6.4*log(r+.12));}
vec2 wind(float a,float r){float t=a+2.5*log(r+.12);return vec2(cos(t),sin(t))*r;}
// Returns the turning angle, the radius and the height of a point of the cross-section.
vec3 cut(vec2 uv){
	float a=uv.x*6.28318;
	if(part==0){
		float s=a+TIME*.55;
		float r,y;
		if(uv.y<.4){
			float h=uv.y/.4;
			r=EYE+.03*h+.12*pow(h,3.);
			y=.02+.42*h;
			// Columns of cloud wind up the wall.
			float t=vn(vec3(cos(s+h*1.3)*4.,sin(s+h*1.3)*4.,h*2.2+seed));
			r-=.05*(t-.5)*smoothstep(0.,.25,h);
		}else{
			float h=(uv.y-.4)/.6;
			r=EYE+.15+2.45*pow(h,1.25);
			y=.44+.07*sin(min(h*6.,1.57))-.40*pow(h,.8);
			// Every lump is drawn out along the arms.
			vec2 e=wind(s,r);
			float arm=arms(s,r)-.5;
			y+=(.13*(vn(vec3(e*4.2,seed))-.45)+.05*(vn(vec3(e*10.,seed+4.))-.5))*(1.-.4*h)+.13*arm*smoothstep(.08,.35,h)*(1.-.5*h);
		}
		return vec3(a,r,max(y,.015));
	}
	float r,y;
	float vary=.55+.55*vn(vec3(cos(a)*3.,sin(a)*3.,seed+age*2.))+.5*vn(vec3(cos(a)*11.,sin(a)*11.,seed+age*5.)+uv.y);
	// It rears up over the shallows, breaks on the shore and is spent before the high ground.
	vec2 c=textureLod(coast,vec2(uv.x,.5),0.).rg*far;
	float past=smoothstep(c.x-.08,c.x+.42,ring);
	vary*=(1.+.45*smoothstep(c.x-.7,c.x-.05,ring))*(1.-.97*past);
	float at_=min(ring,c.y);
	float fall_=smoothstep(c.x-.2,c.x+.2,ring);
	if(uv.y<.6){float t=uv.y/.6;r=at_-.62*(1.-t);y=pow(smoothstep(0.,1.,t),1.35);}
	else{float t=(uv.y-.6)/.4;r=at_+(.09+.13*fall_)*(exp(-pow((t-.16)/.2,2.))-.527)+.10*t*t;y=cos(t*1.5708);}
	return vec3(a,max(r,0.),y*tall*vary);
}
vec3 spot(vec3 c){
	vec3 n=normalize(up_+(ax*cos(c.x)+az*sin(c.x))*c.y*tile/ball);
	return n*(ball+lie+c.z*tile);
}
void vertex(){
	vec3 c=cut(UV);
	q_=c;
	VERTEX=spot(c);
	vec3 dx=spot(cut(UV+vec2(.006,0.)))-spot(cut(UV-vec2(.006,0.)));
	vec3 dy=spot(cut(vec2(UV.x,min(1.,UV.y+.012))))-spot(cut(vec2(UV.x,max(0.,UV.y-.012))));
	vec3 n=cross(dx,dy);
	NORMAL=length(n)>1e-9?normalize(n):normalize(VERTEX);
	up_v=normalize((MODELVIEW_MATRIX*vec4(normalize(VERTEX),0.)).xyz);
}
void fragment(){
	vec3 col=tone;float a=1.;vec3 glow=vec3(0.);
	float r=q_.y;
	if(part==0){
		float s=q_.x+TIME*.55;
		vec2 e=wind(s,r);
		float n=fbm(vec3(e*3.6,seed));
		float m=fbm(vec3(e*9.,seed+TIME*.05));
		bool wall=UV.y<.4;
		float h=wall?UV.y/.4:(UV.y-.4)/.6;
		if(wall){
			float streak=fbm(vec3(cos(s+h*1.3)*7.,sin(s+h*1.3)*7.,h*2.6+seed));
			col=mix(vec3(.12,.14,.19),vec3(.44,.47,.52),smoothstep(.0,1.,h*.75+.7*(streak-.42)));
			a=smoothstep(0.,.12,h+.12*(streak-.5))*.98;
		}else{
			float arm=arms(s,r)-.5;
			// A solid shield round the eye, then two long arms with thinner bands and clear air between.
			float shield=1.-smoothstep(.10,.42,h);
			float band=.5+.5*sin(5.*s+15.*log(r+.12)+3.*n);
			float d=n*.55+m*.35+1.05*arm*smoothstep(.06,.3,h)+.16*(band-.5)+.45*shield-.22*h;
			a=max(smoothstep(.22,.74,d+.45*(m-.5)),.42*smoothstep(.35,.7,n*.6+m*.4))*(1.-smoothstep(.66,1.,h+.3*(n-.5)))*.96;
			col=mix(vec3(.15,.18,.24),vec3(.50,.52,.56),smoothstep(.22,.85,n*.45+m*.35+.55*arm*smoothstep(0.,.3,h)+.16+.12*shield));
		}
		glow=col*.30*(1.-.8*night);
		a*=smoothstep(0.,.12,age)*(1.-smoothstep(.86,1.,age));
		ROUGHNESS=1.;SPECULAR=0.;
	}else{
		vec3 p=vec3(cos(q_.x),sin(q_.x),0.)*r;
		float n=fbm(p*5.+vec3(0.,0.,TIME*.5));float m=fbm(p*15.+vec3(0.,0.,TIME*1.3+q_.z*9.));
		float crest=smoothstep(.70,.98,q_.z/max(tall,.01)+.35*(n-.5));
		float foot=smoothstep(.9,.99,UV.y+.06*(m-.5));
		vec2 c=textureLod(coast,vec2(UV.x,.5),0.).rg*far;
		float broke=smoothstep(c.x-.25,c.x+.05,ring);
		float foam=clamp(broke*smoothstep(.35,.6,UV.y+.5*(m-.5))+crest*smoothstep(.3,.55,m)+foot+.55*smoothstep(.60,.72,m)*smoothstep(.15,.6,UV.y),0.,1.);
		col=mix(mix(vec3(.02,.17,.24),vec3(.08,.44,.48),smoothstep(.2,1.,q_.z/max(tall,.01))+.3*(n-.5)),vec3(.94,.97,.97),foam);
		glow=vec3(.01,.12,.12)*crest*(1.-foam)*(1.-night);
		// Its back melts into the sea.
		a=smoothstep(0.,.3,UV.y)*mix(.93,1.,foam)*(1.-smoothstep(c.x+.25,c.x+.5,ring))*(1.-smoothstep(.84,1.,age))*smoothstep(0.,.05,age);
		ROUGHNESS=mix(.14,.8,foam);SPECULAR=.55;
	}
	if(a<.02)discard;
	vec3 nn=normalize(NORMAL);
	if(dot(nn,up_v)<0.&&!(part==0&&UV.y<.4))nn=-nn;
	if(dot(nn,VIEW)<0.)nn=normalize(nn-1.02*dot(nn,VIEW)*VIEW);
	if(part==0)nn=normalize(mix(nn,up_v,.45));
	NORMAL=nn;
	ALBEDO=min(col,vec3(1.));
	EMISSION=glow;
	ALPHA=clamp(a,0.,1.);
}
