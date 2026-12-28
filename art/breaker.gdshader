shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A wave breaking on rock: it wells up, bursts, hangs as spray and slides back.
// The beat matches the surge in water.gdshader, so foam and spray arrive together.
uniform float night;
uniform float storm;
uniform float reveal=0.;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
varying float seed;
varying float age;
varying float back;
varying float far;
varying float grand;
void vertex(){
	seed=INSTANCE_CUSTOM.r;back=INSTANCE_CUSTOM.g;grand=INSTANCE_CUSTOM.b;
	// Every other beat the rock is left alone.
	age=min(1.,2.*fract(.5*(TIME*(.13+.05*seed)*mix(1.,.5,grand)+seed*7.)));
	// A great swell takes longer to climb the wall and hangs there before it falls.
	float rise=smoothstep(0.,mix(.13,.24,grand),age)*(1.-smoothstep(mix(.2,.34,grand),mix(.62,.8,grand),age));
	float lift=(.18+.82*rise)*(.55+.6*fract(seed*37.)+.5*storm);
	VERTEX.y*=lift;
	// The sheet curls off the rock as it falls.
	VERTEX.z+=VERTEX.y*(.05+.16*age);
	far=length((MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz);
}
void fragment(){
	vec2 q=UV;q.y=1.-q.y;
	float fall=age*.5;
	float a=texture(ripples,vec2(q.x*.7+seed*5.,q.y*.45-fall)).r;
	float b=texture(ripples,vec2(q.x*2.6-seed*3.,q.y*1.5-fall*2.2)).r;
	float c=texture(ripples,vec2(q.x*7.,q.y*5.-fall*4.)).r;
	float body=a*.45+b*.35+c*.25;
	float side=smoothstep(0.,.35,q.x)*smoothstep(1.,.65,q.x);
	// Ragged fingers: solid white water low down, droplets at the top.
	float crown=q.y+.35*(1.-side)-.25*(a-.5);
	float dens=smoothstep(.2+.75*crown,.55+.55*crown,body+.42-.1*back);
	float life=smoothstep(0.,.06,age)*(1.-smoothstep(.35,.8,age));
	ALBEDO=mix(vec3(.80,.89,.92),vec3(1.),smoothstep(.3,.8,body))*mix(1.,.22,night);
	ALPHA=clamp(dens*side*life*.78,0.,1.)*(1.-smoothstep(5.,11.,far))*smoothstep(.0,.05,q.y+.03);
}
