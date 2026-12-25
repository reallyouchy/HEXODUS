shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The end of worlds. part 0: a shell of burning gas. 1: a flat shock ring. 2: matter winding into a hole. 3: glowing cracks over a globe.
uniform int part=0;
uniform float age=0.;
uniform vec3 hot : source_color=vec3(1.,.8,.5);
uniform vec3 cold : source_color=vec3(.4,.5,1.);
varying vec3 body;
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(a),hash(a+vec3(1,0,0)),f.x),mix(hash(a+vec3(0,1,0)),hash(a+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(a+vec3(0,0,1)),hash(a+vec3(1,0,1)),f.x),mix(hash(a+vec3(0,1,1)),hash(a+vec3(1,1,1)),f.x),f.y),f.z);}
float billow(vec3 q){return noise(q)*.5+noise(q*2.1+4.)*.27+noise(q*4.3+9.)*.15+noise(q*9.1+2.)*.08;}
void vertex(){
	body=normalize(VERTEX);
	if(part==0)VERTEX*=1.+.22*(billow(body*3.+age)-.5);
}
void fragment(){
	vec3 col;float a;
	if(part==0){
		// Filaments, brightest where the shell is seen edge on.
		float edge=pow(1.-abs(dot(normalize(NORMAL),VIEW)),1.6);
		float n=billow(body*5.+age*.7);
		float vein=pow(1.-abs(n*2.-1.),6.);
		col=mix(hot*1.15,cold,smoothstep(.0,.7,age+.35*(n-.5)));
		a=(edge*.75+vein*.5+.04)*smoothstep(0.,.03,age)*pow(1.-age,1.3);
	}else if(part==1){
		vec2 q=UV*2.-1.;float r=length(q);float t=atan(q.y,q.x);
		float n=billow(vec3(cos(t)*4.,sin(t)*4.,age*2.));
		float band=smoothstep(.62,.93,r)*smoothstep(1.,.95,r);
		col=mix(hot*1.1,cold*.9,smoothstep(.75,1.,r));
		a=band*(.35+n)*pow(1.-age,1.2);
	}else if(part==2){
		vec2 q=UV*2.-1.;float r=length(q);float t=atan(q.y,q.x);
		float turn=t*2.+6./(r+.12)+TIME*3.;
		float n=billow(vec3(cos(turn)*1.6,sin(turn)*1.6,r*7.-TIME*1.4));
		float disc=smoothstep(1.,.35,r)*smoothstep(.1,.2,r);
		col=mix(cold*.8,hot*1.25,smoothstep(.75,.12,r));
		a=disc*pow(n,2.4)*1.7*smoothstep(0.,.25,age)*(1.-smoothstep(.85,1.,age));
	}else{
		float n=billow(body*4.);float m=noise(body*9.);
		float crack=1.-smoothstep(.0,.028+.05*age,abs(n-.5+.05*(m-.5)));
		col=hot*2.2;
		a=crack*smoothstep(0.,.5,age);
	}
	ALBEDO=col;
	ALPHA=clamp(a,0.,1.);
}
