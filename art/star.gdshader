shader_type spatial;
render_mode unshaded, shadows_disabled;
// The face of the star: slow cells of light, darker towards the limb.
uniform sampler2D map : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.93, 0.8);
// Stars of another colour than ours take only light and dark from the picture, and their colour from the tint.
uniform float strange = 0.0;
void fragment() {
	vec3 a = texture(map, UV + vec2(TIME * 0.0016, 0.0)).rgb;
	vec3 b = texture(map, UV * vec2(2.0, 1.0) - vec2(TIME * 0.0027, 0.0)).rgb;
	float limb = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 c = mix(a, b, 0.35);
	vec3 edge = mix(vec3(1.0, 0.42, 0.12), tint * tint, strange);
	float cell = dot(c, vec3(0.5, 0.42, 0.08));
	vec3 deep = pow(tint, vec3(1.7));
	c = mix(c * tint, deep * (0.3 + 0.7 * cell) + deep * deep * 0.1, strange);
	ALBEDO = c * mix(edge, vec3(1.0), pow(limb, 0.55)) * (0.75 + 1.1 * limb);
}
