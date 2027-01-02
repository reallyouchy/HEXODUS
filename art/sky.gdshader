shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never;
// View from inside the atmosphere. The tangent to the planet defines the limb.
uniform float night;
uniform vec3 air_tone=vec3(1.);
uniform float chill;
uniform float lunar;
uniform float storm;
uniform float density;
uniform float golden;
uniform float dawn;
uniform float phase;
uniform float moon_up;
// How foul the air is, where the whole world is overworked.
uniform float smog=0.;
uniform float flash=0.;
// An eclipse: of the sun, how far the discs are apart, of the moon, and whether a scene is showing it large.
uniform float omen=0.;
uniform float slide=0.;
uniform float blood=0.;
uniform float grand=0.;
uniform sampler2D vapour : repeat_enable, filter_linear;
void vertex(){POSITION=vec4(VERTEX.xy,-.9999,1.);}
void fragment(){
	vec4 q=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,1.,1.);
	vec3 ray=normalize((INV_VIEW_MATRIX*vec4(q.xyz,0.)).xyz);
	vec3 eye=CAMERA_POSITION_WORLD;
	float limb=length(cross(eye,ray))-10.;
	float up=clamp(limb*.8,0.,1.);
	float east=smoothstep(-.42,.52,ray.x);
	// Layered cloud receding to the horizon, lit from under when the sun is low.
	float far=1./(max(limb,0.)*.55+.16);
	vec2 c0=normalize(ray.xy+1e-4)*far*vec2(.16,.10)+ray.xy*far*.12+vec2(TIME*.0012,0.);
	float body=texture(vapour,c0).r*.55+texture(vapour,c0*2.3+.4).r*.3+texture(vapour,c0*5.1+.1).r*.15;
	float under=texture(vapour,c0+vec2(.02,-.03)).r*.55+texture(vapour,c0*2.3+vec2(.43,.36)).r*.3+.075;
	// Only a thin high haze is painted; the clouds themselves are solid forms in the air.
	float cloud=smoothstep(.50-.16*storm,.86-.16*storm,body)*smoothstep(.0,.10,limb)*(.22+.6*storm);
	float relief=clamp(.5+(body-under)*3.5,0.,1.);
	vec3 glow=mix(vec3(.91,.78,.67),vec3(1.,.65,.35),east);
	glow=mix(glow,vec3(.98,.61,.65),dawn*.71);
	vec3 zenith=mix(vec3(.25,.48,.74),vec3(.27,.3,.55),golden*.6);
	vec3 sky=mix(mix(vec3(.78,.85,.92),glow,golden),zenith,pow(smoothstep(.0,1.25,up),.75));
	vec3 lit=mix(vec3(1.,.985,.95),mix(vec3(1.,.55,.30),vec3(1.,.78,.45),relief),golden);
	vec3 dim=mix(vec3(.62,.70,.80),vec3(.42,.33,.47),golden);
	sky=mix(sky,mix(dim,lit,relief),cloud*.85);
	float gilding=exp(-length((SCREEN_UV-vec2(.82,.085))*vec2(3.6,2.)) * 2.5);
	sky+=vec3(.54,.19,.025)*golden*gilding;
	sky=mix(sky,mix(vec3(.66,.58,.44),vec3(.80,.48,.26),golden),smog*.75*exp(-max(limb,0.)*1.1));
	sky=mix(sky,vec3(.26,.32,.43)+cloud*.19,storm*.89);
	sky=mix(sky,vec3(.69,.79,.93),chill*.29);
	vec3 moonlight=mix(vec3(.035,.055,.13),vec3(.14,.20,.34),lunar);
	vec3 col=mix(sky,moonlight+(.035+.09*lunar)*cloud,night);
	// The moon: its phase follows the turn (8 phases), it rides high at midnight and low at twilight and dawn.
	float big=grand*(1.-omen);
	vec2 at=mix(vec2(.2,mix(.42,.12,moon_up)),vec2(.5,.27),big);
	vec2 d=(SCREEN_UV-at)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.)/mix(.034,.11,big);
	float r2=dot(d,d);
	float seen=mix(.3,1.,night)*(1.-storm*.88)*(1.-smoothstep(.55,.95,cloud)*.6);
	col+=vec3(.36,.42,.58)*exp(-r2*.09)*lunar*night*.22*seen;
	seen*=1.-omen;
	if(r2<1.){
		vec3 n=vec3(d.x,-d.y,sqrt(1.-r2));
		vec3 l=vec3(sin(phase),0.,-cos(phase));
		float lit=smoothstep(-.05,.09,dot(n,l));
		float maria=texture(vapour,d*.21+vec2(.3,.6)).r;
		vec3 face=mix(vec3(.1,.12,.17)*(1.-night*.4)+sky*.25*(1.-night),vec3(1.,.96,.86)*(.82+.18*maria),lit);
		// The shadow of the world crosses the face, and only light bent through its air still reaches it.
		float umbra=1.-smoothstep(1.2,1.75,length(vec2(d.x-slide*3.1,d.y*.9+.25)));
		face=mix(face,vec3(.62,.17,.07)*(.45+.75*maria)*(1.25-.35*r2),umbra*max(blood,step(.001,abs(slide)))*lit);
		col=mix(col,face,seen*(1.-smoothstep(.86,1.,r2)));
	}
	col+=vec3(.55,.13,.04)*exp(-r2*.16)*blood*.32*night;
	if(omen>.5){
		vec2 s=(SCREEN_UV-mix(vec2(.72,.16),vec2(.5,.27),grand))*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.)/mix(.042,.085,grand);
		float r=length(s);
		float total=1.-smoothstep(.0,.16,abs(slide));
		float turnd=atan(s.y,s.x);
		float rays=texture(vapour,vec2(turnd*.32,.31)).r*.7+texture(vapour,vec2(turnd*.95,.77)).r*.3;
		float corona=exp(-(max(r,1.)-1.)*mix(3.4,.85,rays*rays*1.6));
		// A sunset all the way around the horizon.
		col+=vec3(.75,.34,.14)*exp(-max(limb,0.)*2.2)*(1.-smoothstep(.1,.9,abs(slide)))*.55;
		col=mix(col,vec3(1.,.97,.88),(1.-smoothstep(.96,1.02,r))*(1.-total*.999));
		col+=vec3(1.,.93,.78)*corona*mix(.55,.95,total);
		vec2 q2=s-vec2(slide*2.1,-slide*.35);
		float moon=1.-smoothstep(1.0,1.03,length(q2)/1.02);
		col=mix(col,vec3(.012,.016,.03),moon*(1.-smoothstep(.9,1.3,r)*(1.-total)));
		// The last bead of sunlight before and after.
		float bead=smoothstep(.02,.06,abs(slide))*(1.-smoothstep(.06,.2,abs(slide)));
		col+=vec3(1.,.95,.85)*bead*exp(-length(s-vec2(-sign(slide),sign(slide)*.16))*5.)*3.;
	}
	col+=vec3(.72,.78,1.)*flash*(.35+.65*smoothstep(.3,.8,cloud));
	ALBEDO=col*air_tone;
	ALPHA=density*(1.-night*.33*(1.-omen));
}
