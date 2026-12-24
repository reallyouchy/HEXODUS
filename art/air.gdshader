shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, shadows_disabled;
// The thin shell of air around a world, seen against the dark.
uniform vec4 tint : source_color = vec4(0.45, 0.68, 1.0, 1.0);
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float edge = clamp(-dot(normalize(wn), v), 0.0, 1.0);
	float day = smoothstep(-0.3, 0.45, dot(normalize(wn), normalize(-wp)));
	ALBEDO = tint.rgb * pow(edge * 2.1, 3.2) * day * tint.a;
}
