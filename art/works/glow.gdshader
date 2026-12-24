shader_type spatial;
// The gallery wall behind a piece: plain grey plaster, washed by coloured lamps. Gold for relics, teal for artifacts, purple for great works.
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 hue : source_color = vec3(0.9, 0.65, 0.2);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float grain(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
// One lamp grazing the wall: a cone from its place toward where it points.
float lamp(vec2 p, vec2 at, vec2 to, float wide) {
	vec2 d = normalize(to - at), q = p - at;
	float along = dot(q, d), off = dot(q, vec2(-d.y, d.x)) / (0.07 + max(along, 0.0) * wide);
	return exp(-off * off * 1.6) * smoothstep(-0.02, 0.12, along) * exp(-max(along, 0.0) * 1.1);
}
void fragment() {
	vec2 p = (UV - vec2(0.5)) * vec2(1.78, 1.0);
	float plaster = 0.92 + 0.1 * grain(p * 7.0) + 0.06 * grain(p * 40.0);
	float room = 0.62 * exp(-dot(p, p) * 2.6) + 0.2;
	float sway = 0.01 * sin(TIME * 0.2);
	float wash = lamp(p, vec2(-0.34, 0.24), vec2(-0.2 + sway, -0.4), 0.13) + lamp(p, vec2(0.34, 0.24), vec2(0.2 - sway, -0.4), 0.13) + 0.32 * exp(-dot(p - vec2(0.0, 0.05), p - vec2(0.0, 0.05)) * 55.0);
	ALBEDO = vec3(0.3, 0.3, 0.305) * plaster * (vec3(room) * 1.15 + hue * wash * 2.6) + (hash(FRAGCOORD.xy) - 0.5) * 0.008;
}
