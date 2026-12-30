shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
// A galaxy as a body of light with depth on every side: the ray of sight is walked through it step by step, so arms stand
// before one another, dust hides what lies behind it, and it can be gone round and seen from its edge. Drawn on a box from
// -1 to 1, flattened to `slab`. `form`: 0 spiral, 1 barred, 2 ball of stars, 3 disc without arms, 4 ragged, 5 dwarf, 6 ring,
// 7 woolly, 8 two falling together, 9 shells, 10 a galaxy that trails its gas, 20 the home galaxy after its chart.
uniform int form = 0;
uniform int steps = 26;
uniform float slab = 0.3;
uniform float seed = 0.0;
uniform float arms = 2.0;
uniform float wind = 3.2;
uniform float bulge = 1.0;
uniform vec3 squash = vec3(1.0);
uniform vec3 core : source_color = vec3(1.0, 0.82, 0.58);
uniform vec3 limb : source_color = vec3(0.5, 0.66, 1.0);
uniform vec3 nursery : source_color = vec3(1.0, 0.36, 0.55);
uniform float power = 1.0;
// 1 a second ring over the poles, 2 gas blown out at both sides.
uniform int extra = 0;
uniform sampler3D fog : repeat_enable, filter_linear;
uniform sampler2D chart : source_color, hint_default_black, filter_linear_mipmap, repeat_disable;
varying vec3 spot;
varying flat vec3 eye;
void vertex() { spot = VERTEX; eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
float ign(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
float n(vec3 p) { return texture(fog, p + seed * 0.137).r; }

// Light of a disc with arms at a place, in xyz, and how much dust is there, in w.
vec4 disc(vec3 p, float many, float tight, bool bar, bool woolly) {
	float r = length(p.xz);
	float lift = abs(p.y);
	if (r > 1.0 || lift > 0.3) return vec4(0.0);
	float grain = n(p * vec3(1.6, 2.0, 1.6));
	float fine = n(p * vec3(5.1, 6.0, 5.1) + 0.3);
	float a = atan(p.z, p.x);
	float inner = bar ? 0.26 : 0.05;
	float turn = a - tight * log(max(r, inner)) + 1.1 * (grain - 0.5);
	float w = 0.5 + 0.5 * cos(many * turn);
	float arm = pow(w, 2.6);
	if (woolly) { vec2 q = vec2(cos(turn), sin(turn)); arm = 1.1 * smoothstep(0.5, 0.72, n(vec3(q * 0.42, r * 1.3))); }
	// Bright clouds billow higher than the faint gas between the arms.
	float tall = 0.028 + 0.034 * arm * grain + 0.024 * r;
	float sheet = exp(-lift * lift / (tall * tall)) * 0.05 / tall;
	float fall = exp(-r * 2.7) * smoothstep(1.0, 0.7, r);
	vec3 e = mix(core, limb, smoothstep(0.06, 0.46, r)) * fall * sheet * (0.16 + 3.4 * arm * smoothstep(0.25, 0.75, grain) * (0.45 + 1.1 * fine));
	e += nursery * pow(w, 7.0) * smoothstep(0.6, 0.74, fine) * smoothstep(0.14, 0.3, r) * exp(-r * 1.5) * sheet * 3.4 * float(!woolly);
	if (bar) { float lie = tight * log(0.26); vec2 q = vec2(cos(lie) * p.x + sin(lie) * p.z, -sin(lie) * p.x + cos(lie) * p.z); e += core * 2.6 * exp(-q.x * q.x * 26.0 - q.y * q.y * 420.0 - lift * lift * 520.0); }
	float dust = pow(0.5 + 0.5 * cos(many * turn + 1.0), 6.0) * smoothstep(0.08, 0.25, r) * smoothstep(1.0, 0.5, r) * exp(-lift * lift / 0.0004) * (0.4 + 1.2 * grain);
	return vec4(e, dust * 34.0);
}
vec4 place(vec3 p) {
	vec4 out_ = vec4(0.0);
	float d = length(p);
	if (form == 0 || form == 1 || form == 7) {
		out_ = disc(p, arms, wind, form == 1, form == 7);
		float b = length(p * vec3(1.0, 1.5, 1.0));
		out_.rgb += core * (4.6 * exp(-b * 27.0) * bulge + 0.35 * exp(-b * 9.0));
	} else if (form == 2 || form == 9) {
		float s = length(p / squash);
		out_.rgb = mix(core, vec3(1.0, 0.95, 0.88), exp(-s * 9.0)) * 11.0 * exp(-9.0 * pow(s, 0.5)) * smoothstep(1.0, 0.6, s);
		if (form == 9) for (int k = 0; k < 4; k++) {
			// Each ripple is a part of a hollow ball, bright on one side.
			float at = 0.36 + 0.16 * float(k), lie = seed * 3.0 + float(k) * 2.4;
			vec3 way = normalize(vec3(cos(lie), 0.7 * sin(lie * 1.7), sin(lie)));
			out_.rgb += core * 1.1 * smoothstep(0.35, 0.95, dot(p / max(s, 0.001), way)) * exp(-pow((s - at) / 0.022, 2.0)) * exp(-at * 1.3);
		}
	} else if (form == 3) {
		float r = length(p.xz), lift = abs(p.y);
		float grain = n(p * vec3(1.6, 2.0, 1.6));
		float tall = 0.03 + 0.02 * r;
		float b = length(p * vec3(1.0, 1.35, 1.0));
		out_.rgb = core * (1.1 * exp(-r * 4.2) * exp(-lift * lift / (tall * tall)) * smoothstep(1.0, 0.75, r) + 5.0 * exp(-b * 15.0 / bulge) + 0.3 * bulge * exp(-b * 7.0));
		out_.a = exp(-pow((r - 0.6) / 0.11, 2.0)) * exp(-lift * lift / 0.0005) * (0.4 + 1.2 * grain) * 30.0 * bulge;
	} else if (form == 4) {
		vec3 q = p * vec3(1.0, 1.7, 1.25);
		float body = smoothstep(0.46, 0.8, n(q * 0.5) + 0.42 * (1.0 - length(q)) - 0.12) * smoothstep(1.0, 0.7, d);
		float fine = n(p * 2.9 + 0.4);
		out_.rgb = mix(limb, core, smoothstep(0.35, 0.7, n(p * 1.1 + 0.7))) * body * (0.05 + 1.5 * fine * fine * fine) * 0.9;
		out_.rgb += nursery * body * smoothstep(0.62, 0.74, n(p * 2.1 + 0.2)) * 1.1;
		out_.a = body * smoothstep(0.55, 0.7, n(p * 1.7 + 0.9)) * 9.0;
	} else if (form == 5) {
		out_.rgb = mix(limb, core, 0.5) * exp(-d * d * 7.0) * (0.3 + 0.7 * n(p * 0.9)) * 0.7;
	} else if (form == 6) {
		// Something passed through the middle once, and a ring of young suns runs outward from it.
		float r = length(p.xz);
		float grain = n(p * vec3(1.7, 2.0, 1.7)), fine = n(p * 5.3);
		float ring = exp(-pow((r - 0.68 - 0.06 * (grain - 0.5)) / 0.075, 2.0) - pow((p.y - 0.05 * sin(2.0 * atan(p.z, p.x) + seed)) / 0.05, 2.0));
		out_.rgb = limb * ring * (0.12 + 2.6 * grain * grain * grain) * 1.1 + nursery * ring * smoothstep(0.58, 0.72, fine) * 1.6;
		out_.rgb += core * (5.0 * exp(-length(p * vec3(1.0, 1.4, 1.0)) * 24.0) + 0.35 * exp(-r * 4.0 - p.y * p.y * 600.0));
	} else if (form == 8) {
		// Two discs that lean each its own way, and the tails they have torn from one another, one up and one down.
		for (int k = 0; k < 2; k++) {
			float s = k == 0 ? 1.0 : -1.0;
			vec3 c = p - vec3(0.2, 0.05, 0.07) * s;
			float ca = cos(0.75 * s + 0.2), sa = sin(0.75 * s + 0.2);
			vec3 q = vec3(c.x, ca * c.y - sa * c.z, sa * c.y + ca * c.z) * 1.55;
			vec4 one = disc(q, 2.0, wind * s, false, false);
			one.rgb += core * 5.0 * exp(-length(q) * 20.0);
			out_ += one * 1.15;
			float a = mod(atan(p.z * s, p.x * s) * sign(wind) + TAU, TAU);
			float way = 0.24 + 0.19 * a;
			float r = length(p.xz);
			float wide = 0.03 + 0.016 * a;
			float tail = exp(-(pow(r - way, 2.0) + pow(p.y - s * 0.07 * a, 2.0)) / (wide * wide)) * smoothstep(3.9, 1.0, a) * smoothstep(0.0, 0.35, a);
			out_.rgb += mix(limb, nursery, smoothstep(0.55, 0.7, n(p * 4.0))) * tail * (0.3 + 1.6 * n(p * 2.2)) * 1.6;
		}
	} else if (form == 10) {
		vec3 q = p - vec3(0.0, 0.5, 0.0);
		float ca = cos(0.35), sa = sin(0.35);
		out_ = disc(vec3(q.x, ca * q.y - sa * q.z, sa * q.y + ca * q.z) * 1.6, 2.0, wind, false, true);
		out_.rgb += core * 5.0 * exp(-length(q) * 32.0);
		float down = clamp((0.5 - p.y) / 1.45, 0.0, 1.0);
		float strand = smoothstep(0.5, 0.68, n(vec3(p.x * 2.6, p.y * 0.22, p.z * 2.6) + 0.12 * n(p * 0.8)));
		out_.rgb += mix(limb, nursery, smoothstep(0.52, 0.66, n(p * 2.4))) * strand * exp(-dot(p.xz, p.xz) / pow(0.34 - 0.12 * down, 2.0)) * smoothstep(-0.02, 0.2, down) * pow(1.0 - down, 1.4) * 2.2;
	} else {
		vec4 c = textureLod(chart, p.xz * 0.5 + 0.5, 1.5);
		float lum = dot(c.rgb, vec3(0.3, 0.5, 0.2));
		float tall = 0.02 + 0.046 * lum + 0.018 * length(p.xz);
		out_.rgb = c.rgb * exp(-p.y * p.y / (tall * tall)) * 0.045 / tall * (0.3 + 2.2 * lum) * smoothstep(1.0, 0.85, length(p.xz));
		out_.rgb += core * (4.0 * exp(-length(p * vec3(1.0, 1.5, 1.0)) * 25.0) + 0.3 * exp(-d * 9.0));
		// Dust in the plane: little of it from above, a dark band from the edge.
		out_.a = (3.0 + 22.0 * c.a) * exp(-p.y * p.y / 0.0003) * smoothstep(0.04, 0.2, length(p.xz)) * smoothstep(1.0, 0.7, length(p.xz));
	}
	if (extra == 1) {
		float r = length(p.yz);
		out_.rgb += limb * exp(-pow((r - 0.78) / 0.07, 2.0) - pow((p.x - 0.12 * p.y) / 0.03, 2.0)) * (0.5 + 3.0 * n(p * 2.0) * n(p * 4.7)) * 1.3;
	} else if (extra == 2) {
		float r = length(p.xz), up = abs(p.y);
		out_.rgb += mix(nursery, vec3(1.0, 0.2, 0.12), 0.45) * exp(-pow(r / (0.08 + 0.55 * up), 2.0)) * exp(-up * 2.6) * smoothstep(0.02, 0.14, up) * smoothstep(0.42, 0.68, n(p * vec3(2.3, 0.9, 2.3))) * 2.4;
	}
	// Nothing may end at the wall of the box.
	out_.rgb *= smoothstep(slab, slab * 0.72, abs(p.y));
	return out_;
}
void fragment() {
	vec3 ray = spot - eye;
	float whole = length(ray);
	ray /= whole;
	// The part of the ray inside the box.
	vec3 inv = 1.0 / (sign(ray + 1e-9) * max(abs(ray), vec3(1e-5)));
	vec3 box = vec3(1.0, slab, 1.0);
	vec3 t0 = (-box - eye) * inv, t1 = (box - eye) * inv;
	vec3 lo = min(t0, t1), hi = max(t0, t1);
	float near = max(max(lo.x, lo.y), max(lo.z, 0.0)), far = min(hi.x, min(hi.y, hi.z));
	if (far <= near) discard;
	// Where the ray meets the plane, but never far from where it comes nearest the middle, so no seam shows over the bulge.
	float close = dot(-eye, ray);
	float mid = clamp(clamp(-eye.y * inv.y, close - 0.3, close + 0.3), near, far);
	bool flat_ = slab < 0.7;
	// Seen along the disc the steps go evenly, or all of them would crowd into one spot of it and leave a thin line.
	float even = clamp(0.055 * abs(inv.y) / (0.5 * (far - near)), 0.2, 1.0);
	mid = mix(mid, 0.5 * (near + far), smoothstep(0.25, 0.9, even));
	float jit = ign(FRAGCOORD.xy);
	vec3 sum = vec3(0.0);
	float through = 1.0, last = near;
	for (int k = 0; k < steps; k++) {
		float u = (float(k) + jit) / float(steps);
		float at = mix(near, far, u);
		if (flat_) {
			// Steps crowd together round the plane, where all the detail is.
			float v = u * 2.0 - 1.0, w = v * v * v * (1.0 - even) + v * even;
			at = w < 0.0 ? mix(mid, near, -w) : mix(mid, far, w);
		}
		float len = at - last;
		last = at;
		vec4 e = place(eye + ray * at);
		sum += through * e.rgb * len * vec3(1.0, mix(0.72, 1.0, through), mix(0.5, 1.0, through));
		through *= exp(-e.a * len);
	}
	sum *= 5.2 * power;
	ALBEDO = sum / (1.0 + 0.22 * max(sum.r, max(sum.g, sum.b)));
	ALPHA = (1.0 - through) * 0.7;
}
