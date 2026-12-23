shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// What a disaster does to the ground, drawn on a sheet laid over the land. UV: tile widths from the middle.
// kind: 0 fissures, 1 drying earth, 2 brown flood, 3 fire front, 4 snow, 5 shock ring, 6 slide, 7 shadow.
uniform int kind=0;
uniform float age=0.;
uniform float night=0.;
uniform float reach=1.;
uniform float rise=0.;
uniform vec3 tone : source_color=vec3(.4,.3,.2);
global uniform sampler3D lattice : repeat_enable, filter_linear;
varying vec3 place;
float vn(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
float fbm(vec3 q){return vn(q)*.5+vn(q*2.1+3.)*.3+vn(q*4.7+7.)*.2;}
vec2 cells(vec3 q){
	vec3 ip=floor(q);float d1=9.,d2=9.;
	for(int i=0;i<27;i++){
		vec3 o=vec3(float(i%3)-1.,float((i/3)%3)-1.,float(i/9)-1.);
		vec3 c=ip+o+texelFetch(lattice,ivec3(ip+o)&ivec3(63),0).gba-q;
		float d=dot(c,c);
		if(d<d1){d2=d1;d1=d;}else d2=min(d2,d);
	}
	return sqrt(vec2(d1,d2));
}
void vertex(){
	place=VERTEX;
	VERTEX+=normalize(VERTEX)*rise;
}
void fragment(){
	float r=length(UV)/reach;
	float n=fbm(place*6.);
	float fine=fbm(place*24.);
	float edge=1.-smoothstep(.72,1.,r+.3*(n-.5));
	vec3 col=tone;
	float a=0.;
	if(kind==0){
		// Cracks run outward from the middle, open wide, then settle.
		vec3 q=place*4.2+vec3(n,fine,n)*.5;
		vec2 c=cells(q);
		float front=smoothstep(r-.12,r+.02,age*4.);
		float open_=mix(.02,.11,smoothstep(.0,.25,age))*(1.-r*.75);
		float gap=1.-smoothstep(open_*.55,open_,c.y-c.x);
		float lip=(1.-smoothstep(open_,open_*2.2,c.y-c.x));
		col=mix(tone*(.7+.6*fine),vec3(.03,.022,.018),gap);
		a=max(gap,lip*.55)*front*edge*(1.-smoothstep(.82,1.,age));
	}else if(kind==1){
		vec2 c=cells(place*15.);
		float gap=1.-smoothstep(.03,.11,c.y-c.x);
		col=mix(vec3(.66,.53,.35)*(.75+.5*fine),vec3(.22,.15,.09),gap);
		a=edge*smoothstep(.0,.4,age)*(1.-smoothstep(.8,1.,age))*mix(.55,.9,gap);
	}else if(kind==2){
		vec3 run=vec3(TIME*.35,TIME*.1,-TIME*.22);
		float w=fbm(place*9.+run);
		float foam=smoothstep(.56,.72,fbm(place*21.+run*2.4))*.8;
		col=mix(tone*(.6+.8*w),vec3(.86,.85,.80),foam);
		a=edge*mix(.82,.95,foam)*smoothstep(.0,.2,age)*(1.-smoothstep(.78,1.,age));
	}else if(kind==3){
		// Black ground behind, a ragged bright line at the front.
		float f=r+1.15*(n-.5)+.3*(fine-.5);
		float line=smoothstep(0.,.42,age)*1.5;
		float burnt=1.-smoothstep(line-.06,line,f);
		float hot=burnt*smoothstep(line-.26,line-.02,f);
		float ember=burnt*smoothstep(.62,.8,fbm(place*31.+TIME*.6))*(1.-smoothstep(.5,.95,age));
		col=mix(vec3(.035,.028,.024),mix(vec3(1.,.25,.03),vec3(1.,.82,.35),fine)*1.5,clamp(hot*(1.-smoothstep(.6,.9,age))+ember*.8,0.,1.));
		a=burnt*edge*mix(.82,1.,hot)*(1.-smoothstep(.85,1.,age));
	}else if(kind==4){
		float deep=smoothstep(.0,.7,age)*1.25-.25;
		a=edge*smoothstep(1.-deep-.25,1.-deep+.15,n*.6+fine*.4+.25)*.93*(1.-smoothstep(.88,1.,age));
		col=mix(vec3(.74,.81,.90),vec3(.97,.98,1.),fine);
	}else if(kind==5){
		float at=age*1.15;
		a=(1.-smoothstep(.0,.09+.1*age,abs(r-at)))*(1.-age)*(.6+.6*n);
		col=tone*(.8+.5*fine);
	}else if(kind==6){
		float front=1.-smoothstep(age*3.4-.2,age*3.4,UV.y/reach*.5+.5+.18*(n-.5));
		float body=1.-smoothstep(.55,.95,abs(UV.x)/reach*1.7+.3*(n-.5));
		vec2 c=cells(place*27.+vec3(n,fine,n)*1.6);
		float stone=smoothstep(.5,.62,fbm(place*13.+5.));
		col=tone*(.45+.95*fbm(place*vec3(37.)))*mix(1.,.78+.42*smoothstep(.0,.35,c.y-c.x),stone);
		a=front*body*.96*(1.-smoothstep(.86,1.,age));
	}else{
		a=edge*smoothstep(1.,.2,r)*.55*smoothstep(0.,.15,age)*(1.-smoothstep(.8,1.,age));
		col=tone;
	}
	float glow=kind==3?.35:1.;
	ALBEDO=col*(1.-.62*night*glow);
	ALPHA=clamp(a,0.,1.);
}
