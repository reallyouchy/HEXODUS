shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, depth_draw_never, shadows_disabled;
// What a disaster does to the ground, drawn on a sheet laid over the land. UV: tile widths from the middle.
// kind: 0 fissures, 1 drying earth, 2 brown flood, 3 fire front, 4 snow, 5 shock ring, 6 slide, 7 shadow, 8 firelight.
uniform int kind=0;
uniform float age=0.;
uniform float night=0.;
uniform float reach=1.;
uniform float rise=0.;
uniform float lie=0.;
uniform float shoal=0.;
// 1 where the sheet is cut to the tiles it covers, and needs no round edge of its own.
uniform float whole=0.;
uniform float thin=1.;
uniform vec3 tone : source_color=vec3(.4,.3,.2);
global uniform sampler3D lattice : repeat_enable, filter_linear;
// A length of nothing has no direction, and dividing by it breaks the whole picture on some cards.
vec3 dir(vec3 v,vec3 other){v=clamp(v,vec3(-1e6),vec3(1e6));float big=max(abs(v.x),max(abs(v.y),abs(v.z)));if(!(big>1e-20))return other;v/=big;return v*inversesqrt(dot(v,v));}
float sq(float x){return x*x;}
varying vec3 place;
varying vec3 up_v;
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
	vec3 up=normalize(VERTEX);
	if(kind!=8)VERTEX+=up*rise;
	NORMAL=up;
	// A slide has a body: thick down its middle, with a swollen snout at the front.
	if(kind==6){
		float along=UV.y/reach*.5+.5;
		float mid=1.-smoothstep(.25,.9,abs(UV.x)/reach*1.7);
		float snout=exp(-sq((along-age*3.4+.12)/.16));
		VERTEX+=up*mid*step(along,age*3.4+.1)*(.035+.06*snout)*(.6+.8*vn(VERTEX*17.));
	}
	if(kind==4)VERTEX+=up*.03*smoothstep(0.,.6,age)*vn(VERTEX*9.);
	up_v=normalize((MODELVIEW_MATRIX*vec4(up,0.)).xyz);
}
void fragment(){
	float r=length(UV)/reach;
	float n=fbm(place*6.);
	float fine=fbm(place*24.);
	float edge=1.-smoothstep(.72,1.,r+.3*(n-.5));
	vec3 col=tone;
	float a=0.;
	float relief=0.;
	float rough=1.;
	vec3 fire=vec3(0.);
	// The way the eye looks into the ground, for seeing down into a crack.
	vec3 look=dir((INV_VIEW_MATRIX*vec4(-VIEW,0.)).xyz,vec3(0.,-1.,0.));
	look=dir(transpose(mat3(MODEL_MATRIX))*look,vec3(0.,-1.,0.));
	if(kind==0){
		// Cracks run outward from the middle, open wide, then settle.
		vec3 q=place*4.2+vec3(n,fine,n)*.5;
		vec2 c=cells(q);
		float front=smoothstep(r-.12,r+.02,age*4.);
		float open_=mix(.012,.045,smoothstep(.0,.25,age))*(1.-r*.75);
		float gap=1.-smoothstep(open_*.55,open_,c.y-c.x);
		float lip=(1.-smoothstep(open_,open_*2.2,c.y-c.x));
		// Its far wall is seen through the opening, in layers, until the dark takes it.
		vec2 deep=cells(q+look*.16);
		vec2 deeper=cells(q+look*.34);
		float wall=1.-max(0.,1.-smoothstep(open_*.55,open_,deep.y-deep.x));
		float wall2=1.-max(0.,1.-smoothstep(open_*.55,open_,deeper.y-deeper.x));
		vec3 inside=mix(mix(vec3(.012,.009,.008),tone*.22,wall2),tone*(.42+.3*fine),wall);
		col=mix(tone*(.7+.6*fine),inside,gap);
		relief=.05*lip-.05*gap;
		a=max(gap*.9,lip*.25)*front*edge*(1.-smoothstep(.82,1.,age));
	}else if(kind==1){
		vec2 c=cells(place*15.);
		float gap=1.-smoothstep(.03,.11,c.y-c.x);
		vec2 deep=cells(place*15.+look*.22);
		float wall=smoothstep(.03,.11,deep.y-deep.x);
		col=mix(vec3(.66,.53,.35)*(.75+.5*fine),mix(vec3(.10,.07,.045),vec3(.36,.26,.16),wall),gap);
		// Each plate curls up at its rim as it dries.
		relief=.012*smoothstep(.5,.1,c.y-c.x)-.03*gap;
		a=edge*smoothstep(.0,.4,age)*(1.-smoothstep(.8,1.,age))*mix(.45,.8,gap);
	}else if(kind==2){
		vec3 run=vec3(TIME*.35,TIME*.1,-TIME*.22);
		float w=fbm(place*9.+run);
		float chop=fbm(place*21.+run*2.4);
		float foam=smoothstep(.63,.8,chop*.75+w*.25)*.75;
		float deep=lie+rise-UV2.x;
		foam=max(foam,shoal*step(.002,UV2.x)*(1.-smoothstep(.0,.022,deep+.014*(chop-.5))));
		// Muddy water still holds a little of the sky.
		col=mix(mix(tone*(.55+.7*w),vec3(.34,.44,.50),.30+.34*smoothstep(.35,.7,chop)),vec3(.86,.85,.80),foam);
		relief=.03*w+.012*chop;
		rough=mix(.12,.7,foam);
		// It thins out against the rising land instead of ending in a line.
		a=mix(edge,1.,whole)*mix(.8,.95,foam)*smoothstep(.0,.2,age)*(1.-smoothstep(.78,1.,age));
	}else if(kind==3){
		// Black ground behind, a ragged bright line at the front.
		float f=r+1.15*(n-.5)+.3*(fine-.5);
		float line=smoothstep(0.,.42,age)*1.5;
		float burnt=1.-smoothstep(line-.06,line,f);
		float hot=burnt*smoothstep(line-.26*mix(.55,1.,step(.99,thin)),line-.02,f);
		float ember=burnt*smoothstep(.62,.8,fbm(place*31.+TIME*.6))*(1.-smoothstep(.5,.95,age));
		col=mix(mix(vec3(.035,.028,.024),tone,step(thin,.99)),mix(vec3(1.,.25,.03),vec3(1.,.82,.35),fine)*1.5,clamp(hot*(1.-smoothstep(.6,.9,age))+ember*.8,0.,1.));
		fire=col*clamp(hot*(1.-smoothstep(.6,.9,age))+ember*.8,0.,1.);
		relief=.02*fine;
		a=burnt*edge*mix(.82*thin,1.,hot)*(1.-smoothstep(.85,1.,age));
	}else if(kind==4){
		float deep=smoothstep(.0,.7,age)*1.25-.25;
		a=edge*smoothstep(1.-deep-.25,1.-deep+.15,n*.6+fine*.4+.25)*.93*(1.-smoothstep(.88,1.,age));
		col=mix(vec3(.78,.84,.92),vec3(.97,.98,1.),fine);
		relief=.08*n;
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
		relief=.05*fbm(place*19.)+.03*stone*smoothstep(0.,.35,c.y-c.x);
		// It thins to nothing at the head and at the toe, or the sheet would end in a straight cut.
		float along=UV.y/reach*.5+.5+.16*(n-.5)+.08*(fine-.5);
		a=front*body*.96*(1.-smoothstep(.86,1.,age))*smoothstep(.02,.12,along)*(1.-smoothstep(.8,.94,along));
	}else if(kind==8){
		// Light of a fire on the ground: strongest under it, gone at the rim.
		col=vec3(0.);
		fire=tone*(.8+.4*n);
		a=clamp(rise,0.,1.)*sq(max(0.,1.-r));
	}else{
		a=edge*smoothstep(1.,.2,r)*.55*smoothstep(0.,.15,age)*(1.-smoothstep(.8,1.,age));
		col=tone;
	}
	// Lit by the same sun as the land it lies on, with its own bumps and hollows.
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 face=dir(cross(dx,dy),up_v);
	face*=sign(dot(face,up_v)+1e-5);
	vec3 nn=dir(mix(up_v,face,kind==4?.3:.7),up_v);
	vec3 r1=cross(dy,nn),r2=cross(nn,dx);
	float det=dot(dx,r1);
	vec3 grad=sign(det)*(dFdx(relief)*r1+dFdy(relief)*r2);
	NORMAL=dir(abs(det)*nn-grad*.4,nn);
	ALBEDO=kind==7?vec3(0.):min(col,vec3(1.))*(kind==3?1.-clamp(fire.r,0.,1.):1.);
	if(kind==7)EMISSION=tone*.4*(1.-.7*night);
	if(!(a>=0.)||!(a<=9.)||!(dot(fire,fire)<1e4)||!(dot(col,col)<1e4)||!(dot(NORMAL,NORMAL)<4.))discard;
	EMISSION+=clamp(fire,vec3(0.),vec3(2.));
	ROUGHNESS=rough;
	SPECULAR=kind==2?.6:.1;
	// UV2.y is 0 over ground this cannot touch, such as open water under a fire.
	// A fire's border is as ragged as the fire.
	ALPHA=clamp(a,0.,1.)*smoothstep(.35,.75,UV2.y*(kind==3?1.+.7*(n-.5)+.5*(fine-.5):1.));
}
