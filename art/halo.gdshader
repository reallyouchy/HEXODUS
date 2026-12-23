shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// Lit air behind a ruler's head and shoulders.
uniform vec4 tint : source_color;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){
	vec2 p=(UV-.5)*2.;
	float d=max(0.,1.-dot(p,p));
	ALBEDO=tint.rgb;
	ALPHA=tint.a*d*d*(.92+.08*sin(TIME*.7+p.x*2.));
}
