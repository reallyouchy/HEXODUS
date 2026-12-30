shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// What takes hold of a world, a star or a galaxy. part 0: a storm of dust that winds round it. 1: one great eye.
// 2: lightning in thin gas. 3: a dark that grows. 4: a sickness that spreads from many places.
uniform int part = 0;
uniform float age = 0.0;
uniform vec3 tone : source_color = vec3(0.9, 0.7, 0.4);
varying vec3 at;
float hash(vec3 q) { q = fract(q * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float noise(vec3 q) { vec3 a = floor(q), f = fract(q); f = f * f * (3. - 2. * f);
	return mix(mix(mix(hash(a), hash(a + vec3(1, 0, 0)), f.x), mix(hash(a + vec3(0, 1, 0)), hash(a + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(a + vec3(0, 0, 1)), hash(a + vec3(1, 0, 1)), f.x), mix(hash(a + vec3(0, 1, 1)), hash(a + vec3(1, 1, 1)), f.x), f.y), f.z); }
float billow(vec3 q) { return noise(q) * .5 + noise(q * 2.1 + 4.) * .27 + noise(q * 4.3 + 9.) * .15 + noise(q * 9.1 + 2.) * .08; }
vec3 spin(vec3 v, float a) { return vec3(v.x * cos(a) - v.z * sin(a), v.y, v.x * sin(a) + v.z * cos(a)); }
void vertex() { at = normalize(VERTEX); }
void fragment() {
	float face = abs(dot(normalize(NORMAL), VIEW));
	float come = smoothstep(0.0, 0.25, age) * smoothstep(1.0, 0.85, age);
	vec3 col = tone;
	float a = 0.0;
	if (part == 0) {
		vec3 q = spin(at, age * 5.0 + 0.8 * cos(at.y * 6.0));
		float n = billow(q * vec3(4.0, 9.0, 4.0) + 0.7 * billow(q * 6.0));
		float front = smoothstep(-0.15, 0.15, age * 2.6 - 1.0 - at.x * 0.9 + 0.5 * (n - 0.5));
		col = mix(tone * 0.42, tone * 1.15, n);
		a = front * smoothstep(0.22, 0.6, n) * (0.45 + 0.55 * face);
	} else if (part == 1) {
		vec3 eye = normalize(vec3(0.75, 0.22, 0.62));
		float d = acos(clamp(dot(at, eye), -1.0, 1.0));
		vec3 e1 = normalize(cross(eye, vec3(0, 1, 0)));
		vec3 e2 = cross(e1, eye);
		float t = atan(dot(at, e2), dot(at, e1));
		float reach = 0.25 + 0.75 * smoothstep(0.0, 0.7, age);
		float wind = t * 2.0 + 5.0 * log(d + 0.05) - age * 26.0;
		float n = billow(vec3(cos(wind) * 1.4, sin(wind) * 1.4, d * 7.0));
		float arms = 0.5 + 0.5 * cos(wind + 3.0 * n);
		col = mix(tone * 0.38, mix(tone, vec3(1.0), 0.55), smoothstep(0.25, 0.85, arms * 0.6 + n * 0.5));
		col = mix(vec3(0.05, 0.03, 0.04), col, smoothstep(0.05, 0.11, d));
		a = smoothstep(reach, reach * 0.55, d);
		// Lightning lights the cloud from within.
		float bolt = smoothstep(0.72, 0.9, noise(at * 5.0 + vec3(floor(TIME * 7.0) * 5.3))) * step(0.55, hash(vec3(floor(TIME * 7.0))));
		col += vec3(0.7, 0.82, 1.0) * bolt * 0.7;
	} else if (part == 2) {
		float n = billow(at * 3.0 + vec3(0, 0, floor(TIME * 7.0) * 3.7));
		float m = billow(at * 7.0 + vec3(floor(TIME * 7.0) * 1.3));
		float vein = 1.0 - smoothstep(0.0, 0.014, abs(n + 0.18 * (m - 0.5) - 0.5));
		float haze = billow(spin(at, age * 1.5) * 3.0);
		vein += 0.35 * (1.0 - smoothstep(0.0, 0.06, abs(n + 0.18 * (m - 0.5) - 0.5)));
		col = mix(tone * 0.8, vec3(1.0), vein);
		a = 0.4 * smoothstep(0.4, 0.75, haze) * (1.0 - face * 0.6) + vein * step(0.45, hash(vec3(floor(TIME * 7.0), floor(at.x * 2.0), floor(at.y * 2.0))));
	} else if (part == 3) {
		float n = billow(at * 2.6 + vec3(age * 2.0));
		float rim = pow(1.0 - face, 2.4);
		col = mix(vec3(0.004, 0.002, 0.012), tone * 1.4, clamp(rim * (0.35 + n) , 0.0, 1.0));
		a = 0.93 * smoothstep(0.1, 0.35, face + n * 0.5) + rim * 0.5;
	} else {
		float n = noise(at * 5.0) * 0.6 + noise(at * 11.0) * 0.4;
		float grow = smoothstep(0.0, 0.16, age * 1.15 - n + 0.05);
		float vein = 1.0 - smoothstep(0.0, 0.06, abs(billow(at * 6.0) - 0.5));
		col = mix(tone * 0.35, tone * 1.3, vein);
		a = grow * (0.35 + 0.6 * vein);
	}
	ALBEDO = col;
	ALPHA = clamp(a * come, 0.0, 1.0);
}
