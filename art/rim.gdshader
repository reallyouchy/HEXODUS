shader_type spatial;
render_mode unshaded, cull_front, blend_add, depth_draw_never;
void fragment(){
	float facing=abs(dot(NORMAL,VIEW));
	ALBEDO=vec3(.33,.62,.89);
	ALPHA=pow(smoothstep(.0,.38,facing),2.)*.56;
}
