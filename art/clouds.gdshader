shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Clouds built from soft balls of vapour that always face the camera, plus ice streaks and falling rain.
// COLOR: style (0 heaped, .5 smooth lens, 1 ice streaks, 2 rain or snow), height in the cloud, variety.
// UV: corner of the ball; UV2: its width and height. INSTANCE_CUSTOM: darkness, seed, how far it has formed.
uniform float night;
uniform vec3 vapor_tone=vec3(1.);
uniform float golden;
uniform float flash;
uniform float snowing;
uniform vec3 sun_dir=vec3(.6,.4,.7);
// How far away the ground the camera looks at is, and how firmly to clear the view to it.
uniform float focus=5.;
uniform float clear=1.;
// How fast a wide storm falls away with the curve of the globe.
uniform float curve=0.;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying vec2 uv;
varying vec3 across;
varying vec3 upward;
varying vec3 toward;
varying vec3 swell;
varying float rise;
varying float dark;
varying float seed;
varying float life;
varying float style;
varying float level;
varying float day;
void vertex(){
	style=COLOR.r;level=COLOR.g;uv=UV;
	dark=INSTANCE_CUSTOM.r;life=INSTANCE_CUSTOM.b;
	seed=fract(INSTANCE_CUSTOM.g+COLOR.b);
	vec3 up=normalize(MODEL_MATRIX[3].xyz);
	day=smoothstep(-.25,.3,dot(up,sun_dir));
	if(style<.75){
		float size=length(MODEL_MATRIX[0].xyz);
		vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
		at+=up*size*.012*sin(TIME*.35+seed*20.);
		toward=normalize(CAMERA_POSITION_WORLD-at);
		across=normalize(cross(up,toward)+vec3(1e-4,0.,0.));
		upward=cross(toward,across);
		// Seen from the side a ball is as tall as the cloud there; seen from above, as wide.
		float tall=mix(UV2.y,UV2.x,abs(dot(up,toward)));
		vec2 q=UV*vec2(UV2.x,tall)*1.62;
		rise=VERTEX.y+curve*dot(VERTEX.xz,VERTEX.xz)+q.y*(1.-abs(dot(up,toward)));
		swell=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
		vec3 w=at+(across*q.x+upward*q.y)*size;
		VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;
	}
}
// 1 where a cloud may stand, thinning to nothing between the eye and the land on screen.
float standing(vec3 v,vec2 s,vec2 size){
	float dist=length(v);
	float r=length((s-.5)*vec2(size.x/size.y,1.))*2.;
	float before=1.-smoothstep(.95,1.3,dist/focus);
	float inway=before*(1.-smoothstep(.7,1.9,r))*clear;
	return (1.-inway)*smoothstep(.5,1.7,dist);
}
void fragment(){
	float hold=standing(VERTEX,SCREEN_UV,VIEWPORT_SIZE)*life;
	if(hold<.01)discard;
	if(style>1.5){
		// Rain slants down in streaks; snow drifts.
		float slow=mix(1.,.22,snowing);
		float s=texture(vapor,vec2(uv.x*2.3+seed,uv.y*.12-TIME*.25*slow)).r*texture(vapor,vec2(uv.x*7.1,uv.y*.2-TIME*.6*slow)).r;
		float side=fract(uv.x);
		ALBEDO=(mix(vec3(.60,.67,.75),vec3(.88,.91,.95),snowing)*mix(1.,.2,night))*vapor_tone;
		ALPHA=smoothstep(.12,.42,s)*.42*smoothstep(0.,.3,side)*smoothstep(1.,.7,side)*smoothstep(1.,.55,uv.y)*hold;
	}else if(style>.75){
		// Mares' tails: fibres of ice combed out along the wind.
		float bend=.12*sin(uv.x*4.+seed*9.);
		float fib=texture(vapor,vec2(uv.x*.32+seed,(uv.y+bend)*1.9+seed*3.)).r*.6+texture(vapor,vec2(uv.x*.7-seed,(uv.y+bend)*5.3)).r*.4;
		float body=texture(vapor,uv*vec2(.7,.6)+seed*5.).r;
		float edge=smoothstep(0.,.3,uv.x)*smoothstep(1.,.45,uv.x)*smoothstep(0.,.3,uv.y)*smoothstep(1.,.7,uv.y);
		ALBEDO=(mix(mix(vec3(.96,.97,1.),vec3(1.,.72,.52),golden),vec3(.16,.2,.32),night))*vapor_tone;
		// A sheet seen edge on is only a pale haze, never a slab.
		float facing=abs(dot(normalize(cross(dFdx(VERTEX),dFdy(VERTEX))),normalize(VERTEX)));
		ALPHA=smoothstep(.42,.86,fib*.7+body*.45)*edge*.58*hold*smoothstep(.1,.42,facing);
	}else{
		float d=dot(uv,uv);
		if(d>1.)discard;
		vec2 q=uv*.21+vec2(seed*5.,seed*9.);
		float a=texture(vapor,q+vec2(TIME*.0015,0.)).r;
		float b=texture(vapor,q*2.9-vec2(0.,TIME*.002)).r;
		float c=texture(vapor,q*7.7).r;
		float f=a*.5+b*.32+c*.18;
		// Billowed edges: the ball is eaten away by finer and finer curls.
		float smooth_=step(.25,style);
		float dens=smoothstep(.0,.62,(1.-sqrt(d))*1.25+(f-.52)*mix(1.5,.3,smooth_));
		// All of it condenses at one level, so the underside is nearly flat.
		dens*=mix(smoothstep(-.06,.05,rise+(f-.5)*.07),1.,smooth_);
		vec3 ball=normalize(across*uv.x+upward*uv.y+toward*sqrt(max(0.,1.-d)));
		vec3 n=normalize(ball*.75+swell*.7+(across*(b-.5)+upward*(c+a-1.))*.9);
		float lit=smoothstep(-.5,.9,dot(n,sun_dir)+(f-.5)*.6);
		float high=smoothstep(-.1,.7,level+uv.y*.18);
		vec3 shade=mix(vec3(.55,.62,.73),vec3(.52,.41,.55),golden);
		vec3 light=mix(vec3(1.,.99,.965),vec3(1.,.74,.50),golden);
		vec3 col=mix(shade,light,lit*(.42+.58*high)+.14*high);
		col=mix(col,mix(vec3(.22,.25,.31),vec3(.64,.67,.72),lit*high),dark);
		// Thin vapour glows with the light behind it.
		col+=light*(1.-dens)*.1*(1.-dark);
		col+=vec3(.75,.82,1.)*flash*dark*smoothstep(.45,.75,a+.2*sin(TIME*40.+seed*9.));
		ALBEDO=(mix(col,col*vec3(.15,.19,.31),max(night,1.-day)))*vapor_tone;
		ALPHA=dens*mix(.78,.6,smooth_)*hold;
	}
}
