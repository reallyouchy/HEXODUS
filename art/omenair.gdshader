shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Things that stand or move in the air. part: 0 funnel, 1 wall of dust, 2 spiral storm, 3 breaking wave,
// 4 fiery trail. UV.x runs round or along, UV.y from the foot (0) to the top (1).
uniform int part=0;
uniform float age=0.;
uniform float night=0.;
uniform float seed=0.;
uniform vec3 tone : source_color=vec3(.6,.5,.4);
global uniform sampler3D lattice : repeat_enable, filter_linear;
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
	if(part==1)VERTEX.z+=.10*(vn(vec3(VERTEX.x*5.,VERTEX.y*5.-TIME*.8,seed))-.5);
}
void fragment(){
	vec3 col=tone;
	float a=1.;
	float env=smoothstep(0.,.1,age)*(1.-smoothstep(.86,1.,age));
	if(part==0){
		float ang=UV.x*6.2832-TIME*7.+UV.y*9.;
		vec3 q=vec3(cos(ang),sin(ang),UV.y*5.-TIME*1.4);
		float n=fbm(q*2.2+seed);
		float rim=abs(dot(normalize(NORMAL),VIEW));
		col=mix(tone*.62,tone*1.35,n)*(.75+.4*UV.y);
		a=smoothstep(.02,.55,rim)*(.62+.6*n)*(1.-smoothstep(.86,1.,UV.y));
	}else if(part==1){
		vec3 q=vec3(lp.x*3.2,lp.y*4.-TIME*.55,seed+TIME*.25);
		float n=fbm(q);float m=fbm(q*2.7+2.);
		float top=UV.y+.34*(n-.5)+.12*(m-.5);
		col=mix(tone*.55,tone*1.28,clamp(n*.7+m*.5-.12+UV.y*.25,0.,1.));
		a=(1.-smoothstep(.62,.92,top))*smoothstep(0.,.14,UV.x)*smoothstep(1.,.86,UV.x)*.93;
	}else if(part==2){
		vec2 p=UV*2.-1.;
		float r=length(p);
		float ang=atan(p.y,p.x);
		// The whole storm turns as one, so that its bands never wind themselves to threads.
		float turn=ang+2.1*log(r+.09)+TIME*.4;
		vec2 e=vec2(cos(turn),sin(turn))*r;
		float arms=.5+.5*sin(2.*(ang+2.7*log(r+.07)+TIME*.4)+2.*fbm(vec3(p*3.,seed)));
		float n=fbm(vec3(e*6.,seed+TIME*.05));float m=fbm(vec3(e*17.,seed+TIME*.08));
		float d=n*.7+m*.3+.32*arms*smoothstep(.1,.5,r)+.4*smoothstep(.42,.12,r);
		a=smoothstep(.40,.72,d)*(1.-smoothstep(.62,1.,r+.22*(n-.5)))*smoothstep(.05,.1,r);
		col=mix(vec3(.40,.44,.52),vec3(.95,.96,.98),smoothstep(.25,.75,m*.55+n*.45+.12*smoothstep(.2,.05,r)));
		a*=.95;
	}else if(part==3){
		vec3 q=vec3(lp.x*7.,UV.y*3.+TIME*1.7,seed);
		float n=fbm(q);float m=fbm(q*3.1);
		float foam=smoothstep(.62,.86,UV.y+.35*(n-.5))+smoothstep(.62,.75,m)*.55*UV.y+(1.-smoothstep(.0,.12,UV.y));
		col=mix(mix(vec3(.02,.14,.20),vec3(.10,.46,.48),smoothstep(.15,.9,UV.y)+.25*(n-.5)),vec3(.95,.98,.98),clamp(foam,0.,1.));
		a=mix(.94,1.,foam)*smoothstep(0.,.1,UV.x)*smoothstep(1.,.9,UV.x);
	}else{
		float n=fbm(vec3(UV.x*6.,UV.y*5.-TIME*6.,seed));
		float rim=abs(dot(normalize(NORMAL),VIEW));
		col=mix(vec3(1.,.95,.75)*1.8,vec3(1.,.36,.06)*1.3,smoothstep(.0,.55,UV.y+.3*(n-.5)));
		a=pow(1.-UV.y,1.5)*(.35+.9*n)*smoothstep(.0,.6,rim);
		env=1.;
	}
	ALBEDO=col*(1.-(part==4?0.:.62)*night);
	ALPHA=clamp(a*env,0.,1.);
}
