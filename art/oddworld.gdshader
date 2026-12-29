shader_type spatial;
render_mode unshaded, shadows_disabled;
// A world without life, made by rule and not from a map, so that no two are the same. `look`: 0 lava, 1 ice, 2 rock and craters,
// 3 tar and carbon, 5 a giant with bands, 6 one deep cloud, 7 dunes, 8 water from pole to pole.
uniform int look = 0;
uniform float seed = 0.0;
uniform vec3 low : source_color = vec3(0.1);
uniform vec3 mid : source_color = vec3(0.4);
uniform vec3 top : source_color = vec3(0.8);
uniform vec3 ember : source_color = vec3(0.0);
uniform vec4 air : source_color = vec4(0.5, 0.7, 1.0, 0.0);
uniform vec3 sunny : source_color = vec3(1.0);
// A world held fast has its own hot side and its own frozen one.
uniform float held = 0.0;
uniform vec3 shape = vec3(1.0);
uniform float ring_in = 0.0;
uniform float ring_out = 0.0;
uniform vec3 pole = vec3(0.0, 1.0, 0.0);
uniform vec3 middle = vec3(0.0);
// The ground as it lies for those who walk there, and how much of it shows through.
uniform sampler2D ground : source_color, repeat_enable, filter_linear_mipmap;
uniform float told = 0.0;
varying vec3 at;
varying vec3 wp;
varying vec3 wn;
varying mat3 turn;
float h(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
vec3 h3(vec3 p) { return vec3(h(p), h(p + 19.7), h(p + 43.1)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float fbm(vec3 p, int k) { float s = 0.0, a = 0.5; for (int i = 0; i < k; i++) { s += a * n3(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
// Lines like cracks: sharp where the noise crosses its middle.
float veins(vec3 p, int k) { return 1.0 - abs(2.0 * fbm(p, k) / 0.97 - 1.0); }
// Bowls with a raised lip and a flat floor, one to a cell where chance allows.
float bowls(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	float s = 0.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 c = vec3(float(x), float(y), float(z));
		vec3 o = h3(i + c);
		float big = 0.16 + 0.34 * o.x * o.y;
		float d = length(c + 0.2 + 0.6 * o - f) / big;
		s += (smoothstep(0.55, 1.0, d) - 1.0) * smoothstep(1.25, 1.0, d) + 0.6 * exp(-pow((d - 1.08) * 6.0, 2.0));
	}
	return s;
}
float land(vec3 p) {
	vec3 q = p * 2.1 + seed;
	if (look == 0) return 0.55 * fbm(q + 0.8 * fbm(q * 1.7, 3), 6) + 0.2 * veins(q * 1.6, 4);
	if (look == 1) return 0.4 * fbm(q * 1.4, 5) - 0.03 * smoothstep(0.8, 1.0, veins(q * 1.3 + 0.4 * fbm(q * 3.0, 3), 3)) - 0.014 * smoothstep(0.86, 1.0, veins(q * 3.4, 3)) + 0.03 * bowls(p * 4.3 + seed);
	if (look == 2) return 0.35 * fbm(q * 1.2, 5) + 0.1 * bowls(p * 2.6 + seed) + 0.055 * bowls(p * 6.1 + seed) + 0.03 * bowls(p * 13.0 + seed);
	if (look == 3) return 0.62 * fbm(q + 1.1 * fbm(q * 0.9 + 5.0, 3), 6);
	if (look == 7) return 0.5 * fbm(q * 0.9, 5) + 0.035 * sin(26.0 * (p.x + 0.35 * p.z) + 9.0 * fbm(q * 2.2, 3)) + 0.05 * bowls(p * 3.3 + seed);
	return 0.0;
}
void vertex() {
	at = NORMAL;
	turn = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	if (look < 5 || look == 7) VERTEX *= 1.0 + (land(at) - 0.28) * 0.09;
	VERTEX *= shape;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL / shape, 0.0)).xyz);
}
void fragment() {
	vec3 p = normalize(at);
	vec3 n = normalize(wn);
	vec3 l = normalize(-wp);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 nb = n;
	float raw = dot(n, l);
	vec3 col;
	vec3 glow = vec3(0.0);
	float shine = 0.0;
	vec3 q = p * 2.1 + seed;
	if (look == 5) {
		// Belts and zones that shear past each other, with storms riding between them.
		float lat = p.y;
		float wob = fbm(p * vec3(3.0, 7.0, 3.0) + seed, 4) - 0.5;
		float fine = fbm(vec3(p.x * 5.0, lat * 34.0, p.z * 5.0) + 2.4 * wob + seed, 5);
		float band = 0.5 + 0.5 * sin(lat * (11.0 + 7.0 * fract(seed * 0.37)) + wob * 1.7 + seed);
		float t = clamp(0.62 * band + 0.75 * (fine - 0.3) , 0.0, 1.0);
		col = mix(mix(low, mid, smoothstep(0.0, 0.5, t)), top, smoothstep(0.45, 1.0, t));
		vec3 eye = normalize(vec3(cos(seed * 5.0), 0.32 * sin(seed * 3.0), sin(seed * 5.0)));
		vec3 d = p - eye;
		float storm = length(vec2(length(d.xz), d.y * 2.1));
		float whirl = fbm(vec3(d.xz * 14.0, d.y * 24.0) + storm * 16.0, 3);
		col = mix(col, mix(top, low, 0.35 + 0.5 * whirl), smoothstep(0.27, 0.17, storm) * 0.8);
		col = mix(col, top * 1.1, exp(-pow((storm - 0.24) * 22.0, 2.0)) * 0.5);
		col *= 1.0 - 0.35 * smoothstep(0.75, 1.0, abs(lat));
		glow = ember * smoothstep(0.55, 0.2, t) * 0.55 * (0.4 + 0.6 * smoothstep(-0.2, 0.6, raw));
	} else if (look == 6) {
		float swirl = fbm(q * vec3(1.0, 2.2, 1.0) + 1.5 * fbm(q * 1.2 + vec3(TIME * 0.004, 0.0, 0.0), 4), 5);
		col = mix(mix(low, mid, smoothstep(0.25, 0.5, swirl)), top, smoothstep(0.45, 0.72, swirl));
	} else if (look == 8) {
		float deep_ = fbm(q * 1.3, 5);
		col = mix(low, mid, smoothstep(0.35, 0.65, deep_));
		col = mix(col, top, 0.25 * smoothstep(0.55, 0.75, fbm(q * 5.0, 4)));
		float cl = smoothstep(0.5, 0.74, fbm(q * vec3(1.6, 2.6, 1.6) + 1.3 * fbm(q * 2.0 + vec3(TIME * 0.006, 0.0, 0.0), 3), 5));
		col = mix(col, vec3(0.93, 0.96, 1.0), cl);
		shine = 1.0 - cl;
	} else {
		float e = land(p);
		// The slope of the ground, felt along two ways on the sphere.
		vec3 a = normalize(cross(p, abs(p.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		vec3 b = cross(p, a);
		float s = max(0.006, length(fwidth(p)) * 0.8);
		vec3 g = a * (land(normalize(p + a * s)) - e) / s + b * (land(normalize(p + b * s)) - e) / s;
		nb = normalize(n - turn * g * 0.62);
		float t = smoothstep(0.12, 0.5, e);
		col = mix(mix(low, mid, smoothstep(0.0, 0.5, t)), top, smoothstep(0.45, 1.0, t));
		if (told > 0.0) {
			vec2 off = vec2(fbm(p * 9.0 + 3.0, 4) - 0.47, fbm(p * 9.0 + 31.0, 4) - 0.47) * 0.05;
			col = mix(col, texture(ground, UV + off).rgb * (0.7 + 0.6 * t), told);
		}
		col *= 0.8 + 0.4 * n3(p * 31.0 + seed);
		if (look == 0) {
			float melt = smoothstep(0.31, 0.24, e + 0.12 * (1.0 - held) - 0.13 * held * raw);
			float crack = smoothstep(0.9, 1.0, veins(q * 2.7 + 0.5 * fbm(q * 4.0, 3), 4)) * smoothstep(0.5, 0.3, e);
			float skin = fbm(q * 7.0 + TIME * 0.01, 3);
			glow = mix(ember, vec3(1.0, 0.86, 0.5), 0.55 * melt * smoothstep(0.42, 0.62, skin)) * (melt * (0.5 + 1.2 * skin) + crack * 0.9);
			col = mix(col, vec3(0.03, 0.015, 0.01), melt * 0.8);
		} else if (look == 1) {
			float line = smoothstep(0.86, 1.0, veins(q * 1.3 + 0.4 * fbm(q * 3.0, 3), 3));
			col = mix(col, low, line * 0.7);
			glow = ember * line * 0.5;
			shine = 0.35;
		} else if (look == 3) {
			float pool = smoothstep(0.235, 0.22, e);
			col = mix(col, low * 0.45, pool);
			if (pool > 0.5) nb = n;
			shine = pool * 0.9 + 0.12 * step(0.985, n3(p * 90.0));
		}
	}
	if (held > 0.5) col = mix(col, mix(vec3(0.72, 0.8, 0.9), col, 0.25), (look == 7 || look == 2) ? smoothstep(-0.25, -0.55, raw) * 0.8 : 0.0);
	float day = smoothstep(-0.05 - air.a * 0.12, 0.2, raw);
	float lit = max(dot(nb, l), 0.0) * day;
	col *= sunny * (lit * 1.32) + 0.014;
	col += sunny * pow(max(dot(nb, normalize(l + v)), 0.0), 60.0) * shine * day * 0.9;
	if (ring_out > 0.0) {
		float down = dot(middle - wp, pole) / min(-1e-4, -abs(dot(l, pole))) * (dot(l, pole) > 0.0 ? -1.0 : 1.0);
		if (down > 0.0) { float r = length(wp + l * down - middle); col *= 1.0 - 0.55 * smoothstep(ring_in, ring_in * 1.08, r) * (1.0 - smoothstep(ring_out * 0.97, ring_out, r)); }
	}
	float rim = pow(1.0 - max(dot(n, v), 0.0), 2.6);
	col += air.rgb * air.a * rim * smoothstep(-0.25, 0.5, raw) * 1.4 * sunny;
	col = mix(col, col * vec3(1.15, 0.72, 0.5), air.a * (1.0 - smoothstep(0.0, 0.3, abs(raw))) * 0.4);
	ALBEDO = col + glow;
}
