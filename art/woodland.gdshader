shader_type spatial;
render_mode cull_disabled, specular_disabled;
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
	snow=max(0.,frost*pole)*INSTANCE_CUSTOM.b;
	if(bird>.5){
		float flight=TIME*.61*breeze+seed*6.283;
		VERTEX.y+=.43*abs(VERTEX.x)*sin(TIME*7.4+seed*50.)*breeze;
		VERTEX+=vec3(sin(flight)*5.,cos(flight*3.)*.74,cos(flight)*4.);
	}
	tip=smoothstep(.02,1.2,VERTEX.y);
	float t=TIME*1.3+seed*6.283;
	VERTEX.x+=tip*tip*breeze*leafy*(.026*sin(t)+.013*sin(t*2.3+seed*6.));
	VERTEX.y+=graze*breeze*.052*sin(TIME*1.5+seed*6.)*smoothstep(.05,.49,VERTEX.x);
	// Rounded canopy shading: bend facet normals toward a soft volume around the trunk,
	// so crowns read as clustered foliage instead of hard low-poly facets.
	vec3 crown=normalize(VERTEX*vec3(1.,.62,1.)-vec3(0.,.06,0.));
	NORMAL=normalize(mix(NORMAL,crown,.3*leafy)+vec3(0.,.25*leafy,0.));
}
void fragment(){
	vec3 col=pow(max(vec3(.001),COLOR.rgb),vec3(.64));
	// Natural foliage: pull saturated greens toward sage and olive.
	float luma=dot(col,vec3(.3,.59,.11));
	col=mix(vec3(luma),col,.82)*vec3(.97,1.,.93);
	col*=mix(.81,1.15,seed);
	col*=mix(vec3(.86,.96,1.05),vec3(1.09,1.03,.91),seed);
	col*=mix(.64,1.04,smoothstep(.015,.5,local_pos.y)*leafy+(1.-leafy));
	col*=1.+leafy*(tip-.5)*.38;
	col=mix(col,col*vec3(1.73,1.,.53),max(0.,autumn*pole)*deciduous*tip);
	float fall=max(0.,autumn*pole)*deciduous;
	col=mix(col,mix(vec3(.86,.23,.055),vec3(1.,.68,.09),seed),fall*tip*.81);
	// Snow settles on evergreen boughs; broadleaves go bare and grey in deep winter.
	float settle=smoothstep(.3,.85,snow);
	col=mix(col,vec3(.76,.82,.86),settle*leafy*(1.-deciduous)*smoothstep(.38,.98,tip+.18*seed));
	col=mix(col,vec3(.42,.38,.33),settle*leafy*deciduous*.7*smoothstep(.2,.9,tip));
	// Spring blossom on some broadleaves, fresh pale green on the rest.
	float spring=max(0.,-autumn*pole)*(1.-settle);
	float bloom=step(.62,seed)*smoothstep(.55,.95,fract(sin(dot(floor(local_pos*24.),vec3(7.1,3.3,5.9)))*91.7));
	col=mix(col,col*vec3(1.08,1.18,.86),spring*deciduous*.6);
	col=mix(col,mix(vec3(.96,.8,.86),vec3(.98,.96,.9),seed),spring*deciduous*bloom*tip*.85);
	float fleck=fract(sin(dot(floor(local_pos*39.),vec3(51.73,17.87,4.45)))*137.23);
	float clump=fract(sin(dot(floor(local_pos*13.+seed*7.),vec3(12.9898,78.233,37.719)))*43758.5453);
	col*=1.+(fleck-.5)*.16*(1.-smoothstep(2.8,5.,length(VERTEX)))+(clump-.5)*.14*leafy;
	// Self-shadowed interior of the crown and darker understory near the ground.
	col*=mix(1.,.55+.45*smoothstep(.0,.55,tip),leafy);
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	ALBEDO=col;
	EMISSION=col*(.035+.05*tip)*(1.-night*.84);
	ROUGHNESS=1.;
}

void light(){
	// Wrapped diffuse plus a little light through the leaves when backlit.
	float ndl=dot(NORMAL,LIGHT);
	float wrap=clamp((ndl+.42*leafy)/(1.+.42*leafy),0.,1.);
	vec3 base=LIGHT_COLOR*ATTENUATION/PI;
	DIFFUSE_LIGHT+=wrap*base;
	float back=pow(clamp(dot(VIEW,-LIGHT),0.,1.),3.)*leafy*tip;
	DIFFUSE_LIGHT+=back*base*vec3(.55,.62,.22);
}
