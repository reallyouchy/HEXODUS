shader_type spatial;
render_mode unshaded, shadows_disabled;
// A world lit by the star at the middle of the system: relief from a normal map, a soft terminator,
// air that glows along the lit limb, glint on water, drifting cloud and city lights on the night side.
uniform sampler2D map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bump : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D cloud : hint_default_black, repeat_enable, filter_linear_mipmap;
uniform sampler2D lamps : hint_default_black, repeat_enable, filter_linear;
uniform float relief = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float sea = 0.0;
uniform float cloudy = 0.0;
uniform vec4 air : source_color = vec4(0.5, 0.7, 1.0, 0.0);
uniform float ring_in = 0.0;
uniform float ring_out = 0.0;
uniform vec3 pole = vec3(0.0, 1.0, 0.0);
uniform vec3 middle = vec3(0.0);
varying vec3 wp;
varying vec3 wn;
varying vec3 wt;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wt = normalize((MODEL_MATRIX * vec4(cross(vec3(0.0, 1.0, 0.0), NORMAL + vec3(1e-4)), 0.0)).xyz);
}
void fragment() {
	vec3 n = normalize(wn);
	vec3 t = normalize(wt - n * dot(wt, n));
	vec3 b = cross(n, t);
	vec3 l = normalize(-wp);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 nb = n;
	if (relief > 0.0) {
		vec3 d = texture(bump, UV).xyz * 2.0 - 1.0;
		nb = normalize(n + (t * d.x + b * d.y) * relief);
	}
	vec4 c = texture(map, UV);
	c.rgb *= tint;
	float raw = dot(n, l);
	float day = smoothstep(-0.06 - air.a * 0.12, 0.22, raw);
	float lit = max(dot(nb, l), 0.0) * day;
	float cl = cloudy > 0.0 ? texture(cloud, UV + vec2(TIME * 0.0012, 0.0)).r * cloudy : 0.0;
	vec3 col = mix(c.rgb, vec3(1.0), cl * 0.92) * (lit * 1.32 + 0.012);
	if (sea > 0.0) {
		float glint = pow(max(dot(n, normalize(l + v)), 0.0), 90.0) * (1.0 - c.a) * (1.0 - cl);
		col += vec3(1.0, 0.92, 0.75) * glint * 1.2 * sea;
		col += texture(lamps, UV).rgb * (1.0 - day) * (1.0 - cl * 0.8) * 1.5;
	}
	if (ring_out > 0.0) {
		// The rings throw their shadow across the globe.
		float down = dot(middle - wp, pole) / min(-1e-4, -abs(dot(l, pole))) * (dot(l, pole) > 0.0 ? -1.0 : 1.0);
		if (down > 0.0) { float r = length(wp + l * down - middle); col *= 1.0 - 0.55 * smoothstep(ring_in, ring_in * 1.08, r) * (1.0 - smoothstep(ring_out * 0.97, ring_out, r)); }
	}
	float rim = pow(1.0 - max(dot(n, v), 0.0), 2.6);
	col += air.rgb * air.a * rim * smoothstep(-0.25, 0.5, raw) * 1.5;
	col = mix(col, col * vec3(1.15, 0.72, 0.5), air.a * (1.0 - smoothstep(0.0, 0.3, abs(raw))) * 0.5);
	ALBEDO = col;
}
