shader_type spatial;
render_mode blend_mix, unshaded, cull_back, depth_draw_never, shadows_disabled;
// The world's weather seen from high up: banded, curling cloud that parts as the camera comes down.
uniform float fade=1.;
uniform float night;
uniform float cover=.45;
uniform vec3 sun_dir;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying vec3 p;
varying vec3 wn;
float tex(vec3 q){vec3 a=abs(normalize(q));a*=a;a*=a;a/=a.x+a.y+a.z;return dot(a,vec3(texture(vapor,q.yz).r,texture(vapor,q.xz).r,texture(vapor,q.xy).r));}
void vertex(){p=normalize(VERTEX);wn=normalize((MODEL_MATRIX*vec4(VERTEX,0.)).xyz);}
void fragment(){
	float lat=asin(clamp(p.y,-1.,1.));
	// Air circulates in belts, so the cloud shears between them and curls at their edges.
	float turn=TIME*.0035*-cos(3.*lat)+.12*sin(lat*6.);
	mat2 r=mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)));
	vec3 q=p;q.xz=r*q.xz;
	float w=tex(q*.7+3.);
	vec3 curl=vec3(tex(q*1.3+w),tex(q*1.3+w+5.),tex(q*1.3-w))-.5;
	float f=tex(q*.62+curl*.3)*.5+tex(q*1.7+curl*.4)*.3+tex(q*4.3+curl*.3)*.2;
	float belt=.5+.5*cos(lat*6.);
	float dens=smoothstep(.56-.18*cover-.08*belt,.80-.08*belt,f+.03);
	float day=smoothstep(-.15,.35,dot(normalize(wn),sun_dir));
	ALBEDO=mix(vec3(.75,.80,.88),vec3(1.,.99,.97),smoothstep(.2,.8,dens))*mix(.12,1.,day);
	ALPHA=dens*dens*.72*fade;
}
