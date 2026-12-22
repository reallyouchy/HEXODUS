shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cut=.38;
uniform float lash=0.;
varying vec3 paint;
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec4 t=texture(tex,UV);
	if(t.a<cut)discard;
	float g=dot(t.rgb,vec3(.3,.6,.1));
	ALBEDO=lash>.5?paint*(.5+.5*g):paint*(.35+1.25*g);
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
	SPECULAR_LIGHT+=(pow(s,90.)*.022+pow(s,22.)*.006)*max(0.,d+.25)*ATTENUATION*LIGHT_COLOR*(1.-lash);
}
