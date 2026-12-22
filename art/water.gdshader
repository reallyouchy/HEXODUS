shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, specular_schlick_ggx, shadows_disabled;
// Sea and lake surface. UV2.x is the local water depth, UV2.y marks sea ice.
uniform float night;
uniform float reveal=0.;
varying flat float visibility;
uniform float season;
uniform float storm=0.;
uniform float golden=0.;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
varying vec3 place;
varying float depth;
varying flat float habitat;
varying float ice;
varying vec3 up_v;
varying float inner;
varying float other_hab;
varying float cliff_v;
float h3w(vec3 p){p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
float vn3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(mix(h3w(i),h3w(i+vec3(1,0,0)),f.x),mix(h3w(i+vec3(0,1,0)),h3w(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(h3w(i+vec3(0,0,1)),h3w(i+vec3(1,0,1)),f.x),mix(h3w(i+vec3(0,1,1)),h3w(i+vec3(1,1,1)),f.x),f.y),f.z);}
bool hab_clear(float h){return (h>.5 && h<3.5) || h>5.5;}
vec3 hab_col(float h,vec3 col,float bed,float shoal,float dpth,vec2 fleck,float brk){
	if(h<.5)return col;
	if(h<1.5)return mix(col,mix(vec3(.09,.71,.69),vec3(.91,.58,.32),smoothstep(.58,.86,bed)),.72*shoal);
	if(h<3.5)return mix(col,h<2.5?vec3(.035,.21,.18):vec3(.15,.48,.30),.67*shoal);
	if(h<4.5)return col;
	if(h>7.5)return mix(vec3(.09,.23,.23),vec3(.31,.49,.36),bed);
	if(h>6.5){
		float silt=smoothstep(.24,.81,bed+.14*fleck.y+.09*sin(dpth*58.+brk*7.));
		return mix(vec3(.09,.48,.43),vec3(.74,.59,.32),silt*.83);
	}
	if(h>5.5)return mix(col,vec3(.10,.36,.26),.42+.36*shoal);
	return mix(col,vec3(.14,.39,.53),.32+.22*shoal);
}
void vertex(){
	place=VERTEX;
	int id=int(UV.x+.5);
	visibility=(reveal<.5 && texelFetch(state,ivec2(id%64,id/64),0).g<.5)?0.:1.;
	depth=UV2.x;
	habitat=UV.y;
	ice=UV2.y;
	inner=COLOR.r;
	other_hab=COLOR.g;
	cliff_v=COLOR.b;
	float wave=sin(dot(VERTEX,vec3(5.1,3.7,4.3))+TIME*1.3)*.5+sin(dot(VERTEX,vec3(-3.3,6.1,2.2))+TIME*1.7)*.5;
	VERTEX+=normalize(VERTEX)*wave*.004*smoothstep(.0,.05,depth);
	up_v=normalize((MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz);
}
void fragment(){
	vec3 dir=normalize(place);
	float t=TIME;
	vec3 q=place*9.;
	vec3 g=vec3(cos(q.x*1.3+t*1.1)*1.3,cos(q.y*1.7+t*1.4)*1.1,cos(q.z*1.5-t*1.2)*1.2)+vec3(cos(q.y*3.1-t*2.)*.6,cos(q.z*2.7+t*1.7)*.6,cos(q.x*3.3+t*1.9)*.6);
	vec3 gv=(VIEW_MATRIX*MODEL_MATRIX*vec4(g-dir*dot(g,dir),0.)).xyz;
	vec3 axis=dir*dir;
	vec2 wind=vec2(t*.027,-t*.012);
	vec3 uvw=place*1.32;
	vec2 fleck=texture(ripples,uvw.yz+wind).rg*axis.x+texture(ripples,uvw.xz+wind).rg*axis.y+texture(ripples,uvw.xy+wind).rg*axis.z-.5;
	vec3 n=normalize(up_v);
	NORMAL=normalize(n+gv*.048+vec3(fleck,0.)*(.28+storm*.25));
	float chill=1.-smoothstep(.24,.8,ice);
	vec3 shallow=mix(vec3(.19,.5,.5),vec3(.34,.51,.57),chill);
	vec3 mid=mix(vec3(.04,.26,.34),vec3(.14,.29,.4),chill);
	vec3 deep=vec3(.022,.085,.16);
	// Open-ocean swell bands and slow current streaks keep deep water from reading flat.
	float current=vn3(place*1.9+vec3(t*.01,0.,t*.006))*.65+vn3(place*5.3)*.35;
	deep*=.8+.42*current;
	vec3 col=mix(shallow,mid,smoothstep(.0,.09,depth));
	// A broad ramp with drift so the open sea never shows the tile pattern of the sea floor.
	col=mix(col,deep,smoothstep(.05,.42,depth+.08*(current-.5)));
	// The abyss darkens with depth itself, not by tile.
	col=mix(col,vec3(.012,.04,.105),.45*smoothstep(.35,.8,depth+.1*(current-.5)));

	// Surf: broken bands of foam rolling in to the shore, a bright wash at the waterline,
	// and scattered whitecaps further out.
	float brk=vn3(place*59.+vec3(t*.3,0.,0.));
	// Water habitats blend into their neighbors: each vertex mixes its own habitat with the
	// one across the nearest edge, meeting at 50/50 on the shared edge, so mangroves, swamps,
	// estuaries, reefs and open water fade into one another with no hard boundary.
	float bed=vn3(place*13.)*.72+brk*.28;
	float shoal=smoothstep(.35,.72,bed+.08*fleck.x);
	float hf=.5*(1.-smoothstep(0.,.7,inner*(1.+1.1*(bed-.5))));
	float other_h=floor(other_hab*10.+.5);
	col=mix(hab_col(habitat,col,bed,shoal,depth,fleck,brk),hab_col(other_h,col,bed,shoal,depth,fleck,brk),hf);
	// Surf breaks in broken, irregular lines (never even rings): the phase wanders with
	// along-shore noise and the sets come and go.
	float drift=vn3(place*7.+vec3(0.,t*.05,0.));
	float bands=smoothstep(.62,.92,sin(depth*360.-t*2.1+drift*9.+brk*5.+fleck.x*2.)*.5+.5)*smoothstep(.3,.7,drift+.2*brk);
	float foam=(1.-smoothstep(.0,.026,depth))*bands*(.4+.6*brk);
	foam+=(1.-smoothstep(.0,.006,depth))*(.55+.35*brk);
	foam+=smoothstep(.9,.97,vn3(place*55.+vec3(0.,t*.4,t*.2)))*smoothstep(.03,.12,depth)*.18;
	foam*=mix(habitat>7.5?.08:1.,other_h>7.5?.08:1.,hf);
	float swell=smoothstep(.14,.35,depth);
	float line=sin(dot(place,vec3(51.,23.,38.))+t*1.55+brk*6.+fleck.x*2.);
	float whitecaps=smoothstep(.88,1.,line)*smoothstep(.61,.88,brk+storm*.17+fleck.y*.26);
	foam+=whitecaps*swell*.64;
	col+=vec3(.014,.048,.062)*swell*(.5+.5*line);
	// Sea cliffs: heavier white water and spray against the rock.
	foam+=cliff_v*(1.-smoothstep(.0,.05,depth))*(.35+.65*smoothstep(.4,.9,brk+.3*sin(t*1.7+drift*8.)));
	float lat=abs(dir.y);
	float winter=(-sin(season)*sign(place.y));
	float frozen=ice>1.5?1.:1.-smoothstep(.04,.1,ice-(habitat>7.5?.24:.145)*max(0.,winter)*smoothstep(.27,.68,lat));
	col=mix(col,vec3(.93,.97,1.),clamp(foam,0.,1.)*.75);
	// Sea ice: floes split by dark leads, pressure ridges, snow on top, a blue-green edge
	// where the shelf meets open water.
	// Pack ice breaks up toward open water into separate floes instead of ending at a hex edge.
	float floes=vn3(place*21.)*.6+vn3(place*63.)*.4;
	if(ice>1.5 && other_h<8.5)frozen*=smoothstep(.42,.52,floes+inner*.75-.2);
	// A few narrow dark leads, not a mesh of cracks.
	float leads=1.-(1.-smoothstep(.0,.012,abs(vn3(place*9.)-.5)))*smoothstep(.55,.7,vn3(place*3.));
	float ridge_i=smoothstep(.85,.98,abs(sin(dot(place,vec3(130.,70.,90.))+floes*6.)));
	vec3 icec=mix(vec3(.74,.85,.9),vec3(.93,.95,.97),smoothstep(.3,.8,floes));
	icec=mix(vec3(.16,.3,.36),icec,leads);
	icec+=vec3(.06)*ridge_i;
	float edge_ice=frozen*(1.-smoothstep(.5,.9,frozen+inner*.3));
	icec=mix(icec,vec3(.42,.7,.74),edge_ice*.5);
	col=mix(col,icec,frozen);
	float orbit=smoothstep(7.,22.,length(VERTEX));
	col=mix(col,mix(vec3(dot(col,vec3(.3,.59,.11))),col,.7)*vec3(.85,.95,1.05),orbit*(1.-frozen));
	if(visibility<.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
	ALBEDO=col*(1.-.35*night);
	ROUGHNESS=mix(.08,.6,frozen);
	SPECULAR=.7;
	ALPHA=mix(mix(.64,.96,smoothstep(.0,.1,depth)),1.,frozen);
	float shallow_a=mix(.32,.68,smoothstep(.01,.145,depth))+foam*.16;
	ALPHA=mix(hab_clear(habitat)?shallow_a:ALPHA,hab_clear(other_h)?shallow_a:ALPHA,hf);
	ALPHA=mix(clamp(ALPHA,.28,1.),1.,max(frozen,orbit*.45));
	float fres=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);
	EMISSION=mix(vec3(.26,.42,.61),vec3(1.,.71,.42),smoothstep(.12,.84,VIEW.x+gv.x*.13))*fres*.8*(1.-night);
	// Long, broken sunset reflection. Sheltered lakes catch more of the sky.
	float path=exp(-13.*abs(VIEW.x+.21+.10*fleck.x+.025*gv.x));
	float glow=path*(.22+smoothstep(.38,.85,brk+fleck.y))*(.32+fres);
	EMISSION+=vec3(1.,.52,.23)*glow*golden*(1.-frozen)*(1.-storm);
	float sparks=smoothstep(.69,.93,brk+.38*fleck.x+.23*fleck.y);
	EMISSION+=vec3(1.,.87,.64)*sparks*(.09+.68*fres)*(1.-night*.9)*(1.-frozen);
}
