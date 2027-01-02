// One recipe for every cloud: the fog over undiscovered land, the soft heads at its edge and the weather in the sky.
const vec3 VAPOUR_NIGHT=vec3(.10,.13,.23);
const vec3 VAPOUR_MOON=vec3(.27,.33,.50);
// Colour of vapour: how lit it is, how dark a rain cloud it is, how golden the hour.
vec3 vapour_tone_of(float lit,float dark,float golden){
	vec3 shade=mix(vec3(.33,.40,.50),vec3(.38,.31,.42),golden);
	vec3 light=mix(vec3(.71,.76,.82),vec3(.90,.70,.53),golden);
	shade=mix(shade,shade*vec3(.30,.33,.41),dark);
	light=mix(light,light*vec3(.46,.50,.59),dark);
	return mix(shade,light,clamp(lit,0.,1.));
}
vec3 vapour_night(vec3 col,float night,float moonlit){return mix(col,col*mix(VAPOUR_NIGHT,VAPOUR_MOON,moonlit),night);}
// How much of a cloud shows past the curve of the sea: none of what stands below the horizon. The water itself hides nothing,
// being clear, so that cloud beyond the horizon was seen through it, cut off along the hills of the sea floor.
// look: from the eye toward the point; off: how far away it stands.
float over_sea(vec3 eye,vec3 look,float off){
	float m=-dot(eye,look);
	float b=sqrt(max(0.,dot(eye,eye)-m*m));
	if(m<0.||b>=10.)return 1.;
	float enter=m-sqrt(100.-b*b);
	return max(smoothstep(9.985,10.,b),1.-smoothstep(.2,1.,off-enter));
}
// A soft ball of vapour drawn on a card. xyz: noise at three sizes, w: all of them together.
vec4 vapour_folds(sampler2D tex,vec2 uv,float seed){
	vec2 q=uv*.17+vec2(seed*5.,seed*9.);
	float a=texture(tex,q+vec2(TIME*.0012,0.)).r;
	float b=texture(tex,q*2.7-vec2(0.,TIME*.0016)).r;
	float c=texture(tex,q*6.9).r;
	return vec4(a,b,c,a*.5+b*.32+c*.18);
}
// A rounded dome of cloud, 0 in the crease beside it and 1 on its crown.
float cap(sampler3D billow,vec3 q){return clamp(sqrt(max(0.,1.-texture(billow,q).r))*1.8-.36,0.,1.);}
float vapour_body(float d,float f){return smoothstep(.05,.85,(1.-sqrt(d))*1.3+(f-.5)*.95);}
float vapour_light(vec3 ball,vec3 across,vec3 upward,vec4 f,vec3 sun){
	vec3 n=normalize(ball+(across*(f.y-.5)+upward*(f.z+f.x-1.))*.6);
	return smoothstep(-.45,1.05,dot(n,sun)+(f.w-.5)*1.1);
}
