shader_type spatial;
render_mode unshaded, shadows_disabled;
// A world lit by the star at the middle of the system: relief from a normal map, a soft terminator,
// air that glows along the lit limb, glint on water, drifting cloud and city lights on the night side.
uniform sampler2D map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bump : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D cloud : hint_default_black, repeat_enable, filter_linear_mipmap;
uniform sampler2D lamps : hint_default_black, repeat_enable, filter_linear;
uniform float relief = 0.0;
// The land itself: how high it stands, and how far that lifts it, as a share of the radius.
uniform sampler2D high : hint_default_black, repeat_enable, filter_linear;
uniform float lift = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float sea = 0.0;
uniform float cloudy = 0.0;
uniform vec4 air : source_color = vec4(0.5, 0.7, 1.0, 0.0);
uniform float ring_in = 0.0;
uniform float ring_out = 0.0;
uniform vec3 pole = vec3(0.0, 1.0, 0.0);
uniform vec3 middle = vec3(0.0);
uniform vec3 sunny : source_color = vec3(1.0);
// The home world is painted from its tiles. This much noise frays their edges into coasts and woods.
uniform float fray = 0.0;
// The picture a dead world wore before its land was painted: its craters and stains stay as the grain of the new one.
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float grainy = 0.0;
float h31(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h31(i), h31(i + vec3(1, 0, 0)), f.x), mix(h31(i + vec3(0, 1, 0)), h31(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h31(i + vec3(0, 0, 1)), h31(i + vec3(1, 0, 1)), f.x), mix(h31(i + vec3(0, 1, 1)), h31(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float rough(vec3 p) { return n3(p) * 0.5 + n3(p * 2.1 + 5.0) * 0.27 + n3(p * 4.3 + 9.0) * 0.15 + n3(p * 9.1 + 3.0) * 0.08 - 0.5; }
varying vec3 ball;
varying vec3 wp;
varying vec3 wn;
varying vec3 wt;
void vertex() {
	if (lift > 0.0) VERTEX *= 1.0 + (textureLod(high, UV, 0.0).r - 0.35) * lift;
	ball = NORMAL;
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
	float shade = 1.0;
	if (lift > 0.0) {
		// Slopes catch the light or turn from it, and mountains throw long shadows near the edge of night.
		vec2 e = vec2(1.6 / 512.0, 1.6 / 256.0);
		float here = texture(high, UV).r;
		vec2 g = vec2(texture(high, UV + vec2(e.x, 0.0)).r - texture(high, UV - vec2(e.x, 0.0)).r, texture(high, UV - vec2(0.0, e.y)).r - texture(high, UV + vec2(0.0, e.y)).r);
		nb = normalize(nb - (t * g.x + b * g.y) * lift * 22.0);
		vec2 way = vec2(dot(l, t), dot(l, b) * -2.0);
		float rise = max(dot(n, l), 0.02);
		for (int k = 1; k <= 5; k++) {
			float d = float(k) * 0.0032;
			shade = min(shade, 1.0 - smoothstep(0.0, 0.05, texture(high, UV + way * d).r - here - d * 6.28 * rise / lift));
		}
		shade = mix(0.35, 1.0, shade);
	}
	vec4 c;
	if (fray > 0.0) {
		vec3 q = normalize(ball) * 11.0;
		float thin = max(0.25, sqrt(1.0 - pow(normalize(ball).y, 2.0)));
		vec2 off = vec2(rough(q) / thin, rough(q + 31.0) * 2.0) * fray;
		// Two soft looks at the map, the second pulled back to where the colour changes, give an edge that is neither blurred nor stepped.
		vec4 soft = texture(map, UV + off, 2.2);
		vec4 near = texture(map, UV + off * 1.25, 0.8);
		// From close by the picture is smaller than the screen. A few looks around each point keep its dots from showing.
		vec2 dot_ = 1.0 / vec2(textureSize(map, 0));
		float big = smoothstep(1.2, 0.4, max(length(dFdx(UV) / dot_), length(dFdy(UV) / dot_)));
		if (big > 0.0) {
			vec2 far = UV + off * 1.12 + (vec2(rough(q * 6.0) / thin, rough(q * 6.0 + 17.0) * 2.0)) * fray * 0.3;
			vec4 sum = textureLod(map, far, 0.0) * 0.2;
			for (int k = 0; k < 8; k++) { float a = float(k) * 0.7854; sum += textureLod(map, far + vec2(cos(a), sin(a)) * dot_ * (k % 2 == 0 ? 1.0 : 1.7), 0.0) * 0.1; }
			soft = mix(soft, sum, big);
			near = mix(near, sum, big);
		}
		c = mix(soft, near, 0.45);
		c.a = smoothstep(0.35, 0.65, c.a);
		c.rgb *= 0.86 + 0.5 * (rough(q * 3.1) + 0.5) * c.a + 0.14 * (1.0 - c.a);
	} else c = texture(map, UV);
	if (grainy > 0.0) {
		const vec3 eye = vec3(0.3, 0.59, 0.11);
		c.rgb *= mix(1.0, clamp(dot(texture(grain, UV).rgb, eye) / max(dot(textureLod(grain, UV, 6.0).rgb, eye), 0.02), 0.45, 1.8), grainy);
	}
	c.rgb *= tint;
	float raw = dot(n, l);
	float day = smoothstep(-0.06 - air.a * 0.12, 0.22, raw);
	float lit = max(dot(nb, l), 0.0) * day * shade;
	float cl = cloudy > 0.0 ? texture(cloud, UV + vec2(TIME * 0.0012, 0.0)).r * cloudy : 0.0;
	vec3 col = mix(c.rgb, vec3(1.0), cl * 0.92) * (sunny * lit * 1.32 + 0.012);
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
