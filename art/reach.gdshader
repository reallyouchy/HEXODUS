shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// How far a unit can go this turn: a low curtain of light rises along the outside of the area.
// UV.x runs along each tile edge, UV.y up the curtain.
uniform vec4 tint : source_color=vec4(.1,.84,.82,1.);
uniform float born=0.;
uniform float ghost=1.;
uniform float glow=0.;
uniform float reach=0.;
varying float facing;
varying float away;
void vertex(){
	away=length(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
	// Nothing shows from behind the curve of the planet.
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(CAMERA_POSITION_WORLD-at));
	// Drawn a little before the land, along the line of sight, so that turf, rocks and trees never break it.
	VERTEX+=transpose(mat3(MODEL_MATRIX))*normalize(CAMERA_POSITION_WORLD-at)*min(reach,length(CAMERA_POSITION_WORLD-at)*.2);
}
void fragment(){
	float open=clamp(born,0.,1.);
	open=1.-pow(1.-open,3.);
	float y=UV.y/max(open,.02);
	float fade=max(0.,1.-y);
	// Rings of light climb the curtain one after another.
	float climb=fract(y*1.1-TIME*.42);
	float ring=smoothstep(.72,.95,climb)*(1.-smoothstep(.95,1.,climb));
	// From far off the bright foot is thicker, or it would break up into dots.
	float foot=exp(-y*mix(14.,5.,smoothstep(4.,10.,away)));
	float shimmer=.9+.1*sin(UV.x*TAU+TIME*2.1);
	//STILL
	if(glow>.5){ring=0.;float beat=.82+.18*sin(TIME*2.6);foot=min(1.,foot*1.25+exp(-y*7.)*.5)*beat;fade*=1.15*beat;}
	ALBEDO=mix(tint.rgb,vec3(1.),clamp(foot*.4+ring*.15,0.,1.))*(1.+glow*.9);
	ALPHA=clamp((foot*.95+fade*fade*.3+ring*fade*.42)*shimmer,0.,1.)*step(y,1.)*ghost*smoothstep(0.,.12,facing);
}
