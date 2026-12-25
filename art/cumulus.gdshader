shader_type spatial;
render_mode cull_back, unshaded, shadows_disabled;
// Solid, rounded cloud heads that wall in the unexplored land. INSTANCE_CUSTOM: seed, height in the bank.
uniform float night;
uniform vec3 vapor_tone=vec3(1.);
uniform float golden;
uniform vec3 sun_dir=vec3(.6,.4,.7);
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying vec3 lp;
varying vec3 wn;
varying float seed;
varying float level;
float bump(vec3 q){return sin(q.x*5.+seed*30.)*sin(q.y*6.+seed*17.+TIME*.12)*sin(q.z*5.5-seed*23.)+.5*sin(q.x*11.-seed*9.)*sin(q.y*12.+seed*5.)*sin(q.z*10.+TIME*.2);}
void vertex(){
	seed=INSTANCE_CUSTOM.r;
	level=INSTANCE_CUSTOM.g;
	vec3 d=normalize(VERTEX);
	float h=bump(d);
	vec3 t1=normalize(cross(d,vec3(.31,.9,.2))),t2=cross(d,t1);
	NORMAL=normalize(d-(t1*(bump(normalize(d+t1*.1))-h)+t2*(bump(normalize(d+t2*.1))-h))*1.1);
	VERTEX=d*.5*(1.+.15*h);
	lp=VERTEX;
	wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
}
void fragment(){
	vec2 uv=lp.xy*1.1+lp.z*.7+seed*5.;
	float f=texture(vapor,uv).r*.65+texture(vapor,uv*2.9).r*.35;
	vec3 n=normalize(wn+(f-.5)*.9);
	float lit=smoothstep(-.35,.8,dot(n,sun_dir)+(f-.5)*.5);
	float up=smoothstep(.0,1.,level+lp.y*.5);
	vec3 shade=mix(vec3(.43,.52,.66),vec3(.47,.38,.53),golden);
	vec3 light=mix(vec3(1.,.985,.95),vec3(1.,.73,.47),golden);
	vec3 col=mix(shade,light,lit*(.55+.45*up));
	// Light leaks round the thin rims.
	col+=light*.12*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	col*=vapor_tone;
	ALBEDO=mix(col,col*vec3(.17,.21,.34),night);
}
