shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The museum wall, the same warm grey plaster in every room, washed from below and above by lamps of the room's colour.
uniform vec3 hue : source_color=vec3(.1,.6,.6);
uniform float lit=1.;
float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float grain(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float lamp(vec2 p,vec2 at,vec2 to,float wide){
	vec2 d=normalize(to-at),q=p-at;
	float along=dot(q,d),off=dot(q,vec2(-d.y,d.x))/(.1+max(along,0.)*wide);
	return exp(-off*off*1.4)*smoothstep(-.05,.5,along)*exp(-max(along,0.)*.34);
}
void fragment(){
	// Lengths in the units of the hall: x from the middle of the bay, y from the floor.
	vec2 p=vec2((UV.x-.5)*10.,(1.-UV.y)*7.);
	float plaster=.93+.09*grain(p*2.2)+.05*grain(p*13.)+.03*grain(p*60.);
	float soft=exp(-dot(p-vec2(0.,3.2),p-vec2(0.,3.2))*.085);
	float wash=lamp(p,vec2(-3.1,.7),vec2(-2.2,6.),.34)+lamp(p,vec2(3.1,.7),vec2(2.2,6.),.34)+.8*exp(-dot((p-vec2(0.,2.6))*vec2(.55,.8),(p-vec2(0.,2.6))*vec2(.55,.8)));
	// A raised panel: a thin line of light along its top, shade below.
	vec2 b=abs(p-vec2(0.,3.55))-vec2(3.9,2.35);
	float rim=max(b.x,b.y);
	float line=smoothstep(.05,.0,abs(rim))*.16-smoothstep(.07,.0,abs(rim+.07))*.22;
	vec3 c=vec3(.225,.22,.215)*plaster*(1.+line)*(vec3(.22+.75*soft)+hue*wash*2.3*lit);
	ALBEDO=c+(hash(FRAGCOORD.xy)-.5)*.007;
}
