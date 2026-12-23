shader_type spatial;
render_mode cull_back;
// Cloth, metal, leather, fur, feathers and stones worn by the leaders. kind picks the weave and the sheen.
uniform int kind=0; // 0 cloth 1 metal 2 leather 3 fur 4 feather 5 gem 6 mail 7 lace
uniform vec3 above : source_color=vec3(.55,.68,.9);
uniform vec3 below : source_color=vec3(.42,.34,.26);
varying vec3 paint;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){paint=COLOR.rgb;}
// Folds, thread, hammer marks and grain, as heights in metres.
float relief(vec2 u,float near){
	if(kind==0||kind==7){float f=noise(u*vec2(46.,7.))*.0026+noise(u*vec2(120.,26.)+3.)*.0010;return f+(sin(u.x*1500.)*sin(u.y*1500.))*.00010*near;}
	if(kind==1)return noise(u*150.)*.0007+noise(u*420.)*.00025*near;
	if(kind==2)return noise(u*130.)*.0007+noise(u*380.)*.0004*near;
	if(kind==3)return noise(u*vec2(420.,46.))*.0016;
	return 0.;
}
void fragment(){
	vec3 c=paint;
	vec3 n=NORMAL;
	float near=1.-smoothstep(1.2,3.4,length(VERTEX));
	float ht=relief(UV,near);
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
		float weave=(sin(w.x)*.5+.5)*.5+(sin(w.y)*.5+.5)*.5;
		c*=mix(1.,.86+.28*weave,near*.7)*(.93+.14*noise(UV*38.))*(.95+.1*noise(UV*vec2(210.,24.)));
		// Deep folds go dark and the raised thread keeps its colour.
		c*=.84+.24*smoothstep(.0008,.0028,ht);
		c+=c*rim*.6;
	}else if(kind==1||kind==6){
		float link=1.;
		if(kind==6){vec2 q=UV*vec2(150.,150.);q.x+=.5*floor(mod(q.y,2.));vec2 f=fract(q)-.5;link=smoothstep(.12,.3,abs(length(f)-.3)+.1);link=.35+.9*(1.-link);}
		float ham=noise(UV*140.)*.6+noise(UV*310.)*.4;
		float sky=smoothstep(-.35,.6,wr.y+.18*(ham-.5));
		vec3 env=mix(below*.55,above*1.05,sky);
		env+=vec3(1.25,1.12,.92)*(pow(max(0.,1.-abs(wr.y-.28)*2.6),3.)*.85+pow(max(0.,1.-abs(wr.x-.55)*4.),4.)*.5);
		c=c*(.34+.4*ham*.5)*link+c*env*1.05*link;
		ROUGHNESS=.34+.18*ham;SPECULAR=.75;METALLIC=.18;
	}else if(kind==2){
		float g=noise(UV*120.)*.6+noise(UV*340.)*.4;
		c*=.78+.42*g;ROUGHNESS=.5+.2*g;SPECULAR=.45;
	}else if(kind==3){
		c*=.82+.34*noise(UV*vec2(420.,46.));c+=c*rim*.7;ROUGHNESS=.95;SPECULAR=.12;
	}else if(kind==4){
		c*=.86+.22*sin(UV.y*1500.)*near+.16*noise(UV*90.);c+=c*rim*.9;ROUGHNESS=.55;SPECULAR=.4;
	}else{
		c=c*(.7+.5*max(0.,up))+vec3(1.)*pow(max(0.,wr.y),18.)*.5;ROUGHNESS=.12;SPECULAR=.8;
	}
	ALBEDO=c*(kind==0||kind==7?.84:1.);
	EMISSION=c*mix(below,above,.5+.5*up)*.16;
}
void light(){
	float d=dot(NORMAL,LIGHT);
	float soft=kind==3||kind==4?.35:.16;
	float w=clamp((d+soft)/(1.+soft),0.,1.);
	vec3 e=ATTENUATION*LIGHT_COLOR/PI;float m=max(e.r,max(e.g,e.b));e*=1./(1.+.3*max(0.,m-.6));
	DIFFUSE_LIGHT+=w*e;
	vec3 h=normalize(LIGHT+VIEW);
	float a=ROUGHNESS*ROUGHNESS;float nh=max(dot(NORMAL,h),0.);float b=nh*nh*(a*a-1.)+1.;
	SPECULAR_LIGHT+=min(6.,a*a/(PI*b*b))*max(d,0.)*ATTENUATION*LIGHT_COLOR*SPECULAR_AMOUNT*(kind==1||kind==5||kind==6?.12:.02);
}
