shader_type spatial;
render_mode unshaded,fog_disabled;
uniform float storm=0.;
varying vec2 coast;
void vertex(){coast=VERTEX.xz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(71.3,157.6)))*4375.38);}
float surf(vec2 p){
 vec2 f=fract(p),i=floor(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
 float x=coast.x,z=coast.y,t=TIME;
 float d=-z-.68*x-2.2+.25*sin(x*1.4+t*.5)+.14*sin(t*1.85)+.17*surf(coast*4.);
 float n=surf(vec2(x*2.,z*12.-t*1.6));
 float s=surf(vec2(x*.88+t*.5,z*3.8-t));
 vec3 water=mix(vec3(.04,.78,.76),vec3(.025,.23,.52),smoothstep(0.,17.,d));
 water+=vec3(.53,.92,1.)*(.18*n+.11*s+.53*smoothstep(.85,.96,n)*s);
 float breaker=fract(d*.54-t*-.17+.12*s);
 water=mix(water,vec3(.91,1.,1.),.72*(1.-smoothstep(.01,.12,breaker))*smoothstep(.3,.79,n));
 vec3 sand=mix(vec3(.75,.59,.43),vec3(1.,.855,.63),smoothstep(.0,.62,-d))*(.92+.08*surf(coast*72.));
 vec3 col=mix(sand,water,smoothstep(-.08,.09,d));
 col=mix(col,vec3(.96,1.,1.),(1.-smoothstep(.015,.18,abs(d-.09*s)))*(.61+.38*n));
 ALBEDO=mix(vec3(1.),vec3(.28,.41,.52),storm)*mix(col,vec3(.37,.69,.87),smoothstep(24.,130.,-z));
}
