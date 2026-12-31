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
// Of a figure with joints, a number of its own; below nothing for everything else.
varying flat float person;
// Whether this is a person, a beast or an engine rather than a building, and which way is up for the eye.
varying flat float alive;
varying flat vec3 aloft;
// While a wonder is being raised: where it stands in the world, the height it has reached, which way is up and how wide its site is.
uniform vec4 raising=vec4(0.,0.,0.,-1.);
uniform vec4 raising_up=vec4(0.,1.,0.,0.);
// Where the eye is while a wonder is shown, and how far its site is cleared of whatever stood there. Below nothing nobody looks.
uniform vec4 clearing=vec4(0.,0.,0.,-1.);
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
// Ready-made random values, 64 to a side; the card blends between them for us.
global uniform sampler3D lattice : repeat_enable, filter_linear;
// Leaves drawn by tools/foliage.py. Surface 21 cuts them out; UV2 then holds a place in the picture.
global uniform sampler2D foliage : filter_linear_mipmap;
varying vec2 spray;
float vnoise(vec3 q){vec3 a=floor(q),f=fract(q);f=f*f*(3.-2.*f);return textureLod(lattice,(a+f+.5)*.015625,0.).r;}

// ---- Figures with joints ----
// Parts, ways of fighting and the numbers they carry are described in tools/body.py. INSTANCE_CUSTOM of a company's
// figure holds what it is doing (0 nothing, 1 strike or shoot, 2 work, 3 struck, 4 falling, 5 cheering, 6 braced),
// how far through that it is (or how far its stride has come), a number of its own, and how fast it goes (1 walk, 2 run).
const float METRE=.029;
void swing(inout vec3 p,inout vec3 n,vec3 c,float a){
	// About the axis from left to right. Whatever hangs swings forward, whatever stands leans back.
	float s=sin(a),k=cos(a);vec2 q=p.yz-c.yz;p.yz=c.yz+vec2(q.x*k+q.y*s,q.y*k-q.x*s);n.yz=vec2(n.y*k+n.z*s,n.z*k-n.y*s);
}
void wring(inout vec3 p,inout vec3 n,vec3 c,float a){float s=sin(a),k=cos(a);vec2 q=p.xz-c.xz;p.xz=c.xz+vec2(q.x*k+q.y*s,q.y*k-q.x*s);n.xz=vec2(n.x*k+n.z*s,n.z*k-n.x*s);}
void cant(inout vec3 p,inout vec3 n,vec3 c,float a){float s=sin(a),k=cos(a);vec2 q=p.xy-c.xy;p.xy=c.xy+vec2(q.x*k-q.y*s,q.y*k+q.x*s);n.xy=vec2(n.x*k-n.y*s,n.y*k+n.x*s);}
float bump(float a,float b,float c,float d,float x){return smoothstep(a,b,x)*(1.-smoothstep(c,d,x));}
// The way a horse's back goes: how high, and how it rocks.
vec2 canter(float ph,float go){
	float run=clamp(go-1.,0.,1.),walk=min(go,1.)*(1.-run);
	return vec2(METRE*(walk*.02*sin(ph*2.)+run*.075*sin(ph+.6)),walk*.015*sin(ph*2.+.8)-run*.085*cos(ph+.6));
}
void figure(inout vec3 p,inout vec3 n,int part,vec2 way,vec4 joint,vec4 rootf,vec4 doing,float t,float own){
	float act=floor(doing.r+.5),f=doing.g,go=doing.a;
	vec3 root=rootf.xyz;
	float mounted=step(.5,rootf.w)*step(rootf.w,1.5),crew=step(1.5,rootf.w);
	float s=own*6.2831;
	float ph=act<.5?f*6.2831:t*8.;
	float walk=min(go,1.),run=clamp(go-1.,0.,1.),still=1.-walk;
	bool horse=part>=30&&part<=33;
	float strike=act==1.?1.:0.;
	float dead=act==4.?f:0.;
	int style=int(way.x+.5);
	// Horses ------------------------------------------------------------
	vec2 back=canter(ph,go);
	float rear=strike*bump(.05,.22,.3,.5,f);
	if(horse){
		if(part==32){
			vec3 hip=root;
			float leg=way.x;
			// A walk sets the feet down one after another, a gallop in two pairs.
			float at_=ph+mix(leg*1.5708,(leg<.5?0.:leg<1.5?3.5:leg<2.5?.7:4.2),run);
			float fore=rootf.w;
			float a=sin(at_)*mix(.34,.78,run)*walk+run*.08;
			float fold_=pow(max(0.,cos(at_+.25)),1.4)*mix(.85,1.5,run)*walk;
			// At rest one hind foot is eased now and then.
			float ease=still*step(leg,.5)*smoothstep(.5,.8,sin(t*.21+s*3.))*(1.-min(1.,act));
			fold_+=ease*.35;a+=ease*.12;
			a+=rear*fore*.9;fold_+=rear*fore*1.5;
			float low=joint.w;
			float shin=smoothstep(.85,1.15,low),foot=smoothstep(1.7,2.05,low);
			vec3 ankle=vec3(hip.x,.13*METRE,joint.z+(fore>.5?-.01:.055)*METRE);
			swing(p,n,ankle,-fold_*.55*foot);
			swing(p,n,joint.xyz,(fore>.5?-fold_:-fold_*.8)*shin);
			if(fore<.5)a+=fold_*.35;
			swing(p,n,hip,a*(1.-.35*step(low,.0001)));
			p.y+=back.x*(1.-min(low*.5,1.));
		}else{
			if(part==31){
				float w=smoothstep(0.,.5,joint.w),up=smoothstep(.85,1.2,joint.w);
				float dip=smoothstep(.55,.95,sin(t*.33+s*2.))*still*(1.-min(1.,act));
				float a=dip*.7+.035*sin(t*1.1+s)*still-walk*(1.-run)*.06*sin(ph*2.+1.)-run*(.09*sin(ph-.4)-.04)-rear*.25;
				vec3 poll=vec3(joint.x,1.84*METRE,joint.z+.42*METRE);
				swing(p,n,poll,-up*(dip*.35+run*.3+.03*sin(t*.9+s*4.)+.25*rear));
				wring(p,n,joint.xyz,w*.22*still*sin(t*.27+s*5.));
				swing(p,n,joint.xyz,-a*w);
			}else if(part==33){
				float w=joint.w;
				p.x+=w*METRE*(.11*sin(t*1.7+s*3.-w*1.6)*still+.05*sin(ph*2.-w*2.)*walk);
				swing(p,n,joint.xyz,-(walk*.18+run*.75+.1*sin(ph-w*2.)*run)*(1.-.3*w));
			}
			swing(p,n,vec3(root.x,root.y,root.z-.55*METRE*rear),back.y+rear*.42);
			p.y+=back.x;
		}
	}
	// People ------------------------------------------------------------
	if(!horse&&part>=20){
		float breath=sin(t*1.5+s*2.);
		float feet=(1.-mounted)*(1.-crew);
		float busy=min(1.,act);
		vec3 waist=root+vec3(0.,.06*METRE,0.);
		vec3 sho=root+vec3((part==22?-.21:part==23?.21:0.)*METRE,.52*METRE,0.);
		float lean=.012*breath*still+feet*(walk*.05+run*.2),turn_=feet*(.13*walk+.1*run)*sin(ph),side=0.;
		float look=(1.-busy)*still*(smoothstep(.35,.8,sin(t*.31+s*3.))-smoothstep(.35,.8,sin(t*.23+s*5.)))*.6;
		float nod=.03*sin(t*.7+s)-.1*lean;
		float sink=0.,step_=0.,shift=0.;
		// Shoulders, elbows and wrists: up and forward are positive.
		float upR=0.,upL=0.,foR=0.,foL=0.,wrist=0.,hide_arrow=0.;
		vec3 dR=vec3(0.),dL=vec3(0.);
		float carry=way.y*(1.-busy)*(style==7?0.:1.);
		float loose=style==0?1.:.4;
		upR=feet*sin(ph+3.1416)*(.45*walk+.35*run)*-loose+.02*breath*still;
		upL=feet*sin(ph)*(.45*walk+.35*run)*-loose+.02*sin(t*1.5+s*2.+.6)*still;
		foR=foL=feet*(walk*.12+run*.75)*(style==0?1.:.25);
		// At rest nobody stands like the next: the weight on one leg, the other knee slack, shoulders turned, arms lowered.
		float easy=feet*still*(1.-busy)*(.5+.5*fract(own*31.)),bears=fract(own*23.)>.5?1.:-1.;
		if(easy>0.){
			turn_+=(fract(own*41.)-.5)*.5*easy;look+=(fract(own*53.)-.5)*.7*easy;nod-=.07*fract(own*61.)*easy;
			side-=bears*.05*easy;lean+=(fract(own*37.)-.4)*.09*easy;
			if(style==1){float low_=fract(own*19.);upR-=.5*low_*easy;foR-=.25*low_*easy;wrist-=.75*low_*easy;upL-=.3*fract(own*7.3)*easy;}
			else if(style==2||style==7)wrist+=(fract(own*19.)-.5)*.16*easy;
			else if(style==0){upR+=(fract(own*19.)-.5)*.3*easy;foR+=.35*fract(own*29.)*easy;upL+=(fract(own*7.3)-.5)*.3*easy;foL+=.3*fract(own*43.)*easy;}
			carry*=1.-.3*fract(own*19.)*easy;
		}
		if(act==1.){
			float up=bump(0.,.3,.36,.5,f),hit=smoothstep(.36,.48,f)*(1.-smoothstep(.62,1.,f));
			if(style==1||style==0){
				float right_=mod(floor(own*7.),2.)*2.-1.;
				upR=1.75*up-.75*hit;foR=.5*up-.25*hit;wrist=.5*up-.5*hit;upL=-.25*up+.35*hit;
				turn_=-.5*up+.55*hit;lean=-.1*up+.32*hit;step_=.16*hit;side=.12*right_*(up-hit);sink=.05*hit;
			}else if(style==2||style==7){
				float level=smoothstep(0.,.2,f)*(1.-smoothstep(.75,1.,f)),pull=bump(.15,.32,.38,.46,f);
				wrist=-1.36*level;
				dR=vec3(.02,.06,.0)*level+vec3(0.,.02,-.3)*pull+vec3(.05,.08,.34)*hit;
				turn_=-.45*pull-.2*level+.6*hit;lean=.08*level+.26*hit;step_=.2*hit-.05*pull;sink=.07*level+.05*hit;upL=.25*level;
				if(style==7)upL=0.;
				if(mounted>.5){dR.z*=.5;}
			}else if(style==3){
				float aim=smoothstep(0.,.2,f)*(1.-smoothstep(.7,.95,f)),draw_=bump(.18,.44,.5,.53,f);
				float lift=.32*aim;
				upR=lift;upL=lift;dR=vec3(-.13,.06,-.3)*draw_;turn_=-.3*draw_;lean=-.05*aim;
				hide_arrow=step(.515,f)*step(f,.92);dR+=vec3(-.05,0.,-.1)*bump(.52,.56,.6,.75,f);
			}else if(style==4||style==8){
				float aim=smoothstep(0.,.16,f)*(1.-smoothstep(.62,.9,f)),kick=exp(-pow(max(0.,f-.34)/.07,1.))*step(.34,f);
				float load=style==4&&way.y>.3?bump(.55,.66,.84,.97,f):0.;
				upR=upL=.1*aim+.16*kick+load*.95;dR=dL=vec3(0.,.15*aim,-.07*kick);turn_=.12*aim;lean=.06*aim-.12*kick;step_=-.05*kick;sink=.03*aim;nod-=.12*aim;
				dR+=load*vec3(.06,.16,.0)*sin(f*70.);
			}else if(style==5){upR=.6*up-.3*hit;lean=.25*hit;step_=.12*hit;}
			else if(style==6){
				float back_=bump(0.,.3,.34,.46,f),fling=smoothstep(.34,.46,f)*(1.-smoothstep(.55,.95,f));
				upR=.35*back_-2.3*fling;dR=vec3(-.05,-.05,-.12)*back_;turn_=-.7*back_+.6*fling;lean=-.22*back_+.4*fling;step_=-.1*back_+.22*fling;upL=.5*back_-.7*fling;
				if(joint.w>1.5&&part==22)hide_arrow=step(.44,f)*step(f,.93);
			}
			if(feet<.5){step_=0.;sink=0.;turn_*=.7;lean*=.6;}
		}else if(act==2.){
			float dig=sin(f*6.2831*2.+s);
			lean=.42+.2*dig;sink=.1;upR=.55*dig+.15;upL=.5*dig+.2;foR=.2;foL=.2;nod=-.2;
		}else if(act==3.){
			float jolt=exp(-f*5.)*smoothstep(0.,.08,f);
			lean=-.55*jolt;step_=-.14*jolt;turn_=.5*jolt*(fract(own*5.)-.5);upR=.7*jolt;upL=.6*jolt;nod=.4*jolt;sink=.06*jolt;
		}else if(act==5.){
			float up=smoothstep(0.,.15,f)*(1.-smoothstep(.85,1.,f)),beat_=.5+.5*sin(f*25.+s);
			upR=(1.7+.35*beat_)*up*(style==4||style==3?.4:1.);upL=style==4||style==3?upR:.2*up;lean=-.1*up;nod=.2*up;sink=-.05*beat_*up;foR=.3*up;
		}else if(act==6.){
			float up=smoothstep(0.,.2,f)*(1.-smoothstep(.85,1.,f));
			sink=.13*up;lean=.18*up;upL=.35*up;dL=vec3(-.1,.08,.08)*up;turn_=.35*up;
		}
		if(dead>0.){
			float go_=smoothstep(0.,.5,dead);
			sink=.32*bump(0.,.3,.4,.8,dead);lean=.35*go_*(fract(own*3.)>.5?1.:-1.);upR=.9*go_;upL=1.1*go_*fract(own*11.);wrist=-1.1*go_;nod=.4*go_;carry*=1.-go_;foR=.5*go_;
		}
		// The weight goes from one foot to the other.
		shift=feet*still*(1.-busy)*.02*sin(t*.37+s*2.)+bears*.04*easy;
		float run_=run*feet,bob=feet*(walk*(1.-run)*(-.018-.018*cos(ph*2.))+run_*(.03+.055*abs(sin(ph+.5))));
		float drop_=-sink*feet+bob;
		if(part==24||part==25){
			float q=part==24?-1.:1.;
			vec3 hip=root+vec3(.1*q,0.,0.)*METRE,knee=root+vec3(.112*q,-.45,.024)*METRE,ankle=root+vec3(.112*q,-.835,0.)*METRE;
			float at_=ph+(q>0.?3.1416:0.);
			float a=sin(at_)*mix(.37,.72,run)*walk+run*.12;
			float fold_=(.1+pow(max(0.,cos(at_+.45)),1.5)*mix(.68,1.6,run))*walk;
			a+=still*(1.-busy)*q*.07*(fract(own*13.)-.35);
			if(q!=bears){a+=.3*easy;fold_+=.42*easy;}
			// Bending the knees lowers the hips; a lunge puts the left foot forward and the right behind.
			float bend=acos(clamp(1.-sink/.92*1.02,-1.,1.))*step(.0001,sink);
			a+=bend;fold_+=2.*bend;
			float lunge=step_*2.2;a+=q>0.?lunge:-lunge*.8;fold_+=q>0.?lunge*.5:0.;
			float low=joint.w,shin=smoothstep(.8,1.2,low),foot=smoothstep(1.85,2.3,low);
			float flat_=-(a-fold_)*mix(1.,.45,walk*step(0.,cos(at_)))+walk*.35*max(0.,-sin(at_))*step(cos(at_),0.);
			swing(p,n,ankle,flat_*foot);swing(p,n,knee,-fold_*shin);swing(p,n,hip,a);
			// The slack leg stands a little out to its side.
			if(q!=bears)p.x+=q*.05*easy*(root.y-p.y);
			p.x+=shift*METRE*clamp((p.y-root.y+.92*METRE)/(.92*METRE),0.,1.);
			p.yz+=vec2(drop_,step_)*METRE;
		}else if(part==26){
			float deep=max(0.,root.y-p.y)/METRE,a=sin(ph)*mix(.33,.56,run)*walk*feet;
			float sidew=clamp((p.x-root.x)/(.2*METRE),-1.,1.);
			p.z+=-a*sidew*deep*METRE*.85+step_*2.*sidew*deep*METRE*.8;
			p.z-=run*.1*deep*METRE;
			p.x+=METRE*deep*(.03*sin(t*1.3+s+p.z*160.)+.02*sin(ph*2.+p.x*200.)*walk);
			p.z+=METRE*deep*.02*sin(t*1.1+s*2.+p.x*150.);
			if(sink>0.)p.z+=sink*deep*METRE*.5;
			p.x+=shift*METRE;p.yz+=vec2(drop_+deep*sink*.6,step_)*METRE;
		}else{
			vec3 low=p;
			if(part==22||part==23||part==28||part==34){
				bool two=part==28,right_=part==22;
				float w=min(joint.w,1.),fore=smoothstep(.38,.62,joint.w),tool=step(1.5,joint.w);
				vec3 q=root+joint.xyz;
				vec3 D=(right_||two?dR:dL)*METRE;
				float up=(right_?upR:two?max(upR,upL):upL)+carry,fo=(right_?foR:foL)*(two?0.:1.);
				if(part==34){
					// The cord bends to the hand that draws it, and the arrow goes with the hand.
					p+=dR*METRE*(joint.w>1.2?1.:joint.w);up=upL+carry;w=1.;
					if(joint.w>1.2&&hide_arrow>.5)p=q;
					sho=root+vec3(0.,.52*METRE,0.);
				}else{
					if(tool>.5&&right_){
						if(style==2||style==7){
							// A long weapon carried at a run comes down toward the foe.
							float slope_=mounted>.5?-1.15*run:-.5*run*feet;
							swing(p,n,q,wrist+slope_);
						}else swing(p,n,q,wrist);
					}
					if(style==7&&!right_&&!two&&busy>.5){
						// The other hand keeps its hold on the shaft as it swings level.
						float d=-way.y*METRE,a=-wrist;
						D=dR*METRE+vec3(0.,d-d*cos(a),-d*sin(a));
					}
					if(hide_arrow>.5&&tool>.5&&right_)p=q;
					vec3 m=mix(sho,q,.5)-vec3(0.,.06,.05)*METRE;
					swing(p,n,m,fo*fore);
					p+=D*w;
				}
				swing(p,n,vec3(0.,sho.y,sho.z),up);
			}else if(part==21){
				vec3 neck=root+vec3(0.,.62*METRE,0.);
				swing(p,n,neck,nod);wring(p,n,neck,look-turn_*.7);
			}else if(part==27){
				float w=joint.w;
				float blow=walk*.12+run*.42+mounted*(walk*.1+run*.3);
				p.z-=METRE*w*(blow+.03*sin(t*1.4+s+p.x*90.)+(.05+.05*run)*sin(ph*2.-w*4.+p.x*60.)*walk);
				p.y+=METRE*w*w*blow*.45;
				p.x+=METRE*w*.03*sin(t*1.1+s*2.);
			}
			if(part!=29){
				vec3 c=waist;
				wring(p,n,c,turn_);swing(p,n,c,-lean);cant(p,n,c,side);
			}
			p.x+=shift*METRE*(1.-mounted);
			p.yz+=vec2(feet>.5?drop_:0.,feet>.5?step_:0.)*METRE;
		}
		if(mounted>.5&&root.y>1.3*METRE){
			vec3 c=vec3(root.x,1.15*METRE,root.z-.5*METRE*rear);
			swing(p,n,c,back.y+rear*.42);
			p.y+=back.x*1.15;
		}
	}
	if(dead>0.){
		// Down they go, forward, backward or to one side, and lie where they fell.
		float fall=smoothstep(.25,.8,dead);fall*=fall;
		float way_=fract(own*3.);
		float flat_=(mounted>.5||horse)?1.35:1.5;
		if(mounted>.5||horse)cant(p,n,vec3(0.),flat_*fall*(fract(own*9.)>.5?1.:-1.));
		else{swing(p,n,vec3(0.),flat_*fall*(way_>.5?-1.:1.));cant(p,n,vec3(0.),.5*fall*(own-.5));}
		p.y+=METRE*fall*.1;
	}
}
// ---- Engines, hulls, wings and great beasts ----
// Their moving parts are described in tools/engines.py. `gone` counts strides of the company, about three metres each.
void machine(inout vec3 p,inout vec3 n,int part,vec2 way,vec4 joint,vec4 rootf,float kick,vec4 doing,float t,float own){
	float act=floor(doing.r+.5),f=doing.g,go=doing.a;
	float s=own*6.2831,rolling=min(go,1.),still=1.-rolling;
	float strike=act==1.?1.:0.,gone=act<.5?f:0.;
	float boom=strike*step(.32,f)*exp(-pow(max(0.,f-.34)/.13,1.3));
	if(part==35){
		swing(p,n,joint.xyz,-gone*3.1/max(.05,way.x));
	}else if(part==44){
		p+=joint.xyz*fract(gone*3.1/max(.02,way.x));
	}else if(part==36){
		// A throwing arm flies up, stops hard, shakes and is wound down again.
		float up=strike*smoothstep(.2,.36,f)*(1.-smoothstep(.62,1.,f));
		up=pow(up,1.6)+strike*.07*sin((f-.36)*70.)*step(.36,f)*exp(-(f-.36)*14.);
		if(joint.w>.5){vec3 pin=rootf.xyz,m=n;swing(pin,m,joint.xyz,-way.y*up);p+=pin-rootf.xyz;}
		else swing(p,n,joint.xyz,-way.y*up);
	}else if(part==49){
		// A ram on its ropes: drawn back, then home.
		float back_=strike*(bump(.0,.26,.3,.4,f)*.5-bump(.3,.42,.46,.8,f)*.62)+.05*sin(gone*9.+s)*rolling;
		p.z-=METRE*way.x*back_;p.y+=METRE*.12*way.x*back_*back_;
	}else if(part==37){
		p-=joint.xyz*boom;
		if(way.y>.5)wring(p,n,rootf.xyz,(1.-strike)*(.42*sin(t*.23+s*3.)*still));
	}else if(part==43){
		wring(p,n,rootf.xyz,(1.-strike)*(.42*sin(t*.23+s*3.)*still));
	}else if(part==38){
		// Oars reach forward, bite, and come out dripping; at rest they trail.
		float ph=gone*5.2-way.y*1.5;
		float sweep=.5*sin(ph)*rolling-.22*still+.04*sin(t*.8+s+way.y*9.)*still;
		float lift=(.13+.19*cos(ph))*rolling+.07*still;
		wring(p,n,joint.xyz,-way.x*sweep);cant(p,n,joint.xyz,way.x*lift);
	}else if(part==39){
		float w=joint.w,wind=.18*sin(t*.9+s+p.y*14.)+.05*sin(t*5.3+p.y*160.+p.x*90.)-.12*still+.22*rolling;
		p+=joint.xyz*w*wind;
	}else if(part==40){
		float w=joint.w,a=t*5.5-w*5.5+s;
		p+=joint.xyz*METRE*w*(.16*sin(a)+.05*sin(a*2.3+1.));
		p.y-=METRE*w*(.10*still+.05*sin(a*.7));
		n=normalize(n+vec3(0.,.35*cos(a),0.));
	}else if(part==42){
		float a=t*way.y+s;
		if(way.x<.5)wring(p,n,joint.xyz,a);else if(way.x<1.5)cant(p,n,joint.xyz,a);else swing(p,n,joint.xyz,a);
	}else if(part==46){
		float ph=(act<.5?f*6.2831:t*6.)+way.x,run=clamp(go-1.,0.,1.),walk=act<.5?rolling:0.;
		float a=sin(ph)*way.y*walk*(1.+.45*run),fold_=pow(max(0.,cos(ph+.45)),1.4)*way.y*2.1*walk*(1.+.5*run);
		a+=fold_*.3;
		float low=joint.w,shin=smoothstep(.8,1.2,low),foot=smoothstep(1.8,2.2,low);
		vec3 ankle=vec3(joint.x,.14*METRE,joint.z);
		swing(p,n,ankle,-(a-fold_)*.8*foot);swing(p,n,joint.xyz,-fold_*shin);swing(p,n,rootf.xyz,a);
	}else if(part==47){
		// An elephant's head: slow nods, a trunk that never keeps still, thrown up in anger.
		float w=joint.w,rage=strike*bump(.05,.28,.5,.9,f),nod=.05*sin(t*.5+s)*still+.05*sin(gone*6.28*2.)*rolling-.32*rage;
		if(w>0.){
			p.x+=METRE*w*w*(.16*sin(t*.7+s)+.10*sin(gone*6.28+1.)*rolling);
			float curl=(.22*sin(t*.43+s*2.)*still+.10*sin(gone*12.5)*rolling+1.5*rage)*smoothstep(0.,.8,w);
			swing(p,n,joint.xyz,curl);
		}
		swing(p,n,rootf.xyz,-nod);
	}else if(part==48){
		float rage=strike*bump(.05,.2,.6,.9,f);
		wring(p,n,joint.xyz,way.x*(.16*sin(t*1.25+s)+.12*sin(t*.4+s*3.)-.12*rolling-.45*rage));
		swing(p,n,rootf.xyz,-(.05*sin(t*.5+s)*still+.05*sin(gone*6.28*2.)*rolling-.32*rage));
	}
	if(kick>0.&&boom>0.){p.z-=METRE*kick*boom;p.y+=METRE*kick*.22*boom*smoothstep(0.,.6,p.z/METRE+1.2);}
}
// How the whole of it rides: 0 on wheels, 1 afloat, 2 in the air, 3 on great legs.
void ride(inout vec3 p,inout vec3 n,float how,vec4 doing,float t,float own){
	float act=floor(doing.r+.5),f=doing.g,go=min(doing.a,1.),s=own*6.2831,fall=act==4.?smoothstep(.05,1.,f):0.;
	float boom=act==1.?step(.32,f)*exp(-max(0.,f-.34)/.12):0.;
	if(how<.5){
		p.y+=METRE*.014*go*(sin(f*44.+s)+sin(f*27.));
		if(act<.5)swing(p,n,vec3(0.),.006*go*sin(f*23.+s));
		if(fall>0.){cant(p,n,vec3(0.),.3*fall*(own>.5?1.:-1.));swing(p,n,vec3(0.),-.12*fall);p.y-=METRE*.25*fall;}
	}else if(how<1.5){
		cant(p,n,vec3(0.),.035*sin(t*.8+s)+.05*boom*sin(f*30.));
		swing(p,n,vec3(0.),.018*sin(t*.63+s*2.)+.028*go*(.6+.4*sin(f*7.)));
		p.y+=METRE*.06*sin(t*.93+s*3.);
		if(fall>0.){cant(p,n,vec3(0.),.95*fall*(own>.5?1.:-1.));swing(p,n,vec3(0.),.35*fall);p.y-=METRE*2.2*fall*fall;}
	}else if(how<2.5){
		cant(p,n,vec3(0.),.07*sin(t*.7+s)+.10*go*sin(f*3.+s));
		swing(p,n,vec3(0.),.03*sin(t*.53+s*2.)-.10*go);
		p.y+=METRE*.18*sin(t*.9+s*3.);
		if(fall>0.){cant(p,n,vec3(0.),fall*fall*4.);swing(p,n,vec3(0.),-.8*fall);p.y-=METRE*4.5*fall*fall;}
	}else{
		float ph=f*6.2831;
		if(act<.5){p.y+=METRE*.045*go*sin(ph*2.);cant(p,n,vec3(0.),.028*go*sin(ph));}
		p.y+=METRE*.008*sin(t*1.2+s)*smoothstep(.5,1.5,p.y/METRE);
		if(fall>0.){float k=smoothstep(.3,1.,fall);cant(p,n,vec3(0.),1.3*k*k*(own>.5?1.:-1.));p.y+=METRE*(.5*k-.25*fall*(1.-k));}
	}
}
void vertex(){
	code=floor(UV.x+.5);
	float motion=floor(UV.y+.5);
	// A still part has no use for its second coordinate but to say how much finer its courses and windows are drawn.
	spray=motion>.5&&code!=21.?vec2(0.):UV2;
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
	float arc=0.,step_=site?gait:max(gait,min(1.,INSTANCE_CUSTOM.a));
	if(roam>0.){
		float k=t*pace*(.8+.4*seed)+seed*61.+fract(float(id)*.6180339)*17.;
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
		// A leg swings from the hip; that of a beast (tools/beasts.py) also folds at the knee as it comes forward.
		float ph=t*7.5+UV2.y+seed*40.,bend=fract(UV.y+.5)-.5;
		float k=clamp((UV2.x-VERTEX.y)/max(.001,UV2.x),0.,1.);
		float a=sin(ph)*(bend>.01?.42:.5)*step_,up=pow(max(0.,cos(ph+.35)),1.4)*step_;
		VERTEX.z+=a*k*UV2.x;
		VERTEX.y+=(1.-cos(a))*k*UV2.x+max(0.,cos(ph))*.05*step_*k*UV2.x;
		if(bend>.01){
			float low=smoothstep(.42,.95,k);
			VERTEX.z-=up*low*.26*UV2.x*bend*2.38;VERTEX.y+=(up*low*.16*bend*2.38+(1.-k)*.014*sin((t*7.5+seed*40.)*2.)*step_)*UV2.x;
		}
	}else if(motion==3.){
		// Grazing: the head dips and lifts in slow turns. Runners keep it up. The part behind the point says how far each piece goes along.
		float w=fract(UV.y+.5)-.5;w=w>.01?(w-.02)*2.5:.76;
		float dip=smoothstep(.1,.7,sin(t*.42+seed*37.))*(1.-step_);
		float a=w*(dip*(1.25+.05*sin(t*3.1+seed*9.))+.06*sin(t*1.3+seed*9.)*(1.-dip)+step_*.09*sin(t*15.+seed*80.+.8));
		float look=w*(1.-dip)*(1.-.7*step_)*.38*(smoothstep(.3,.8,sin(t*.33+seed*23.))-smoothstep(.3,.8,sin(t*.27+seed*51.)));
		vec3 c=vec3(0.,UV2.x,UV2.y);
		wring(VERTEX,NORMAL,c,look);swing(VERTEX,NORMAL,c,-a);
		VERTEX.y+=.014*sin((t*7.5+seed*40.)*2.)*step_*UV2.x;
	}else if(motion==4.){
		float w=fract(UV.y+.5)-.5;w=w>.01?(w-.02)*2.5:1.;
		float swish=sin(t*3.1+seed*30.)*(.6+.4*sin(t*.7+seed*11.));
		VERTEX.x+=swish*.35*w*max(0.,max(UV2.x-VERTEX.y,-.6*(VERTEX.z+UV2.x*.6)))*step(VERTEX.y,UV2.x*1.6);
		VERTEX.z-=step_*w*.3*max(0.,UV2.x-VERTEX.y);VERTEX.y+=step_*w*.12*max(0.,UV2.x-VERTEX.y);
	}else if(motion==5.){
		VERTEX.y+=UV2.x*sin(t*UV2.y+seed*6.283);
	}
	else if(motion==10.){
		// The trunk of a beast breathes, and rises and falls with its steps.
		VERTEX.x*=1.+.012*sin(t*1.7+seed*19.);
		VERTEX.y+=.014*sin((t*7.5+seed*40.)*2.)*step_*UV2.x;
	}
	if(code==21.){
		// Boughs stir, the higher the more.
		float a_=t*1.3+seed*6.283+VERTEX.x*60.;
		VERTEX.x+=(sin(a_)+.5*sin(a_*2.3))*.014*VERTEX.y;
	}
	person=-1.;
	if(motion>=20.){
		vec4 doing=site?vec4(0.,(t*1.1+seed)*step(.01,step_),seed*.83+fract(float(id)*.618),step_):INSTANCE_CUSTOM;
		if(!site)doing.a=max(doing.a,gait);
		person=fract(doing.b);
		vec4 seat=CUSTOM1;
		float how=floor(seat.w*.1+.01);seat.w-=how*10.;
		if(motion<35.){if(how>.5&&doing.r>3.5&&doing.r<4.5)doing.r=0.;figure(VERTEX,NORMAL,int(motion),UV2,CUSTOM0,seat,doing,t,person);if(how>.5)ride(VERTEX,NORMAL,how,site?doing:INSTANCE_CUSTOM,t,person);}
		else{machine(VERTEX,NORMAL,int(motion),UV2,CUSTOM0,seat,seat.w,doing,t,person);ride(VERTEX,NORMAL,how,doing,t,person);}
	}
	if(motion==7.)VERTEX.x+=UV2.x*sin(t*5.+UV2.y+seed*30.-VERTEX.z/max(.0001,UV2.x)*.45)*clamp(.35-VERTEX.z*12.,.1,1.);
	else if(motion==8.)VERTEX.y+=.5*(abs(VERTEX.x)-UV2.x)*step(UV2.x,abs(VERTEX.x))*sin(t*2.1+UV2.y+seed*20.);
	else if(motion==9.){
		// A whale's breath: up at once, then falling away, and nothing between.
		float puff_=fract(t*.09+seed);
		VERTEX=mix(vec3(0.,UV2.x-.004,VERTEX.z),VERTEX,smoothstep(0.,.02,puff_)*(1.-smoothstep(.05,.13,puff_)));
	}
	if(other>.5&&motion==0.){
		// Rooted things lean and breathe in the wind, tops more than feet, each in its own time.
		// A tall one bends no further for its height than a low one, or it would be blown flat.
		float up=min(VERTEX.y*VERTEX.y*9.,max(VERTEX.y,0.)*.8);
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
	alive=person>=0.||(other<.5&&(motion==2.||motion==3.||motion==4.||motion==10.))?1.:0.;
	aloft=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(0.,1.,0.,0.)).xyz);
	if(clearing.w>=0.){
		// The old town makes room: nothing stands on the site of the wonder, nor between it and the eye.
		vec3 o=MODEL_MATRIX[3].xyz-raising.xyz,eye=clearing.xyz-raising.xyz;
		o-=raising_up.xyz*dot(o,raising_up.xyz);eye-=raising_up.xyz*dot(eye,raising_up.xyz);
		float away=length(o)/raising_up.w;
		if(away>.05){
			vec3 way=normalize(eye);
			float along=dot(o,way),across=length(o-way*along)/raising_up.w;
			float k=max(clearing.w*(1.-smoothstep(.62,.8,away)),smoothstep(.25,.6,along/raising_up.w)*(1.-smoothstep(.75,1.3,across)));
			VERTEX.y*=1.-.96*k;
			if(k>.97&&away<.8)VERTEX=vec3(0.);
		}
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
	vec4 cut=vec4(1.);
	if(code==21.){
		cut=texture(foliage,spray);
		vec2 far=fwidth(spray)*vec2(768.,1024.);
		if(cut.a*(1.+.16*max(0.,log2(max(far.x,far.y))))<.45)discard;
	}
	vec3 n=abs(local_n);
	// Lift the baked shade and calm the paint so built things share the land's palette.
	vec3 col=pow(max(vec3(.0005),COLOR.rgb),vec3(.76));
	col=mix(vec3(dot(col,vec3(.3,.59,.11))),col,.86)*.94;
	vec3 drawn=local_pos*(code!=21.&&spray.x>1.?spray.x:1.);
	vec2 q=n.y>.72?drawn.xz:(n.x>n.z?drawn.zy:drawn.xy);
	float wall=1.-smoothstep(.5,.75,n.y);
	float px=max(length(dFdx(local_pos)),length(dFdy(local_pos)));
	float close=1.-smoothstep(.0012,.006,px);
	float grain=vnoise(local_pos*430.);
	float blotch=vnoise(local_pos*46.+seed*9.);
	float rough=.9;
	float metal=0.;
	vec3 glow=vec3(0.);
	col*=.9+.2*blotch;
	// No two houses of a street are washed and tiled quite alike.
	if(person<-.5&&other<.5&&code>.5&&code<16.)col*=code==2.||code==12.?mix(vec3(.74,1.08,1.16),vec3(1.34,1.2,1.),fract(seed*7.3+.21))*(1.+.5*(1.-smoothstep(.12,.42,dot(col,vec3(.3,.59,.11))))):(code==1.||code==4.||code==15.?mix(vec3(.88,.93,.98),vec3(1.1,1.04,.95),fract(seed*4.7+.6)):vec3(1.));
	if(code==1.){
		vec2 b=q*vec2(62.,130.);
		b.x+=.5*mod(floor(b.y),2.);
		float joint=max(lines(b.y,.05),lines(b.x,.035));
		col*=1.-.3*joint*close;
		col*=1.+(hash(vec3(floor(b),3.))-.5)*.2*close;
		col*=1.-.22*smoothstep(.55,.9,vnoise(vec3(q*vec2(90.,14.),2.)))*wall;
	}else if(code==2.){
		// Pantiles run down the slope.
		float across=n.x>n.z?drawn.z:drawn.x;
		float down=drawn.y*230.;
		col*=1.-.32*lines(across*150.,.16)*close-.18*lines(down,.1)*close;
		col*=.88+.3*hash(vec3(floor(across*150.),floor(down),4.))*close;
	}else if(code==3.){
		float plank=(n.y>.72?drawn.x:drawn.y)*170.;
		col*=1.-.34*lines(plank,.09)*close*(1.-min(max(other,hide),1.));
		col*=.88+.24*vnoise(vec3(drawn.x*60.,drawn.y*500.,drawn.z*60.));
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
		// Painted plate on engines is duller than the polished work of a town.
		rough=person<0.?.42:.6;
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
	else if(code==21.){col*=.4+1.1*cut.r;rough=1.;}
	else if(code==22.){
		// Bark: long furrows that run up the stem.
		float furrow=vnoise(vec3(local_pos.x*420.,local_pos.y*46.,local_pos.z*420.)+blotch*2.);
		col*=mix(.92,.5+.95*furrow,.35+.65*close)*(.92+.16*grain);rough=1.;
	}
	else if(code>=16.){
		// What people wear, in links, scales, weave and skin.
		vec2 u=q*(code==17.?vec2(620.,700.):vec2(1150.));
		float fine=1.-smoothstep(.25,.8,max(fwidth(u.x),fwidth(u.y)));
		if(code==16.){
			u.x+=.5*mod(floor(u.y),2.);vec2 f=fract(u)-.5;float link=smoothstep(.05,.22,abs(length(f)-.3));
			col*=mix(.8,.45+.75*(1.-link),fine);rough=.45;metal=.3;
		}else if(code==17.){
			u.x+=.5*mod(floor(u.y),2.);vec2 f=fract(u);float edge_=1.-smoothstep(.72,1.06,length(vec2((f.x-.5)*1.75,1.-f.y)));
			col*=mix(.88,(.45+.72*edge_)*(.8+.35*(1.-f.y)),fine);rough=.4;metal=.25;
		}else if(code==18.){
			float fold_=vnoise(vec3(local_pos.x*330.,local_pos.y*70.,local_pos.z*330.));
			col*=(.8+.36*fold_)*(person<0.?1.:.93+.14*fract(person*29.));
			rough=.95;
		}else if(code==19.){
			col*=(.96+.08*grain)*(person<0.?1.:.86+.3*fract(person*17.));rough=.55;
			col+=col*vec3(.22,.07,.03)*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
		}else{col*=.84+.3*vnoise(local_pos*620.);rough=.6;}
	}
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
	// The far side of a roof still has the whole sky over it.
	if(person<-.5&&other<.5&&code>.5&&(code<5.||code==12.||code==15.))glow+=col*(.05+.13*smoothstep(-.1,.8,local_n.y))*(1.-night);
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
	float folds_=0.;
	bool living=alive>.5&&max(other,hide)<.5;
	if(living){
		// The same hand painted them as painted the land: broad dabs of warmer and cooler colour, folds that run down cloth,
		// hair that lies along a flank, plate that mirrors sky and earth, and mud to the knee.
		float self=person<0.?seed:person;
		vec3 at_=local_pos+self*7.;
		float dab=smoothstep(.28,.72,vnoise(at_*vec3(190.,105.,190.))),wash_=vnoise(at_*vec3(95.,60.,95.)+9.);
		bool cloth_=code==18.,fur_=code==11.,plate=code==6.||code==16.||code==17.;
		float up_=dot(NORMAL,aloft);
		if(cloth_)folds_=smoothstep(.2,.8,vnoise(at_*vec3(285.,50.,285.)))+.5*vnoise(at_*vec3(170.,210.,170.));
		else if(fur_)folds_=.7*vnoise(at_*vec3(800.,260.,800.))+.6*vnoise(at_*vec3(240.,160.,150.));
		else folds_=.5*dab;
		float lum_=dot(col,vec3(.3,.59,.11));
		col=mix(vec3(lum_),col,cloth_?.84:.92);
		col*=cloth_?.66+.40*folds_+.24*dab:fur_?.70+.30*folds_+.2*dab:.87+.24*dab;
		// Dark cloth keeps enough light to show its folds from afar.
		col*=1.+.75*(1.-smoothstep(.01,.13,lum_));
		col*=mix(vec3(.93,.97,1.06),vec3(1.12,1.01,.83),smoothstep(.3,.7,wash_));
		if(cloth_||fur_)col*=1.+(fract(self*13.7)-.5)*(fur_?.34:.2);
		// Sun fades what faces the sky; what hangs under stays deep.
		col*=mix(.78,1.12,smoothstep(-.8,.75,up_));
		if(plate){
			vec3 back_=reflect(-VIEW,NORMAL);float h_=dot(back_,aloft)+.25*(dab-.5);
			vec3 seen=mix(vec3(.20,.17,.12),vec3(.62,.72,.84),smoothstep(-.05,.35,h_))*(1.-.45*smoothstep(-.35,-.02,h_)*(1.-smoothstep(-.02,.2,h_)));
			col=mix(col*.82,col*(.35+1.35*seen)+.05*seen,person<0.||code==6.?.55:.75)*(1.-.35*smoothstep(.6,.85,wash_));
			rough=max(rough,.5);
		}
		float mud=(1.-smoothstep(.002,person<0.?.02:.017,rise+.012*(dab-.5)))*(1.-night*.3);
		col=mix(col,vec3(.30,.245,.165)*(.75+.5*dab),mud*(fur_?.3:.55));
	}
	// Relief: courses, tiles, boards and grain catch the light instead of being only painted on.
	if(detail>.5&&close>.03&&code!=8.&&code!=9.&&code!=7.&&(code!=11.||living)&&code!=21.){
		float h=living?(code==18.?3.6:2.2)*(1.-.75*smoothstep(.0004,.0011,px))*folds_:.35*grain+.25*blotch;
		if(code==1.){vec2 b=q*vec2(62.,130.);b.x+=.5*mod(floor(b.y),2.);h+=.55*(hash(vec3(floor(b),3.))*.5-max(lines(b.y,.07),lines(b.x,.05)));}
		else if(code==2.)h+=.9*abs(sin((n.x>n.z?drawn.z:drawn.x)*150.*3.1416));
		else if(code==3.)h-=.7*lines((n.y>.72?drawn.x:drawn.y)*170.,.1);
		else if(code==13.)h+=1.6*vnoise(vec3(local_pos.x*30.,local_pos.y*150.+blotch*3.,local_pos.z*30.))+.8*vnoise(local_pos*140.);
		else if(code==4.)h+=.5*smoothstep(.75,.9,rough);
		else if(code==22.)h+=1.5*vnoise(vec3(local_pos.x*420.,local_pos.y*46.,local_pos.z*420.)+blotch*2.);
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
		float low=1.-smoothstep(-.004,person<0.?.012+.02*blotch:.004+.004*blotch,rise);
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
	// People and their mounts keep some light on the shaded side, so that they read against the ground.
	EMISSION=fresh+glow+col*(flood>0.?vec3(.27,.27,.28):living?mix(vec3(.19,.17,.14),vec3(.35,.375,.42),smoothstep(-.7,.8,dot(NORMAL,aloft)))+.16*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.):vec3(.17,.175,.185))*(1.-night*.94);
}
void light(){
	// Sky light wraps a little way round into shade, as it does on the woods and hills.
	float ndl=clamp((dot(NORMAL,LIGHT)+.3)/1.3,0.,1.);
	vec3 h=normalize(VIEW+LIGHT);
	DIFFUSE_LIGHT+=ndl*mix(ATTENUATION,1.,.18)*LIGHT_COLOR/PI;
	SPECULAR_LIGHT+=pow(max(0.,dot(NORMAL,h)),mix(90.,8.,ROUGHNESS))*(1.-ROUGHNESS)*(person<0.?.7:.32)*ATTENUATION*LIGHT_COLOR/PI;
}
