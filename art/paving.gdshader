shader_type spatial;
render_mode diffuse_lambert;
uniform vec4 stone : source_color;
uniform vec4 inlay : source_color;
uniform float planks=0.;
varying vec3 at;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){at=VERTEX;}
void fragment(){
	float r=length(at.xz);
	vec2 q=vec2(r*2.3,atan(at.x,at.z)*(floor(r*2.3)*2.+3.)/1.5708);
	if(planks>.5)q=vec2(at.x*4.5,at.z*.55+floor(at.x*4.5)*.37);
	vec2 f=fract(q);
	float edge=min(min(f.x,1.-f.x)*(planks>.5?.22:.43),min(f.y,1.-f.y)*(planks>.5?1.8:.6));
	float id=hash(floor(q));
	vec3 c=stone.rgb*(.62+.2*id+.16*noise(at.xz*9.)+.12*noise(at.xz*vec2(41.,planks>.5?5.:41.)));
	c*=mix(.5,1.,smoothstep(.004,.02,edge));
	float band=smoothstep(.02,.0,abs(r-2.75)-.09);
	float key=step(.5,fract(atan(at.x,at.z)*14.));
	c=mix(c,inlay.rgb*(.7+.3*key+.15*noise(at.xz*20.)),band);
	ALBEDO=c;
	ROUGHNESS=.55+.3*id;
	SPECULAR=.25;
}
