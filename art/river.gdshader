shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, specular_schlick_ggx, shadows_disabled;
// Rivers. UV.x is the cell and the place across the channel (-1..1 is water, out to 1.9 is bank);
// UV.y runs downstream without a break from source to sea. UV2: discharge, steepness.
// COLOR: climate, strength (fades at the mouth), kind (navigable 1, estuary .77, delta arm .22), white water.
uniform float night;
uniform float golden=0.;
uniform float season;
uniform sampler2D state : filter_nearest;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
uniform float reveal=0.;
varying float across;
varying float run;
varying vec3 point;
varying vec3 up_v;
varying flat float visibility;
float h21(vec2 p){p=fract(p*vec2(.1031,.1030));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y);}
void vertex(){
	int id=int(floor(UV.x/8.));
	across=UV.x-float(id)*8.-2.;
	run=UV.y;
	point=VERTEX;
	vec2 info=texelFetch(state,ivec2(id%64,id/64),0).rg;
	visibility=(reveal<.5 && info.g<.5)?0.:1.;
	if(reveal<.5 && info.r<.5)VERTEX=vec3(0.);
	else{
		// Nudge toward the eye: the land between two sampled points can bulge a hair above the water.
		vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz-VERTEX;
		VERTEX+=normalize(eye)*min(.034,length(eye)*.007);
	}
	up_v=normalize((MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz);
}
void fragment(){
	float climate=COLOR.r;
	float big=step(.9,COLOR.b);
	float estuary=step(.6,COLOR.b)*(1.-big);
	float white=COLOR.a;
	float steep=UV2.y;
	float wide=mix(1.,3.2,big);
	float s=abs(across);
	// Two layers of ripples slide downstream, the middle faster than the edges.
	float pace=mix(.5,.32,big)+white*1.6;
	float lag=s*s*.22;
	vec2 q=vec2(across*wide*.16,run*.55);
	vec2 r1=texture(ripples,q+vec2(0.,-TIME*pace*.10+lag)).rg-.5;
	vec2 r2=texture(ripples,q*2.7+vec2(.37,-TIME*pace*.21+lag)).rg-.5;
	vec2 fleck=r1+r2*.6;
	float streak=n2(vec2(across*wide*9.+fleck.x*3.,run*7.-TIME*(2.+white*7.)));
	float grit=n2(point.xy*43.+point.z*37.);
	float wander=.10*(n2(vec2(run*3.1,sign(across)*7.))-.5)+.05*(grit-.5);
	float shore=s+wander*(1.-.4*big);
	float deepness=1.-smoothstep(.15,.95,shore);
	// Colours: peaty amber shallows over gravel, bottle green into slate blue where it runs deep.
	vec3 gravel=mix(vec3(.36,.31,.23),vec3(.58,.51,.39),grit);
	vec3 shallow=mix(vec3(.20,.31,.27),gravel,.38);
	vec3 deep=mix(vec3(.10,.22,.28),vec3(.045,.20,.20),climate);
	deep=mix(deep,vec3(.025,.135,.185),big);
	vec3 col=mix(shallow,deep,deepness);
	col=mix(col,vec3(.56,.45,.27),estuary*(.25+.4*n2(vec2(run*5.,across*4.))));
	if(COLOR.b>.12&&COLOR.b<.34)col=mix(col,vec3(.24,.37,.29),.35);
	col*=.94+.16*(fleck.x+fleck.y);
	// White water: threads at rapids, a veil over drops, a boil and lace of foam below them.
	float lace=smoothstep(.45,.85,streak*.6+n2(vec2(across*wide*17.,run*19.-TIME*3.))*.4+white*.35);
	float veil=smoothstep(.25,.7,steep)*(.62+.38*n2(vec2(across*wide*30.,run*4.-TIME*6.)));
	float foam=max(veil,lace*smoothstep(.04,.5,white)*1.1);
	foam=max(foam,(1.-smoothstep(.0,.09,abs(shore-.86)))*smoothstep(.45,.8,streak)*(.25+.6*white));
	foam=clamp(foam,0.,1.)*COLOR.g;
	col=mix(col,vec3(.90,.94,.95),foam*.92);
	float freeze=1.-smoothstep(.075,.18,climate+.06*steep-.18*max(0.,(-sin(season)*sign(point.y))));
	vec3 ice=mix(vec3(.55,.70,.79),vec3(.86,.92,.95),n2(point.xy*22.+point.z*9.));
	col=mix(col,ice,freeze);
	// Damp gravel and mud between the water and the grass, dissolving into the land.
	float bank=smoothstep(.93,1.02,shore);
	vec3 mud=mix(gravel*.72,vec3(.27,.25,.16),.4)*(.8+.35*grit);
	col=mix(col,mud,bank);
	float water=(1.-bank)*(1.-freeze*.8);
	float a=mix(.80,.97,max(deepness,foam));
	a=mix(a,.78*(1.-smoothstep(1.02,1.12+.55*n2(vec2(run*4.7,across*2.)),shore)),bank);
	ALPHA=a*COLOR.g*COLOR.g*(3.-2.*COLOR.g);
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	ALBEDO=col*(1.-.3*night);
	vec3 n=normalize(up_v+vec3(fleck,0.)*(.34+.5*white)*water);
	NORMAL=n;
	ROUGHNESS=mix(.85,mix(.10,.5,foam),water);
	SPECULAR=.6*water;
	// The sky in the water: strongest at a glance, warm when the sun is low.
	float fres=.04+.96*pow(1.-clamp(dot(n,VIEW),0.,1.),4.);
	vec3 sky=mix(vec3(.42,.58,.74),vec3(1.,.66,.40),golden);
	EMISSION=(sky*fres*.75*(1.-foam*.7)+vec3(1.,.72,.42)*golden*smoothstep(.0,.6,fleck.x+fleck.y)*(.12+fres)*.6)*water*(1.-night*.88)*(visibility*.6+.4);
}
