shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// What burns in the dark, always facing the eye. mode 0 is a ball of fire that cools to smoke, 1 a wave of light that runs
// outward, 2 a glint with long arms, 3 the ring of light round a hole in space.
uniform int mode = 0;
uniform float age = 0.;
uniform float chance = 0.;
uniform vec3 tone = vec3(1., .5, .2);
float hash(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);}
float cloud(vec2 p){float a=.5,s=0.;for(int k=0;k<5;k++){s+=a*noise(p);p=mat2(vec2(.8,.6),vec2(-.6,.8))*p*2.07+3.1;a*=.5;}return s;}
void vertex(){
	vec3 s=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*s.x,0.),vec4(INV_VIEW_MATRIX[1].xyz*s.y,0.),vec4(INV_VIEW_MATRIX[2].xyz*s.z,0.),MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p),a=atan(p.y,p.x);
	vec3 c=vec3(0.);
	float o=0.;
	if(mode==0){
		float grow=1.-exp(-age*7.);
		vec2 q=p/(.35+.65*grow);
		float n=cloud(q*2.6+chance*17.-normalize(p+1e-4)*age*1.1);
		float m=cloud(q*5.5-chance*9.+n*1.8+age*.7);
		float body=smoothstep(.78,.22,length(q)*.92+(n-.5)*1.05);
		float hot=clamp(body*1.35+(m-.5)*.9-age*1.35,0.,1.4);
		vec3 fire=mix(tone*vec3(.5,.22,.16),tone*1.5,smoothstep(.12,.5,hot));
		fire=mix(fire,mix(tone,vec3(1.),.8)*2.2,smoothstep(.55,1.05,hot));
		float smoke=body*smoothstep(1.,.45,age);
		c=fire*smoothstep(.02,.35,hot)*body+vec3(.035,.03,.035)*smoke;
		o=smoke*mix(.75,.1,smoothstep(.2,.8,hot));
		// The first instant is white and washes out everything near it.
		c+=mix(tone,vec3(1.),.7)*exp(-r*r*7.)*exp(-age*22.)*3.;
	}else if(mode==1){
		float at=.06+.9*(1.-pow(1.-age,2.6));
		float d=(r-at)/(.012+.05*age);
		float line=exp(-d*d)+.4*exp(-max(0.,at-r)*14.)*step(r,at);
		c=mix(tone,vec3(1.),.35)*line*(.75+.5*noise(vec2(a*5.,chance*9.)))*pow(1.-age,1.6)*1.5;
	}else if(mode==2){
		float arm=exp(-abs(p.y)*46.)*pow(max(0.,1.-abs(p.x)),2.4)+.35*exp(-abs(p.x)*60.)*pow(max(0.,1.-abs(p.y)*2.2),2.);
		c=(mix(tone,vec3(1.),.4)*arm+vec3(1.)*exp(-r*r*140.)+tone*exp(-r*r*16.)*.5)*(1.-age)*2.;
	}else{
		float hole=.3*(1.-age*.4);
		float swirl=.6+.6*cloud(vec2(a*2.2+TIME*5.+3./(r+.12),r*9.));
		float ring=exp(-pow((r-hole*1.22)/.055,2.))*1.7+exp(-max(0.,r-hole)*7.)*step(hole,r)*swirl*.9;
		c=mix(tone,vec3(1.),.45*exp(-pow((r-hole*1.2)/.04,2.)))*ring*smoothstep(1.,.6,r);
		o=smoothstep(hole*1.08,hole,r);
		float in_=smoothstep(0.,.12,age)*smoothstep(1.,.86,age);
		c*=in_;o*=in_;
	}
	ALBEDO=c;ALPHA=clamp(o,0.,1.);
}
