shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// The sheet of light inside a star gate. It ripples outward from the middle and is brighter at the rim.
uniform vec4 tint : source_color = vec4(0.35, 0.78, 1.0, 1.0);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float w = sin(r * 26.0 - TIME * 3.2 + sin(a * 3.0 + TIME) * 1.4) * 0.5 + 0.5;
	float v = sin(r * 11.0 + a * 2.0 + TIME * 1.7) * sin(a * 5.0 - TIME * 0.9 + r * 6.0) * 0.5 + 0.5;
	float body = 0.22 + 0.4 * w * v + 0.55 * smoothstep(0.62, 1.0, r) + 0.5 * exp(-r * r * 9.0);
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.45 * w * v) * body * 1.5;
	ALPHA = smoothstep(1.0, 0.94, r) * tint.a;
}
