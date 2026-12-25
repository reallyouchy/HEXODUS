shader_type spatial;
render_mode unshaded, cull_front, blend_add, depth_draw_never;
// Atmospheric limb: Rayleigh blue on the day side, a thin amber band along the
// terminator, and a faint cold glow on the night side.
uniform vec3 sun_world=vec3(.6,.4,.7);
uniform float fade=1.;
uniform vec3 air=vec3(.3,.58,.92);
uniform vec3 dusk_tone=vec3(1.,.55,.26);
varying vec3 wn;
void vertex(){wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);}
void fragment(){
	float facing=abs(dot(NORMAL,VIEW));
	float lit=dot(normalize(wn),normalize(sun_world));
	float day=smoothstep(-.28,.35,lit);
	float dusk=exp(-pow((lit+.04)/.2,2.));
	vec3 col=mix(air*.21,air,day);
	col=mix(col,dusk_tone,dusk*.62);
	float band=pow(smoothstep(.0,.38,facing),2.);
	ALBEDO=col;
	ALPHA=band*(.16+.5*day+.25*dusk)*fade;
}
