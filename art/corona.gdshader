shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Light spilling around the star, with streamers that shift very slowly.
uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.5);
uniform float disc = 0.2;
float h(float n) { return fract(sin(n) * 43758.5453); }
float n1(float x) { float i = floor(x); float f = fract(x); return mix(h(i), h(i + 1.0), f * f * (3.0 - 2.0 * f)); }
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2] * length(MODEL_MATRIX[2]), MODEL_MATRIX[3]); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) + PI;
	float s = 0.0;
	for (int k = 1; k <= 3; k++) { float m = float(k) * 9.0; s += abs(n1(mod(a / TAU * m + TIME * 0.02 * float(k), m) + float(k) * 31.0) - 0.5) / float(k); }
	float out_ = max(r - disc * 0.96, 0.0) / (1.0 - disc);
	float g = exp(-out_ * (6.0 + 4.5 * s)) * smoothstep(1.0, 0.55, r);
	float halo = exp(-out_ * 26.0);
	ALBEDO = (tint * g * 0.85 + vec3(1.0, 0.95, 0.85) * halo * 0.9) * smoothstep(disc * 0.8, disc, r);
}
