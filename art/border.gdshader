shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The border of a people, laid on the ground along one smooth line: a single thin stroke of even width, then a soft
// tint that fades inland. COLOR.a fades it out where unknown country begins, COLOR.r is 0 close to the clouds there.
// NORMAL points inland; UV.y is 0 on the line, .5 at the foot of the stroke and 1 where the tint ends.
uniform vec4 tint : source_color=vec4(.1,.84,.82,1.);
uniform float ghost=1.;
uniform float reach=.05;
uniform float core=.02;
varying float facing;
void vertex(){
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 look=CAMERA_POSITION_WORLD-at;
	float away=length(look);
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(look));
	// From far off the band widens, so that it never thins out. It is then drawn a little before the land.
	// Where the ground is seen at a slant the band is made wider by as much as the slant narrows it.
	float slant=dot(mat3(MODEL_MATRIX)*NORMAL,normalize(look));
	float full=min(1./sqrt(max(.05,1.-slant*slant)),2.2);
	VERTEX+=NORMAL*step(.25,UV.y)*(.034*smoothstep(5.,14.,away)*full+core*(full-1.));
	// Along the line of sight, so nothing moves on the screen.
	// The planet itself is turned, so the way to the eye is turned back into its own frame.
	VERTEX+=transpose(mat3(MODEL_MATRIX))*normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz)*mix(.15,1.,COLOR.r)*min(reach,away*.2);
}
void fragment(){
	float soft=clamp(fwidth(UV.y),.03,.2);
	float mid=1.-smoothstep(.48-soft,.48+soft,UV.y);
	float wash=pow(1.-smoothstep(.4,1.,UV.y),1.6);
	// Paint rather than light: a little less pure than the colour of the people, and never bright enough to glow.
	vec3 paint=mix(vec3(dot(tint.rgb,vec3(.3,.59,.11))),tint.rgb,.95)*.68;
	ALBEDO=paint;
	ALPHA=max(mid*.92,wash*.34)*ghost*COLOR.a*smoothstep(0.,.12,facing);
}
