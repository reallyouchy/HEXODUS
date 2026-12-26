shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// A black hole and the fire that goes round it. Each ray of sight is bent as light is bent there, so the far side of the disc
// shows over the top and under the bottom from wherever it is looked at. Drawn on a ball; the hole has radius 1.
uniform float reach = 3.6;
uniform vec3 hot : source_color = vec3(1.0, 0.94, 0.82);
uniform vec3 cool : source_color = vec3(1.0, 0.4, 0.1);
uniform float fire = 1.0;
uniform float power = 1.0;
uniform sampler3D fog : repeat_enable, filter_linear;
varying vec3 spot;
varying flat vec3 eye;
void vertex() { spot = VERTEX; eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
float ign(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
void fragment() {
	const float RS = 0.385;
	vec3 v = normalize(spot - eye);
	vec3 p = length(eye) < reach ? eye : spot;
	vec3 h = cross(p, v);
	float h2 = dot(h, h);
	vec3 sum = vec3(0.0);
	float through = 1.0, least = 99.0;
	bool gone = false;
	float jit = 0.55 + 0.45 * ign(FRAGCOORD.xy);
	for (int k = 0; k < 90; k++) {
		float r = length(p);
		least = min(least, r);
		if (r < RS) { gone = true; break; }
		if (r > reach * 1.01 && dot(p, v) > 0.0) break;
		float step_ = 0.075 * r * (k == 0 ? jit : 1.0);
		v += -1.5 * RS * h2 * p / pow(r, 5.0) * step_;
		p += v * step_;
		float f = length(p.xz);
		float t = (f - 1.22) / (reach * 0.94 - 1.22);
		if (fire > 0.0 && t > 0.0 && t < 1.0) {
			float tall = 0.035 + 0.045 * f;
			float body = exp(-p.y * p.y / (tall * tall));
			if (body > 0.01) {
				float a = TIME * 1.1 / pow(f, 1.5);
				vec3 q = vec3(cos(a) * p.x - sin(a) * p.z, p.y, sin(a) * p.x + cos(a) * p.z);
				float streak = texture(fog, vec3(f * 0.9, p.y, 0.12 * atan(q.z, q.x))).r * 0.65 + texture(fog, q * 0.45).r * 0.5;
				// Gas that comes toward the eye is brighter than gas that leaves it.
				float to = dot(normalize(vec3(-p.z, 0.0, p.x)), -normalize(v));
				vec3 tone = mix(hot * 1.8, cool, smoothstep(0.0, 0.5, t + 0.3 * (0.5 - streak)));
				float thick = body * smoothstep(0.0, 0.06, t) * pow(1.0 - t, 1.1) * (0.15 + 4.0 * streak * streak * streak);
				sum += through * tone * thick * step_ * 7.0 * pow(1.0 + 0.42 * to, 3.0) * fire;
				through *= exp(-thick * step_ * 2.6);
			}
		}
	}
	// Light that all but fell in goes round and round, and makes a thin bright ring.
	if (!gone) sum += hot * exp(-pow((least - RS * 1.5) / 0.05, 2.0)) * (1.6 - 0.5 * fire) * through;
	sum *= power;
	ALBEDO = sum / (1.0 + 0.3 * max(sum.r, max(sum.g, sum.b)));
	ALPHA = gone ? 1.0 : 1.0 - through;
}
