shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Light and gas round strange suns. `form`: 0 a disc falling inward, 1 a beam or jet, 2 a shell or cloud that faces the eye,
// 3 waves running outward, 4 the bent light round a black hole, 5 a stream of gas, 6 a loop of fire or a line of force.
uniform int form = 0;
uniform vec3 hot : source_color = vec3(1.0, 0.92, 0.78);
uniform vec3 cool : source_color = vec3(1.0, 0.42, 0.14);
uniform float power = 1.0;
uniform float seed = 0.0;
// For shells: how thick the wall is, 1 a full cloud, near 0 a thin bubble. For discs: how fast they turn.
uniform float depth = 0.5;
varying vec3 at;
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float a = 0.5, s = 0.0; for (int k = 0; k < 5; k++) { s += a * vn(p); p = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6)) * p + 11.3; a *= 0.5; } return s; }
void vertex() {
	at = VERTEX;
	if (form == 2 || form == 4) MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2] * length(MODEL_MATRIX[2]), MODEL_MATRIX[3]);
}
void fragment() {
	vec3 col = vec3(0.0);
	if (form == 0) {
		// UV.x runs from the inner edge to the outer. The gas near the middle turns faster and burns whiter.
		float r = UV.x;
		float a = atan(at.z, at.x);
		float turn = TIME * depth * (1.6 - r);
		vec2 q = vec2(cos(a + turn + r * 5.0), sin(a + turn + r * 5.0));
		float streak = fbm(q * 2.2 + vec2(r * 13.0, seed)) * 0.65 + fbm(vec2(r * 34.0, seed + 3.0)) * 0.55;
		float body = smoothstep(0.0, 0.07, r) * pow(1.0 - r, 1.3);
		vec3 tone = mix(hot * 1.7, cool, smoothstep(0.02, 0.55, r + 0.25 * (streak - 0.5)));
		// The side that comes toward the eye is the brighter one.
		float toward = dot(normalize(cross(vec3(0.0, 1.0, 0.0), vec3(at.x, 0.0, at.z) + 1e-4)), normalize((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz));
		col = tone * body * (0.25 + 1.7 * streak * streak * 1.6) * (1.0 + 0.55 * toward);
	} else if (form == 1) {
		float along = UV.y;
		float side = abs(dot(NORMAL, VIEW));
		float knots = 0.55 + 0.9 * fbm(vec2(along * 7.0 - TIME * 0.5, seed)) ;
		col = mix(hot, cool, smoothstep(0.0, 0.6, along)) * pow(side, 1.7) * pow(1.0 - along, 1.6) * knots;
	} else if (form == 2) {
		vec2 p = UV * 2.0 - 1.0;
		float r = length(p);
		if (r > 1.0) discard;
		vec2 w = p * 2.6 + vec2(seed, seed * 0.7) + vec2(TIME * 0.004, 0.0);
		float warp = fbm(w + 1.7 * vec2(fbm(w * 1.3 + 4.0), fbm(w * 1.3 + 9.0)));
		float thread = pow(1.0 - abs(2.0 * fbm(w * 2.1 + warp * 1.5) - 1.0), 7.0);
		float wall = 0.74 + 0.22 * (warp - 0.5);
		float shell = exp(-pow((r - wall) / mix(0.09, 0.42, depth), 2.0));
		float body = mix(shell * (0.45 + 0.9 * warp) + 0.1 * smoothstep(wall, 0.2, r), pow(warp, 2.2) * 2.1 * smoothstep(1.0, 0.1, r), smoothstep(0.6, 1.0, depth));
		col = mix(cool, hot, smoothstep(0.42, 0.68, warp + 0.25 * (1.0 - r) - 0.1)) * body + hot * thread * (shell + 0.25 * depth) * 0.75;
		col *= smoothstep(1.0, mix(0.82, 0.5, smoothstep(0.3, 0.6, depth)), r) * smoothstep(0.06, 0.32, r + 0.1 * warp);
	} else if (form == 3) {
		float r = UV.x;
		float a = atan(at.z, at.x);
		float wave = 0.5 + 0.5 * sin(r * 46.0 - TIME * 2.4 + 2.0 * a);
		col = mix(hot, cool, r) * pow(wave, 5.0) * pow(1.0 - r, 1.5) * smoothstep(0.0, 0.1, r);
	} else if (form == 4) {
		// Light from behind the hole comes round it on every side.
		vec2 p = (UV * 2.0 - 1.0) * 3.0;
		float r = length(p);
		float ring = exp(-pow((r - 1.07) / 0.035, 2.0)) * 1.5 + exp(-max(r - 1.07, 0.0) * 5.5) * 0.5 * step(1.03, r);
		float over = exp(-pow((r - 1.32) / 0.13, 2.0)) * depth * (0.55 + 0.7 * fbm(vec2(atan(p.y, p.x) * 3.0 + TIME * 0.2, r * 9.0)));
		col = mix(hot, cool, smoothstep(1.0, 1.6, r)) * (ring + over) * smoothstep(3.0, 1.7, r);
	} else if (form == 5) {
		float flow = fbm(vec2(UV.x * 5.0, UV.y * 6.0 - TIME * 0.7));
		col = mix(cool, hot, UV.y) * pow(abs(dot(NORMAL, VIEW)), 1.3) * (0.3 + 1.4 * flow);
	} else {
		float side = abs(dot(NORMAL, VIEW));
		col = mix(cool, hot, side) * pow(side, 1.4) * (0.4 + 0.9 * fbm(vec2(UV.y * 9.0 - TIME * 0.4, seed)));
	}
	ALBEDO = col * power;
}
