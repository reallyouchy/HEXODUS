shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;
// A portrait lens. Drawn over the finished solid scene and before any mist or flame: what stands behind the ruler falls
// out of focus with distance, and bright points open into discs. Colours pass through untouched where it is sharp.
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform float focus=4.;      // metres to the ruler's face
uniform float reach=.9;      // how much further stays sharp
uniform float wide=.012;     // widest blur, as a share of the frame height
uniform float falloff=9.;    // metres over which it opens
uniform int taps=20;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
float away(vec2 uv,mat4 inv){vec4 v=inv*vec4(uv*2.-1.,texture(depth,uv).r*2.-1.,1.);return -v.z/v.w;}
float open_at(float z){float d=max(0.,z-focus-reach);return d/(d+falloff);}
void fragment(){
	vec3 c=texture(scene,SCREEN_UV).rgb;
	float mine=open_at(away(SCREEN_UV,INV_PROJECTION_MATRIX));
	if(mine>.02){
		vec2 px=vec2(VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,1.)*wide*mine;
		float turn=fract(52.98*fract(dot(FRAGCOORD.xy,vec2(.0671,.00584))))*6.283;
		vec3 sum=c;float all=1.;
		for(int i=0;i<taps;i++){
			float r=sqrt((float(i)+.5)/float(taps)),a=float(i)*2.39996+turn;
			vec2 uv=SCREEN_UV+vec2(cos(a),sin(a))*r*px;
			vec3 s=texture(scene,uv).rgb;
			// The ruler never bleeds into what is behind them.
			float w=smoothstep(.0,.25,open_at(away(uv,INV_PROJECTION_MATRIX))/mine);
			w*=1.+1.6*smoothstep(.7,1.6,max(s.r,max(s.g,s.b)));
			sum+=s*w;all+=w;
		}
		c=sum/all;
	}
	ALBEDO=c;
}
