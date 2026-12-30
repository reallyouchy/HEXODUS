shader_type spatial;
// The home galaxy as a body of light: the plan in `chart` is walked through step by step, so the disc has
// thickness, dust stands in front of what lies behind it, and the bulge rises out of the middle.
render_mode unshaded, blend_premul_alpha, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D chart: source_color, filter_linear_mipmap, repeat_disable;
uniform int steps = 34;
uniform float gain = 1.0;
uniform float part = 1.0;
varying vec3 spot;
void vertex(){ spot=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float ign(vec2 p){ return fract(52.9829189*fract(dot(p,vec2(.06711056,.00583715)))); }
void fragment(){
	vec3 eye=CAMERA_POSITION_WORLD, ray=normalize(spot-eye);
	const float H=6.5, R=58.;
	// The part of the ray inside a flat drum.
	float iy=1./(abs(ray.y)<1e-4?1e-4:ray.y);
	float a=(-H-eye.y)*iy, b=(H-eye.y)*iy;
	float near=max(min(a,b),0.), far=max(a,b);
	float qa=dot(ray.xz,ray.xz), qb=dot(eye.xz,ray.xz), qc=dot(eye.xz,eye.xz)-R*R, q=qb*qb-qa*qc;
	if(q<=0.) discard;
	q=sqrt(q);
	near=max(near,(-qb-q)/qa); far=min(far,(-qb+q)/qa);
	if(far<=near) discard;
	float mid=clamp(-eye.y*iy,near,far);
	// Along the disc the steps go evenly. Crowded round one spot they would miss the rest of it, and seen from its edge the
	// whole galaxy would shrink to a line.
	float even=clamp(2.6*abs(iy)/(.5*(far-near)),.25,1.);
	mid=mix(mid,.5*(near+far),smoothstep(.3,.9,even));
	float jit=ign(FRAGCOORD.xy);
	vec3 sum=vec3(0.); float through=1., last=near;
	for(int k=0;k<steps;k++){
		// Steps crowd together round the plane, where all the detail is.
		float u=(float(k)+jit)/float(steps)*2.-1.;
		float w=u*u*u*(1.-even)+u*even;
		float at=w<0.?mix(mid,near,-w):mix(mid,far,w);
		float len=min(at-last,9.); last=at;
		vec3 p=eye+ray*at;
		float r=length(p.xz);
		vec4 c=textureLod(chart,p.xz/120.+.5,log2(max(1.,at/70.)));
		float lum=dot(c.rgb,vec3(.3,.5,.2));
		float y=abs(p.y+.5*sin(p.x*.11)*smoothstep(20.,55.,r));
		// Bright clouds billow higher than the faint gas between the arms.
		float tall=.6+1.7*lum+.02*r;
		float glow=exp(-y*y/(tall*tall))/tall;
		vec3 e=c.rgb*c.rgb*glow*1.05+c.rgb*glow*.06;
		float d=length(vec3(p.x*.92,p.y*1.45,p.z));
		e+=vec3(1.,.76,.46)*(.55*exp(-d*.62)+.05*exp(-d*.21))+vec3(1.,.93,.8)*1.4*exp(-d*d*.9);
		float soot=c.a*exp(-y*y/(.55*.55))*1.1*smoothstep(1.5,6.,r);
		float keep=exp(-soot*len);
		sum+=through*e*len*gain*vec3(1.,mix(.72,1.,through),mix(.5,1.,through));
		through*=keep;
	}
	sum=sum*.62;
	sum=sum/(1.+.32*max(sum.r,max(sum.g,sum.b)));
	ALBEDO=sum*part;
	ALPHA=(1.-through)*.55*part;
}
