shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx;
// Everything people build, plus animals and deposits. UV.x is a surface code from tools/shapes.py,
// UV.y a motion, UV2 that motion's pivot height and phase.
uniform float night;
uniform float breeze=1.;
uniform float season;
uniform float gait=1.;
// Creatures that go about by themselves walk a ring this wide, in tile widths, so many times a second; restless ones never stop.
uniform float roam=0.;
uniform float pace=0.;
uniform float restless=0.;
uniform float cell_width=1.;
uniform float lone=0.;
// The hide of a figure met face to face.
uniform float hide=0.;
uniform float strange=0.;
uniform vec3 lone_ground : source_color=vec3(.4,.42,.28);
uniform float detail=1.;
uniform sampler2D site_tex : filter_nearest;
uniform sampler2D wood_tex : filter_nearest;
varying vec3 local_pos;
varying vec3 local_n;
varying flat float code;
varying flat float seed;
varying flat float memory;
varying flat float powered;
// Life from under another star: an instance colour with an alpha of two says so.
varying flat float other;
varying vec3 ground;
varying float snow;
varying float rise;
varying float flood;
varying vec3 world_at;
// While a wonder is being raised: where it stands in the world, the height it has reached, which way is up and how wide its site is.
uniform vec4 raising=vec4(0.,0.,0.,-1.);
uniform vec4 raising_up=vec4(0.,1.,0.,0.);
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
// Ready-made random values, 64 to a side; the card blends between them for us.
global uniform sampler3D lattice : repeat_enable, filter_linear;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}
void vertex(){
	code=floor(UV.x+.5);
	float motion=floor(UV.y+.5);
	float r=INSTANCE_CUSTOM.r+.5;
	bool site=lone<.5;
	seed=site?mod(floor(r/4.),16.)/15.:.5;
	int id=int(INSTANCE_CUSTOM.b+.5)+2048*int(floor(r/64.));
	vec4 land=site?texelFetch(site_tex,ivec2(id%64,id/64),0):vec4(lone_ground,0.);
	vec4 wood=site?texelFetch(wood_tex,ivec2(id%64,id/64),0):vec4(0.,.5,0.,1.);
	ground=land.rgb;
	memory=site?INSTANCE_CUSTOM.g:0.;
	// The instance colour carries how much electric light this place has.
	powered=site?step(.5,1.-COLOR.a):1.;
	other=site?step(1.5,COLOR.a):strange;
	COLOR.a=min(COLOR.a,1.);
	float lat=wood.g*2.-1.;
	float winter=max(0.,-sin(season)*sign(lat));
	snow=site?max(max(smoothstep(-.06,.045,-INSTANCE_CUSTOM.a+.34*winter*smoothstep(.34,.82,abs(lat))),smoothstep(.26,.76,winter*smoothstep(.5,.9,abs(lat))*land.a)),wood.b*.92):0.;
	// Pieces drawn out to fit their place keep courses and boards of the usual size.
	vec3 drawn=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	local_pos=VERTEX*drawn/max(1e-6,drawn.y);
	local_n=NORMAL;
	float t=TIME*breeze;
	float arc=0.,step_=gait;
	if(roam>0.){
		float k=t*pace*(.8+.4*seed)+seed*61.+fract(dot(MODEL_MATRIX[3].xyz,vec3(7.1,3.7,5.3)))*17.;
		float go=fract(k);
		arc=restless>.5?go*6.28318:1.7*mod(floor(k),1024.)+1.7*smoothstep(.4,1.,go);
		step_=restless>.5?1.:smoothstep(.42,.52,go)*(1.-smoothstep(.88,.98,go))*.8;
	}
	if(motion==1.){
		// Sails and turbine blades turn about z at the pivot height.
		float a=t*(1.+UV2.y)+seed*6.283;
		vec2 p=VERTEX.xy-vec2(0.,UV2.x);
		mat2 m=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
		VERTEX.xy=m*p+vec2(0.,UV2.x);
		NORMAL.xy=m*NORMAL.xy;
	}else if(motion==2.){
		float a=sin(t*7.5+UV2.y+seed*40.)*.5*step_;
		float k=clamp((UV2.x-VERTEX.y)/max(.001,UV2.x),0.,1.);
		VERTEX.z+=a*k*UV2.x;
		VERTEX.y+=(1.-cos(a))*k*UV2.x+max(0.,cos(t*7.5+UV2.y+seed*40.))*.05*step_*k*UV2.x;
	}else if(motion==3.){
		// Grazing: the head dips and lifts in slow turns. Runners keep it up.
		float dip=smoothstep(.1,.7,sin(t*.42+seed*37.))*(1.-step_);
		float a=(dip*.95+.05*sin(t*1.9+seed*9.)+step_*.07*sin(t*15.+seed*40.));
		vec2 p=vec2(VERTEX.z-UV2.y,VERTEX.y-UV2.x);
		VERTEX.y=UV2.x+p.y*cos(a)-p.x*sin(a);
		VERTEX.z=UV2.y+p.x*cos(a)+p.y*sin(a);
	}else if(motion==4.){
		VERTEX.x+=sin(t*3.1+seed*30.)*.35*(UV2.x-VERTEX.y)*step(VERTEX.y,UV2.x);
	}else if(motion==5.){
		VERTEX.y+=UV2.x*sin(t*UV2.y+seed*6.283);
	}
	if(motion==7.)VERTEX.x+=UV2.x*sin(t*5.+UV2.y+seed*30.-VERTEX.z/max(.0001,UV2.x)*.45)*clamp(.35-VERTEX.z*12.,.1,1.);
	else if(motion==8.)VERTEX.y+=.5*(abs(VERTEX.x)-UV2.x)*step(UV2.x,abs(VERTEX.x))*sin(t*2.1+UV2.y+seed*20.);
	else if(motion==9.){
		// A whale's breath: up at once, then falling away, and nothing between.
		float breath=fract(t*.09+seed);
		VERTEX=mix(vec3(0.,UV2.x-.004,VERTEX.z),VERTEX,smoothstep(0.,.02,breath)*(1.-smoothstep(.05,.13,breath)));
	}
	if(other>.5&&motion==0.){
		// Rooted things lean and breathe in the wind, tops more than feet, each in its own time.
		float up=VERTEX.y*VERTEX.y*9.;
		VERTEX.x+=up*(.10*sin(t*1.1+seed*20.)+.04*sin(t*2.7+seed*50.+VERTEX.z*30.));
		VERTEX.z+=up*.07*sin(t*.9+seed*31.);
	}
	if(roam>0.){
		float ring=roam*cell_width/max(1e-6,drawn.y);
		float ca=cos(arc),sa=sin(arc);
		VERTEX.x-=ring;
		VERTEX.xz=vec2(ca*VERTEX.x+sa*VERTEX.z,ca*VERTEX.z-sa*VERTEX.x);
		VERTEX.x+=ring;
		NORMAL.xz=vec2(ca*NORMAL.x+sa*NORMAL.z,ca*NORMAL.z-sa*NORMAL.x);
	}
	rise=VERTEX.y;
	flood=motion==6.?UV2.x:0.;
	world_at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float lines(float v,float w){float f=fwidth(v);v=abs(fract(v)-.5);return smoothstep(.5-w-f,.5-w+f,v)*(1.-smoothstep(.25,.7,f));}
// The nearest and next nearest of points strewn in space: the plates of a hide.
vec2 scales(vec3 p){
	p=mat3(vec3(.36,.48,-.8),vec3(-.8,.6,0.),vec3(.48,.64,.6))*p;
	p+=.7*vec3(vnoise(p*.6),vnoise(p*.6+31.),vnoise(p*.6+67.));
	vec3 c=floor(p),f=p-c,s=step(.5,f)*2.-1.;
	vec2 d=vec2(9.);
	for(int i=0;i<8;i++){
		vec3 o=vec3(float(i&1),float((i>>1)&1),float((i>>2)&1))*s;
		vec3 k=o+.12+.76*vec3(hash(c+o),hash(c+o+17.),hash(c+o+41.))-f;
		float l=length(k);
		if(l<d.x)d=vec2(l,d.x);else if(l<d.y)d.y=l;
	}
	return d;
}
void fragment(){
	vec3 fresh=vec3(0.);
	if(raising.w>=0.){
		vec3 d=world_at-raising.xyz;
		float h=dot(d,raising_up.xyz);
		if(length(d-raising_up.xyz*h)<raising_up.w){
			float edge=raising.w-h+.012*(vnoise(local_pos*90.)-.5);
			if(edge<0.)discard;
			fresh=vec3(1.,.62,.28)*exp(-edge*70.)*.5;
		}
	}
	vec3 n=abs(local_n);
	// Lift the baked shade and calm the paint so built things share the land's palette.
	vec3 col=pow(max(vec3(.0005),COLOR.rgb),vec3(.76));
	col=mix(vec3(dot(col,vec3(.3,.59,.11))),col,.86)*.94;
	vec2 q=n.y>.72?local_pos.xz:(n.x>n.z?local_pos.zy:local_pos.xy);
	float wall=1.-smoothstep(.5,.75,n.y);
	float px=max(length(dFdx(local_pos)),length(dFdy(local_pos)));
	float close=1.-smoothstep(.0012,.006,px);
	float grain=vnoise(local_pos*430.);
	float blotch=vnoise(local_pos*46.+seed*9.);
	float rough=.9;
	float metal=0.;
	vec3 glow=vec3(0.);
	col*=.9+.2*blotch;
	if(code==1.){
		vec2 b=q*vec2(62.,130.);
		b.x+=.5*mod(floor(b.y),2.);
		float joint=max(lines(b.y,.05),lines(b.x,.035));
		col*=1.-.3*joint*close;
		col*=1.+(hash(vec3(floor(b),3.))-.5)*.2*close;
		col*=1.-.22*smoothstep(.55,.9,vnoise(vec3(q*vec2(90.,14.),2.)))*wall;
	}else if(code==2.){
		// Pantiles run down the slope.
		float across=n.x>n.z?local_pos.z:local_pos.x;
		float down=local_pos.y*230.;
		col*=1.-.32*lines(across*150.,.16)*close-.18*lines(down,.1)*close;
		col*=.88+.3*hash(vec3(floor(across*150.),floor(down),4.))*close;
	}else if(code==3.){
		float plank=(n.y>.72?local_pos.x:local_pos.y)*170.;
		col*=1.-.34*lines(plank,.09)*close*(1.-min(max(other,hide),1.));
		col*=.88+.24*vnoise(vec3(local_pos.x*60.,local_pos.y*500.,local_pos.z*60.));
	}else if(code==4.||code==5.){
		// Windows are drawn, not modelled, so a skyline stays cheap.
		vec2 cell=code==4.?vec2(74.,58.):vec2(96.,70.);
		vec2 g=q*cell;
		vec2 f=fract(g);
		float id=hash(vec3(floor(g),floor(dot(sign(local_n),vec3(1.,2.,4.)))+seed*31.));
		vec2 aa=fwidth(g);
		vec2 lo=code==4.?vec2(.27,.22):vec2(.07,.1);
		vec2 hi=code==4.?vec2(.73,.78):vec2(.93,.9);
		float pane=smoothstep(lo.x-aa.x,lo.x+aa.x,f.x)*smoothstep(hi.x+aa.x,hi.x-aa.x,f.x)*smoothstep(lo.y-aa.y,lo.y+aa.y,f.y)*smoothstep(hi.y+aa.y,hi.y-aa.y,f.y);
		pane=mix(pane,(hi.x-lo.x)*(hi.y-lo.y),smoothstep(.35,.9,max(aa.x,aa.y)))*wall;
		vec3 glass=code==4.?vec3(.05,.06,.075):col*(.55+.5*id);
		glass=mix(glass,vec3(.42,.55,.68),.32*smoothstep(-.1,.8,local_n.y+.35)+.12*id);
		if(code==4.)col*=1.-.12*lines(g.y,.05)*close;
		col=mix(col*(code==5.?.72:1.),glass,pane*(code==4.?.86:.94));
		rough=mix(rough,.22,pane);
		float lit=step(powered>.5?.6:.8,fract(id*7.31+seed))*night;
		glow=mix(vec3(1.,.58,.22),mix(vec3(1.,.8,.5),vec3(.8,.9,1.),step(.85,id)),powered)*pane*lit*(.22+.5*id*id);
	}else if(code==6.){
		rough=.42;
		metal=.35;
		col*=.92+.16*grain;
	}else if(code==7.){
		float leaf=hash(floor(local_pos*vec3(300.)));
		col*=.72+.55*leaf*close+.25*(1.-close);
		rough=1.;
	}else if(code==8.){
		float w=sin(local_pos.x*190.+TIME*1.3*breeze)+sin(local_pos.z*230.-TIME*1.1*breeze)+sin((local_pos.y*260.+TIME*9.*breeze))*step(.5,wall);
		col=mix(col,vec3(.5,.66,.75),.14+.07*w);
		rough=.12;
	}else if(code==9.){
		float f=.8+.2*sin(TIME*9.*breeze+local_pos.y*80.+seed*9.);
		glow=col*(.35+1.7*night)*f;
	}else if(code==10.){
		col*=.8+.4*hash(floor(local_pos*vec3(260.,120.,260.)));
		rough=1.;
	}else if(code==11.){
		float fur=vnoise(local_pos*vec3(190.,260.,70.));
		col=pow(col,vec3(.86))*(.9+.4*fur);
		rough=1.;
	}else if(code==12.){
		float straw=vnoise(vec3(local_pos.x*420.,local_pos.y*60.,local_pos.z*420.));
		col*=.7+.5*straw;
		rough=1.;
	}else if(code==13.){
		float bed=vnoise(vec3(local_pos.x*30.,local_pos.y*150.+blotch*3.,local_pos.z*30.));
		col*=.72+.36*bed+.22*(grain-.5);
		col=mix(col,vec3(.24,.29,.12),smoothstep(.55,.9,local_n.y)*smoothstep(.45,.8,blotch)*.35*(1.-snow));
	}else if(code==14.)col=mix(col,ground,.45)*(.78+.4*vnoise(local_pos*160.));
	else if(code==15.)col*=.95+.08*grain;
	if(other>.5){
		// Living skin of another making: richer colour, a net of paler veins, and thin parts that let the light through.
		float lum=dot(col,vec3(.3,.59,.11));
		col=max(vec3(0.),mix(vec3(lum),col,1.38));
		float net=1.-smoothstep(.0,.13,abs(vnoise(local_pos*150.+seed*5.)-.5));
		float spot=smoothstep(.66,.74,vnoise(local_pos*210.+seed*17.));
		col*=1.16+.34*net*close;
		col=mix(col,col.brg*.6+vec3(.34),spot*.34*close);
		col*=mix(.74,1.14,smoothstep(-.7,.8,local_n.y));
		float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		edge*=edge;
		vec3 through=col*1.1+vec3(.05);
		glow+=through*edge*.42*(1.-.8*night)+col*.05*(1.-night);
		// After dark the veins and spots are what is seen of it.
		vec3 lamp=mix(col,col.gbr,.35)/max(.12,max(col.r,max(col.g,col.b)));
		glow+=lamp*night*(.5*spot+.22*net+.2*edge)*(.7+.3*sin(TIME*1.3+seed*40.));
	}
	if(max(other,hide)>.5){
		float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		edge*=edge;
		// Close to, hide shows its scales, plates their pits and sheen, fur its strands and cloth its weave.
		float near=1.-smoothstep(.00016,.0008,px);
		if(near>.02){
			float h2=0.;
			if(code==11.){
				h2=vnoise(local_pos*vec3(2600.,520.,2600.))+.5*vnoise(local_pos*vec3(900.,260.,900.));
				col*=mix(1.,.62+.5*h2,near);
			}else if(code==15.){
				vec2 w=q*5200.;
				h2=.5+.4*sin(w.x)*sin(w.y);
				col*=mix(1.,.86+.2*h2,near);
			}else if(code==3.){
				h2=vnoise(local_pos*vec3(1500.,240.,1500.))+.4*vnoise(local_pos*vec3(3600.,900.,3600.));
				col*=mix(1.,.6+.5*h2,near);
			}else if(code==6.){
				h2=.5*vnoise(local_pos*900.)+.25*vnoise(local_pos*2600.);
				col*=mix(1.,.86+.25*h2,near);
				rough=mix(rough,.24+.2*h2,near);
				glow+=(.5+.5*cos(6.283*(vec3(0.,.33,.67)+edge*1.1+blotch*.3)))*edge*.16*near;
			}else if(code==0.||code==7.){
				vec2 c=scales(local_pos*980.+seed*7.);
				float pore=vnoise(local_pos*2600.);
				float hide_=.2+.55*smoothstep(.35,.62,vnoise(local_pos*85.+3.));
				h2=(smoothstep(.0,.3,c.y-c.x)-.35*c.x)*hide_*.8+.25*pore;
				col*=mix(1.,(1.-.3*hide_*(1.-smoothstep(0.,.22,c.y-c.x)))*(.9+.2*pore),near);
				rough=mix(rough,.68+.25*pore,near);
			}
			if(detail>.5){
				vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX),e1=cross(dy,NORMAL),e2=cross(NORMAL,dx);
				float det2=dot(dx,e1);
				vec3 slant_=sign(det2)*(dFdx(h2)*e1+dFdy(h2)*e2)*.00042*length(dx)/max(1e-9,length(dFdx(local_pos)));
				NORMAL=normalize(abs(det2)*NORMAL-slant_*min(1.,abs(det2)*.8/max(1e-14,length(slant_)))*near);
			}
		}
	}
	// Relief: courses, tiles, boards and grain catch the light instead of being only painted on.
	if(detail>.5&&close>.03&&code!=8.&&code!=9.&&code!=7.&&code!=11.){
		float h=.35*grain+.25*blotch;
		if(code==1.){vec2 b=q*vec2(62.,130.);b.x+=.5*mod(floor(b.y),2.);h+=.55*(hash(vec3(floor(b),3.))*.5-max(lines(b.y,.07),lines(b.x,.05)));}
		else if(code==2.)h+=.9*abs(sin((n.x>n.z?local_pos.z:local_pos.x)*150.*3.1416));
		else if(code==3.)h-=.7*lines((n.y>.72?local_pos.x:local_pos.y)*170.,.1);
		else if(code==13.)h+=1.6*vnoise(vec3(local_pos.x*30.,local_pos.y*150.+blotch*3.,local_pos.z*30.))+.8*vnoise(local_pos*140.);
		else if(code==4.)h+=.5*smoothstep(.75,.9,rough);
		vec3 px_=dFdx(VERTEX),py_=dFdy(VERTEX);
		vec3 r1=cross(py_,NORMAL),r2=cross(NORMAL,px_);
		float det=dot(px_,r1);
		vec3 tilt_=sign(det)*(dFdx(h)*r1+dFdy(h)*r2)*.0011;
		float lim=abs(det)*.7/max(1e-12,length(tilt_));
		NORMAL=normalize(abs(det)*NORMAL-tilt_*min(1.,lim)*close);
	}
	// Rain leaves dark runs below ledges, and sun bleaches the heights.
	if(flood>0.&&code!=8.&&code!=9.&&code!=6.){
		float run_=smoothstep(.52,.86,vnoise(vec3(q.x*150.,local_pos.y*9.,q.x*40.)))*wall;
		col*=1.-.2*run_;
		col*=mix(.9,1.07,smoothstep(0.,1.,rise/max(.01,flood)));
	}
	// Footings weather into the soil around them.
	if(code!=8.&&code!=9.){
		float low=1.-smoothstep(-.004,.012+.02*blotch,rise);
		// Works that hang below their court, like the lion of Sigiriya, keep their own stone.
		if(flood>0.)low*=smoothstep(-.03,-.008,rise);
		// Paving and treads are swept, so they keep the color of their stone.
		if(code==1.||code==3.)low*=1.-.75*smoothstep(.6,.85,local_n.y);
		col=mix(col,mix(ground*.72,vec3(.36,.30,.22),.55),low*(code==11.?.12:.62));
	}
	// Snow settles on what faces the sky.
	if(code!=9.&&code!=8.)col=mix(col,vec3(.85,.88,.92),snow*smoothstep(.3,.72,local_n.y+.16*(blotch-.5))*(code==11.?.0:.93));
	if(memory>.5){
		col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
		glow*=.3;
	}
	ALBEDO=col*.95;
	ROUGHNESS=rough;
	METALLIC=metal*.5;
	SPECULAR=.35;
	// Lamps at the foot of a great work wash its walls with warm light after dark.
	if(flood>0.){
		float up_=clamp(rise/max(.01,flood),0.,1.);
		float wash=(.16+.95*exp(-up_*3.6))*(.75+.5*vnoise(local_pos*vec3(24.,3.,24.)))*(.45+.55*wall);
		glow+=col*vec3(1.,.66,.34)*wash*night*(memory>.5?.2:.85);
	}
	EMISSION=fresh+glow+col*(flood>0.?vec3(.27,.27,.28):vec3(.17,.175,.185))*(1.-night*.94);
}
void light(){
	// Sky light wraps a little way round into shade, as it does on the woods and hills.
	float ndl=clamp((dot(NORMAL,LIGHT)+.3)/1.3,0.,1.);
	vec3 h=normalize(VIEW+LIGHT);
	DIFFUSE_LIGHT+=ndl*mix(ATTENUATION,1.,.18)*LIGHT_COLOR/PI;
	SPECULAR_LIGHT+=pow(max(0.,dot(NORMAL,h)),mix(90.,8.,ROUGHNESS))*(1.-ROUGHNESS)*.7*ATTENUATION*LIGHT_COLOR/PI;
}
