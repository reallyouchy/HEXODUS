shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cut=.38;
uniform float lash=0.;
varying vec3 paint;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec4 t=texture(tex,UV);
	if(t.a<cut)discard;
	float g=dot(t.rgb,vec3(.3,.6,.1));
	// Strands: fine streaks down the lock, some sunlit and some in shade.
	float st=noise(vec2(UV.x*420.,UV.y*7.))*.6+noise(vec2(UV.x*150.,UV.y*4.+9.))*.4;
	vec3 p=mix(vec3(dot(paint,vec3(.3,.6,.1))),paint,.84);
	ALBEDO=lash>.5?paint*(.5+.5*g):p*(.2+.95*g)*(.55+.9*st);
	ROUGHNESS=.42;SPECULAR=.35;
	if(!FRONT_FACING)NORMAL=-NORMAL;
	EMISSION=ALBEDO*.12;
}
void light(){
	float d=dot(NORMAL,LIGHT);
	DIFFUSE_LIGHT+=clamp((d+.4)/1.4,0.,1.)*ATTENUATION*LIGHT_COLOR/PI;
	vec3 h=normalize(LIGHT+VIEW);
	vec3 along=normalize(cross(NORMAL,vec3(1.,0.,0.))+vec3(0.,.001,0.));
	float s=sqrt(max(0.,1.-pow(dot(along,h),2.)));
	SPECULAR_LIGHT+=(pow(s,110.)*.016+pow(s,22.)*.005)*max(0.,d+.25)*ATTENUATION*LIGHT_COLOR*(1.-lash);
}
