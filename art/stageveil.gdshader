shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled, blend_mix;
// Drifting mist, smoke, and shafts of light.
uniform vec4 tint : source_color;
uniform float shaft=0.;
uniform float speed=.02;
uniform float seed=0.;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
	ALBEDO=tint.rgb;
	if(shaft>1.5){
		// A column of smoke that leans and widens as it climbs.
		float y=1.-UV.y;float x=(UV.x-.5-.16*y*y)/(.09+.3*y);
		float n=noise(vec2(x*2.+seed,y*6.-TIME*speed*9.))*.6+noise(vec2(x*5.,y*15.-TIME*speed*16.)+seed)*.4;
		ALPHA=tint.a*smoothstep(1.,.2,abs(x)+(.5-n)*.8)*smoothstep(1.,.35,y)*smoothstep(0.,.04,y);
	}else if(shaft>.5){
		float x=abs(UV.x-.5)*2.;
		float dust=.75+.5*noise(vec2(UV.x*9.+seed,UV.y*3.-TIME*speed));
		ALPHA=tint.a*pow(1.-x,1.6)*smoothstep(1.,.25,UV.y)*smoothstep(0.,.08,UV.y)*dust;
	}else{
		vec2 p=UV*vec2(5.,1.6)+vec2(TIME*speed+seed,seed);
		float n=noise(p)*.5+noise(p*2.3+1.7)*.3+noise(p*5.1)*.2;
		ALPHA=tint.a*smoothstep(.25,.8,n)*smoothstep(0.,.35,UV.y)*smoothstep(1.,.55,UV.y)*smoothstep(0.,.12,UV.x)*smoothstep(1.,.88,UV.x);
	}
}
