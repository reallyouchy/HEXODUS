shader_type canvas_item;
// The birth of everything, laid over the galaxy of the title: darkness, a point, the burst, and a front behind which the
// galaxy shows. What is dark hides it, what is bright is added to it.
render_mode blend_premul_alpha, unshaded;
uniform float time = 0.;
uniform vec2 heart = vec2(.5);
const float SPARK=1., BURST=1.7, REST=7.4;
float hash(vec2 p){ vec3 q=fract(vec3(p.xyx)*.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
float noise(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y); }
float fbm(vec2 p){ float s=0., a=.5; for(int i=0;i<5;i++){ s+=a*noise(p); p=mat2(vec2(1.6,1.2),vec2(-1.2,1.6))*p+7.3; a*=.5; } return s; }
void fragment(){
	vec2 p=(UV-heart)*vec2(1.7778,1.);
	float d=length(p);
	vec3 light=vec3(0.);
	float dark=1.;
	float t=time-BURST;
	// A point, drawing itself together before it goes.
	float wake=smoothstep(SPARK,BURST-.25,time)*step(t,0.);
	float grip=1.-.75*smoothstep(-.3,0.,t);
	light+=vec3(1.,.93,.82)*wake*(exp(-d*d/(.000012*grip*grip+.000002))*1.6+.0011*grip/(d+.0035)*(.7+.3*sin(time*31.)));
	if(t>0.){
		float ang=atan(p.y,p.x);
		float rough=fbm(vec2(cos(ang),sin(ang))*2.6+t*.25);
		float front=2.3*(1.-exp(-t*.95))*(.8+.4*rough);
		dark=smoothstep(front*.55,front,d)*(1.-smoothstep(1.3,2.4,t));
		float inside=1.-smoothstep(front*.8,front,d);
		float going=1.-smoothstep(2.6,REST-BURST-.15,t);
		// Clouds, torn outward from the middle and thinning as they go.
		float wide=.16+.62*front;
		vec2 q=p/wide*1.7;
		vec2 warp=vec2(fbm(q+vec2(1.7,9.2)),fbm(q*1.1+vec2(8.3,2.8)));
		float n=fbm(q*1.3+warp*2.4);
		float m=fbm(q*2.1-warp*1.6+4.);
		vec3 gas=mix(vec3(.16,.22,.95),vec3(.82,.2,.6),smoothstep(.4,.74,n));
		gas=mix(gas,vec3(1.,.66,.28),smoothstep(.5,.72,m)*exp(-d*1.6/wide));
		gas=mix(gas,vec3(.2,.85,.95),smoothstep(.55,.75,warp.x)*.55);
		float body=pow(smoothstep(.28,.85,n*.72+m*.42),1.7);
		light+=gas*body*inside*going*going*(1.5*exp(-t*.55)+.35)*1.25;
		// The front itself, bright at first.
		float rim=exp(-abs(d-front)*mix(26.,9.,smoothstep(0.,1.4,t)));
		light+=mix(vec3(1.,.85,.6),vec3(.5,.7,1.),smoothstep(0.,.8,t))*rim*exp(-t*1.9)*(.5+rough)*1.5;
		// Stars and small galaxies flying past, fast at first and then hardly at all.
		float gone=1.9*(1.-exp(-t*.85));
		float speed=1.62*exp(-t*.85);
		for(int i=0;i<11;i++){
			float fi=float(i);
			float z=fract(fi/11.+gone);
			float zoom=mix(11.,.55,pow(z,.6));
			float a=fi*2.4;
			mat2 turn=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
			vec2 g=turn*p*zoom+fi*17.3;
			vec2 cell=floor(g);
			vec2 seed=vec2(hash(cell+fi),hash(cell*1.7+fi*3.1));
			if(seed.x>.62) continue;
			vec2 off=fract(g)-(.3+.4*seed);
			vec2 out_=normalize(turn*p+1e-5);
			float along=dot(off,out_), side=dot(off,vec2(-out_.y,out_.x));
			float seen=smoothstep(0.,.25,z)*smoothstep(1.,.75,z)*inside*going;
			vec3 tint=mix(vec3(.62,.76,1.),vec3(1.,.8,.55),hash(cell+9.1));
			if(seed.y>.86&&zoom<7.){
				// A spiral, tilted its own way.
				float b=seed.x*20.;
				vec2 s=mat2(vec2(cos(b),sin(b)),vec2(-sin(b),cos(b)))*off; s.y*=1.4+2.*hash(cell+4.);
				float r=length(s)*9.;
				float arm=.5+.5*cos(2.*atan(s.y,s.x)-5.*log(r+.12));
				light+=seen*(vec3(1.,.86,.66)*exp(-r*5.)*1.3+tint*exp(-r*1.9)*arm*.75)*smoothstep(3.,1.8,r);
			}else{
				float core=length(vec2(along/(1.+speed*7.),side));
				light+=seen*tint*exp(-core*core*(900.+1800.*seed.y))*(.5+1.1*seed.y);
			}
		}
		// The flash: all white, then gold, then a heart that fades into the galaxy's own.
		float flash=exp(-max(t-.1,0.)*5.);
		light+=mix(vec3(1.,.74,.5),vec3(1.),sqrt(flash))*flash*5.;
		light+=vec3(1.,.82,.58)*(.05*exp(-t*.8)/(d+.02))*going;
		light+=vec3(.8,.88,1.)*exp(-abs(p.y)*90.)*exp(-abs(p.x)*1.6)*exp(-t*2.2);
	}
	light=1.-exp(-light*1.25);
	COLOR=vec4(light,dark);
}
