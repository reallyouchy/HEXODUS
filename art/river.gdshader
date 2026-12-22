shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, specular_disabled;
// River ribbons. UV.x crosses the channel, UV.y runs downstream; UV2.x is relative discharge,
// UV2.y how steeply this stretch falls (rapids and white water where it is steep).
uniform float night;
varying float steep;
float h21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y);}
varying float climate;
varying vec3 point;
uniform float season;
uniform sampler2D state : filter_nearest;
uniform float reveal=0.;
varying flat float visibility;
void vertex(){steep=UV2.y;climate=COLOR.r;point=VERTEX;
	int id=int(floor(UV.x*.5+.01));
	UV.x=mod(UV.x,2.);
	vec2 info=texelFetch(state,ivec2(id%64,id/64),0).rg;
	visibility=(reveal<.5 && info.g<.5)?0.:1.;
	if(reveal<.5 && info.r<.5)VERTEX=vec3(0.);
	else{
		// Depth offset toward the eye: the terrain mesh is a coarser triangulation than the
		// sampled ground, so a facet between bank vertices can sit a hair above the water.
		vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz-VERTEX;
		VERTEX+=normalize(eye)*min(.03,length(eye)*.006);
	}
}
void fragment(){
	float across=abs(UV.x-.5)*2.;
	vec2 q=vec2(UV.x*6.,UV.y*22.-TIME*(1.6+steep*4.));
	float ripple=n2(q)*.6+n2(q*2.3+3.)*.4;
	vec3 deep=mix(vec3(.28,.43,.56),vec3(.09,.40,.46),climate);
	if(COLOR.b>.75)deep=mix(vec3(.05,.19,.35),vec3(.025,.29,.34),climate);
	vec3 shallow=vec3(.39,.58,.56);
	vec3 col=mix(deep,shallow,smoothstep(.2,1.,across)*.8+ripple*.15);
	if(COLOR.b>.12 && COLOR.b<.34)col=mix(col,vec3(.33,.54,.46),.37);
	if(COLOR.b>.68 && COLOR.b<.86)col=mix(col,vec3(.70,.55,.31),.29+.38*ripple);
	// Sky glint on the moving surface.
	col+=vec3(.9,.75,.55)*pow(ripple,6.)*.35;
	float foam=smoothstep(.54,.97,ripple+steep*.27-across*.14)*smoothstep(.26,.89,steep);
	foam=max(.73*foam,smoothstep(.8,.98,across)*(.25+.5*ripple));
	foam*=COLOR.g;
	if(COLOR.a>.5){
		float silk=n2(vec2(UV.x*38.,UV.y*9.-TIME*4.4));
		foam=max(foam,smoothstep(.18,.73,steep)*(.58+.42*silk));
	}
	col=mix(col,vec3(.92,.95,.93),foam);
	float freeze=1.-smoothstep(.075,.18,climate+.06*steep-.18*max(0.,(-sin(season)*sign(point.y))));
	col=mix(col,vec3(.67,.81,.9)+.11*n2(point.xy*65.),freeze);
	EMISSION=vec3(.37,.52,.63)*(.24+.36*foam)*(1.-night*.85);
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	ALBEDO=col*(1.-.4*night);
	ROUGHNESS=mix(.12,.6,foam);
	// Toward the mouth the banks feather out and the current calms into the sea.
	float mouth=1.-COLOR.g;
	ALPHA=(1.-smoothstep(.72-.45*mouth,1.,across+.23*(ripple-.5)))*.97*COLOR.g*COLOR.g*(3.-2.*COLOR.g);
	if(COLOR.b>.4 && COLOR.b<.6){
		float h=UV.x+.095*n2(vec2(UV.y*6.,UV.x*2.));
		float band=.5+.5*sin(48.*h+sin(h*23.));
		float flutes=n2(vec2(UV.y*82.,h*3.));
		vec3 wall=mix(vec3(.30,.14,.115),vec3(.78,.46,.27),.47*h+.3*flutes+.23*band);
		wall*=.57+.43*smoothstep(.0,.56,h);
		ALBEDO=wall*(.74+.26*visibility);
		EMISSION=wall*.1*(1.-night);
		ALPHA=1.;
		ROUGHNESS=.95;
	}
}
