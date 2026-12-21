shader_type canvas_item;
uniform float progress;
uniform float warp;
float hash(vec2 p){return fract(sin(dot(p,vec2(173.7,89.1)))*9393.9);}
void fragment(){
	vec2 p=(UV-.5)*vec2(1.778,1.);
	float d=length(p);
	float a=atan(p.y,p.x);
	float t=progress;
	float burst=max(0.,t-.24);
	vec3 fire=mix(vec3(1.,.66,.24),vec3(.44,.77,1.),smoothstep(.24,.56,t));
	float glow=(.003+.04*t)/(.007+d)*smoothstep(.0,.11,t);
	float ring=exp(-abs(d-pow(burst,1.25)*2.)*70.);
	float streak=pow(max(0.,1.-abs(p.y)*102.),2.)*exp(-abs(p.x)*4.);
	float flash=exp(-abs(t-.26)*27.);
	float ray=hash(vec2(floor(a*461.),2.));
	float mote=exp(-abs(d-(burst+warp)*ray*2.)*(75.-60.*warp))*step(.68,ray);
	vec3 c=fire*(glow+ring+streak*(.3+flash)+mote)+flash*1.8;
	COLOR=vec4(c,(1.-smoothstep(.49,1.,t))*(1.-warp)+warp*mote);
}
