shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// The ground under a leader's feet. mode picks the paving.
uniform int mode=0; // 0 flagstone 1 planks 2 checker 3 parquet 4 tatami 5 star tile 6 earth 7 snow 8 mosaic 9 brick 10 sand 11 grass
uniform vec4 a : source_color;
uniform vec4 b : source_color;
uniform float reach=40.;
uniform float gloss=0.;
varying vec3 at;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=at.xz;
	float r=length(p*vec2(1.,p.y>0.?.3:1.2));
	float ragged=reach+(noise(p*1.3)-.5)*reach*.35+(noise(p*6.)-.5)*.5;
	if(reach<30.&&r>ragged)discard;
	vec3 c=a.rgb;
	float n1=noise(p*2.),n2=noise(p*11.),n3=noise(p*47.)*.6+noise(p*151.)*.4;
	float seam=1.,id=.5,rough=.8,px=length(fwidth(p));
	if(mode==0){vec2 q=p*vec2(1.35,1.9);q.x+=.37*floor(q.y)+.2*hash(vec2(floor(q.y),3.));vec2 f=fract(q);id=hash(floor(q));seam=smoothstep(.01,.045,min(min(f.x,1.-f.x),min(f.y,1.-f.y)));c=mix(a.rgb,b.rgb,id*.55)*(.72+.2*n1+.18*n2+.14*n3);}
	else if(mode==1){vec2 q=vec2(p.x*.45+floor(p.y*6.)*.37,p.y*6.);vec2 f=fract(q);id=hash(floor(q));seam=smoothstep(.02,.09,min(f.y,1.-f.y));c=mix(a.rgb,b.rgb,id)*(.6+.35*noise(p*vec2(5.,60.))+.2*n2);rough=.6;}
	else if(mode==2){vec2 q=mat2(vec2(.707,.707),vec2(-.707,.707))*p*1.5;vec2 f=fract(q);id=mod(floor(q.x)+floor(q.y),2.);seam=smoothstep(.0,.02,min(min(f.x,1.-f.x),min(f.y,1.-f.y)));float v=smoothstep(.06,.0,abs(noise(p*3.+n2*.7)-.5));c=mix(a.rgb,b.rgb,id)*(.86+.14*n1);c=mix(c,vec3(.62),v*.22);rough=.3;}
	else if(mode==3){vec2 q=p*2.2;vec2 g=floor(q);vec2 f=fract(q);bool s=mod(g.x+g.y,2.)<1.;vec2 u=s?f:f.yx;float k=floor(u.y*4.);id=hash(g*7.+k);float e=fract(u.y*4.);seam=smoothstep(.0,.07,min(e,1.-e))*smoothstep(0.,.02,min(u.x,1.-u.x));c=mix(a.rgb,b.rgb,id)*(.72+.3*noise((s?p:p.yx)*vec2(9.,90.)));float R=abs(length(p-vec2(-1.2,-1.5))-3.2);c=mix(c,b.rgb*.35,smoothstep(.1,.08,R));rough=.28;}
	else if(mode==4){vec2 q=p*vec2(.55,1.1);q.x+=.5*mod(floor(q.y),2.);vec2 f=fract(q);seam=smoothstep(.03,.05,min(f.y,1.-f.y));c=mix(b.rgb,a.rgb*(.8+.25*noise(p*vec2(8.,240.))),seam);seam=1.;}
	else if(mode==5){vec2 q=p*1.7;vec2 f=fract(q)-.5;float d1=max(abs(f.x),abs(f.y)),d2=(abs(f.x)+abs(f.y))*.707;float st=min(d1,d2);c=mix(b.rgb,a.rgb,smoothstep(.3,.31,st));c=mix(c,a.rgb*.35,smoothstep(.2,.19,st)*smoothstep(.12,.13,st));seam=smoothstep(0.,.02,abs(st-.3));c*=.8+.25*n2;rough=.3;}
	else if(mode==6){c=mix(a.rgb,b.rgb,smoothstep(.3,.7,n1*.6+n2*.4))*(.55+.4*n2+.35*n3);float peb=step(.965,hash(floor(p*26.)));c=mix(c,vec3(dot(b.rgb,vec3(.4))),peb*.4*smoothstep(.02,.004,px));rough=1.;}
	else if(mode==7){float t=smoothstep(.52,.66,noise(p*1.1+4.)*.6+n2*.4);c=mix(a.rgb*(.86+.14*n3),b.rgb*(.6+.5*n2),t);rough=.7;}
	else if(mode==8){float R=length(p);vec2 q=vec2(atan(p.x,p.y)*4.,R*2.);vec2 t=floor(p*26.);id=hash(t);float band=mod(floor(R*1.6),3.);c=band<1.?a.rgb:(band<2.?b.rgb:mix(a.rgb,b.rgb,step(.5,fract(q.x+floor(R*1.6)*.5))));vec2 f=fract(p*26.);c*=.75+.4*id;seam=mix(1.,smoothstep(.02,.12,min(min(f.x,1.-f.x),min(f.y,1.-f.y))),smoothstep(.02,.004,px));rough=.32;}
	else if(mode==9){vec2 q=p*vec2(3.4,7.);q.x+=.5*mod(floor(q.y),2.);vec2 f=fract(q);id=hash(floor(q));seam=smoothstep(.02,.07,min(min(f.x,1.-f.x),min(f.y,1.-f.y)*.6));c=mix(a.rgb,b.rgb,id)*(.7+.4*n2);}
	else if(mode==10){float w=sin(p.y*9.+n1*7.+p.x*1.6)*.5+.5;c=mix(a.rgb,b.rgb,w*.45+.3*n1)*(.82+.24*n3);rough=.95;}
	else{c=mix(a.rgb,b.rgb,n1)*(.45+.5*noise(p*vec2(60.,22.))+.3*n2);rough=1.;}
	c*=mix(.42,1.,seam);
	float feet=length(p);c*=1.-.5*exp(-feet*feet*2.6);
	ALBEDO=c;
	ROUGHNESS=mix(rough,.24+.14*n2,gloss);
	SPECULAR=.12+.3*gloss;
}
