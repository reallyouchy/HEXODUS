shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Light and gas round strange suns, on solid shapes. `form`: 1 a beam or jet, 3 waves running outward through a sheet that
// rises and falls with them, 5 a stream of gas, 6 a loop of fire or a line of force. Gas with depth is in nebula.gdshader.
uniform int form = 1;
uniform vec3 hot : source_color = vec3(1.0, 0.92, 0.78);
uniform vec3 cool : source_color = vec3(1.0, 0.42, 0.14);
uniform float power = 1.0;
uniform float seed = 0.0;
varying vec3 at;
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float a = 0.5, s = 0.0; for (int k = 0; k < 5; k++) { s += a * vn(p); p = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6)) * p + 11.3; a *= 0.5; } return s; }
void vertex() {
	at = VERTEX;
	if (form == 3) {
		float a = atan(VERTEX.z, VERTEX.x);
		VERTEX.y += sin(UV.x * 46.0 - TIME * 2.4 + 2.0 * a) * 0.16 * pow(1.0 - UV.x, 1.3);
	}
}
void fragment() {
	vec3 col = vec3(0.0);
	if (form == 1) {
		float along = UV.y;
		float side = abs(dot(NORMAL, VIEW));
		float knots = 0.55 + 0.9 * fbm(vec2(along * 7.0 - TIME * 0.5, seed)) ;
		col = mix(hot, cool, smoothstep(0.0, 0.6, along)) * pow(side, 1.7) * pow(1.0 - along, 1.6) * knots;
	} else if (form == 3) {
		float r = UV.x;
		float a = atan(at.z, at.x);
		float wave = 0.5 + 0.5 * sin(r * 46.0 - TIME * 2.4 + 2.0 * a);
		col = mix(hot, cool, r) * pow(wave, 5.0) * pow(1.0 - r, 1.5) * smoothstep(0.0, 0.1, r);
	} else if (form == 5) {
		float flow = fbm(vec2(UV.x * 5.0, UV.y * 6.0 - TIME * 0.7));
		col = mix(cool, hot, UV.y) * pow(abs(dot(NORMAL, VIEW)), 1.3) * (0.3 + 1.4 * flow);
	} else {
		float side = abs(dot(NORMAL, VIEW));
		col = mix(cool, hot, side) * pow(side, 1.4) * (0.4 + 0.9 * fbm(vec2(UV.y * 9.0 - TIME * 0.4, seed)));
	}
	ALBEDO = col * power;
}
