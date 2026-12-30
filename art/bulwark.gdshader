shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A shield at the moment it is struck: six-sided cells light up round the blow, and a ripple runs over the shell.
uniform vec3 tone : source_color = vec3(0.5, 0.9, 1.0);
uniform vec3 struck = vec3(1.0, 0.0, 0.0);
uniform float age = 0.0;
varying vec3 at;
void vertex() { at = normalize(VERTEX); }
float hex(vec2 p) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 c = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 h = vec4(p - c.xy * s, p - (c.zw + 0.5) * s);
	vec2 q = abs(dot(h.xy, h.xy) < dot(h.zw, h.zw) ? h.xy : h.zw);
	return 0.5 - max(dot(q, s * 0.5), q.x);
}
void fragment() {
	vec3 b = abs(at);
	vec2 p = b.y > b.x && b.y > b.z ? at.xz / b.y : (b.x > b.z ? at.yz / b.x : at.xy / b.z);
	float edge = hex(p * 9.0);
	float w = fwidth(edge) + 0.02;
	float line = 1.0 - smoothstep(0.03, 0.03 + w, edge);
	float d = acos(clamp(dot(at, struck), -1.0, 1.0)) / 3.14159;
	float front = age * 1.25;
	float ripple = exp(-pow((d - front) * 13.0, 2.0)) * (1.0 - age);
	float blow = exp(-d * 7.0) * exp(-age * 4.0) * 2.4;
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.6) * exp(-age * 2.2) * 0.9;
	float inside = step(d, front) * exp(-(front - d) * 6.0) * (1.0 - age);
	float a = ripple * (0.5 + line) + blow * (0.35 + 0.9 * line) + rim * (0.6 + 0.6 * line) + inside * line * 0.6;
	ALBEDO = mix(tone, vec3(1.0), clamp(blow * 0.4 + ripple * 0.3, 0.0, 0.8));
	ALPHA = clamp(a * smoothstep(1.0, 0.8, age), 0.0, 1.0);
}
