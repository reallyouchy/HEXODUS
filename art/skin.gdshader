shader_type spatial;
// Living skin: light bleeds red past the terminator, pores and creases catch it, and the brow, nose and lips
// carry a soft sheen that breaks up with the skin beneath.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 above : source_color=vec3(.6,.72,.95);
uniform vec3 below : source_color=vec3(.45,.36,.28);
varying vec3 paint;
varying float gleam;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float relief(vec2 u){vec3 t=texture(tex,u).rgb;return dot(t,vec3(.2,.6,.2))*.0032;}
void vertex(){paint=COLOR.rgb;}
void fragment(){
	vec3 t=texture(tex,UV).rgb;
	float near=1.-smoothstep(1.6,4.5,length(VERTEX));
	float pore=noise(UV*900.)*.6+noise(UV*1900.)*.4;
	float l=dot(t,vec3(.3,.6,.1));
	// The photograph's own creases stand up as relief.
	float h=relief(UV)+pore*.00016*near;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX),n=NORMAL;
	vec3 r1=cross(dy,n),r2=cross(n,dx);float det=dot(dx,r1);
	vec3 g=sign(det)*(dFdx(h)*r1+dFdy(h)*r2);
	// Hands and ears have few texels to the inch, so their creases must not be let stand up like cliffs.
	g*=min(1.,.38*abs(det)/max(length(g),1e-12));
	vec3 bent=normalize(max(abs(det),1e-9)*n-g);
	NORMAL=normalize(mix(n,bent,.42));
	// The tint sets how deep the colour runs; the photograph already carries most of the warmth.
	vec3 c=t*mix(vec3(dot(paint,vec3(.3,.6,.1))),paint,.62)*1.06*(.96+.08*pore);
	// Blood near the surface: where the photograph runs red, let it.
	float blood=clamp((t.r-t.g)*2.2-.45,0.,1.);
	c=mix(vec3(dot(c,vec3(.3,.6,.1))),c,.78+.14*blood);
	// The palest faces keep their modelling under a strong lamp.
	c*=1.-.2*smoothstep(.42,.8,dot(c,vec3(.3,.6,.1)));
	ALBEDO=c;
	gleam=mix(.7,1.25,smoothstep(.25,.6,l))*(.8+.4*pore);
	ROUGHNESS=mix(.6,.42,smoothstep(.25,.6,l))+.14*(pore-.5);
	SPECULAR=.42;
	float up=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y;
	float rim=pow(1.-max(dot(n,VIEW),0.),3.);
	EMISSION=c*mix(below,above,.5+.5*up)*(.13+.3*rim);
}
void light(){
	float d=dot(NORMAL,LIGHT);
	vec3 w=clamp((vec3(d)+vec3(.31,.2,.16))/vec3(1.31,1.2,1.16),0.,1.);
	vec3 k=w*w*(3.-2.*w)*.6+w*.4;
	// Strong lamps roll off instead of bleaching the brow.
	vec3 e=ATTENUATION*LIGHT_COLOR/PI;float m=max(e.r,max(e.g,e.b));e*=.86/(1.+1.1*max(0.,m-.36));
	DIFFUSE_LIGHT+=k*e;
	vec3 h=normalize(LIGHT+VIEW);
	float nh=max(dot(NORMAL,h),0.);
	float a=ROUGHNESS*ROUGHNESS;float b=nh*nh*(a*a-1.)+1.;
	SPECULAR_LIGHT+=(min(4.,a*a/(PI*b*b))*.013+pow(nh,16.)*.006)*max(d,0.)*e*1.6*gleam*SPECULAR_AMOUNT;
}
