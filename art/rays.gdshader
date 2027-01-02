shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// Sunbeams over the finished picture, from where the sun stands at the upper right: each pixel looks toward it, and where clouds,
// peaks and trees stand in the way the beam is cut. Broad beams fan out through gaps in the cloud; under trees they are fine.
// Strongest with a low sun, a breath of them by day, pale under the moon.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D vapour : repeat_enable, filter_linear;
uniform float golden;
uniform float night;
uniform float moonlit;
uniform float storm;
uniform float dawn;
uniform float amount=1.;
uniform float wood=0.;
uniform vec3 air_tone=vec3(1.);
void vertex(){POSITION=vec4(VERTEX.xy,0.,1.);}
void fragment(){
	vec2 wide=vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.);
	vec2 from=vec2(.93,-.10);
	vec2 s=SCREEN_UV;
	vec2 to=from-s;
	float away=length(to*wide);
	float jit=fract(52.9829*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
	float open=0.;
	float sum=0.;
	for(int i=0;i<14;i++){
		float f=(float(i)+jit)/14.;
		vec2 q=s+to*f*.92;
		float w=1.-.45*f;
		sum+=w;
		if(q.y<0.||q.x>1.){open+=w*.8;continue;}
		// Open sky lets light by, and so does thin bright cloud; anything solid stops it.
		float sky=1.-step(.0016,textureLod(depth_tex,q,0.).r);
		float lum=dot(textureLod(screen_tex,q,0.).rgb,vec3(.3,.59,.11));
		open+=w*sky*mix(smoothstep(.25,.8,lum),1.,.35);
	}
	open/=sum;
	float turn_=atan(to.x*wide.x,-to.y);
	float t=TIME*.006;
	float beams=texture(vapour,vec2(turn_*.17+t,.21+t*.4)).r*.62+texture(vapour,vec2(turn_*.45-t*1.3,.67)).r*.38;
	beams=smoothstep(.40,.68,beams);
	float fine=smoothstep(.42,.7,texture(vapour,vec2(turn_*1.1+t*2.,.43)).r);
	beams=mix(beams,max(beams*.7,fine),wood*.65);
	float z=textureLod(depth_tex,s,0.).r;
	float off=.08/max(z,.0008);
	float air=.5+.65*(1.-exp(-off*.16));
	float fall=exp(-away*mix(1.25,.95,golden));
	float power=(mix(.24,.78,golden)*(1.-night)+.16*moonlit*night)*(1.-.45*storm);
	vec3 tone=mix(vec3(1.,.95,.82),mix(vec3(1.,.66,.34),vec3(1.,.62,.55),dawn*.6),golden);
	tone=mix(tone,vec3(.55,.68,1.),night);
	float core=exp(-away*4.)*.35;
	ALBEDO=tone*air_tone*amount*power*(open*beams*fall*air*1.5+core*(.3+.7*open));
	ALPHA=1.;
}
