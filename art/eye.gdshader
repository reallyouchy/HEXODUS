shader_type spatial;
// Eyes and teeth. The eye is wet: it holds a small window of light wherever the ruler looks.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float wet=1.;
varying vec3 paint;
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec4 t=texture(tex,UV);
	if(wet>.5&&t.a<.5)discard;
	float rim=pow(1.-max(dot(NORMAL,VIEW),0.),2.);
	// The lid shades the top of the ball, the corners redden, and the white is never paper white.
	vec3 n=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
	float white=smoothstep(.42,.75,min(t.r,min(t.g,t.b)))*wet;
	t.rgb=mix(t.rgb,t.rgb*vec3(.74,.69,.66),white);
	t.rgb*=mix(1.,1.-.6*smoothstep(-.05,.5,n.y),wet);
	ALBEDO=t.rgb*mix(vec3(.86,.84,.82),vec3(.92,.9,.9),wet)*(1.-.45*rim);
	ROUGHNESS=mix(.35,.08,wet);SPECULAR=.6;
	vec3 r=reflect(-VIEW,NORMAL);
	// Two soft windows, high on one side and faint low on the other.
	float w=smoothstep(.955,.985,dot(r,normalize(vec3(-.42,.5,.76))))*.85+smoothstep(.93,.99,dot(r,normalize(vec3(.5,-.35,.8))))*.12;
	EMISSION=ALBEDO*.07+vec3(1.,.97,.92)*w*wet;
}
