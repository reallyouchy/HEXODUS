shader_type canvas_item;
// The sky of an eclipse scene, drawn over the land so no mountain can hide it.
uniform float lunar=0.;
uniform float slide=-1.; // -1 to 1, 0 when the discs meet
uniform float aspect=1.78;
uniform float look=1.; // 0 with the camera on the land, 1 with it tipped up to the sky
uniform sampler2D vapour:repeat_enable,filter_linear;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
	vec2 V=vec2(UV.x,UV.y+(1.-look)*.95);
	vec2 p=(V-vec2(.5,.38))*vec2(aspect,1.);
	float r=length(p)/.2;
	float near=1.-smoothstep(.0,.75,abs(slide));
	float total=1.-smoothstep(.0,.1,abs(slide));
	float mist=texture(vapour,V*vec2(1.6,.8)+TIME*.002).r;
	vec2 cell=floor(p*90.);
	vec2 off=fract(p*90.)-.5;
	float star=step(.985,hash(cell))*smoothstep(.22,.0,length(off))*(.5+.5*sin(TIME*2.+hash(cell+3.)*40.));
	vec3 col;
	if(lunar<.5){
		vec3 day=mix(vec3(.62,.76,.90),vec3(.25,.47,.75),1.-V.y);
		vec3 dusk=mix(vec3(.85,.42,.2),vec3(.025,.035,.09),smoothstep(1.25,.45,V.y));
		col=mix(day,dusk,near)+mist*.05+star*near;
		float turnd=atan(p.y,p.x);
		float rays=texture(vapour,vec2(turnd/6.28318,.31)).r*.65+texture(vapour,vec2(turnd/6.28318*3.,.77)).r*.35;
		col+=vec3(1.,.93,.80)*exp(-(max(r,1.)-1.)*mix(3.6,.9,rays*rays*1.7))*mix(.5,.95,total);
		col=mix(col,vec3(1.,.97,.86),1.-smoothstep(.97,1.01,r));
		float shade=1.-smoothstep(1.,1.02,length(p/.2-vec2(slide*2.4,-slide*.3))/1.03);
		col=mix(col,mix(mix(vec3(.45,.6,.8),vec3(.03),near),vec3(.008,.01,.02),1.-smoothstep(.98,1.02,r)),shade*max(1.-smoothstep(.98,1.02,r),total));
		float bead=smoothstep(.02,.07,abs(slide))*(1.-smoothstep(.07,.24,abs(slide)));
		col+=vec3(1.,.96,.88)*bead*2.6*exp(-length(p/.2-vec2(-sign(slide),sign(slide)*.12))*4.);
	}else{
		float blood=1.-smoothstep(.12,.62,abs(slide));
		col=mix(vec3(.05,.08,.18),vec3(.012,.018,.05),1.-V.y)+mist*.03+star*(.35+.65*blood);
		vec2 q=p/.2;
		float maria=texture(vapour,q*.21+vec2(.3,.6)).r;
		float limb=sqrt(max(0.,1.-r*r));
		vec3 face=vec3(1.,.96,.87)*(.55+.6*maria)*(.75+.25*limb);
		vec3 copper=vec3(.78,.23,.09)*(.35+.95*maria)*(.65+.45*limb);
		float umbra=1.-smoothstep(1.9,2.6,length(q-vec2(slide*4.8,-slide*.9)));
		col+=mix(vec3(.45,.52,.7),vec3(.6,.15,.05),umbra)*exp(-max(r-1.,0.)*2.2)*.3;
		col=mix(col,mix(face,copper,umbra),1.-smoothstep(.98,1.01,r));
	}
	col*=1.-.5*smoothstep(.55,.74,UV.y)*(1.-near); // the caption stays readable against a bright sky
	COLOR=vec4(col,1.-smoothstep(1.,1.3,V.y));
}
