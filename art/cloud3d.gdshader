shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque, specular_disabled;
// Volumetric-looking cloud puffs for weather fronts, storms, hurricanes and tornadoes.
// INSTANCE_CUSTOM: r = darkness (storm core), g = seed, b = kind (0 cloud, 1 funnel).
uniform float night;
uniform float golden;
uniform float flash;
uniform float force_funnel=0.;
varying float dark;
varying float seed;
varying float funnel;
varying vec3 lp;
void vertex(){
	dark=INSTANCE_CUSTOM.r;
	seed=INSTANCE_CUSTOM.g;
	funnel=max(INSTANCE_CUSTOM.b,force_funnel);
	lp=VERTEX;
	// Lumpy, slowly boiling surface.
	float n=sin(VERTEX.x*7.+seed*20.+TIME*.6)*sin(VERTEX.z*6.+seed*9.-TIME*.4)*sin(VERTEX.y*8.+TIME*.5);
	VERTEX+=NORMAL*n*.09*(1.-funnel);
	if(funnel>.5){
		// Rotating funnel: twist with height and sway at the base.
		float a=TIME*3.+VERTEX.y*4.;
		VERTEX.xz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*VERTEX.xz;
		VERTEX.x+=sin(TIME*1.3+seed*6.)*.12*(1.-VERTEX.y);
	}
}
void fragment(){
	float top=smoothstep(-.4,.5,lp.y);
	vec3 col=mix(vec3(.72,.76,.82),vec3(.97,.97,.98),top);
	col=mix(col,mix(vec3(.25,.28,.33),vec3(.42,.45,.5),top),dark);
	col=mix(col,col*vec3(1.1,.85,.7),golden*.5*top);
	if(funnel>.5)col=mix(vec3(.32,.31,.3),vec3(.5,.49,.47),fract(lp.y*6.-TIME*2.)*.4+.3);
	col+=vec3(.8,.85,1.)*flash*dark;
	ALBEDO=col*(1.-.6*night);
	// See through clouds sitting between the camera and what it looks at; edges stay solid.
	float centre=length(SCREEN_UV-vec2(.5,.55));
	float fade=mix(.18,1.,smoothstep(.1,.42,centre));
	fade*=smoothstep(.4,1.4,length(VERTEX));
	float rim=pow(clamp(dot(NORMAL,VIEW),0.,1.),.6);
	ALPHA=clamp(rim*(.82+.18*dark),0.,1.)*fade*(funnel>.5?.85:1.);
}
void light(){
	float wrap=clamp((dot(NORMAL,LIGHT)+.5)/1.5,0.,1.);
	DIFFUSE_LIGHT+=wrap*LIGHT_COLOR*ATTENUATION/PI;
}
