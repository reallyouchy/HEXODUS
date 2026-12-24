shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float tall;
uniform float lean;
uniform float turn;
uniform float pace;
varying float along;
void vertex(){
	along=VERTEX.y/tall+.5;
	vec3 p=VERTEX+vec3(0.,tall*.5,0.);
	float b=lean>.8?.32+.16*sin(TIME*pace*2.+turn):1.5-lean*.2;
	p.yz=mat2(vec2(cos(b),sin(b)),vec2(-sin(b),cos(b)))*p.yz;
	float a=turn+TIME*pace;
	p.xz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p.xz;
	VERTEX=p;
}
void fragment(){ALBEDO=vec3(1.,.93,.74)*.26*pow(1.-along,1.6);}
