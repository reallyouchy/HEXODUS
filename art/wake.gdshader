shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled,specular_disabled;
// The water about a ship. INSTANCE_CUSTOM: how fast she goes (0 to 1), how many of her own lengths she has come,
// a number of her own, and half her beam in parts of her length. UV: across and back from the bow, in her lengths.
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying flat vec4 ship;
void vertex(){ship=INSTANCE_CUSTOM;VERTEX.y+=.004*sin(TIME*1.3+ship.b*20.+VERTEX.z*3.);}
void fragment(){
	float x=abs(UV.x),s=UV.y,run=ship.r,b=ship.a;
	float a=texture(vapor,vec2(UV.x*1.7+ship.b,s*.9-TIME*.05*(1.+run))).r,c=texture(vapor,vec2(UV.x*4.1-TIME*.03,s*2.6+ship.b+TIME*.04)).r;
	float lace=smoothstep(.34,.72,a*.5+c*.5);
	// The hull at the waterline: sharp at the bow, full amidships, drawn in astern.
	float inside=clamp(s,0.,1.),hull=b*pow(max(0.,sin(3.1416*pow(inside,.72)*.93)),.55);
	float off_=length(vec2(max(0.,x-hull),max(0.,max(-s,s-1.))));
	float collar=(1.-smoothstep(.0,.035+.04*run,off_))*(.16+.84*run);
	// Two arms run off the bow, each a crest with broken water behind it.
	float arm=b*.35+s*(.2+.06*run),wide=.022+.05*s;
	float crest=exp(-pow((x-arm)/wide,2.))*smoothstep(-.04,.1,s)*exp(-s*.75)*run;
	// Astern the water boils and slowly smooths over.
	float back=s-.93,track=b*(.75+.4*max(0.,back));
	float boil=smoothstep(.0,.12,back)*(1.-smoothstep(track*.55,track*1.25,x))*exp(-max(0.,back)*.95)*run;
	float end_=1.-smoothstep(.6,1.,(s-1.)/max(.05,min(2.6,ship.g)));
	float foam=collar*(.35+.65*lace)+(crest*(.45+.75*lace)+boil*(.3+.9*lace))*(s>1.?end_:1.);
	ALBEDO=mix(vec3(.62,.82,.86),vec3(.95,.98,.98),smoothstep(.2,.7,foam));
	ROUGHNESS=.9;
	ALPHA=clamp(foam,0.,.92);
}
