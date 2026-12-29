shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "res://art/flap.gdshaderinc"
uniform float reach;
uniform float high;
uniform float pace;
uniform float size;
void vertex(){
	float phase=INSTANCE_CUSTOM.r*6.283+INSTANCE_CUSTOM.a*.4;
	float a=phase+TIME*pace;
	float r=reach*INSTANCE_CUSTOM.g*(.85+.15*sin(TIME*.31+phase*3.));
	vec3 out_=vec3(sin(a),0.,cos(a));
	vec3 on=vec3(cos(a),0.,-sin(a));
	// Spells of beating, then a glide.
	float beat=smoothstep(-.3,.5,sin(TIME*.9+INSTANCE_CUSTOM.a*20.));
	vec3 v=VERTEX,n=NORMAL;
	flap(v,n,UV.x,TIME*(8.+3.*INSTANCE_CUSTOM.a)+INSTANCE_CUSTOM.a*40.,beat);
	vec3 p=v*size;
	vec3 lift=normalize(vec3(0.,1.,0.)-out_*.35);
	VERTEX=out_*r+vec3(0.,high*INSTANCE_CUSTOM.b+.04*reach*sin(TIME*.5+phase*5.),0.)+cross(lift,on)*p.x+on*p.z+lift*p.y;
	NORMAL=normalize(cross(lift,on)*n.x+on*n.z+lift*n.y);
}
void fragment(){ALBEDO=COLOR.rgb;EMISSION=COLOR.rgb*.12;ROUGHNESS=.9;}
