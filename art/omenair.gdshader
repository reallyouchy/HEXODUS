shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, depth_draw_never, shadows_disabled;
// Things that stand or move in the air. part: 0 funnel, 1 wall of dust, 2 spiral storm, 3 breaking wave,
// 4 fiery trail. UV.x runs round or along, UV.y from the foot (0) to the top (1).
uniform int part=0;
uniform float age=0.;
uniform float night=0.;
uniform float seed=0.;
uniform vec3 tone : source_color=vec3(.6,.5,.4);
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
varying vec3 lp;
float vn(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
float fbm(vec3 q){return vn(q)*.5+vn(q*2.1+3.)*.28+vn(q*4.7+7.)*.22;}
void vertex(){
	lp=VERTEX;
	if(part==0){
		// The rope sways and trails behind its foot.
		float h=UV.y;
		VERTEX.x+=(sin(TIME*1.1+h*2.6)*.09+sin(TIME*2.3+h*6.)*.03)*(1.-h)*(.4+h);
		VERTEX.z+=(cos(TIME*.9+h*3.1)*.08)*(1.-h)*(.4+h)+.16*h*h;
		VERTEX.xz*=1.+.09*sin(TIME*5.+h*17.);
	}
	if(part==2){
		// The storm is a mountain of cloud: high round the eye, falling away in shelves, with towers along its arms.
		vec2 p=UV*2.-1.;
		float r=length(p),ang=atan(p.y,p.x);
		float arms=.5+.5*sin(2.*(ang+2.7*log(r+.07)+TIME*.4));
		float tw=ang+1.1*log(r+.09)+TIME*.4;
		VERTEX.y+=.17*(vn(vec3(vec2(cos(tw),sin(tw))*r*9.,seed))-.3)*smoothstep(.06,.2,r)+.13*arms*smoothstep(.12,.3,r)*(1.-smoothstep(.6,1.,r));
	}
	if(part==1)VERTEX.z+=.10*(vn(vec3(VERTEX.x*5.,VERTEX.y*5.-TIME*.8,seed))-.5);
}
void fragment(){
	vec3 col=tone;
	float a=1.;
	float relief=0.;
	float rough=1.;
	vec3 fire=vec3(0.);
	float env=smoothstep(0.,.1,age)*(1.-smoothstep(.86,1.,age));
	if(part==0){
		float ang=UV.x*6.2832-TIME*7.+UV.y*9.;
		vec3 q=vec3(cos(ang),sin(ang),UV.y*5.-TIME*1.4);
		float n=fbm(q*2.2+seed);
		float rim=abs(dot(dir(NORMAL,VIEW),VIEW));
		col=mix(tone*.62,tone*1.35,n)*(.75+.4*UV.y);
		relief=.05*n;
		a=smoothstep(.02,.55,rim)*(.62+.6*n)*(1.-smoothstep(.86,1.,UV.y));
	}else if(part==1){
		vec3 q=vec3(lp.x*3.2,lp.y*4.-TIME*.55,seed+TIME*.25);
		float n=fbm(q);float m=fbm(q*2.7+2.);
		float top=UV.y+.34*(n-.5)+.12*(m-.5);
		col=mix(tone*.55,tone*1.28,clamp(n*.7+m*.5-.12+UV.y*.25,0.,1.));
		relief=.16*n+.06*m;
		a=(1.-smoothstep(.62,.92,top))*smoothstep(.02,.24,UV.y+.3*(m-.5))*smoothstep(0.,.14,UV.x)*smoothstep(1.,.86,UV.x)*.93;
	}else if(part==2){
		vec2 p=UV*2.-1.;
		float r=length(p);
		float ang=atan(p.y,p.x);
		// The whole storm turns as one, so that its bands never wind themselves to threads.
		float turn=ang+1.1*log(r+.09)+TIME*.4;
		vec2 e=vec2(cos(turn),sin(turn))*r;
		float arms=.5+.5*sin(2.*(ang+2.7*log(r+.07)+TIME*.4)+2.*fbm(vec3(p*3.,seed)));
		float n=fbm(vec3(e*6.,seed+TIME*.05));float m=fbm(vec3(e*11.,seed+TIME*.08));
		float d=n*.7+m*.3+.32*arms*smoothstep(.1,.5,r)+.4*smoothstep(.42,.12,r);
		a=smoothstep(.40,.72,d)*(1.-smoothstep(.62,1.,r+.22*(n-.5)))*smoothstep(.05,.1,r);
		col=mix(vec3(.40,.44,.52),vec3(.95,.96,.98),smoothstep(.25,.75,m*.55+n*.45+.12*smoothstep(.2,.05,r)));
		relief=.12*n+.05*arms;
		a*=.95;
	}else if(part==3){
		vec3 q=vec3(lp.x*7.,UV.y*3.+TIME*1.7,seed);
		float n=fbm(q);float m=fbm(q*3.1);
		float foam=smoothstep(.72,.95,UV.y+.35*(n-.5))+smoothstep(.62,.75,m)*.5*UV.y+.6*(1.-smoothstep(.0,.10,UV.y+.1*(m-.5)));
		relief=.09*n+.03*m;rough=mix(.1,.8,clamp(foam,0.,1.));
		col=mix(mix(vec3(.02,.14,.20),vec3(.10,.46,.48),smoothstep(.15,.9,UV.y)+.25*(n-.5)),vec3(.95,.98,.98),clamp(foam,0.,1.));
		a=mix(.94,1.,foam)*smoothstep(0.,.22,UV.x)*smoothstep(1.,.78,UV.x);
		// The sun shines through the thin green lip.
		fire=vec3(.02,.16,.15)*smoothstep(.45,.9,UV.y)*(1.-foam)*(1.-night);
	}else{
		float n=fbm(vec3(UV.x*6.,UV.y*5.-TIME*6.,seed));
		float rim=abs(dot(dir(NORMAL,VIEW),VIEW));
		col=mix(vec3(1.,.95,.75)*1.8,vec3(1.,.36,.06)*1.3,smoothstep(.0,.55,UV.y+.3*(n-.5)));
		a=pow(clamp(1.-UV.y,0.,1.),1.5)*(.35+.9*n)*smoothstep(.0,.6,rim);
		env=1.;
	}
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 nn=dir(cross(dx,dy),VIEW);
	if(part==2)nn=dir(mix(dir(NORMAL,VIEW),nn*sign(dot(nn,VIEW)+1e-5),.18),VIEW);
	if(dot(nn,VIEW)<0.)nn=-nn;
	vec3 r1=cross(dy,nn),r2=cross(nn,dx);
	float det=dot(dx,r1);
	NORMAL=dir(abs(det)*nn-sign(det)*.35*(dFdx(relief)*r1+dFdy(relief)*r2),nn);
	if(!(a>=0.)||!(a<=9.)||!(dot(col,col)<1e4)||!(dot(fire,fire)<1e4)||!(dot(NORMAL,NORMAL)<4.))discard;
	ALBEDO=part==4?vec3(0.):min(col,vec3(1.));
	EMISSION=part==4?col:fire+(part==3?vec3(0.):col*.14*(1.-.8*night));
	ROUGHNESS=rough;
	SPECULAR=part==3?.6:0.;
	ALPHA=clamp(a*env,0.,1.)*(part==3?1.:standing(VERTEX,SCREEN_UV,VIEWPORT_SIZE));
}
