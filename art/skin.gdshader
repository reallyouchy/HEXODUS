shader_type spatial;
// Living skin: light bleeds red past the terminator and the brow and cheek carry a soft oily sheen.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 above : source_color=vec3(.6,.72,.95);
uniform vec3 below : source_color=vec3(.45,.36,.28);
varying vec3 paint;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec3 t=texture(tex,UV).rgb;
	float pore=noise(UV*900.)*.6+noise(UV*1900.)*.4;
	float l=dot(t,vec3(.3,.6,.1));
	// Let the photograph give detail while the sheet gives the complexion.
	vec3 c=t*paint*1.12*(.965+.07*pore);
	c=mix(vec3(dot(c,vec3(.3,.6,.1))),c,.9);
	ALBEDO=c;
	ROUGHNESS=mix(.62,.44,smoothstep(.25,.6,l))+.12*(pore-.5);
	SPECULAR=.42;
	float up=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y;
	float rim=pow(1.-max(dot(NORMAL,VIEW),0.),3.);
	EMISSION=c*mix(below,above,.5+.5*up)*(.14+.5*rim);
}
void light(){
	float d=dot(NORMAL,LIGHT);
	vec3 w=clamp((vec3(d)+vec3(.42,.2,.13))/vec3(1.42,1.2,1.13),0.,1.);
	DIFFUSE_LIGHT+=w*w*(3.-2.*w)*.55*ATTENUATION*LIGHT_COLOR/PI+w*.45*ATTENUATION*LIGHT_COLOR/PI;
	vec3 h=normalize(LIGHT+VIEW);
	float nh=max(dot(NORMAL,h),0.);
	float a=ROUGHNESS*ROUGHNESS;float b=nh*nh*(a*a-1.)+1.;
	SPECULAR_LIGHT+=(min(4.,a*a/(PI*b*b))*.014+pow(nh,18.)*.012)*max(d,0.)*ATTENUATION*LIGHT_COLOR;
}
