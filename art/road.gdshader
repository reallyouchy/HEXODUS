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
		// Asphalt: dark, even and worn a little paler where wheels run, with a broken line down the middle, a whole one along
		// each side and a gravel shoulder that thins into the ground. Lines narrower than a pixel fade instead of crawling.
		float px=max(fwidth(across),.0001);
		col=mix(vec3(.118,.121,.128),vec3(.165,.166,.168),(.5+.5*n)*(1.-smoothstep(.0,.16,abs(across-.38))))*(.95+.1*fine);
		float run=UV.y*9.;
		float dash=fwidth(run);
		float broken=mix(smoothstep(.5-dash,.5+dash,abs(fract(run)-.5)*2.),.5,clamp(dash*2.,0.,1.));
		float mid=(1.-smoothstep(.028,.028+px*1.5,across))*broken*clamp(.056/px,.25,1.);
		float side=(1.-smoothstep(.018,.018+px*1.5,abs(across-.72)))*clamp(.036/px,.2,1.);
		col=mix(col,vec3(.90,.74,.30),mid*.9);
		col=mix(col,vec3(.80,.80,.78),side*.85);
		vec3 gravel=mix(vec3(.40,.37,.33),ground,.35)*(.8+.4*fine);
		col=mix(col,gravel,smoothstep(.80-px,.84+px,across));
		edge=1.-smoothstep(.86,1.,across+(n-.5)*.10);
	}else if(code>2.5){
		// Dressed slabs with fine joints between two low kerbs, worn smooth down the middle. From far off only their colour is left.
		float px=max(fwidth(across),.0001);
		vec2 b=UV*vec2(4.,46.);
		float row=floor(b.y);
		b.x+=.5*mod(row,2.);
		vec2 wide=fwidth(UV)*vec2(4.,46.);
		float near_=1.-smoothstep(.25,.8,max(wide.x,wide.y));
		vec2 rim=abs(fract(b)-.5)*2.;
		vec2 seam_=smoothstep(vec2(.90)-wide,vec2(.95)+wide,rim);
		float joint=max(seam_.x,seam_.y)*near_;
		float tone=mix(.5,hash(vec3(floor(b),1.)),near_);
		col=mix(vec3(.585,.565,.525),vec3(.515,.50,.47),tone)*(1.-.26*joint)*(.94+.12*mix(n,fine,near_));
		col*=1.+.07*(1.-smoothstep(.1,.6,across));
		float kerb=smoothstep(.74-px,.78+px,across)*(1.-smoothstep(.87-px,.90+px,across));
		col=mix(col,vec3(.67,.645,.59)*(.95+.1*fine),kerb);
		col=mix(col,mix(dirt,ground,.4),smoothstep(.88-px,.93+px,across));
		edge=1.-smoothstep(.86,1.,across+(n-.5)*.12);
	}else if(code>1.5){
		float tie=step(.5,fract(UV.y*95.))*(1.-smoothstep(.52,.58,across));
		float rail=smoothstep(.06,.03,abs(across-.36));
		col=mix(vec3(.38,.35,.32)*(.8+.4*fine),vec3(.25,.17,.11),tie);
		col=mix(col,vec3(.62,.64,.66),rail);
		edge=1.-smoothstep(.7,.98,across+(n-.5)*.5);
	}
	ALBEDO=col*.88;
	ALPHA=edge*(code>2.5?.98:.94);
	ROUGHNESS=.95;
}
