shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A galaxy far away, seen on its own disc. `form`: 0 spiral, 1 barred spiral, 2 elliptical, 3 lenticular, 4 irregular, 5 dwarf, 6 ring,
// 7 woolly spiral, 8 two galaxies merging, 9 shells of stars, 10 a galaxy that trails its gas.
uniform int form = 0;
uniform float seed = 0.0;
uniform float arms = 2.0;
uniform float wind = 3.2;
uniform float squash = 1.0;
uniform vec3 core : source_color = vec3(1.0, 0.82, 0.58);
uniform vec3 limb : source_color = vec3(0.5, 0.66, 1.0);
uniform vec3 nursery : source_color = vec3(1.0, 0.36, 0.55);
uniform float power = 1.0;
// Round galaxies have no disc to lie flat, so they always face the eye.
uniform bool ball = false;
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float a = 0.5, s = 0.0; for (int k = 0; k < 4; k++) { s += a * vn(p); p = p * 2.07 + 11.3; a *= 0.5; } return s; }
void vertex() {
	if (ball) MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[2], -INV_VIEW_MATRIX[1], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y /= squash;
	float r = length(p);
	if (r > 1.0) discard;
	float a = atan(p.y, p.x);
	float grain = fbm(p * 7.0 + seed);
	float fine = fbm(p * 22.0 + seed * 1.7);
	float edge = smoothstep(1.0, 0.72, r);
	vec3 col = vec3(0.0);
	if (form <= 1) {
		// Arms wound as a logarithmic spiral, with dust along their inner edge and nurseries strung along the outer.
		float turn = a - wind * log(max(r, 0.05)) + 0.7 * (grain - 0.5);
		float w = 0.5 + 0.5 * cos(arms * turn);
		float arm = pow(w, 2.6);
		float dust = pow(0.5 + 0.5 * cos(arms * turn + 1.0), 9.0) * smoothstep(0.1, 0.3, r);
		float disc = exp(-r * 3.0);
		col = mix(core, limb, smoothstep(0.05, 0.5, r)) * disc * (0.22 + 2.6 * arm * (0.35 + 1.1 * grain));
		col += nursery * pow(w, 9.0) * smoothstep(0.62, 0.8, fine + 0.2 * grain) * smoothstep(0.15, 0.3, r) * exp(-r * 1.8) * 2.2;
		col *= 1.0 - 0.7 * dust;
		col += core * 1.5 * exp(-r * r * 90.0);
		if (form == 1) { float lie = seed; vec2 q = mat2(vec2(cos(lie), -sin(lie)), vec2(sin(lie), cos(lie))) * p; col += core * 1.1 * exp(-q.x * q.x * 16.0 - q.y * q.y * 260.0); }
	} else if (form == 2) {
		col = mix(core, vec3(1.0, 0.95, 0.88), exp(-r * 9.0)) * (2.1 * exp(-6.4 * pow(r, 0.62))) + core * 0.05 * (1.0 - r);
	} else if (form == 3) {
		// A smooth disc with a lane of dust round it and no arms at all.
		col = core * (1.6 * exp(-r * r * 60.0) + 0.62 * exp(-r * 3.4));
		col *= 1.0 - 0.75 * exp(-pow((r - 0.42 - 0.03 * grain) / 0.045, 2.0));
	} else if (form == 4) {
		float body = smoothstep(0.35, 0.85, fbm(p * 2.6 + seed * 3.1) + 0.38 * (1.0 - r) - 0.08);
		col = mix(limb, core, grain) * body * (0.35 + 1.3 * fine);
		col += nursery * body * smoothstep(0.6, 0.78, fbm(p * 9.0 - seed)) * 1.7;
	} else if (form == 5) {
		float body = exp(-r * r * 6.0);
		col = mix(limb, core, 0.5) * body * 0.42 + vec3(0.9, 0.95, 1.0) * step(0.965, h(floor(p * 34.0) + seed)) * body * 1.3;
	} else if (form == 7) {
		float turn = a - wind * log(max(r, 0.05));
		vec2 q = vec2(cos(turn), sin(turn)) * 2.4;
		float tuft = smoothstep(0.42, 0.72, fbm(q * 1.6 + r * 7.0 + seed));
		col = mix(core, limb, smoothstep(0.05, 0.4, r)) * exp(-r * 3.0) * (0.35 + 2.4 * tuft * (0.4 + grain));
		col += nursery * tuft * smoothstep(0.62, 0.78, fine) * smoothstep(0.12, 0.3, r) * exp(-r * 2.0) * 1.8 + core * 1.4 * exp(-r * r * 90.0);
	} else if (form == 8) {
		// Two hearts, a bridge between them, and two long tails thrown out behind.
		for (int k = 0; k < 2; k++) {
			float s = k == 0 ? 1.0 : -1.0;
			vec2 q = p - vec2(0.17, 0.06) * s;
			float d = length(q), b = atan(q.y, q.x) + (k == 0 ? 0.0 : PI);
			float w = 0.5 + 0.5 * cos(2.0 * (b - wind * 0.7 * log(max(d, 0.04))) + 1.4 * (grain - 0.5));
			col += mix(core, limb, smoothstep(0.03, 0.3, d)) * exp(-d * 5.6) * (0.4 + 2.4 * pow(w, 2.0) * (0.3 + grain)) + core * 1.5 * exp(-d * d * 220.0);
			float along = mod(a * s * sign(wind) + (k == 0 ? 0.0 : PI) + TAU, TAU);
			float way = 0.26 + 0.2 * along;
			float tail = exp(-pow((r - way) / (0.028 + 0.02 * along), 2.0)) * smoothstep(3.5, 0.8, along) * smoothstep(0.0, 0.3, along);
			col += mix(limb, nursery, smoothstep(0.55, 0.75, fine)) * tail * (0.35 + 1.0 * grain) * 0.8;
		}
	} else if (form == 9) {
		col = mix(core, vec3(1.0, 0.95, 0.88), exp(-r * 9.0)) * (1.8 * exp(-6.8 * pow(r, 0.62)));
		for (int k = 0; k < 5; k++) {
			float at = 0.3 + 0.13 * float(k), lie = seed * 3.0 + float(k) * 2.4;
			float part = smoothstep(0.1, 0.8, cos(a - lie));
			col += core * 0.42 * part * exp(-at * 1.6) * smoothstep(at + 0.012, at - 0.004, r) * smoothstep(at - 0.12, at, r);
		}
	} else if (form == 10) {
		vec2 q = p - vec2(0.0, 0.42);
		float d = length(q * vec2(1.0, 1.25));
		col = mix(core, limb, smoothstep(0.05, 0.3, d)) * exp(-d * 5.0) * (0.5 + 1.9 * grain) + core * 1.4 * exp(-d * d * 160.0);
		float down = clamp((0.42 - p.y) / 1.3, 0.0, 1.0);
		float strand = pow(0.5 + 0.5 * sin(p.x * 34.0 + 5.0 * fbm(vec2(p.x * 3.0, p.y * 2.2) + seed) + seed), 3.0);
		float wide = exp(-pow(p.x / (0.2 + 0.12 * down), 2.0));
		col += mix(limb, nursery, smoothstep(0.5, 0.72, fbm(p * vec2(12.0, 7.0) + seed))) * strand * wide * step(0.0, 0.42 - p.y) * pow(1.0 - down, 1.5) * 0.85 * (0.4 + grain);
	} else {
		// Something passed through the middle once, and a ring of young suns runs outward from it.
		float ring = exp(-pow((r - 0.66 - 0.05 * (grain - 0.5)) / 0.085, 2.0));
		col = limb * ring * (0.4 + 1.6 * grain) + nursery * ring * smoothstep(0.55, 0.75, fine) * 1.4 + core * 1.5 * exp(-r * r * 80.0) + core * 0.1 * exp(-r * 3.0);
	}
	ALBEDO = col * edge * power;
	ALPHA = 1.0;
}
