shader_type sky;
// Procedural star field and Milky Way on the direction to the sky itself, so it has no
// texture seams and no stretching at the poles. Stars sit well inside their hash cells.
float h31(vec3 p){p=fract(p*vec3(.1031,.1030,.0973));p+=dot(p,p.yxz+33.33);return fract((p.x+p.y)*p.z);}
vec3 h33(vec3 p){p=fract(p*vec3(.1031,.1030,.0973));p+=dot(p,p.yxz+33.33);return fract((p.xxy+p.yxx)*p.zyx);}
float vn(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fbm(vec3 p){float a=.5,s=0.;for(int k=0;k<5;k++){s+=a*vn(p);p=p*2.03+vec3(1.7,9.2,3.1);a*=.5;}return s;}
vec3 layer(vec3 d,float n,float keep,float size){
	vec3 p=d*n;
	vec3 c=floor(p);
	vec3 r=h33(c);
	if(r.x>keep)return vec3(0.);
	vec3 star=c+.25+.5*h33(c+17.);
	float dist=length(p-star);
	float b=pow(h31(c+5.),6.)*.9+.1;
	vec3 tint=mix(vec3(.75,.82,1.),vec3(1.,.86,.7),r.y);
	tint=mix(tint,vec3(1.),.5);
	return tint*b*exp(-dist*dist/(size*size));
}
void sky(){
	vec3 d=normalize(EYEDIR);
	vec3 axis=normalize(vec3(.28,.86,.42));
	float lat=dot(d,axis);
	float band=exp(-lat*lat*22.);
	float dust=fbm(d*3.1);
	float lanes=smoothstep(.45,.75,fbm(d*7.3+4.));
	vec3 milky=mix(vec3(.10,.11,.16),vec3(.32,.28,.27),dust)*band*(.55+.6*dust)*(1.-.55*lanes*band);
	vec3 col=vec3(.006,.008,.016)+milky*.55;
	col+=layer(d,170.,.12,.09)*1.6;
	col+=layer(d,420.,.16+.25*band,.075)*.75;
	col+=layer(d,900.,.25*band,.07)*.4;
	COLOR=col;
}
