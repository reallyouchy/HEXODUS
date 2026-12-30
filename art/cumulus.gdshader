shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Soft heads of vapour that round off the edge of the unexplored land. Each is a card that faces the camera and
// stands on the border between a hidden cell and a known one; it forms and fades with the cloud on those two.
// INSTANCE_CUSTOM: hidden cell, known cell (both modulo 2048), the rest of both, kind (0 low, 1 high, 2 more
// with known land all round) + variety. The third axis of its frame points to the known land.
uniform float night;
uniform vec3 vapor_tone=vec3(1.);
uniform float moonlit=0.;
uniform float golden;
uniform float reveal=0.;
uniform vec3 sun_dir=vec3(.6,.4,.7);
uniform sampler2D veil : filter_nearest, hint_default_white;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying vec2 uv;
varying vec3 across;
varying vec3 upward;
varying vec3 toward;
varying float seed;
varying float level;
varying float life;
varying float height;
float lies(int i){return texelFetch(veil,ivec2(i%64,i/64),0).r;}
void vertex(){
	int more=int(INSTANCE_CUSTOM.b+.5);
	float hidden=lies(int(INSTANCE_CUSTOM.r+.5)+2048*(more%16));
	float known=lies(int(INSTANCE_CUSTOM.g+.5)+2048*(more/16));
	level=floor(INSTANCE_CUSTOM.a);
	bool narrow=level>1.5;
	if(narrow)level-=2.;
	seed=fract(INSTANCE_CUSTOM.a);
	life=smoothstep(.05,.95,hidden*(1.-known))*(1.-step(.5,reveal));
	uv=VERTEX.xy*2.;
	vec3 at=MODEL_MATRIX[3].xyz;
	vec3 up=normalize(at);
	float size=length(MODEL_MATRIX[0].xyz);
	at+=up*size*.02*sin(TIME*.3+seed*20.);
	toward=normalize(CAMERA_POSITION_WORLD-at);
	// Seen from behind, over the cloud toward the known land, a head keeps small, low and back, so that it hides
	// none of the country it borders on. Seen from the known land it stands at its full size.
	vec3 outward=normalize(MODEL_MATRIX[2].xyz);
	float behind=narrow?1.:smoothstep(-.15,.45,-dot(outward,toward));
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
	float off=distance(CAMERA_POSITION_WORLD,at);
	w=mix(w,CAMERA_POSITION_WORLD,min(size*1.5/off,.5));
	if(life<.01)w=vec3(0.);
	// Close to the eye they give way.
	life*=smoothstep(.6,1.7,distance(CAMERA_POSITION_WORLD,at));
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;
}
void fragment(){
	float d=dot(uv,uv);
	if(d>1.)discard;
	vec2 q=uv*.17+vec2(seed*5.,seed*9.);
	float a=texture(vapor,q+vec2(TIME*.0012,0.)).r;
	float b=texture(vapor,q*2.7-vec2(0.,TIME*.0016)).r;
	float c=texture(vapor,q*6.9).r;
	float f=a*.5+b*.32+c*.18;
	float dens=smoothstep(.05,.85,(1.-sqrt(d))*1.3+(f-.5)*1.15);
	// Seen from the side its foot thins out into the ground.
	dens*=smoothstep(-.22,.06,height+(f-.5)*.12);
	vec3 ball=across*uv.x+upward*uv.y+toward*sqrt(max(0.,1.-d));
	vec3 n=normalize(ball+(across*(b-.5)+upward*(c+a-1.))*.8);
	float lit=smoothstep(-.35,1.05,dot(n,sun_dir)+(f-.5)*1.7);
	float high=smoothstep(-.9,.7,uv.y+level*.5);
	vec3 shade=mix(vec3(.55,.64,.77),vec3(.60,.50,.62),golden);
	vec3 light=mix(vec3(.985,.975,.95),vec3(1.,.79,.58),golden);
	vec3 col=mix(shade,light,clamp(lit*(.46+.5*high)+.05+(1.-dens)*.2,0.,1.))*vapor_tone;
	ALBEDO=mix(col,col*mix(vec3(.10,.13,.23),vec3(.27,.33,.50),moonlit),night);
	ALPHA=dens*life*mix(.62,.8,level);
}
