shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Soft lit billows of dust, ash, smoke, snow and flame that always face the eye. COLOR tints each one.
// look: 0 billow, 1 flame, 2 swarm of specks, 3 plain soft glow.
uniform int look=0;
uniform float night=0.;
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
	float a=1.-smoothstep(.35,.98,d);
	vec3 col=COLOR.rgb;
	if(look==0){
		vec3 up=normalize((VIEW_MATRIX*vec4(normalize(INV_VIEW_MATRIX[3].xyz),0.)).xyz);
		float lit=.42+.78*clamp((body-.5)*2.3-p.y*.42+.45,0.,1.);
		col*=lit*(1.-.66*night);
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
	ALBEDO=col;
	ALPHA=clamp(a*COLOR.a,0.,1.);
}
