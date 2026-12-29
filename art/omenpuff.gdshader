shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, depth_draw_never, shadows_disabled;
// Soft lit billows of dust, ash, smoke, snow and flame that always face the eye. COLOR tints each one.
// look: 0 billow, 1 flame, 2 swarm of specks, 3 plain soft glow.
uniform int look=0;
uniform float night=0.;
// How far the ground under it lies from the middle of the world, or 0 where that is not known.
uniform float foot=0.;
// As in clouds.gdshader: how far off the land on screen is, and how firmly to clear the view to it.
uniform float focus=5.;
uniform float clear=0.;
uniform sampler2D vapor : repeat_enable, filter_linear;
varying float seed;
void vertex(){
	seed=fract(float(INSTANCE_ID)*.61803);
	float size=length(MODEL_MATRIX[0].xyz);
	float turn=(look==1||look==2)?0.:seed*6.28;
	vec3 x=INV_VIEW_MATRIX[0].xyz,y=INV_VIEW_MATRIX[1].xyz;
	vec3 x2=x*cos(turn)+y*sin(turn),y2=y*cos(turn)-x*sin(turn);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(x2*size,0.),vec4(y2*size,0.),vec4(cross(x2,y2)*size,0.),MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=UV*2.-1.;
	float n=texture(vapor,UV*.55+vec2(seed,seed*3.7)+TIME*vec2(.013,.02)).r;
	float m=texture(vapor,UV*1.3+vec2(seed*5.,seed)-TIME*vec2(.02,.05)).r;
	float body=n*.65+m*.35;
	float d=length(p)+(body-.5)*.85;
	// Whatever the lumps do, nothing is left where the square it is drawn on ends.
	float a=(1.-smoothstep(.35,.98,d))*(1.-smoothstep(.72,1.,length(p)));
	vec3 col=COLOR.rgb;
	vec3 shine=vec3(0.);
	// A billow is a ball of cloud: its face turns with the lumps on it, so the sun finds one side and not the other.
	float z=sqrt(max(0.,1.-min(1.,dot(p,p))));
	vec2 slope=vec2(dFdx(n),dFdy(n))/max(vec2(1e-5),fwidth(UV));
	vec3 round_=normalize(vec3(p.x-clamp(slope.x*.07,-.5,.5),-p.y+clamp(slope.y*.07,-.5,.5),z*.8+.25));
	if(look==0){
		col*=.72+.5*clamp((body-.5)*2.+.5,0.,1.);
		// Sunlight that has come through the cloud fills its dark side.
		shine=col*.16*(1.-.8*night);
	}else if(look==1){
		float lick=1.-smoothstep(.1,.95,abs(p.x)*(1.3+.9*(1.-UV.y))+(1.-UV.y)*.75+(m-.5)*1.1);
		a=lick*smoothstep(1.,.86,UV.y);
		col=mix(vec3(1.,.24,.02),vec3(1.,.86,.36),smoothstep(.25,.85,lick))*1.35;
	}else if(look==2){
		float speck=texture(vapor,UV*5.+vec2(seed*9.,TIME*.35)).r*texture(vapor,UV*7.3-vec2(TIME*.41,seed)).r;
		a=smoothstep(.34,.46,speck)*(1.-smoothstep(.4,1.,length(p)));
		col*=1.-.5*night;
	}else{
		a=pow(max(0.,1.-length(p)),1.6);
		col*=1.6;
	}
	if(look==1||look==3){shine=col;col=vec3(0.);}
	// It fades where it meets the ground, a tree or a wall, and never cuts them with an edge.
	// The depth of the picture is never read for it: that turned the whole screen green on some cards.
	float over=length((INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz)-foot;
	float soft=look==3||foot<=0.?1.:smoothstep(look==1?-.06:-.05,look==1?.0:.1,over);
	if(look!=1&&look!=3){
		float r_=length((SCREEN_UV-.5)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.))*2.;
		soft*=1.-(1.-smoothstep(.95,1.3,length(VERTEX)/max(focus,.01)))*(1.-smoothstep(.7,1.9,r_))*clear;
	}
	// A bad number here would spread through the glow over the whole picture.
	if(!(a>=0.)||!(a<=9.)||!(soft>=0.)||!(dot(shine,shine)<1e4)||!(dot(col,col)<1e4)||!(dot(round_,round_)<4.))discard;
	ALBEDO=clamp(col,vec3(0.),vec3(1.));
	EMISSION=clamp(shine,vec3(0.),vec3(2.));
	NORMAL=round_;
	ROUGHNESS=1.;
	SPECULAR=0.;
	ALPHA=clamp(a*COLOR.a*soft,0.,1.);
}
