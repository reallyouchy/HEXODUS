shader_type spatial;
render_mode cull_disabled;
// A shell of country round a black hole. Seas, land, snow and towns lie on its outside; the inside is ribbed hull lit from
// below. Where building goes on, six-sided pieces are missing and the shells beneath show through.
uniform float open = 0.2;
uniform float salt = 0.0;
uniform vec3 tone : source_color = vec3(0.5, 0.9, 1.0);
varying vec3 at;
void vertex() { at = normalize(VERTEX); }
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float noise(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { float s = 0.0, a = 0.5; for (int k = 0; k < 5; k++) { s += a * noise(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
// Six-sided cells on the ball: how far to the edge of the cell in x, and a number for the cell in y.
vec2 cell(vec3 v) {
	vec2 p = vec2(atan(v.z, v.x) * 3.8197, asin(clamp(v.y, -1.0, 1.0)) * 5.0);
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 c = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 h = vec4(p - c.xy * s, p - (c.zw + 0.5) * s);
	vec4 best = dot(h.xy, h.xy) < dot(h.zw, h.zw) ? vec4(h.xy, c.xy) : vec4(h.zw, c.zw + 0.5);
	vec2 q = abs(best.xy);
	vec2 id = best.zw; id.x = mod(id.x, 24.0);
	return vec2(0.5 - max(dot(q, s * 0.5), q.x), h3(vec3(id * 7.3, salt + 3.0)));
}
void fragment() {
	vec2 c = cell(at);
	float gap = 0.55 * noise(at * 1.7 + salt) + 0.45 * c.y;
	float w = fwidth(c.x) + 0.004;
	if (gap < open * 1.35 + 0.08) {
		// Only the frame of a missing piece stands.
		if (c.x > 0.05) discard;
		ALBEDO = vec3(0.35, 0.38, 0.42);
		METALLIC = 0.7; ROUGHNESS = 0.4;
		EMISSION = tone * smoothstep(0.02 + w, 0.02, abs(c.x - 0.035)) * 0.8;
	} else if (!FRONT_FACING) {
		ALBEDO = vec3(0.16, 0.13, 0.11);
		EMISSION = vec3(1.0, 0.42, 0.14) * (0.12 + 0.5 * smoothstep(0.05, 0.0, c.x));
	} else {
		vec3 q = at * 3.4 + salt;
		float high = fbm(q + 0.6 * fbm(q * 1.7));
		float fine = fbm(at * 17.0 + salt);
		float land = smoothstep(0.495, 0.515, high + 0.05 * (fine - 0.5));
		float wet = fbm(at * 5.0 - 4.0);
		vec3 sea = mix(vec3(0.012, 0.06, 0.17), vec3(0.03, 0.3, 0.38), smoothstep(0.42, 0.51, high));
		vec3 green = mix(vec3(0.42, 0.34, 0.18), vec3(0.06, 0.2, 0.06), smoothstep(0.42, 0.56, wet));
		green = mix(green, vec3(0.3, 0.27, 0.24), smoothstep(0.6, 0.7, high));
		green = mix(green, vec3(0.9), smoothstep(0.7, 0.76, high + 0.1 * abs(at.y)));
		ALBEDO = mix(sea, green * (0.7 + 0.6 * fine), land);
		ROUGHNESS = mix(0.25, 0.9, land);
		float town = land * smoothstep(0.62, 0.8, noise(at * 60.0 + salt)) * smoothstep(0.5, 0.65, noise(at * 6.0 + 9.0));
		float cloud = smoothstep(0.53, 0.72, fbm(at * 4.2 + vec3(TIME * 0.006, 3.0, salt) + 0.5 * fbm(at * 7.0)));
		ALBEDO = mix(ALBEDO, vec3(0.95), cloud * 0.85);
		EMISSION = ALBEDO * 0.22 + vec3(1.0, 0.75, 0.4) * town * 0.9 * (1.0 - cloud);
		float seam = 1.0 - smoothstep(0.008, 0.008 + w, c.x);
		ALBEDO = mix(ALBEDO, vec3(0.4, 0.43, 0.47), seam * 0.6);
	}
}
