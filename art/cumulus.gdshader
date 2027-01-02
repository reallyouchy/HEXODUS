shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The heads of the cloud over unexplored land: the same soft balls of vapour, in the same light, as the clouds of the sky
// (clouds.gdshader), heaped side by side. Each is a card that faces the camera. Those of the edge stand on the border
// between a hidden cell and a known one, and form and fade with the cloud on those two. All others stand between two
// cells that are both hidden, and go when either becomes known, so that none ever covers land that is known.
// INSTANCE_CUSTOM: hidden cell, the other cell (both modulo 2048), the rest of both, kind (0 low, 1 high, 2 more
// with known land all round, 4 more between hidden cells) + variety. The third axis of its frame points to the known land.
#include "res://art/vapour.gdshaderinc"
uniform float night;
uniform vec3 vapor_tone=vec3(1.);
uniform float moonlit=0.;
uniform float golden;
uniform float glory=0.;
uniform float reveal=0.;
uniform vec3 sun_dir=vec3(.6,.4,.7);
uniform sampler2D veil : filter_nearest, hint_default_white;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying vec3 across;
varying vec3 upward;
varying vec3 toward;
varying vec3 crown;
varying vec2 uv;
varying float seed;
varying float level;
varying float life;
varying float height;
varying float off;
float lies(int i){return texelFetch(veil,ivec2(i%64,i/64),0).r;}
void vertex(){
	int more=int(INSTANCE_CUSTOM.b+.5);
	float hidden=lies(int(INSTANCE_CUSTOM.r+.5)+2048*(more%16));
	float known=lies(int(INSTANCE_CUSTOM.g+.5)+2048*(more/16));
	level=floor(INSTANCE_CUSTOM.a);
	bool inner=level>3.5;
	if(inner)level-=4.;
	bool narrow=level>1.5;
	if(narrow)level-=2.;
	seed=fract(INSTANCE_CUSTOM.a);
	life=smoothstep(.05,.95,hidden*(inner?known:1.-known))*(1.-step(.5,reveal));
	uv=VERTEX.xy*2.;
	vec3 at=MODEL_MATRIX[3].xyz;
	vec3 up=normalize(at);
	float size=length(MODEL_MATRIX[0].xyz);
	at+=up*size*.02*sin(TIME*.3+seed*20.);
	toward=normalize(CAMERA_POSITION_WORLD-at);
	// Seen from behind, over the cloud toward the known land, a head keeps small, low and back, so that it hides
	// none of the country it borders on. Seen from the known land it stands at its full size.
	vec3 outward=normalize(MODEL_MATRIX[2].xyz);
	float behind=inner?0.:narrow?1.:smoothstep(-.15,.45,-dot(outward,toward));
	if(!narrow)at-=outward*size*.75*behind;
	at-=up*max(0.,length(at)-10.06)*.6*behind;
	size*=1.-(narrow?.22:.42)*behind;
	toward=normalize(CAMERA_POSITION_WORLD-at);
	across=normalize(cross(up,toward)+vec3(1e-4,0.,0.));
	upward=cross(toward,across);
	// Flatter from the side than from above.
	vec3 w=at+(across*uv.x+upward*uv.y*mix(.72,1.,abs(dot(up,toward))))*size*(.8+.2*life);
	height=length(w)-10.;
	// Drawn a little nearer to the eye than it stands, at the same size on screen, so that the deck it rests on
	// never cuts it along a line.
	off=distance(CAMERA_POSITION_WORLD,at);
	w=mix(w,CAMERA_POSITION_WORLD,min(size*1.5/off,.5));
	crown=up;
	if(life<.01)w=vec3(0.);
	// Close to the eye they give way.
	life*=smoothstep(.6,1.7,distance(CAMERA_POSITION_WORLD,at));
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;
}
void fragment(){
	float d=dot(uv,uv);
	if(d>1.)discard;
	vec4 f=vapour_folds(vapor,uv,seed);
	float dens=vapour_body(d,f.w);
	// Seen from the side its foot thins out into the ground.
	dens*=smoothstep(-.22,.06,height+(f.w-.5)*.12);
	vec3 ball=normalize(across*uv.x+upward*uv.y+toward*sqrt(max(0.,1.-d)));
	float lit=vapour_light(ball*.6+crown*.55,across,upward,f,sun_dir);
	float high=smoothstep(-.2,.7,level*.38+seed*.3+uv.y*.38-.12);
	vec3 col=vapour_tone_of(lit*(.34+.72*high)+.10+(1.-dens)*.14,0.,golden)*vapor_tone;
	col+=glory*mix(vec3(.06,.055,.04),vec3(.42,.21,.08),golden)*smoothstep(-.1,.9,dot(ball,normalize(sun_dir)))*(1.-dens*.7);
	ALBEDO=vapour_night(col,night,moonlit);
	ALPHA=dens*life*mix(.78,.92,level)*over_sea(CAMERA_POSITION_WORLD,(INV_VIEW_MATRIX*vec4(normalize(VERTEX),0.)).xyz,off);
}
