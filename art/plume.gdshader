shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// The exhaust of a drive: a hot core that thins out behind, with knots of light standing in it.
varying vec3 tint;
void vertex(){
	tint=COLOR.rgb;
	float f=.92+.08*sin(TIME*23.+VERTEX.x*90.);
	VERTEX.z=mix(CUSTOM0.x,VERTEX.z,f);
}
void fragment(){
	float rim=abs(dot(normalize(NORMAL),VIEW));
	float t=UV.y;
	float knots=1.+.5*sin(t*26.-TIME*14.)*(1.-t);
	float a=pow(1.-t,2.2)*pow(rim,1.8)*knots;
	ALBEDO=mix(tint,vec3(1.),pow(1.-t,5.)*rim*.6)*a*1.3;
}
