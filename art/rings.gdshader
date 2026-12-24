shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Rings lit by the star, with the shadow of their world lying across them.
uniform sampler2D map : source_color, filter_linear_mipmap;
uniform vec3 middle = vec3(0.0);
uniform float radius = 1.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 c = texture(map, vec2(UV.x, 0.5));
	vec3 l = normalize(-middle);
	vec3 o = wp - middle;
	float along = dot(o, l);
	float off = length(o - l * along);
	float dark = along < 0.0 ? 1.0 - smoothstep(radius * 0.93, radius * 1.04, off) : 0.0;
	ALBEDO = c.rgb * (1.0 - 0.94 * dark) * 1.05;
	ALPHA = c.a * 0.94;
}
