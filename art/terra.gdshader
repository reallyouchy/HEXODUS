shader_type spatial;
render_mode unshaded, shadows_disabled;
// A living world: seas, coasts, plains, forests, mountains and polar ice grown from noise, in the world's own colours.
uniform float seed = 0.0;
uniform float level = 0.5;
uniform vec3 sea : source_color = vec3(0.05, 0.16, 0.32);
uniform vec3 shore : source_color = vec3(0.76, 0.68, 0.48);
uniform vec3 leaf : source_color = vec3(0.16, 0.36, 0.13);
uniform vec3 plain : source_color = vec3(0.45, 0.48, 0.22);
uniform vec3 rock : source_color = vec3(0.42, 0.38, 0.34);
uniform vec3 ice : source_color = vec3(0.93, 0.96, 1.0);
uniform vec3 air : source_color = vec3(0.4, 0.66, 1.0);
uniform sampler2D cloud : hint_default_black, repeat_enable, filter_linear_mipmap;
uniform float lights = 0.0;
// One face to the star for good: fire under it, ice behind, and life in the ring between.
uniform float locked = 0.0;
uniform vec3 sunny : source_color = vec3(1.0);
varying vec3 wp;
varying vec3 wn;
varying vec3 op;
float h(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float fbm(vec3 p, int o) { float a = 0.5; float s = 0.0; for (int k = 0; k < o; k++) { s += a * n3(p); p = p * 2.03 + 17.1; a *= 0.5; } return s; }
void vertex() {
	vec3 q = normalize(VERTEX) * 1.9 + seed;
	float up = fbm(q + vec3(fbm(q + 3.1, 3), fbm(q + 9.7, 3), fbm(q + 5.3, 3)) * 0.9, 6) - level;
	VERTEX *= 1.0 + max(up, 0.0) * 0.16;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); op = normalize(VERTEX); }
void fragment() {
	vec3 n = normalize(wn);
	vec3 l = normalize(-wp);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 p = normalize(op) * 1.9 + seed;
	vec3 warp = vec3(fbm(p + 3.1, 3), fbm(p + 9.7, 3), fbm(p + 5.3, 3));
	float e = fbm(p + warp * 0.9, 6);
	float land = smoothstep(level - 0.006, level + 0.006, e);
	float up = clamp((e - level) / 0.24, 0.0, 1.0);
	// Slope toward the light, taken from the same noise a step away.
	float sunward = dot(n, l) + 0.14 * (fbm(p * 2.4, 4) - 0.47);
	float e2 = fbm(p + warp * 0.9 + (transpose(mat3(MODEL_MATRIX)) * (l - n * dot(l, n))) * 0.05, 6);
	float cold = abs(op.y) + 0.12 * (fbm(p * 3.0, 3) - 0.5) + up * 0.18;
	float wet = fbm(p * 1.7 + 40.0, 4);
	vec3 ground = mix(plain, leaf, smoothstep(0.4, 0.58, wet));
	ground = mix(shore, ground, smoothstep(0.02, 0.14, up + (wet - 0.5) * 0.3));
	ground = mix(ground, rock, smoothstep(0.42, 0.7, up));
	ground = mix(ground, ice, smoothstep(0.76, 0.84, cold));
	vec3 water = mix(sea, sea * 2.1 + shore * 0.12, smoothstep(level - 0.09, level, e));
	water = mix(water, ice, smoothstep(0.86, 0.9, cold));
	if (locked > 0.5) {
		float baked = smoothstep(0.2, 0.42, sunward), frozen = smoothstep(-0.16, -0.36, sunward);
		vec3 waste = mix(shore * vec3(1.05, 0.72, 0.5), rock * vec3(0.9, 0.5, 0.36), smoothstep(0.4, 0.62, wet));
		float cracks = 1.0 - smoothstep(0.0, 0.03, abs(fbm(p * 5.0, 4) - 0.48));
		waste += vec3(1.0, 0.3, 0.05) * cracks * smoothstep(0.72, 0.95, sunward) * 1.6;
		ground = mix(mix(leaf, plain, smoothstep(0.35, 0.65, wet)), rock, smoothstep(0.55, 0.8, up));
		ground = mix(mix(ground, waste, baked), mix(ice, rock * 0.55, smoothstep(0.6, 0.9, up) * 0.5), frozen);
		// What seas the hot side had have boiled away to salt.
		water = mix(mix(water, mix(waste, vec3(0.93, 0.88, 0.78), 0.55), smoothstep(0.4, 0.62, sunward)), ice * vec3(0.8, 0.9, 1.0), smoothstep(-0.2, -0.38, sunward));
	}
	float raw = dot(n, l);
	float day = smoothstep(-0.14, 0.24, raw);
	float lit = max(raw, 0.0) * day * (1.0 + land * clamp((e - e2) * 16.0, -0.55, 0.5));
	float cl = texture(cloud, UV + vec2(TIME * 0.0012 + seed, 0.0)).r * 0.85;
	if (locked > 0.5) {
		// Cloud piles up over the ring, and the sun reaches a little past the edge of the day.
		cl = max(cl * (1.0 - smoothstep(0.3, 0.7, sunward)), 0.5 * smoothstep(0.55, 0.8, fbm(p * 2.2 + vec3(TIME * 0.004), 5) + 0.25 * exp(-sunward * sunward * 14.0)));
		lit = max(lit, 0.16 * smoothstep(-0.3, 0.05, raw));
	}
	vec3 col = mix(mix(water, ground, land), vec3(1.0), cl) * (sunny * lit * 1.32 + 0.012);
	col += vec3(1.0, 0.92, 0.75) * pow(max(dot(n, normalize(l + v)), 0.0), 90.0) * (1.0 - land) * (1.0 - cl);
	float town = step(0.86, h(floor(op * 70.0) + 3.0)) * smoothstep(0.5, 0.6, wet) * land * (1.0 - smoothstep(0.7, 0.8, cold));
	col += vec3(1.0, 0.76, 0.4) * town * lights * (1.0 - day) * (1.0 - cl * 0.8);
	float rim = pow(1.0 - max(dot(n, v), 0.0), 2.6);
	col += air * rim * smoothstep(-0.25, 0.5, raw) * 1.4;
	ALBEDO = col;
}
