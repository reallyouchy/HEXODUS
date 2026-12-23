shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D vapor : repeat_enable, filter_linear;
uniform float night;
uniform bool spray=false;
void vertex(){
	// Keep the local vertical aligned with gravity, rotate about it toward the viewer.
	vec3 up=normalize(MODEL_MATRIX[1].xyz);
	vec3 right=normalize(cross(up,INV_VIEW_MATRIX[2].xyz));
	mat4 billboard=mat4(vec4(right,0.),vec4(up,0.),vec4(cross(right,up),0.),MODEL_MATRIX[3]);
	MODELVIEW_MATRIX=VIEW_MATRIX*billboard;
}
void fragment(){
	float h=1.-UV.y;
	float smoke=texture(vapor,vec2(UV.x*1.45+TIME*.029,UV.y+TIME*.19)).r;
	float drift=(.14*sin(h*10.-TIME*1.3)+.23)*h;
	float side=abs(UV.x-.4-drift+.095*(smoke-.5));
	float plume=1.-smoothstep(.0,.062+h*.24,side);
	ALBEDO=mix(vec3(.97,.82,.65),vec3(.69,.73,.81),h)*(1.-night*.51);
	ALPHA=plume*(1.-h)*smoothstep(.0,.06,h)*smoothstep(.1,.88,smoke)*.79;
	if(spray){
		// The foot of the cloud hangs below the water, so it fades out before it gets there and shows no cut edge.
		float droplets=texture(vapor,UV*vec2(2.3,1.4)+vec2(TIME*.072,TIME*.48)).r;
		float arc=1.-smoothstep(.22,.53,length(vec2(UV.x-.5,(h-.36)*.77)));
		ALBEDO=vec3(.82,.94,1.)*(1.-.68*night);
		ALPHA=arc*(1.-h)*smoothstep(.17,.40,h)*(.23+.60*droplets);
	}
}
