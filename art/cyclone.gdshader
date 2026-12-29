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
uniform float turn=0.;
uniform float golden=0.;
uniform float ring=0.;
uniform float tall=.3;
uniform sampler2D coast : filter_linear, repeat_enable, hint_default_white;
uniform float far=1.;
uniform vec3 tone : source_color=vec3(.6);
// How much taller than wide its cross-section is drawn.
uniform float lofty=1.;
uniform float focus=5.;
uniform float clear=0.;
// Thins whatever stands between the eye and the land on screen, as the other clouds do.
float standing(vec3 v,vec2 s,vec2 size){
	float r=length((s-.5)*vec2(size.x/size.y,1.))*2.;
	return 1.-(1.-smoothstep(.95,1.3,length(v)/max(focus,.01)))*(1.-smoothstep(.7,1.9,r))*clear;
}
global uniform sampler3D lattice : repeat_enable, filter_linear;
// A length of nothing has no direction, and dividing by it breaks the whole picture on some cards.
vec3 dir(vec3 v,vec3 other){v=clamp(v,vec3(-1e6),vec3(1e6));float big=max(abs(v.x),max(abs(v.y),abs(v.z)));if(!(big>1e-20))return other;v/=big;return v*inversesqrt(dot(v,v));}
float sq(float x){return x*x;}
varying vec3 q_;
varying vec3 up_v;
float vn(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
float fbm(vec3 q){return vn(q)*.5+vn(q*2.1+3.)*.28+vn(q*4.7+7.)*.22;}
const float EYE=.15;
const float WALL=.16;
float arms(float a,float r){return .5+.5*sin(2.*a+6.4*log(r+.12));}
// The same place in a storm that has been wound up less, so that puffs stay round.
vec2 calm(float a,float r){float t=a+.7*log(r+.3);return vec2(cos(t),sin(t))*r;}
vec2 wind(float a,float r){float t=a+2.5*log(r+.12);return vec2(cos(t),sin(t))*r;}
// Returns the turning angle, the radius and the height of a point of the cross-section.
vec3 cut(vec2 uv){
	float a=uv.x*6.28318;
	if(part==0){
		float s=a+turn;
		float r,y;
		if(uv.y<WALL){
			// A small eye: its wall curves back like the inside of a trumpet.
			float h=uv.y/WALL;
			r=EYE+.02*h+.09*h*h*h;
			y=.03+.27*h;
			r-=.02*(vn(vec3(cos(s+h)*4.,sin(s+h)*4.,h*2.+seed))-.5)*smoothstep(0.,.25,h);
		}else{
			// A broad, low shield that thins toward its rim.
			float h=(uv.y-WALL)/(1.-WALL);
			r=EYE+.11+3.0*pow(max(h,0.),1.25);
			y=.27-.05*smoothstep(0.,.1,h)+.035*sin(min(h*9.,1.57))-.17*h;
			vec2 e=wind(s,r);
			y+=(.075*(vn(vec3(e*4.2,seed))-.45)+.07*(vn(vec3(calm(s,r)*8.5,seed+4.))-.5))*smoothstep(0.,.12,h)+.07*(arms(s,r)-.5)*smoothstep(.12,.4,h);
		}
		return vec3(a,r,max(y,.015)*lofty);
	}
	float r,y;
	float vary=.55+.55*vn(vec3(cos(a)*3.,sin(a)*3.,seed+age*2.))+.5*vn(vec3(cos(a)*11.,sin(a)*11.,seed+age*5.)+uv.y);
	// It rears up over the shallows, breaks on the shore and is spent before the high ground.
	vec2 c=textureLod(coast,vec2(uv.x,.5),0.).rg*far;
	float past=smoothstep(c.x-.08,c.x+.42,ring);
	vary*=(1.+.45*smoothstep(c.x-.7,c.x-.05,ring))*(1.-.97*past);
	float at_=min(ring,c.y);
	float fall_=smoothstep(c.x-.2,c.x+.2,ring);
	if(uv.y<.6){float t=uv.y/.6;r=at_-.30*(1.-t);y=pow(smoothstep(0.,1.,t),1.35);}
	else{float t=(uv.y-.6)/.4;r=at_+(.035+.06*fall_)*(exp(-sq((t-.16)/.2))-.527)+.04*t*t;y=cos(t*1.5708);}
	return vec3(a,max(r,0.),y*tall*vary);
}
vec3 spot(vec3 c){
	vec3 n=dir(up_+(ax*cos(c.x)+az*sin(c.x))*c.y*tile/ball,up_);
	return n*(ball+lie+c.z*tile);
}
void vertex(){
	vec3 c=cut(UV);
	q_=c;
	VERTEX=spot(c);
	vec3 dx=spot(cut(UV+vec2(.006,0.)))-spot(cut(UV-vec2(.006,0.)));
	vec3 dy=spot(cut(vec2(UV.x,min(1.,UV.y+.012))))-spot(cut(vec2(UV.x,max(0.,UV.y-.012))));
	vec3 n=cross(dx,dy);
	NORMAL=dir(n,normalize(VERTEX));
	up_v=normalize((MODELVIEW_MATRIX*vec4(normalize(VERTEX),0.)).xyz);
}
void fragment(){
	vec3 col=tone;float a=1.;vec3 glow=vec3(0.);
	float r=q_.y;
	if(part==0){
		float s=q_.x+turn;
		// Only the body of the storm: the vapour that gives it its heads is laid over this by the game's own clouds.
		vec2 q=calm(s,r);
		float n=fbm(vec3(q*3.4,seed));
		float m=fbm(vec3(q*9.,seed+turn*.1));
		vec3 shade=mix(vec3(.47,.54,.65),vec3(.46,.37,.48),golden);
		vec3 light=mix(vec3(.66,.70,.80),vec3(.95,.72,.52),golden);
		// The eye is lined by that vapour alone.
		if(UV.y<WALL)a=0.;
		else{
			float arm=arms(s,r)-.5;
			float d=.50+.75*(1.-smoothstep(.45,1.15,r))+.95*arm*smoothstep(.45,1.1,r)+1.1*(n-.5)+.6*(m-.5)-.2*max(0.,r-.9);
			a=smoothstep(.25,.95,d)*(1.-smoothstep(1.3,2.2,r+1.2*(n-.5)))*.95*smoothstep(.44,.60,r+.12*(n-.5));
			float band=.5+.5*sin(3.*s+9.6*log(r+.12)+.8);
			band=mix(arm+.5,band,1.-smoothstep(.45,1.1,r));
			col=mix(shade*.82,light,clamp(-.05+.75*band+.9*(n-.5)+.8*(m-.5),0.,1.));
		}
		glow=col*.28*(1.-.8*night);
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
	if(part==0)a*=standing(VERTEX,SCREEN_UV,VIEWPORT_SIZE);
	if(!(a>=.02)||!(a<=9.)||!(dot(col,col)<1e4)||!(dot(glow,glow)<1e4))discard;
	vec3 nn=dir(NORMAL,up_v);
	if(dot(nn,up_v)<0.&&!(part==0&&UV.y<WALL))nn=-nn;
	if(dot(nn,VIEW)<0.)nn=dir(nn-1.02*dot(nn,VIEW)*VIEW,VIEW);
	if(part==0)nn=dir(mix(nn,up_v,.6),up_v);
	NORMAL=nn;
	ALBEDO=min(col,vec3(1.));
	EMISSION=glow;
	ALPHA=clamp(a,0.,1.);
}
