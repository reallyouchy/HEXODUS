shader_type spatial;
render_mode unshaded, shadows_disabled;
// The loose ice in a planet's rings, lit by the star and dark where the planet's shadow falls.
uniform vec3 middle = vec3(0.0);
uniform float radius = 1.0;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; }
void fragment() {
	vec3 l = normalize(-middle);
	vec3 o = wp - middle;
	float along = dot(o, l);
	float dark = along < 0.0 ? 1.0 - smoothstep(radius * 0.93, radius * 1.04, length(o - l * along)) : 0.0;
	ALBEDO = COLOR.rgb * (0.07 + 0.95 * max(0.0, dot(normalize(wn), l)) * (1.0 - dark)) * (1.0 - 0.7 * dark);
}
