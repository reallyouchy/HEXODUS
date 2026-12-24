shader_type spatial;
// Sculpted museum pieces. The colour of each vertex also says, in its alpha, how the surface shines.
render_mode cull_disabled;
uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable, hint_default_white;
// 1: a picture on the front, 2: on the front and the back, 3: the whole skin of the front, colour and shine.
uniform int way = 0;
varying vec3 spot;
varying float look;
float hash(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float grain(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { spot = VERTEX; look = NORMAL.z; }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	float shine = COLOR.a;
	if (way > 0) {
		vec4 t = texture(face, UV);
		float on = smoothstep(0.12, 0.3, way == 2 ? abs(look) : look);
		c = way == 3 ? mix(c, t.rgb, on) : c * mix(vec3(way == 2 ? 0.2 : 1.0), t.rgb, on);
		if (way == 3) shine = mix(shine, (t.a - 0.3) / 0.7, on);
	}
	float g = grain(spot * 38.0) * 0.6 + grain(spot * 95.0) * 0.4;
	float gold = smoothstep(0.75, 1.0, shine);
	ALBEDO = min(c * (0.86 + 0.28 * g) * mix(vec3(1.0), vec3(1.75, 1.75, 1.5), gold), vec3(1.0));
	METALLIC = smoothstep(0.55, 0.75, shine) * mix(0.72, 0.58, gold);
	ROUGHNESS = clamp(mix(0.92, 0.2, smoothstep(0.0, 0.45, shine)) + smoothstep(0.5, 0.75, shine) * mix(0.3, 0.14, gold) + 0.16 * (g - 0.5), 0.08, 1.0);
	SPECULAR = 0.5;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
