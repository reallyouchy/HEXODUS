shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A shaft of light that thins out along its length and sweeps round the mast.
uniform vec4 tint : source_color = vec4(1.,.92,.6,.2);
void vertex(){
	float a=TIME*CUSTOM0.z;
	mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
	VERTEX.xz=r*VERTEX.xz;NORMAL.xz=r*NORMAL.xz;
}
void fragment(){
	float side=pow(abs(dot(NORMAL,VIEW)),1.5);
	ALBEDO=tint.rgb*tint.a*pow(1.-UV.y,1.6)*side*2.;
}
