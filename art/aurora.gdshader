shader_type spatial;
render_mode blend_add, cull_disabled, unshaded, depth_draw_never;
uniform float night;
uniform float boost=0.;
// Longitudes whose lights have been discovered: southern sky in the first row, northern in the second.
uniform sampler2D found:filter_linear,repeat_enable,hint_default_black;
varying float pole;
void vertex(){
	pole=step(0.,VERTEX.y);
	VERTEX+=NORMAL*(.092*sin(UV.x*119.38052+TIME*.61)+.046*sin(UV.x*251.3274-TIME*.8))*(.28+UV.y);
}
void fragment(){
	float a=UV.x*6.2831853;
	float u=a+.021*sin(18.*a+TIME*.57)+.004*sin(39.*a-TIME*.3);
	float h=UV.y+.043*sin(a*23.+TIME*.52);
	float arc=.72+.28*sin(u*13.+TIME*.63);
	float rays=.67+.18*sin(213.*u+TIME*1.24)+.12*sin(361.*u-TIME*1.8)+.03*sin(582.*u);
	float veil=smoothstep(.015,.135,h)*(1.-smoothstep(.13,.94,h));
	vec3 c=mix(vec3(.045,.99,.58),vec3(.10,.58,.82),smoothstep(.12,.51,h));
	ALBEDO=mix(c,vec3(.6,.25,.95),smoothstep(.43,.82,h));
	ALPHA=texture(found,vec2(UV.x,.25+.5*step(.5,pole))).r*veil*rays*arc*(.105+.78*max(night,boost));
}
