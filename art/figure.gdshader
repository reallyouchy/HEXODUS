shader_type spatial;
render_mode cull_back;
// Cloth, metal, leather, fur, feathers and stones worn by the leaders. kind picks the weave and the sheen.
uniform int kind=0; // 0 cloth 1 metal 2 leather 3 fur 4 feather 5 gem 6 mail 7 lace 8 hair
uniform vec3 above : source_color=vec3(.55,.68,.9);
uniform vec3 below : source_color=vec3(.42,.34,.26);
// Figured cloth: COLOR.a falls to nothing where the weave runs. 1 damask 2 rosette 3 net 4 star 5 kawung 6 plaid
uniform int weave=0;
uniform float pitch=1.;
uniform vec3 thread : source_color=vec3(.8,.6,.25);
uniform float breeze=0.;
varying float plain;
varying vec3 skyward;
varying vec3 paint;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){
	paint=COLOR.rgb;plain=COLOR.a;skyward=(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz;
	// Whatever hangs clear of the legs stirs in the air of the place. Both faces of a cloak move as one.
	if(breeze>0.&&(kind==0||kind==3||kind==4)){
		float r=length(VERTEX.xz);
		float hang=smoothstep(1.2,.1,VERTEX.y)*smoothstep(.17,.36,r);
		float a=atan(VERTEX.x,VERTEX.z);
		float wave=sin(a*3.+VERTEX.y*4.+TIME*1.9)*.6+sin(a*7.-VERTEX.y*6.+TIME*3.1)*.25+sin(TIME*.7)*.35;
		VERTEX.xz+=VERTEX.xz/max(r,.01)*wave*hang*.03*breeze+vec2(.022,-.012)*hang*breeze*(1.+sin(TIME*.9+VERTEX.y*2.));
	}
}
float edge(float d){float w=fwidth(d)+.012;return 1.-smoothstep(-w,w,d);}
// How far a point lies inside the woven figure, 0 to 1.
float figured(vec2 u){
	vec2 cell=(weave==1?vec2(.075,.115):weave==2?vec2(.062):weave==3?vec2(.05):weave==4?vec2(.09):vec2(.07))/pitch;
	vec2 q=u/cell;
	if(weave==1||weave==2)q.x+=.5*mod(floor(q.y),2.);
	vec2 f=fract(q)*2.-1.;
	float r=length(f),a=atan(f.x,f.y),m;
	if(weave==1){
		// A pomegranate in an ogee lattice.
		float o=abs(abs(f.x)-.5-.44*cos(f.y*3.14159));
		m=edge(o-.055);
		float b=length(f*vec2(1.25,.8));
		m=max(m,edge(b-(.36+.13*cos(a*6.)))*(1.-edge(abs(b-.22)-.035)));
		m=max(m,edge(max(abs(f.x)-.04,abs(f.y+.62)-.16)));
	}else if(weave==2){m=edge(r-(.4+.12*cos(a*6.)))*(1.-edge(abs(r-.2)-.045));}
	else if(weave==3){m=max(edge(abs(abs(f.x)+abs(f.y)-1.)-.13),edge(r-.24));}
	else if(weave==4){float d1=max(abs(f.x),abs(f.y)),d2=(abs(f.x)+abs(f.y))*.707;m=edge(abs(min(d1,d2)-.52)-.05);m=max(m,edge(r-.2));}
	else if(weave==5){vec2 g=abs(f);vec2 k=g.x>g.y?vec2(g.x-.5,g.y):vec2(g.y-.5,g.x);m=edge(length(k*vec2(1.,1.7))-.43)*(1.-edge(length(k*vec2(1.,3.))-.13));}
	else m=0.;
	return m;
}
// Folds, thread, hammer marks and grain, as heights in metres.
float relief(vec2 u,float near){
	if(kind==0||kind==7){float f=noise(u*vec2(46.,7.))*.0026+noise(u*vec2(120.,26.)+3.)*.0010;float still=1.-smoothstep(.5,1.4,max(fwidth(u.x),fwidth(u.y))*1500.);return f+(sin(u.x*1500.)*sin(u.y*1500.))*.00010*near*still;}
	if(kind==1)return noise(u*150.)*.0003+noise(u*420.)*.00012*near;
	if(kind==2)return noise(u*130.)*.0007+noise(u*380.)*.0004*near;
	if(kind==3)return noise(u*vec2(420.,46.))*.0016;
	if(kind==8)return noise(u*vec2(700.,30.))*.0004*near;
	return 0.;
}
vec3 tartan(vec2 u){
	vec2 q=u/.085;vec2 f=fract(q);float w=fwidth(q.x)+fwidth(q.y);
	vec2 b=smoothstep(.5-w,.5+w,abs(f-.5)*2.);vec3 c=mix(vec3(.3,.03,.02),vec3(.05,.13,.05),(b.x+b.y)*.5);
	vec2 l=1.-smoothstep(.035,.035+w,abs(f-.5));return mix(c,thread,max(l.x,l.y)*.8);
}
void fragment(){
	vec3 c=paint;
	vec3 n=NORMAL;
	float near=1.-smoothstep(1.2,3.4,length(VERTEX));
	float ht=relief(UV,near);
	float gold=0.;
	if(weave>0){
		float on=smoothstep(.65,.35,plain);
		if(weave==6)c=mix(c,tartan(UV)*(.35+.65*clamp(dot(paint,vec3(.33))/.06,0.,1.)),on);
		else{
			// Away from the camera the figure melts into its average rather than shimmering.
			float far=smoothstep(.012,.035,max(fwidth(UV.x),fwidth(UV.y))*pitch);
			gold=mix(figured(UV),.3,far)*on;
			ht+=gold*.0007*(1.-far);
		}
	}
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 r1=cross(dy,n),r2=cross(n,dx);float det=dot(dx,r1);
	n=normalize(max(abs(det),1e-9)*n-sign(det)*(dFdx(ht)*r1+dFdy(ht)*r2));
	NORMAL=n;
	vec3 r=reflect(-VIEW,n);
	vec3 wr=(INV_VIEW_MATRIX*vec4(r,0.)).xyz;
	float up=(INV_VIEW_MATRIX*vec4(n,0.)).y;
	float rim=pow(1.-max(dot(n,VIEW),0.),3.);
	ROUGHNESS=.85;SPECULAR=.25;
	if(kind==0||kind==7){
		vec2 w=UV*900.;
		float yarn=(sin(w.x)*.5+.5)*.5+(sin(w.y)*.5+.5)*.5;
		// Threads finer than a pixel would crawl and cross into a mesh, so they fade out first.
		float still=1.-smoothstep(.5,1.5,max(fwidth(w.x),fwidth(w.y)));
		c*=mix(1.,.86+.28*yarn,near*.7*still)*(.93+.14*noise(UV*38.))*(.95+.1*noise(UV*vec2(210.,24.)));
		// Deep folds go dark and the raised thread keeps its colour.
		c*=.84+.24*smoothstep(.0008,.0028,ht);
		c+=c*rim*.6;
		if(gold>0.){
			// Metal thread: dull from one side, alight from the other.
			float glint=pow(max(0.,1.-abs(wr.y-.3)*1.7),2.);
			vec3 g=thread*(.5+.35*noise(UV*vec2(900.,160.))+.75*glint);
			c=mix(c,g,gold);ROUGHNESS=mix(.85,.42,gold);SPECULAR=mix(.25,.7,gold);
		}
	}else if(kind==1||kind==6){
		float link=1.;
		if(kind==6){vec2 q=UV*vec2(150.,150.);q.x+=.5*floor(mod(q.y,2.));vec2 f=fract(q)-.5;link=smoothstep(.12,.3,abs(length(f)-.3)+.1);link=.35+.9*(1.-link);}
		float ham=noise(UV*140.)*.35+noise(UV*310.)*.2+.225;
		float sky=smoothstep(-.35,.6,wr.y+.18*(ham-.5));
		vec3 env=mix(below*.55,above*1.05,sky);
		env+=vec3(.8,.72,.58)*(pow(max(0.,1.-abs(wr.y-.28)*2.6),3.)*.85+pow(max(0.,1.-abs(wr.x-.55)*4.),4.)*.5);
		c=c*(.26+.3*ham*.5)*link+c*env*.72*link;c=c/(1.+.35*max(0.,max(c.r,max(c.g,c.b))-.45));
		ROUGHNESS=.34+.18*ham;SPECULAR=.75;METALLIC=.18;
	}else if(kind==2){
		float g=noise(UV*120.)*.6+noise(UV*340.)*.4;
		c*=.78+.42*g;ROUGHNESS=.5+.2*g;SPECULAR=.45;
	}else if(kind==3){
		c*=.82+.34*noise(UV*vec2(420.,46.));c+=c*rim*.7;ROUGHNESS=.95;SPECULAR=.12;
	}else if(kind==8){
		// Combed hair: soft streaks along the fall, lit as one mass.
		c*=.88+.24*noise(UV*vec2(520.,18.));c+=c*rim*.35;ROUGHNESS=.55;SPECULAR=.3;
	}else if(kind==4){
		c*=.86+.22*sin(UV.y*1500.)*near+.16*noise(UV*90.);c+=c*rim*.9;ROUGHNESS=.55;SPECULAR=.4;
	}else{
		c=c*(.7+.5*max(0.,up))+vec3(1.)*pow(max(0.,wr.y),18.)*.5;ROUGHNESS=.12;SPECULAR=.8;
	}
	ALBEDO=c*(kind==0||kind==7?.84:1.);
	EMISSION=c*mix(below,above,.5+.5*up)*.12;
}
void light(){
	float d=dot(NORMAL,LIGHT);
	float soft=kind==8?.42:kind==3||kind==4?.35:.16;
	float w=clamp((d+soft)/(1.+soft),0.,1.);
	vec3 e=ATTENUATION*LIGHT_COLOR/PI;float m=max(e.r,max(e.g,e.b));e*=1./(1.+.55*max(0.,m-.5));
	DIFFUSE_LIGHT+=w*e*(kind==1||kind==6?.62:1.);
	// Metal throws light back in its own colour.
	vec3 own=kind==1||kind==6?ALBEDO/max(.05,max(ALBEDO.r,max(ALBEDO.g,ALBEDO.b))):vec3(1.);
	vec3 h=normalize(LIGHT+VIEW);
	float a=ROUGHNESS*ROUGHNESS;float nh=max(dot(NORMAL,h),0.);float b=nh*nh*(a*a-1.)+1.;
	// Cloth, hide and hair shine only in their own colour, so black stays black under a strong lamp.
	vec3 sheen=kind==1||kind==5||kind==6?vec3(.12):min(vec3(.02),.0028+ALBEDO*(kind==2?.075:.05));
	SPECULAR_LIGHT+=min(6.,a*a/(PI*b*b))*max(d,0.)*ATTENUATION*LIGHT_COLOR*SPECULAR_AMOUNT*sheen*own;
	if(kind==8){
		vec3 along=normalize(skyward-NORMAL*dot(skyward,NORMAL)+vec3(0.,.0001,0.));
		float a1=dot(normalize(along+NORMAL*.09),h),a2=dot(normalize(along-NORMAL*.1),h);
		SPECULAR_LIGHT+=((ALBEDO*.09+.001)*pow(sqrt(max(0.,1.-a1*a1)),90.)+(ALBEDO*.7+.001)*pow(sqrt(max(0.,1.-a2*a2)),16.)*.035)*smoothstep(-.2,.5,d)*ATTENUATION*LIGHT_COLOR;
	}
}
