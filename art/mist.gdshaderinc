// The cloud over unexplored country. The solid deck (cover.gdshader) and its soft hem (mist.gdshader) share
// this file, so that one runs into the other with no seam.
// UV = cell, the cell across this edge; UV2 = the cells across the next edge and the last one.
// COLOR.rgb = how near a point is to the middle and to each of the two corners, in steps of 1/cuts.
uniform float night;
uniform vec3 vapor_tone=vec3(1.);
uniform float moonlit=0.;
uniform float golden;
uniform float reveal=0.;
uniform float cuts=3.;
uniform vec3 sun_dir=vec3(.6,.4,.7);
// R: how much cloud still lies on each cell, 1 untouched, 0 gone. It falls smoothly when land is discovered.
// G: 1 on known land that the hem reaches, and on the first hidden cells beside it, where the bank stays low. B: how high the rim of that known land stands, over 1.5.
uniform sampler2D veil : filter_nearest, hint_default_white;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
uniform sampler3D billow : repeat_enable, filter_linear_mipmap;
varying vec3 p;
varying float bulk;
vec3 lies(float id){int i=int(id+.5);return texelFetch(veil,ivec2(i%64,i/64),0).rgb;}
// Corners stand near one half as soon as any of their three cells is hidden and any is not: that rounds the hexagons off.
float corner(float a,float b,float c){float m=(a+b+c)/3.;return m+(.5-m)*2.2*m*(1.-m);}
// A low bank beside known land keeps it in sight from behind the cloud: it reaches its full height one cell farther in.
float pile(vec3 a){return a.r*mix(1.,.36,step(.5,a.g));}
// x: how much cloud lies on a point. y: how high the known ground beside it stands. z: how high the bank is piled.
vec3 spread(vec2 u,vec2 u2,vec3 c){
	vec3 k=floor(c*cuts+.5)/cuts;
	vec3 a=lies(u.x),b=lies(u.y),l=lies(u2.x),r=lies(u2.y);
	float pa=pile(a),pb=pile(b);
	// Between two cells that are alike the mist keeps to the corners, or it would run along their shared edge.
	float q=corner(a.r,b.r,l.r)-a.r,w=corner(a.r,b.r,r.r)-a.r;
	float lie=a.r+k.y*k.y*q+k.z*k.z*w+k.y*k.z*(q+w)*smoothstep(0.,.3,abs(a.r-b.r));
	return vec3(lie,
		(k.x*a.b+k.y*max(max(a.b,b.b),l.b)+k.z*max(max(a.b,b.b),r.b))*1.5,
		k.x*pa+k.y*(pa+pb+pile(l))/3.+k.z*(pa+pb+pile(r))/3.);
}
// The bank climbs from the ground at its hem to its full height inside.
vec3 stand(vec3 v,vec3 much){
	float r=length(v);
	float bank=mix(10.04,r,much.z),foot=10.03+much.y*.6;
	// The higher of the two, with the crease between them rounded.
	float k=max(.16-abs(bank-foot),0.);
	return v/r*(max(bank,foot)+k*k/.64);
}
float drift(vec3 q){vec3 a=abs(normalize(q));a*=a;vec2 w=vec2(TIME*.003,0.);
	return dot(a,vec3(texture(vapor,q.yz*.27+w).r,texture(vapor,q.xz*.27+w).r,texture(vapor,q.xy*.27+w).r));}
float heads(vec3 q){
	return (1.-texture(billow,q*.26).r)*.55+(1.-texture(billow,q*.71+.37).r)*.3+(1.-texture(billow,q*1.9+.11).r)*.15;
}
vec3 vapour(vec3 q,float f,vec3 s){
	// Heads of cloud packed together, lit from the slope of the field they make.
	vec3 at=q+(f-.5)*.3+vec3(TIME*.004,0.,0.);
	float h=heads(at);
	float lit=clamp(.58+(h-heads(at+s*.14))*2.1,0.,1.);
	float hollow=smoothstep(.25,.8,h);
	vec3 shade=mix(vec3(.55,.64,.77),vec3(.60,.50,.62),golden);
	vec3 light=mix(vec3(.985,.975,.95),vec3(1.,.79,.58),golden);
	vec3 col=mix(shade,light,clamp(lit*.62+.26*hollow+.2*f,0.,1.));
	col*=vapor_tone;
	return mix(col,col*mix(vec3(.10,.13,.23),vec3(.27,.33,.50),moonlit),night);
}
