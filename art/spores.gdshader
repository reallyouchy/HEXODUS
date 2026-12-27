shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// What hangs in the air of a living world: spores, seeds on threads and small lights that wander over the ground.
// INSTANCE_CUSTOM: r = its own time, g = how large, b = which of the two colours, a = how high it may rise.
uniform vec3 tone : source_color=vec3(1.,.8,.4);
uniform vec3 tone2 : source_color=vec3(.5,1.,.9);
uniform float night;
uniform float size=.02;
varying float beat;
varying float mix_;
void vertex(){
	float s=INSTANCE_CUSTOM.r*6.283;
	vec3 at=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
	vec3 up=normalize(MODEL_MATRIX[1].xyz),ex=normalize(MODEL_MATRIX[0].xyz),ez=normalize(MODEL_MATRIX[2].xyz);
	float reach=INSTANCE_CUSTOM.a;
	at+=ex*sin(TIME*.23+s)*reach*1.6+ez*cos(TIME*.19+s*1.7)*reach*1.6+up*(.55+.45*sin(TIME*.31+s*2.3))*reach;
	float far=length(CAMERA_POSITION_WORLD-at);
	beat=(.45+.55*sin(TIME*(.8+INSTANCE_CUSTOM.r)+s*5.))*smoothstep(7.,2.2,far)*smoothstep(.15,.5,far);
	mix_=INSTANCE_CUSTOM.b;
	float r=size*INSTANCE_CUSTOM.g;
	VERTEX=at+(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*r;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=UV*2.-1.;
	float d=length(p);
	// A bright seed in a soft halo, with a few threads.
	float a=atan(p.y,p.x);
	float body=smoothstep(.22,.05,d)+.35*pow(max(0.,1.-d),2.)+.25*smoothstep(.85,.2,d)*smoothstep(.93,1.,abs(cos(a*3.)));
	ALBEDO=mix(tone,tone2,mix_)*body*max(0.,beat)*mix(.55,1.1,night);
}
