shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float autumn;
uniform float frost;
uniform float breeze=1.;
uniform float leafy=1.;
uniform float deciduous;
uniform float graze;
uniform float bird;
uniform float pole;
varying float snow;
varying vec3 local_pos;
uniform float night;
varying float tip;
varying float seed;
varying float visibility;
uniform float brightness=1.;
void vertex(){
	// Per-instance variation must stay fixed as the globe rotates.
	seed=INSTANCE_CUSTOM.r;
	visibility=brightness*(1.-INSTANCE_CUSTOM.g);
	local_pos=VERTEX;
	snow=max(0.,frost*pole);
	if(bird>.5){
		float flight=TIME*.61*breeze+seed*6.283;
		VERTEX.y+=.43*abs(VERTEX.x)*sin(TIME*7.4+seed*50.)*breeze;
		VERTEX+=vec3(sin(flight)*5.,cos(flight*3.)*.74,cos(flight)*4.);
	}
	tip=smoothstep(.02,1.2,VERTEX.y);
	float t=TIME*1.3+seed*6.283;
	VERTEX.x+=tip*tip*breeze*leafy*(.026*sin(t)+.013*sin(t*2.3+seed*6.));
	VERTEX.y+=graze*breeze*.052*sin(TIME*1.5+seed*6.)*smoothstep(.05,.49,VERTEX.x);
	NORMAL=normalize(NORMAL+vec3(.0,1.35*leafy,.0));
}
void fragment(){
	vec3 col=pow(max(vec3(.001),COLOR.rgb),vec3(.53));
	col*=mix(.81,1.15,seed);
	col*=mix(vec3(.86,.96,1.05),vec3(1.09,1.03,.91),seed);
	col*=mix(.64,1.04,smoothstep(.015,.5,local_pos.y)*leafy+(1.-leafy));
	col*=1.+leafy*(tip-.5)*.38;
	col=mix(col,col*vec3(1.73,1.,.53),max(0.,autumn*pole)*deciduous*tip);
	float fall=max(0.,autumn*pole)*deciduous;
	col=mix(col,mix(vec3(.86,.23,.055),vec3(1.,.68,.09),seed),fall*tip*.81);
	col=mix(col,vec3(.73,.82,.86),snow*leafy*smoothstep(.38,.98,tip+.18*seed));
	float fleck=fract(sin(dot(floor(local_pos*39.),vec3(51.73,17.87,4.45)))*137.23);
	col*=1.+(fleck-.5)*.185*(1.-smoothstep(2.8,5.,length(VERTEX)));
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	ALBEDO=col;
	EMISSION=col*(.105+.093*tip)*(1.-night*.84);
	ROUGHNESS=1.;
}
