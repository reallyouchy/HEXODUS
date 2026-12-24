shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// An orbit, bright just behind the world that travels it.
uniform vec4 tint : source_color = vec4(0.55, 0.72, 1.0, 0.5);
uniform float at = 0.0;
void fragment() { float back = fract(at - UV.x); ALBEDO = tint.rgb * tint.a * (0.13 + 0.87 * pow(1.0 - back, 5.0)); }
