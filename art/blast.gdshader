shader_type spatial;
render_mode cull_back, unshaded, shadows_disabled;
// Explosions. part 0 is a plain burst; 1, 2 and 3 are the cap, stem and skirt of a mushroom cloud. age runs 0 to 1.
uniform int part=0;
uniform float age=0.;
uniform float chance=0.;
varying float heat;
varying vec3 body;
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(a),hash(a+vec3(1,0,0)),f.x),mix(hash(a+vec3(0,1,0)),hash(a+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(a+vec3(0,0,1)),hash(a+vec3(1,0,1)),f.x),mix(hash(a+vec3(0,1,1)),hash(a+vec3(1,1,1)),f.x),f.y),f.z);}
float billow(vec3 q){return noise(q)*.46+noise(q*2.1+4.)*.28+noise(q*4.3+9.)*.16+noise(q*9.1+2.)*.1;}
void vertex(){
	vec3 v=VERTEX;
	float grow=1.-exp(-age*(part==0?6.:5.));
	float rise=1.-exp(-age*2.6);
	// The cap rolls outward and under as it climbs.
	vec3 roll=vec3(0.,-age*(part==2?7.:2.6),0.);
	float n=billow(v*3.1+roll+chance);
	// Rounded lobes, not flat facets.
	n=mix(n,1.-abs(n*2.-1.),.45);
	body=v;
	if(part==0)v*=grow*(.7+.75*n);
	else if(part==1){
		v*=.72+.62*n;
		v.y=v.y>0.?v.y*.8:v.y*.42;
		v.xz*=1.+.35*smoothstep(.5,-.4,VERTEX.y);
		v=v*mix(.55,1.35,grow)+vec3(0.,.35+2.7*rise,0.);
	}else if(part==2){
		float up=VERTEX.y*.5+.5;
		float wide=mix(.62,.3,smoothstep(0.,.4,up))+.24*smoothstep(.7,1.,up);
		vec2 round_=normalize(VERTEX.xz+vec2(1e-4));
		v.xz=round_*wide*(.6+.8*n)*sqrt(max(0.,1.-pow(abs(VERTEX.y),6.)))*(.5+.5*grow);
		v.y=up*(.35+2.7*rise);
	}else{
		v.xz*=(.5+1.75*grow)*(.7+.6*n);
		v.y=max(0.,v.y)*.36*(.3+n)*grow;
	}
	heat=n;
	VERTEX=v;
}
void fragment(){
	float n=billow(body*5.2+vec3(0.,-age*(part==2?9.:3.),0.)+chance);
	vec3 nor=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	float lit=.55+.45*clamp(dot(nor,normalize(vec3(.35,.8,.45))),0.,1.);
	float cool=smoothstep(0.,part==0?.7:(part==3?.22:.4),age+.12*(n-.5));
	vec3 fire=mix(vec3(1.,.95,.78)*2.2,vec3(1.,.42,.08)*1.5,smoothstep(.0,.55,cool+.5*(n-.4)));
	vec3 smoke=mix(vec3(.20,.17,.155),vec3(.62,.56,.50),n)*lit;
	// Embers glow in the folds long after the flash.
	float ember=smoothstep(.52,.32,n)*(1.-smoothstep(.35,.85,age))*(part==3?.25:1.);
	vec3 col=mix(fire,smoke,smoothstep(.25,.9,cool));
	col=mix(col,vec3(1.,.36,.07)*1.3,ember*.5*smoothstep(.2,.7,cool));
	ALBEDO=col;
	ALPHA=1.-smoothstep(part==0?.45:.78,1.,age+.15*(n-.5));
}
