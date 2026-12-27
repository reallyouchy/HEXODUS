shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D vapor : repeat_enable, filter_linear;
uniform float night;
uniform bool spray=false;
uniform bool steam=false;
uniform float soot=0.;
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
	if(steam){
		// A geyser: a straight white jet, then slow round billows that thin out downwind.
		float slow=texture(vapor,vec2(UV.x*1.1-h*.35+TIME*.012,UV.y*.9+TIME*.09)).r;
		float fine_=texture(vapor,vec2(UV.x*2.6,UV.y*1.9+TIME*.21)).r;
		float puff=slow*.65+fine_*.35;
		float open=smoothstep(.22,1.,h);
		float off_=abs(UV.x-.36-.34*open*open-.03*sin(h*9.-TIME*.9)*open+.16*open*(puff-.5));
		float wide=.045+.012*sin(TIME*2.1)*h+.27*pow(open,.6);
		float body=1.-smoothstep(wide*.25,wide,off_);
		ALBEDO=mix(vec3(.80,.85,.92),vec3(1.),smoothstep(.25,.65,puff+.25*(.5-off_/max(wide,.01))))*(1.-night*.55);
		ALPHA=body*(1.-smoothstep(.55,.98,h))*smoothstep(.0,.03,h)*mix(.95,smoothstep(.18,.62,puff),open)*.92;
	}
	if(soot>0.){ALBEDO=mix(vec3(.23,.22,.22),vec3(.55,.56,.60),h)*(1.-night*.51);ALPHA=min(.92,plume*pow(1.-h,.7)*smoothstep(0.,.03,h)*smoothstep(-.1,.6,smoke)*1.1);}
	ALPHA*=smoothstep(0.,.08,UV.x)*smoothstep(1.,.92,UV.x);
	if(spray){
		// The foot of the cloud hangs below the water, so it fades out before it gets there and shows no cut edge.
		float droplets=texture(vapor,UV*vec2(2.3,1.4)+vec2(TIME*.072,TIME*.48)).r;
		float arc=1.-smoothstep(.22,.53,length(vec2(UV.x-.5,(h-.36)*.77)));
		ALBEDO=vec3(.82,.94,1.)*(1.-.68*night);
		ALPHA=arc*(1.-h)*smoothstep(.17,.40,h)*(.23+.60*droplets);
	}
}
