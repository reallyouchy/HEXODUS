shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The border of a people, laid on the ground along one smooth line: a bright core of even width, then a wash that
// fades inland. NORMAL points inland; UV.y is 0 on the line, .5 at the foot of the core and 1 where the wash ends.
uniform vec4 tint : source_color=vec4(.1,.84,.82,1.);
uniform float born=1.;
uniform float ghost=1.;
varying float facing;
void vertex(){
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 look=CAMERA_POSITION_WORLD-at;
	float away=length(look);
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(look));
	// From far off the band widens, so that it never thins out. It leans a little toward the eye, clear of the turf.
	VERTEX+=NORMAL*step(.25,UV.y)*.06*smoothstep(6.,18.,away);
	VERTEX+=normalize(look)*min(.05,away*.007);
}
void fragment(){
	float core=1.-smoothstep(.36,.56,UV.y);
	float wash=pow(1.-smoothstep(.0,1.,UV.y),1.4);
	ALBEDO=mix(tint.rgb,vec3(1.),.2*core)*1.12;
	ALPHA=clamp(max(core*.95,wash*.4),0.,1.)*born*ghost*smoothstep(0.,.12,facing);
}
