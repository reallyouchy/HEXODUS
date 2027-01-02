// The floor of the cloud over unexplored country, seen only between the heads that are heaped upon it (cumulus.gdshader).
// It is the shaded inside of the same vapour, so no light of its own and no folds: only slow, wide changes of tone. Needs
// vapour.gdshaderinc and its uniforms and vapor.
const float BLANKET=10.34;
float drift(vec3 q){vec3 a=abs(normalize(q));a*=a;vec2 w=vec2(TIME*.003,0.);
	return dot(a,vec3(texture(vapor,q.yz*.27+w).r,texture(vapor,q.xz*.27+w).r,texture(vapor,q.xy*.27+w).r));}
// `eye`, `s`: the camera and the way to the sun, in the same space as q.
vec3 blanket(vec3 q,vec3 s,vec3 eye){
	vec3 look=normalize(q-eye);
	float b=dot(eye,look),c=dot(eye,eye)-BLANKET*BLANKET;
	if(c>0.)q=eye+look*(-b-sqrt(max(0.,b*b-c)));
	float wide=drift(q*.31),f=drift(q);
	float lit=.52+.16*dot(normalize(q),s)+(f-.5)*.5+(wide-.5)*.3;
	return vapour_night(vapour_tone_of(lit,0.,golden)*vapor_tone,night,moonlit);
}
