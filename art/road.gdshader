shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, depth_draw_opaque;
// Tracks, paved roads and railways laid as ribbons over the terrain. UV2.x: 0 dirt, 1 paving, 2 rails.
uniform float night;
uniform float breeze;
uniform float season;
uniform sampler2D site_tex : filter_nearest;
uniform sampler2D wood_tex : filter_nearest;
varying vec3 place;
varying flat float code;
varying vec3 ground;
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
// Ready-made random values, 64 to a side; the card blends between them for us.
global uniform sampler3D lattice : repeat_enable, filter_linear;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
void vertex(){
	place=VERTEX;
	code=UV2.x;
	int id=int(UV2.y+.5);
	// Drawn a hair nearer than it lies, so the coarser cut of the land further off never swallows it.
	vec3 seen=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	POSITION=PROJECTION_MATRIX*vec4(seen*(1.-.0022-.004/max(.5,length(seen))),1.);
	ground=texelFetch(site_tex,ivec2(id%64,id/64),0).rgb;
}
void fragment(){
	float across=abs(UV.x-.5)*2.;
	float n=vnoise(place*34.);
	float fine=vnoise(place*150.);
	vec3 dirt=mix(vec3(.45,.34,.22),ground*.9,.25)*(.82+.32*fine);
	float ruts=smoothstep(.14,.0,abs(across-.42));
	dirt*=1.-.2*ruts;
	float edge=1.-smoothstep(.62,.98,across+(n-.5)*.7);
	vec3 col=dirt;
	if(code>.5&&code<1.5){
		vec2 b=UV*vec2(5.,190.);
		b.x+=.5*mod(floor(b.y),2.);
		float joint=step(.86,max(fract(b.x),fract(b.y)));
		col=mix(vec3(.55,.51,.45),vec3(.42,.4,.37),hash(vec3(floor(b),1.)))*(1.-.25*joint);
		edge=1.-smoothstep(.8,.99,across+(n-.5)*.3);
	}else if(code>1.5){
		float tie=step(.5,fract(UV.y*95.))*(1.-smoothstep(.52,.58,across));
		float rail=smoothstep(.06,.03,abs(across-.36));
		col=mix(vec3(.38,.35,.32)*(.8+.4*fine),vec3(.25,.17,.11),tie);
		col=mix(col,vec3(.62,.64,.66),rail);
		edge=1.-smoothstep(.7,.98,across+(n-.5)*.5);
	}
	ALBEDO=col*.88;
	ALPHA=edge*.94;
	ROUGHNESS=.95;
}
