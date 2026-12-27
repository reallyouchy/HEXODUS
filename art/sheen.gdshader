shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Domes and fields of force: nearly nothing in the middle and a bright rim, with a slow net of light running over them.
uniform vec4 tint : source_color = vec4(.6,.9,1.,.2);
varying vec3 at;
void vertex(){at=normalize(VERTEX);}
void fragment(){
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),2.4);
	vec2 q=vec2(atan(at.z,at.x)*9.,at.y*14.);
	q.x+=.5*mod(floor(q.y),2.);
	vec2 f=abs(fract(q)-.5);
	float net=smoothstep(.44,.5,max(f.x,f.y))*(1.-abs(at.y));
	float wave=.5+.5*sin(TIME*1.1+at.y*7.+at.x*3.);
	ALBEDO=tint.rgb*(.35*tint.a+edge*(.5+tint.a*2.)+net*tint.a*wave*1.4);
}
