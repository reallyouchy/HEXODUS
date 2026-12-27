shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// Bolts and beams: white at the heart and in their own colour towards an edge that has no line, with a shiver running along.
uniform vec3 tone=vec3(.5,.8,1.);
uniform float much=2.;
varying vec3 at;
void vertex(){at=VERTEX;}
void fragment(){
	float d=clamp(dot(NORMAL,VIEW),0.,1.);
	float body=pow(d,2.2),core=pow(d,14.);
	float run=.82+.18*sin(at.y*60.-TIME*40.)*sin(at.y*23.+TIME*17.);
	ALBEDO=(tone*body*much*.75+vec3(1.)*core*1.3)*run;
}
