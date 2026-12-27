shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, depth_draw_opaque;
// Tracks, paved roads and railways laid as ribbons over the terrain. UV2.x: 0 a path, 1 set stones, 2 rails, 3 paving, 4 asphalt.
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
		// Rough stones of every size, set into the earth.
		vec2 b=UV*vec2(4.,120.);
		b+=vec2(vnoise(place*70.),vnoise(place*70.+9.))*.9-.45;
		b.x+=.5*mod(floor(b.y),2.);
		float rnd=hash(vec3(floor(b),1.));
		vec2 in_=abs(fract(b)-.5)*2.;
		float stone=1.-smoothstep(.62,.95,max(in_.x,in_.y)+.25*rnd*in_.x*in_.y);
		col=mix(dirt*.8,mix(vec3(.62,.57,.49),vec3(.42,.4,.37),rnd)*(.85+.3*fine),stone);
		edge=1.-smoothstep(.72,.99,across+(n-.5)*.45);
	}else if(code>3.5){
		// Asphalt: dark and even, a broken line down the middle and a whole one along each side.
		col=vec3(.105,.108,.115)*(.88+.24*fine);
		float mid=(1.-smoothstep(.035,.06,across))*step(.45,fract(UV.y*42.));
		float side=1.-smoothstep(.03,.05,abs(across-.84));
		col=mix(col,vec3(.93,.76,.28),mid);
		col=mix(col,vec3(.86),side*.9);
		edge=1.-smoothstep(.95,1.,across);
	}else if(code>2.5){
		// Dressed slabs between two kerbs.
		vec2 b=UV*vec2(5.,170.);
		b.x+=.5*mod(floor(b.y),2.);
		float joint=step(.9,max(fract(b.x),fract(b.y)));
		col=mix(vec3(.6,.575,.53),vec3(.49,.475,.45),hash(vec3(floor(b),1.)))*(1.-.3*joint)*(.92+.16*fine);
		float kerb=smoothstep(.8,.84,across);
		col=mix(col,vec3(.72,.69,.63)*(1.-.3*step(.92,fract(UV.y*60.))),kerb);
		edge=1.-smoothstep(.95,1.,across);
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
