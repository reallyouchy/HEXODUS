shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// How far a unit can go this turn: a low, thin veil of light rises along the outside of the area.
// UV.x runs along each tile edge, UV.y up the curtain.
uniform vec4 tint : source_color=vec4(.12,.6,.58,1.);
uniform float born=0.;
uniform float ghost=1.;
// 1 for the veil over a border: it only stands there, fainter still, and fades where unknown country begins.
uniform float still=0.;
uniform float reach=0.;
varying float facing;
varying float away;
void vertex(){
	away=length(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
	// Nothing shows from behind the curve of the planet.
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(CAMERA_POSITION_WORLD-at));
	// Drawn a little before the land, along the line of sight, so that turf, rocks and trees never break it.
	VERTEX+=transpose(mat3(MODEL_MATRIX))*normalize(CAMERA_POSITION_WORLD-at)*mix(1.,mix(.15,1.,COLOR.r),still)*min(reach,length(CAMERA_POSITION_WORLD-at)*.2);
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
	float foot=exp(-y*mix(9.,4.,smoothstep(4.,10.,away)));
	float shimmer=.9+.1*sin(UV.x*TAU+TIME*2.1);
	float veil=mix((foot*.95+fade*fade*.2+ring*fade*.12)*shimmer,fade*fade*.17,still);
	// Never brighter than the paint of the world, so nothing blooms.
	ALBEDO=mix(mix(vec3(dot(tint.rgb,vec3(.3,.59,.11))),tint.rgb,.85)*.95,vec3(1.,.97,.88),foot*.12*(1.-still));
	ALPHA=clamp(veil,0.,1.)*step(y,1.)*ghost*COLOR.a*smoothstep(0.,.12,facing);
}
