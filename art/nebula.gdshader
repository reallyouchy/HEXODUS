shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// Gas with depth, drawn in a ball of radius 1 and walked through step by step. `form`: 0 a shell or a cloud, 1 a ring or disc
// that lies flat. What stands in the gas is lost in it only as far as the gas before it goes.
uniform int form = 0;
uniform int steps = 24;
uniform vec3 hot : source_color = vec3(1.0, 0.92, 0.78);
uniform vec3 cool : source_color = vec3(1.0, 0.42, 0.14);
uniform float power = 1.0;
uniform float seed = 0.0;
// How thick the wall of a shell is: 1 a full cloud, near 0 a thin bubble.
uniform float depth = 0.5;
uniform float inner = 0.4;
uniform float pace = 0.5;
uniform sampler3D fog : repeat_enable, filter_linear;
uniform sampler2D seen : hint_depth_texture, filter_nearest;
varying vec3 spot;
varying flat vec3 eye;
void vertex() { spot = VERTEX; eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
float ign(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
float n(vec3 p) { return texture(fog, p + seed * 0.137).r; }
vec3 gas(vec3 p) {
	float r = length(p);
	if (form == 1) {
		float f = length(p.xz);
		float a = pace * TIME / (0.35 + f);
		vec3 q = vec3(cos(a) * p.x - sin(a) * p.z, p.y, sin(a) * p.x + cos(a) * p.z);
		float t = (f - inner) / (0.97 - inner);
		float body = smoothstep(0.0, 0.1, t) * pow(max(0.0, 1.0 - t), 1.2) * exp(-pow(p.y / (0.02 + 0.05 * f), 2.0));
		float streak = n(vec3(f * 2.6, q.y * 2.0, 0.15 * atan(q.z, q.x))) * 0.6 + n(q * 1.3) * 0.5;
		return mix(hot * 1.6, cool, smoothstep(0.0, 0.6, t)) * body * (0.1 + 3.4 * streak * streak * streak) * 9.0;
	}
	vec3 drift = vec3(TIME * 0.002, 0.0, 0.0);
	float warp = n(p * 0.55 + drift);
	float fine = n(p * 1.7 + 0.6 * warp);
	// Threads of brighter gas, where two sheets of it meet.
	float thread = pow(1.0 - abs(2.0 * n(p * 1.05 + 0.7 * warp + drift) - 1.0), 14.0);
	float wall = 0.74 + 0.55 * (warp - 0.5);
	float shell = exp(-pow((r - wall) / mix(0.05, 0.3, depth), 2.0));
	float cloud = smoothstep(0.5, 0.78, warp * 0.65 + fine * 0.4 + 0.08 * (1.0 - r)) * smoothstep(1.0, 0.45, r);
	float body = mix(shell * smoothstep(0.38, 0.72, 0.5 * warp + 0.5 * fine), cloud * 0.9, smoothstep(0.72, 1.0, depth));
	vec3 tone = mix(cool, hot, smoothstep(0.42, 0.62, n(p * 0.7 + 0.37)));
	return (tone * body + hot * thread * (shell * 0.8 + cloud * 0.6)) * smoothstep(1.0, 0.86, r) * smoothstep(0.1, 0.45, r) * 0.95;
}
void fragment() {
	vec3 ray = normalize(spot - eye);
	float b = dot(eye, ray), c = dot(eye, eye) - 1.0, d = b * b - c;
	if (d <= 0.0) discard;
	d = sqrt(d);
	float near = max(-b - d, 0.0), far = -b + d;
	// Stop at the first solid thing.
	vec4 v = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, texture(seen, SCREEN_UV).r) * 2.0 - 1.0, 1.0);
	vec3 hit = (inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	if (v.w > 1e-6) far = min(far, dot(hit - eye, ray));
	if (form == 1) {
		// Nothing lies far from the plane of a disc.
		float iy = 1.0 / (abs(ray.y) < 1e-4 ? 1e-4 : ray.y);
		near = max(near, min((-0.2 - eye.y) * iy, (0.2 - eye.y) * iy));
		far = min(far, max((-0.2 - eye.y) * iy, (0.2 - eye.y) * iy));
	}
	if (far <= near) discard;
	float len = (far - near) / float(steps), at = near + len * ign(FRAGCOORD.xy);
	vec3 sum = vec3(0.0);
	for (int k = 0; k < steps; k++) { sum += gas(eye + ray * at) * len; at += len; }
	sum *= power;
	ALBEDO = sum / (1.0 + 0.35 * max(sum.r, max(sum.g, sum.b)));
}
