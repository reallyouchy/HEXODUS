shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, depth_prepass_alpha;
// The prepass lets the solid deck and walls hide each other from any side, so no wall shows through.
// Unexplored cells sit under a cloud deck. UV holds (cell, neighbor); UV2.x is 1 at a cell center.
uniform float night;
uniform float golden;
uniform float season;
uniform float reveal=0.;
uniform float weather=.22;
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
uniform sampler2D vapor : repeat_enable, filter_linear;
uniform vec4 fronts[16];
uniform float kinds[16];
varying vec3 p;
varying float edge;
varying float wall;
varying flat ivec2 cells;
vec4 cell_data(int id){return texelFetch(state,ivec2(id%64,id/64),0);}
float puff(vec3 q){
	vec3 a=abs(normalize(q));a*=a;
	vec2 wind=vec2(TIME*.004,0.);
	return dot(a,vec3(texture(vapor,q.yz*.27+wind).r,texture(vapor,q.xz*.27+wind).r,texture(vapor,q.xy*.27+wind).r));
}
void vertex(){
	p=VERTEX;
	edge=UV2.x;
	wall=UV2.y;
	cells=ivec2(int(UV.x+.5),int(UV.y+.5));
}
void fragment(){
	float hidden=1.-cell_data(cells.x).r;
	float other=1.-cell_data(cells.y).r;
	if(reveal>.5)hidden=0.;
	float f=puff(p);
	float soft;
	if(wall>.5){
		// Walls only stand on the boundary between hidden and explored cells.
		if(hidden<.5||other>.5)discard;
		soft=1.;
	}
	else if(hidden>.5)soft=1.;
	else {
		float billow=puff(p*3.1);
		float margin=other*(1.-smoothstep(.03,.53,edge+.33*(billow-.5)));
		soft=max(margin,smoothstep(1.-weather,1.-weather+.18,f+.12*sin(dot(p,vec3(.3,.2,.4))+TIME*.05))*.65);
	}
	// Weather fronts: banded rain, dark storms with lightning, snow decks and spiral cyclones.
	float storm=0.;
	float dark=0.;
	float flash=0.;
	if(hidden<.5){
		vec3 n=normalize(p);
		for(int i=0;i<16;i++){
			if(kinds[i]<-.5)continue;
			vec3 c=fronts[i].xyz;
			float r=fronts[i].w;
			float d=acos(clamp(dot(n,c),-1.,1.));
			if(d>r*1.25)continue;
			float t=d/r;
			vec3 e1=normalize(cross(c,vec3(.0013,1.,.0007)));
			vec3 e2=cross(c,e1);
			float ang=atan(dot(n,e2),dot(n,e1));
			float dens;
			int k=int(kinds[i]+.5);
			if(k==3){
				float arm=.5+.5*sin(ang*2.+t*11.-TIME*.7);
				dens=smoothstep(1.15,.25,t)*(.45+.55*arm)*smoothstep(.05,.16,t);
				dark=max(dark,dens*.75);
			}else{
				dens=smoothstep(1.2,.3,t)*(.55+.45*smoothstep(.2,.8,f+.25*sin(ang*3.+TIME*.2)));
				if(k==1){
					dark=max(dark,dens*.85);
					float h=fract(sin(floor(TIME*5.)+float(i)*13.1)*43758.5);
					flash=max(flash,step(.93,h)*dens*smoothstep(.6,.2,t));
				}else if(k==0){dark=max(dark,dens*.45);}
			}
			storm=max(storm,dens);
		}
	}
	// Fronts read as broken, darker cloud bands over the land below, never a white-out.
	soft=max(soft,min(.82,storm*(.5+.45*smoothstep(.3,.8,f))));
	if(soft<.02)discard;
	float light=pow(abs(dot(normalize(NORMAL),VIEW)),1.4);
	vec3 cloud=mix(vec3(.80,.84,.90),vec3(.98,.99,1.),smoothstep(.12,.88,f));
	float texture_detail=.52*f+.32*puff(p*3.7)+.16*puff(p*9.4);
	cloud=mix(vec3(.45,.55,.69),vec3(1.,.935,.83),smoothstep(.15,.85,texture_detail));
	if(wall>.5)cloud*=.92+.08*edge;
	vec3 deck=mix(vec3(.82,.85,.9),vec3(.32,.35,.42),clamp(dark/max(storm,.01),0.,1.)*smoothstep(.25,.8,storm));
	cloud=mix(cloud,deck,smoothstep(.05,.5,storm));
	float winter=-sin(season)*sign(p.y)*smoothstep(.12,.72,abs(normalize(p).y));
	cloud=mix(cloud,vec3(.69,.78,.91),.24*max(0.,winter));
	cloud=mix(cloud,vec3(1.,.59,.37),golden*.52*smoothstep(.39,.77,texture_detail));
	cloud*=.86+.23*smoothstep(.2,.7,texture_detail);
	cloud+=vec3(.9,.92,1.)*flash;
	ALBEDO=cloud*(.91+.09*light)*(1.-.54*night*(1.-flash));
	// Clouds over explored land thin out where they sit in front of what the camera is looking
	// at; the edges of the view keep them. The fog-of-war deck stays solid.
	float centre=length(SCREEN_UV-vec2(.5,.55));
	float see=mix(.22,1.,smoothstep(.1,.42,centre));
	ALPHA=soft*(hidden>.5?1.:see);
}
