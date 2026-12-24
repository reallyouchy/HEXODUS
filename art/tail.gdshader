shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 tint : source_color = vec3(0.6, 0.8, 1.0);
uniform float power = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float across = abs(UV.x - 0.5) * 2.0;
	float along = UV.y;
	float wide = 0.12 + 0.88 * along;
	float s = 0.6 + 0.8 * n2(vec2(UV.x * 22.0 / wide, along * 4.0 - TIME * 0.35));
	ALBEDO = tint * s * exp(-pow(across / wide, 2.0) * 5.0) * pow(1.0 - along, 1.7) * smoothstep(0.0, 0.03, along) * power;
}
