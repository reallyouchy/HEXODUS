// The look of the cloud over unexplored country, as one blanket round the whole planet. The deck, its hem and the soft
// heads at its edge all ask for the colour where the line of sight meets the same sphere, so that no piece shows apart
// from the next and nothing in it follows the tiles. Needs vapour.gdshaderinc and its uniforms, vapor and billow.
const float BLANKET=10.34;
const float DEEP=.24;
float drift(vec3 q){vec3 a=abs(normalize(q));a*=a;vec2 w=vec2(TIME*.003,0.);
	return dot(a,vec3(texture(vapor,q.yz*.27+w).r,texture(vapor,q.xz*.27+w).r,texture(vapor,q.xy*.27+w).r));}
// How high it swells: long banks many tiles wide, billows on those and small folds on the billows.
float swell_of(vec3 q){return cap(billow,q*.15)*.26+cap(billow,q*.37+.37)*.4+cap(billow,q*.9+.71)*.34;}
// `eye`, `s`: the camera and the way to the sun, in the same space as q.
vec3 blanket(vec3 q,vec3 s,vec3 eye){
	vec3 look=normalize(q-eye);
	float b=dot(eye,look),c=dot(eye,eye)-BLANKET*BLANKET;
	if(c>0.)q=eye+look*(-b-sqrt(max(0.,b*b-c)));
	vec3 up=normalize(q);
	float wide=drift(q*.31),f=drift(q)*.6+drift(q*2.7)*.4;
	// Bent out of shape at two sizes, so that no two billows are alike.
	vec3 bend=vec3(wide-.5,f-.5,.5-wide)*vec3(.75,.6,.65)+vec3(TIME*.004,0.,0.);
	float steep=max(-dot(look,up),.38);
	vec3 at=q+bend;
	float h=swell_of(at);
	// Followed into the sheet until it meets the billows, so that near ones stand before far ones.
	float under=0.;
	if(distance(q,eye)<15.)for(int i=0;i<5;i++){
		float gap=(1.-h)*DEEP-under;
		if(gap<.012)break;
		float go=gap*.6;
		under+=go;
		at+=(look+up*steep)*go/steep;
		h=swell_of(at);
	}
	float sunward=swell_of(at+(s-up*dot(s,up)*.6)*.2);
	// Light on the side of the sun, blue shade away from it and down between the billows.
	float open=smoothstep(.2,.8,(h+sunward)*.5);
	float lit=.24+.56*open+(h-sunward)*.7+(f-.5)*.35+(wide-.5)*.25;
	return vapour_night(vapour_tone_of(smoothstep(-.05,1.,lit),0.,golden)*vapor_tone,night,moonlit);
}
