shader_type canvas_item;
// Laid over the flight into a campaign: dust streaming past, and the glare of the home star as the camera goes by it.
render_mode blend_premul_alpha, unshaded;
uniform float glare = 0.;
uniform float rush = 0.;
uniform float time = 0.;
uniform vec2 heart = vec2(.5);
float hash(vec2 p){ vec3 q=fract(vec3(p.xyx)*.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
void fragment(){
	vec3 light=vec3(0.);
	vec2 c=(UV-.5)*vec2(1.7778,1.);
	if(rush>.01) for(int i=0;i<7;i++){
		float fi=float(i);
		float z=fract(fi/7.+time*.42);
		float zoom=mix(9.,.6,z);
		vec2 g=c*zoom+fi*13.7;
		vec2 cell=floor(g);
		vec2 seed=vec2(hash(cell+fi),hash(cell*1.9+fi));
		if(seed.x>.45) continue;
		vec2 off=fract(g)-(.3+.4*seed);
		vec2 o=normalize(c+1e-5);
		float core=length(vec2(dot(off,o)/(1.+9.*rush),dot(off,vec2(-o.y,o.x))));
		light+=mix(vec3(.7,.82,1.),vec3(1.,.86,.66),seed.y)*exp(-core*core*2600.)*smoothstep(0.,.3,z)*smoothstep(1.,.7,z)*rush*.55;
	}
	vec2 p=(UV-heart)*vec2(1.7778,1.);
	float d=length(p);
	float a=atan(p.y,p.x);
	float ray=.75+.25*sin(a*7.+time*.3)*sin(a*13.-time*.2);
	float shine=glare*(.16/(d+.05)*ray+exp(-d*d*3.)*1.4)+pow(glare,3.)*5.;
	light+=mix(vec3(1.,.74,.4),vec3(1.,.96,.88),clamp(shine*.6,0.,1.))*shine;
	light=1.-exp(-light*1.3);
	COLOR=vec4(light,smoothstep(.75,1.,glare));
}
