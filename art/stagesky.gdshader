shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
// A painted sky for one leader: gradient, lit clouds, sun or moon, stars and the glow of distant fires.
uniform vec4 zenith : source_color;
uniform vec4 middle : source_color;
uniform vec4 horizon : source_color;
uniform vec4 lit : source_color;
uniform vec4 shade : source_color;
uniform float cover=.5;
uniform float stars=0.;
uniform float streak=1.;
uniform vec3 sun_dir=vec3(0.,.3,-1.);
uniform vec4 sun_col : source_color=vec4(1.);
uniform float disc=0.;
uniform float crescent=0.;
uniform vec4 fire : source_color=vec4(0.);
uniform float bolt=0.;
uniform float aurora=0.;
varying vec3 d;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int i=0;i<5;i++){v+=a*noise(p);p=mat2(vec2(1.6,1.2),vec2(-1.2,1.6))*p+3.1;a*=.5;}return v;}
void vertex(){d=VERTEX;}
void fragment(){
	vec3 n=normalize(d);
	float h=max(0.,n.y);
	vec3 c=mix(horizon.rgb,middle.rgb,smoothstep(0.,.2,h));
	c=mix(c,zenith.rgb,smoothstep(.12,.62,h));
	float s=max(0.,dot(n,normalize(sun_dir)));
	c+=sun_col.rgb*(pow(s,7.)*.16+pow(s,42.)*.34+pow(s,300.)*.5)*(disc>0.?1.:.35);
	c+=fire.rgb*fire.a*exp(-h*7.)*(.8+.2*sin(TIME*2.3+n.x*9.))*exp(-pow(n.x*1.6+.35,2.)*3.);
	if(stars>0.){
		vec3 g=n*130.;vec2 q=n.xy/(1.2-n.z)*190.;float r=hash(floor(q));vec2 f=fract(q)-.5;
		c+=vec3(.8,.88,1.)*step(.985,r)*smoothstep(.32,.0,length(f))*(.4+.6*hash(floor(q)+7.))*(.8+.2*sin(TIME*2.+r*900.))*stars*smoothstep(.02,.22,h);
		c+=vec3(.3,.34,.5)*pow(fbm(n.xy*4.+n.z),3.)*stars*exp(-pow(n.y-n.x*.6-.42,2.)*22.)*1.3;
	}
	if(aurora>0.){
		// Two hanging curtains, folded by slow noise and rayed from below.
		for(int i=0;i<2;i++){
			float k=float(i);float x=n.x*2.2+k*.9;float w=(fbm(vec2(x*1.4+TIME*.03,k*5.+TIME*.02))-.5)*.5;
			float base=.2+.13*k+w*.5+n.x*.16;float y=(h-base)/(.3+.1*k);
			float ray=.45+.55*noise(vec2(x*26.+w*20.,TIME*.25+k));
			float g=smoothstep(0.,.08,y)*exp(-max(0.,y)*2.6)*ray;
			c+=mix(vec3(.12,.95,.5),vec3(.45,.25,.85),clamp(y*1.1,0.,1.))*g*aurora*(.5-.16*k);
		}
	}
	if(disc>0.){
		float a=acos(clamp(dot(n,normalize(sun_dir)),-1.,1.));
		float m=smoothstep(disc,disc*.92,a);
		if(crescent>0.){vec3 o=normalize(normalize(sun_dir)+vec3(.55,.35,0.)*disc);m*=smoothstep(disc*.8,disc*.96,acos(clamp(dot(n,o),-1.,1.)));}
		c=mix(c,sun_col.rgb*1.7,m);
	}
	vec2 p=n.xz/(h+.16)*vec2(.62,.62*streak);
	float a=fbm(p+vec2(TIME*.006,0.)),b=fbm(p*2.3+a*1.6+vec2(TIME*.011,4.));
	float v=a*.66+b*.34;
	float k=smoothstep(1.-cover,1.-cover+.24,v+.12)*smoothstep(.0,.07,h);
	float toward=fbm(p+normalize(sun_dir).xz*-.16+vec2(TIME*.006,0.));
	float edge=clamp((a-toward)*3.4+.42+.5*pow(s,5.),0.,1.);
	vec3 cloud=mix(shade.rgb,lit.rgb,edge)*(1.+.7*pow(s,8.)*(1.-k));
	cloud+=vec3(.7,.75,1.)*bolt*pow(b,3.)*3.;
	c=mix(c,cloud,k*.93);
	ALBEDO=c+bolt*.12;
}
