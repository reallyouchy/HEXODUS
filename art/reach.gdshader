shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// How far a unit can go this turn: a low curtain of light rises from the outer edge, and thin lines mark the
// tiles inside. UV.x runs along the edge, UV.y up the curtain. COLOR.r is 1 on the curtain and 0 on the lines.
uniform vec4 tint : source_color=vec4(.1,.84,.82,1.);
uniform float born=0.;
void fragment(){
	float y=UV.y;
	float open=clamp(born,0.,1.);
	open=1.-pow(1.-open,3.);
	if(COLOR.r<.5){
		float line=1.-smoothstep(.25,1.,abs(y*2.-1.));
		ALBEDO=tint.rgb;
		ALPHA=line*.42*open;
	}else{
		y/=max(open,.02);
		float fade=max(0.,1.-y);
		// Rings of light climb the curtain one after another.
		float climb=fract(y*1.1-TIME*.42);
		float ring=smoothstep(.72,.95,climb)*(1.-smoothstep(.95,1.,climb));
		float foot=exp(-y*17.);
		float shimmer=.86+.14*sin(UV.x*9.+TIME*2.1);
		ALBEDO=mix(tint.rgb,vec3(1.),clamp(foot*.4+ring*.15,0.,1.));
		ALPHA=clamp((foot*.95+fade*fade*.3+ring*fade*.42)*shimmer,0.,1.)*step(y,1.);
	}
}
