shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cut=.38;
varying vec3 paint;
varying vec3 skyward;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){paint=COLOR.rgb;skyward=(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz;}
void fragment(){
	vec4 t=texture(tex,UV);
	if(t.a<cut)discard;
	float g=dot(t.rgb,vec3(.3,.6,.1));
	// Strands: fine streaks down the lock, some sunlit and some in shade.
	float st=noise(vec2(UV.x*420.,UV.y*7.))*.6+noise(vec2(UV.x*150.,UV.y*4.+9.))*.4;
	vec3 p=mix(vec3(dot(paint,vec3(.3,.6,.1))),paint,.84);
	ALBEDO=p*(.42+.78*g)*(.84+.32*st);
	// White hair keeps its strands in strong light.
	ALBEDO*=1.-.45*smoothstep(.4,.95,dot(paint,vec3(.3,.6,.1)));
	ROUGHNESS=.5;SPECULAR=.3;
	if(!FRONT_FACING)NORMAL=-NORMAL;
	EMISSION=ALBEDO*.12;
}
void light(){
	float d=dot(NORMAL,LIGHT);
	DIFFUSE_LIGHT+=clamp((d+.4)/1.4,0.,1.)*ATTENUATION*LIGHT_COLOR/PI;
	vec3 h=normalize(LIGHT+VIEW);
	// Two bands of sheen run round the head across the fall of the hair: a tight clear one, and a broad one in its own colour.
	vec3 along=normalize(skyward-NORMAL*dot(skyward,NORMAL)+vec3(0.,.0001,0.));
	float a1=dot(normalize(along+NORMAL*.09),h),a2=dot(normalize(along-NORMAL*.1),h);
	float s1=sqrt(max(0.,1.-a1*a1)),s2=sqrt(max(0.,1.-a2*a2));
	SPECULAR_LIGHT+=(ALBEDO*pow(s1,120.)*.09+vec3(pow(s1,120.)*.0012)+(ALBEDO*.7+.001)*pow(s2,18.)*.035)*smoothstep(-.2,.5,d)*ATTENUATION*LIGHT_COLOR;
}
