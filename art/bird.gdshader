shader_type spatial;
render_mode cull_disabled,shadows_disabled,specular_disabled;
// Birds that go about over coast, forest and reeds, each on a round of its own.
#include "res://art/flap.gdshaderinc"
uniform float breeze=1.;
uniform float night;
varying float known;
void vertex(){
	float seed=mod(floor((INSTANCE_CUSTOM.r+.5)/4.),16.)/15.;
	known=1.-INSTANCE_CUSTOM.g;
	float a=TIME*.45*breeze+seed*6.283;
	float force=smoothstep(-.35,.45,sin(TIME*.7+seed*31.));
	vec3 v=VERTEX,n=NORMAL;
	flap(v,n,UV.x,TIME*(8.+2.5*seed)*breeze+seed*50.,force);
	vec3 at=vec3(sin(a)*5.,cos(a*3.)*.74,cos(a)*4.);
	vec3 on=normalize(vec3(cos(a)*5.,-sin(a*3.)*1.2,-sin(a)*4.));
	vec3 lift=normalize(vec3(0.,1.,0.)-vec3(sin(a),0.,cos(a))*.4);
	vec3 side=normalize(cross(lift,on));lift=cross(on,side);
	VERTEX=at+side*v.x+lift*v.y+on*v.z;
	NORMAL=normalize(side*n.x+lift*n.y+on*n.z);
}
void fragment(){
	vec3 c=COLOR.rgb*(.55+.45*known);
	ALBEDO=c;ROUGHNESS=1.;EMISSION=c*.16*(1.-night*.9);
	if(!FRONT_FACING)NORMAL=NORMAL;
}
