shader_type spatial;
// Lashes and brows: many fine hairs, blended rather than cut, so they never turn to scratches at a distance.
render_mode cull_disabled, blend_mix, depth_draw_never, specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float full=.9;
varying vec3 paint;
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec4 t=texture(tex,UV);
	ALBEDO=paint*(.62+.5*dot(t.rgb,vec3(.3,.6,.1)));
	ROUGHNESS=1.;
	ALPHA=smoothstep(.06,.85,t.a)*full;
	EMISSION=ALBEDO*.1;
}
void light(){DIFFUSE_LIGHT+=clamp((dot(NORMAL,LIGHT)+.8)/1.8,0.,1.)*ATTENUATION*LIGHT_COLOR/PI;}
