shader_type canvas_item;
// Finds the tile under every pixel afresh, so the map is as sharp as the screen it is drawn on. Neighbouring
// colours flow into each other, and coasts and the edge of the known world follow smooth curves.
uniform sampler2D ids : filter_nearest, repeat_disable;
uniform sampler2D centers : filter_nearest, repeat_disable;
uniform sampler2D links : filter_nearest, repeat_disable;
uniform sampler2D tints : filter_nearest, repeat_disable;
uniform float spacing=.05;
uniform vec4 unknown : source_color=vec4(.055,.18,.2,1.);
ivec2 cell(int i){return ivec2(i%64,i/64);}
int link(int i,int k){return int(texelFetch(links,ivec2((i%64)*6+k,i/64),0).r+.5)-1;}
float hash(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float noise(vec3 x){
	vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
float fbm(vec3 x){return noise(x)*.5+noise(x*2.03+7.)*.27+noise(x*4.1+19.)*.15+noise(x*8.3+3.)*.08;}
// Ridges and spurs, sharp along their crests.
float crest(vec3 x){
	float a=1.-abs(noise(x)*2.-1.),b=1.-abs(noise(x*2.1+11.)*2.-1.),c=1.-abs(noise(x*4.3+5.)*2.-1.);
	return a*a*.55+a*b*b*.3+b*c*c*.15;
}
void fragment(){
	float y=1.-2.*UV.y,r=sqrt(max(0.,1.-y*y)),lon=(UV.x-.5)*TAU;
	vec3 p=vec3(sin(lon)*r,y,cos(lon)*r);
	vec3 q=p*(3./spacing);
	vec3 wob=vec3(noise(q),noise(q+31.),noise(q+67.))-.5;
	p=normalize(p+wob*spacing*.46+(vec3(noise(q*3.1),noise(q*3.1+13.),noise(q*3.1+47.))-.5)*spacing*.16);
	vec2 at=texelFetch(ids,clamp(ivec2(UV*vec2(textureSize(ids,0))),ivec2(0),textureSize(ids,0)-1),0).rg;
	int id=int(at.r*255.+.5)+256*int(at.g*255.+.5);
	// Walk to the nearest centre from the rough guess.
	for(int step_=0;step_<2;step_++){
		int best=id;float d=distance(p,texelFetch(centers,cell(id),0).rgb);
		for(int k=0;k<6;k++){int j=link(id,k);if(j<0)continue;float e=distance(p,texelFetch(centers,cell(j),0).rgb);if(e<d){d=e;best=j;}}
		if(best==id)break;
		id=best;
	}
	vec4 land=vec4(0.),sea=vec4(0.),tone=vec4(0.);float seen=0.,all=0.,high=0.;
	for(int k=-1;k<6;k++){
		int j=k<0?id:link(id,k);if(j<0)continue;
		vec4 c=texelFetch(centers,cell(j),0);
		float d=distance(p,c.rgb)/spacing;
		float w=pow(max(0.,1.-d*d/2.1),3.);
		vec4 t=texelFetch(tints,cell(j),0);
		all+=w;
		if(t.a<.25)continue;
		seen+=w;
		if(t.a>.75){
			land+=vec4(t.rgb,1.)*w;
			// Country keeps its own colour right up to a narrow, ragged border with the next.
			float own=pow(max(0.,1.-d*d/2.1),10.);
			tone+=vec4(t.rgb,1.)*own;high+=(t.a-.8)*5.*own;
		}else sea+=vec4(t.rgb,1.)*w;
	}
	float f=land.a/max(1e-5,land.a+sea.a);
	float aa=max(fwidth(f),.03);
	vec3 water=sea.a>0.?sea.rgb/sea.a:land.rgb/max(1e-5,land.a);
	vec3 ground=land.a>0.?tone.rgb/max(1e-9,tone.a):water;
	high=land.a>0.?clamp(high/max(1e-9,tone.a),0.,1.):0.;
	// Relief and vegetation, worked out for each pixel and lit from the north-west.
	vec3 e=normalize(vec3(cos(lon),0.,-sin(lon))),n=cross(p,e);
	vec3 g=p*(2.6/spacing),toward=(n-e)*.09;
	float ha=crest(g),hb=crest(g+toward);
	float fine=1.-smoothstep(.12,.5,fwidth(UV.x)*TAU/spacing);
	float lit=clamp((ha-hb)*3.4,-1.,1.);
	float mount=smoothstep(.55,.95,high),hill=smoothstep(.1,.5,high);
	float mottle=fbm(p*(5.5/spacing))-.5,speck=noise(p*(17./spacing))-.5;
	ground*=1.+mottle*.55+speck*.22*fine;
	ground=mix(ground,ground*vec3(1.1,1.02,.86),smoothstep(.0,.25,noise(p*(1.7/spacing)+40.)-.5)*.5);
	ground=mix(ground,mix(ground,vec3(.5,.47,.43),.55)*(.7+.6*ha),mount);
	ground*=1.+lit*(.1+.28*hill+.45*mount);
	ground=mix(ground,vec3(.86,.88,.9),mount*smoothstep(.54,.76,ha)*.6);
	water*=1.+(fbm(p*(3./spacing))-.5)*.16;
	water=mix(water,water*1.12+.015,smoothstep(.12,.5,f));
	ground*=1.-.22*(1.-smoothstep(.5,.62,f))*step(1e-5,sea.a);
	vec3 col=mix(water,ground,smoothstep(.5-aa,.5+aa,f));
	float known=seen/max(1e-5,all);
	COLOR=vec4(mix(unknown.rgb,col,smoothstep(.38,.62,known)),1.);
}
