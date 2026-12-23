shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A route drawn as light: UV.x runs across the ribbon, UV.y along it, UV2.x is what is left before the tip.
// Lengths are in half widths.
uniform vec4 tint : source_color=vec4(1.,.8,.2,1.);
void fragment(){
	float x=abs(UV.x*2.-1.);
	float head=4.2;
	float edge=UV2.x<head?UV2.x/head*.86:.36;
	float d=edge-x;
	float core=smoothstep(-.03,.1,d);
	float halo=exp(-max(-d,0.)*5.5)*(1.-smoothstep(.72,1.,x));
	// Chevrons of light travel towards the tip.
	float c=fract((UV.y+(UV2.x<head?0.:-x*2.2))*.17-TIME*.55);
	float band=smoothstep(0.,.55,c)*(1.-smoothstep(.72,1.,c));
	float pulse=.82+.18*sin(TIME*2.6-UV.y*.12);
	float rim=smoothstep(.16,.02,d)*core;
	float tail=smoothstep(0.,3.5,UV.y);
	ALBEDO=mix(tint.rgb,vec3(1.),band*.6*core+rim*.18);
	ALPHA=clamp((core*(.26+.58*band+.22*rim)+halo*.24)*pulse*tail*tint.a,0.,1.);
}
