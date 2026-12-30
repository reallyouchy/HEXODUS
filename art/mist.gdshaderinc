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
// G: 1 where the hem reaches, on known land beside the unknown. B: how high the rim of that known land stands, over 1.5.
uniform sampler2D veil : filter_nearest, hint_default_white;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
uniform sampler3D billow : repeat_enable, filter_linear_mipmap;
varying vec3 p;
varying float bulk;
vec3 lies(float id){int i=int(id+.5);return texelFetch(veil,ivec2(i%64,i/64),0).rgb;}
// Corners stand near one half as soon as any of their three cells is hidden and any is not: that rounds the hexagons off.
float corner(float a,float b,float c){float m=(a+b+c)/3.;return m+(.5-m)*2.2*m*(1.-m);}
// x: how much cloud lies on a point. y: how high the known ground beside it stands.
vec2 spread(vec2 u,vec2 u2,vec3 c){
	vec3 k=floor(c*cuts+.5)/cuts;
	vec3 a=lies(u.x),b=lies(u.y),l=lies(u2.x),r=lies(u2.y);
	return vec2(k.x*a.r+k.y*corner(a.r,b.r,l.r)+k.z*corner(a.r,b.r,r.r),
		(k.x*a.b+k.y*max(max(a.b,b.b),l.b)+k.z*max(max(a.b,b.b),r.b))*1.5);
}
// The bank climbs from the ground at its hem to its full height inside.
vec3 stand(vec3 v,vec2 much){
	float r=length(v);
	float bank=mix(10.04,r,smoothstep(.0,1.,much.x)),foot=10.03+much.y*.6;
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
