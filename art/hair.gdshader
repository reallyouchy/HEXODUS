shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Ribbons of strands. Light runs along the strand, so the sheen crosses the fall of the hair wherever it goes.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float cut=.38;
varying vec3 paint;
varying vec3 along;
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec4 t=texture(tex,UV);
	// Coverage is lost as strands shrink below a pixel, so the cut eases with distance.
	vec2 tx=vec2(1024.,512.)*UV;float lod=max(0.,.5*log2(max(dot(dFdx(tx),dFdx(tx)),dot(dFdy(tx),dFdy(tx)))));
	if(t.a*(1.+lod*.28)<cut)discard;
	along=BINORMAL;
	float g=t.r;
	float lum=dot(paint,vec3(.3,.6,.1));
	ALBEDO=paint*mix(.42,1.5,g*g*.6+g*.4)*mix(1.12,1.22,smoothstep(.1,.6,lum));
	ROUGHNESS=.5;SPECULAR=.3;
	if(!FRONT_FACING)NORMAL=-NORMAL;
	EMISSION=ALBEDO*.10;
}
void light(){
	float d=dot(NORMAL,LIGHT);
	vec3 e=ATTENUATION*LIGHT_COLOR/PI;float m=max(e.r,max(e.g,e.b));e*=1./(1.+.7*max(0.,m-.5));
	DIFFUSE_LIGHT+=clamp((d+.35)/1.35,0.,1.)*e;
	vec3 h=normalize(LIGHT+VIEW);vec3 T=normalize(along);
	// A tight clear band, and a broad one behind it in the hair's own colour.
	float a1=dot(normalize(T+NORMAL*.10),h),a2=dot(normalize(T-NORMAL*.12),h);
	float s1=sqrt(max(0.,1.-a1*a1)),s2=sqrt(max(0.,1.-a2*a2));
	SPECULAR_LIGHT+=(vec3(.022)*pow(s1,110.)+(ALBEDO*.8+vec3(.0025))*pow(s2,18.)*.5)*smoothstep(-.1,.45,d)*e;
}
