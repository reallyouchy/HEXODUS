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
	// The photograph lays both eyes on one sheet, so the iris is known by its place and not by its colour.
	float from=min(length(UV-vec2(.707,.297)),length(UV-vec2(.293,.707)))/.118;
	float iris=(1.-smoothstep(.94,1.06,from))*wet;
	float lum=dot(t.rgb,vec3(.3,.6,.1));
	t.rgb=mix(t.rgb,t.rgb*vec3(.7,.665,.64),wet-iris);
	// The iris gathers light low, opposite the window, and darkens to a ring at its edge. Pale ones are held down, dark ones opened up.
	vec3 ring=mix(t.rgb,vec3(lum),.2)*mix(1.2,.3,smoothstep(.06,.34,lum))*(1.+.7*smoothstep(.15,-.4,n.y))*(1.-.6*smoothstep(.72,1.,from));
	// Brown eyes are brown: the photograph runs to red, so red gives way to amber.
	float red=clamp((ring.r-ring.g)/max(ring.r,.001)-.3,0.,1.);
	ring=mix(ring,vec3(ring.r*.78,ring.r*.5,ring.r*.27),smoothstep(0.,.3,red));
	t.rgb=mix(t.rgb,ring,iris);
	// The upper lid and its lashes throw a shadow over the top third of the ball.
	t.rgb*=mix(1.,1.-.62*smoothstep(-.05,.42,n.y),wet);
	ALBEDO=t.rgb*mix(vec3(.86,.84,.82),vec3(.92,.9,.9),wet)*(1.-.3*rim);
	if(wet<.5)ALBEDO*=.42;
	ROUGHNESS=mix(.35,.08,wet);SPECULAR=.6;
	vec3 r=reflect(-VIEW,NORMAL);
	// Two soft windows, high on one side and faint low on the other.
	float w=smoothstep(.955,.985,dot(r,normalize(vec3(-.42,.5,.76))))*.85+smoothstep(.93,.99,dot(r,normalize(vec3(.5,-.35,.8))))*.12;
	EMISSION=ALBEDO*mix(.07,.1,wet)+vec3(1.,.97,.92)*w*wet;
}
