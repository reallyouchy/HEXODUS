shader_type spatial;
render_mode cull_disabled;
// The skin of everything built for space. CUSTOM0 tells a face what it is made of (see HullWork.CODE), how fast it turns
// about the keel and about the mast, and how much it sways. With `coded` off a whole part is plain plating in `paint`.
uniform bool coded = true;
uniform vec4 paint : source_color = vec4(.8,.8,.8,1.);
uniform float metal = .5;
uniform float grain = 14.;
uniform float warm = 1.;
varying flat vec4 kind;
varying vec3 at;
varying vec3 face;
#ifdef SHARD
// One of the pieces a broken ship comes apart into: whatever lies nearest its own seed, with an edge that is still molten.
uniform int piece = 0;
uniform vec3 seeds[7];
uniform float cool = 0.;
#endif

float hash(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float noise(vec3 p){
	vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	float a=0.;
	for(int k=0;k<8;k++){vec3 o=vec3(float(k&1),float((k>>1)&1),float((k>>2)&1));vec3 w=mix(1.-f,f,o);a+=w.x*w.y*w.z*hash((i+o).xy+(i+o).z*37.7);}
	return a;
}
void vertex(){
	kind=coded?CUSTOM0:vec4(0.);
	at=VERTEX;face=NORMAL;
	if(coded){
		if(kind.y!=0.){float a=TIME*kind.y;mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));VERTEX.xy=r*VERTEX.xy;NORMAL.xy=r*NORMAL.xy;}
		if(kind.z!=0.){float a=TIME*kind.z;mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));VERTEX.xz=r*VERTEX.xz;NORMAL.xz=r*NORMAL.xz;}
		if(kind.w!=0.){
			float s=kind.w;
			VERTEX.x+=s*sin(TIME*1.7+VERTEX.z*7.+VERTEX.y*4.);
			VERTEX.y+=s*.8*sin(TIME*1.3+VERTEX.z*6.+VERTEX.x*5.+1.6);
		}
	}
}
// Seams between plates: how near one is, and a number for the plate.
vec2 plates(vec2 p){
	float row=floor(p.y);
	p.x+=hash(vec2(row,3.1))*7.;
	p.x*=.6+.8*hash(vec2(row,9.7));
	vec2 cell=vec2(floor(p.x),row),f=fract(p);
	float id=hash(cell);
	if(id>.62){vec2 q=f*vec2(id>.8?3.:2.,2.);id=fract(id*7.13+hash(cell+floor(q)+.7));f=fract(q);}
	vec2 w=max(fwidth(p),vec2(.0005));
	vec2 e=min(f,1.-f)/w;
	float fade=smoothstep(.7,.25,max(w.x,w.y));
	return vec2((1.-smoothstep(.5,1.4,min(e.x,e.y)))*fade,mix(.5,id,fade));
}
void fragment(){
#ifdef SHARD
	float near1=1e6,near2=1e6;int who=0;
	vec3 rough_=at+(vec3(noise(at*17.),noise(at*17.+9.),noise(at*17.+21.))-.5)*.075;
	for(int k=0;k<7;k++){float d_=distance(rough_,seeds[k]);if(d_<near1){near2=near1;near1=d_;who=k;}else if(d_<near2)near2=d_;}
	if(who!=piece)discard;
	float torn=near2-near1;
#endif
	if(dot(NORMAL,VIEW)<0.)NORMAL=-NORMAL;
	int code=int(kind.x+.5);
	vec3 base=coded?pow(COLOR.rgb,vec3(2.2)):paint.rgb;
	vec2 uv=UV;
	if(!coded){vec3 a=abs(face);uv=a.y>a.x&&a.y>a.z?at.xz:(a.x>a.z?at.zy:at.xy);}
	float seen=dot(NORMAL,VIEW);
	float rough=.42,met=coded?.45:metal;
	vec3 lit=vec3(0.);
	if(code==0||code==1||code==2||code==7){
		vec2 p=plates(uv*grain),q=plates(uv*grain*3.1+4.);
		base*=mix(.88,1.07,p.y)*(1.-.3*p.x)*(1.-.12*q.x);
		// Streaks of wear run aft along the plating.
		float worn=noise(vec3(uv.x*6.,uv.y*30.,1.));
		base*=.86+.24*worn;
		rough=mix(.3,.62,p.y);
		if(code==1){met=.4;rough+=.1;}
		if(code==2){met=.15;rough=.4;}
		if(code==7){met=.5;rough=.3;base*=.8+.6*noise(vec3(uv*60.,2.));}
		if(code==0&&coded){
			vec2 c=uv*grain*vec2(7.,5.);
			vec2 cell=floor(c),f=fract(c);
			float deck=step(.8,hash(vec2(cell.y,7.)));
			float on=deck*step(.45,hash(cell+2.))*step(.25,f.x)*step(f.x,.75)*step(.3,f.y)*step(f.y,.62);
			float near_=smoothstep(.9,.3,max(fwidth(c.x),fwidth(c.y)));
			lit+=vec3(1.,.82,.5)*mix(deck*.05,on,near_)*1.7*warm;
			base*=1.-.6*on*near_;
		}
	}else if(code==3){
		// A lit deck behind glass, with frames between the panes.
		vec2 c=uv*vec2(60.,45.);
		vec2 f=fract(c),w=fwidth(c);
		float pane=smoothstep(.0,.2+w.x,min(f.x,1.-f.x));
		float on=.45+.55*hash(floor(c)+.5);
		lit=base*mix(.7,pane*on,smoothstep(1.,.4,max(w.x,w.y)))*2.1;
		base*=.12;rough=.08;met=.2;
	}else if(code==4){
		lit=base*(1.7+.35*sin(TIME*1.9+at.z*9.));base*=.2;
	}else if(code==5){
		lit=mix(base,vec3(1.),.45)*(3.2+.5*sin(TIME*31.+at.x*40.)*sin(TIME*17.));base*=0.;
	}else if(code==6){
		// Solar cells: blue-black glass ruled with silver.
		vec2 c=uv*vec2(26.,26.);
		vec2 f=fract(c),w=max(fwidth(c),vec2(.001));
		float wire=1.-min(smoothstep(0.,.07+w.x,min(f.x,1.-f.x)),smoothstep(0.,.07+w.y,min(f.y,1.-f.y)));
		base=mix(vec3(.012,.035,.13)*(.75+.7*hash(floor(c))),vec3(.42,.46,.52),wire*.6*smoothstep(.9,.4,max(w.x,w.y)));
		base+=vec3(.02,.05,.16)*pow(1.-abs(seen),2.);
		rough=.16;met=.55;
	}else if(code==8){
		// Radiators glow with the heat they are getting rid of, most of all near the root.
		float rib=.5+.5*sin(uv.x*210.);
		rib=mix(.5,rib,smoothstep(1.4,.5,fwidth(uv.x*210.)*.5));
		base=mix(vec3(.05),vec3(.16),rib);
		lit=vec3(1.,.2,.05)*rib*(.32+.14*sin(TIME*.8+at.z*3.));
		rough=.75;met=.1;
	}else if(code==9){
		float t=fract(TIME*.55+at.x*.8+at.z*.4);
		lit=base*(smoothstep(.0,.04,t)*smoothstep(.2,.06,t)*7.+.25);
	}else if(code==10||code==12){
		// Hide and shell: mottled, wet at the edges, with a slow pulse under the skin.
		float m=noise(at*17.),fine=noise(at*58.),v=abs(noise(at*9.+4.)-.5);
		base*=.55+.7*m;base*=.8+.4*fine;
		float beat=.5+.5*sin(TIME*1.5-at.z*7.);
		if(code==10)lit=mix(base,vec3(1.),.15)*smoothstep(.05,.0,v)*(.5+1.5*beat);
		lit+=base*pow(1.-clamp(seen,0.,1.),3.)*1.4;
		rough=mix(.2,.5,fine);met=0.;
		SPECULAR=.7;
	}else if(code==11){
		float m=noise(at*7.)+.5*noise(at*19.)+.25*noise(at*46.);
		base*=.45+.6*m;rough=.95;met=0.;
		vec3 g=vec3(noise(at*19.+.1)-noise(at*19.-.1));
		NORMAL=normalize(NORMAL+g*1.1);
	}else if(code==13){
		// Crystal: dark inside, bright along its edges.
		float f=pow(1.-clamp(seen,0.,1.),1.6);
		lit=base*(.25+1.7*f+.4*sin(TIME*1.2+at.z*12.)*f);
		base*=.35;rough=.06;met=.3;
	}
	if(met>0.&&code<9){
		// There is no sky to mirror out here, so metal is given one: a pale band of stars over a dark floor.
		vec3 r=(INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz;
		float band=smoothstep(-.25,.5,r.y)*.5+.9*smoothstep(.22,.0,abs(r.y-.32+.2*sin(r.x*2.)))+.12;
		float f=.35+.65*pow(1.-clamp(seen,0.,1.),3.);
		lit+=mix(vec3(.55,.66,.85),base*1.5,.6)*band*f*met*(1.-rough*.6)*.8;
	}
	if(code<4||code==7)lit+=base*vec3(.05,.06,.08);
	ALBEDO=base;METALLIC=met;ROUGHNESS=clamp(rough,.05,1.);EMISSION=lit;
#ifdef SHARD
	EMISSION*=max(0.,1.-cool*2.5);
	EMISSION+=mix(vec3(1.,.16,.03),vec3(1.,.72,.3),smoothstep(.022,.0,torn))*smoothstep(.05,.0,torn)*4.*(1.-cool);
	ALBEDO*=mix(.35,1.,smoothstep(.0,.16,torn));
#endif
}
