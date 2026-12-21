shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never;
// View from inside the atmosphere. The tangent to the planet defines the limb.
uniform float night;
uniform float chill;
uniform float lunar;
uniform float storm;
uniform float density;
uniform float golden;
uniform float dawn;
uniform float phase;
uniform float moon_up;
uniform float flash=0.;
uniform sampler2D vapour : repeat_enable, filter_linear;
void vertex(){POSITION=vec4(VERTEX.xy,-.9999,1.);}
void fragment(){
	vec4 q=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,1.,1.);
	vec3 ray=normalize((INV_VIEW_MATRIX*vec4(q.xyz,0.)).xyz);
	vec3 eye=CAMERA_POSITION_WORLD;
	float limb=length(cross(eye,ray))-10.;
	float up=clamp(limb*.97,0.,1.);
	float east=smoothstep(-.42,.52,ray.x);
	float cloud=texture(vapour,ray.xz*vec2(1.24,3.4)+vec2(TIME*.003,.07)).r;
	cloud+=texture(vapour,ray.xz*vec2(3.4,8.)-TIME*.001).r*.32;
	vec3 glow=mix(vec3(.91,.78,.67),vec3(1.,.65,.35),east);
	glow=mix(glow,vec3(.98,.61,.65),dawn*.71);
	vec3 zenith=mix(vec3(.25,.48,.74),vec3(.27,.3,.55),golden*.6);
	vec3 sky=mix(mix(vec3(.78,.85,.92),glow,golden),zenith,pow(smoothstep(.0,1.25,up),.75));
	sky=mix(sky,mix(vec3(.87,.845,.85),glow,golden),smoothstep(.48,.9,cloud)*.86);
	float gilding=exp(-length((SCREEN_UV-vec2(.82,.085))*vec2(3.6,2.)) * 2.5);
	sky+=vec3(.54,.19,.025)*golden*gilding;
	sky=mix(sky,vec3(.26,.32,.43)+cloud*.19,storm*.89);
	sky=mix(sky,vec3(.69,.79,.93),chill*.29);
	float strands=texture(vapour,ray.xz*vec2(6.,19.)+TIME*.0015).r;
	sky+=vec3(.17,.11,.068)*smoothstep(.4,.77,cloud)*strands*golden;
	vec3 moonlight=mix(vec3(.035,.055,.13),vec3(.14,.20,.34),lunar);
	vec3 col=mix(sky,moonlight+(.035+.09*lunar)*cloud,night);
	// The moon: its phase follows the turn (8 phases), it rides high at midnight and low at twilight and dawn.
	vec2 at=vec2(.2,mix(.42,.12,moon_up));
	vec2 d=(SCREEN_UV-at)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.)/.034;
	float r2=dot(d,d);
	float seen=mix(.3,1.,night)*(1.-storm*.88)*(1.-smoothstep(.55,.95,cloud)*.6);
	col+=vec3(.36,.42,.58)*exp(-r2*.09)*lunar*night*.22*seen;
	if(r2<1.){
		vec3 n=vec3(d.x,-d.y,sqrt(1.-r2));
		vec3 l=vec3(sin(phase),0.,-cos(phase));
		float lit=smoothstep(-.05,.09,dot(n,l));
		float maria=texture(vapour,d*.21+vec2(.3,.6)).r;
		vec3 face=mix(vec3(.1,.12,.17)*(1.-night*.4)+sky*.25*(1.-night),vec3(1.,.96,.86)*(.82+.18*maria),lit);
		col=mix(col,face,seen*(1.-smoothstep(.86,1.,r2)));
	}
	col+=vec3(.72,.78,1.)*flash*(.35+.65*smoothstep(.3,.8,cloud));
	ALBEDO=col;
	ALPHA=density*(1.-night*.33);
}
