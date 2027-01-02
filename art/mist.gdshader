shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, depth_draw_never, shadows_disabled;
// The hem: the same cloud thinning out over known land beside the unknown, and over land it is lifting from.
#include "res://art/mist.gdshaderinc"
uniform sampler3D billow : repeat_enable, filter_linear_mipmap;
varying vec3 stood;
void vertex(){
	p=VERTEX;
	bulk=0.;
	vec3 own=lies(UV.x);
	if(reveal>.5||own.r>=.999||own.g<.5)VERTEX=vec3(0.);
	else{
		vec3 much=spread(UV,UV2,COLOR.rgb);
		bulk=much.x;
		VERTEX=stand(VERTEX,much);
		stood=VERTEX;
		// Drawn a little nearer to the eye, at the same place on screen, so that rising ground does not cut through it.
		vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
		VERTEX=mix(VERTEX,eye,min(.4/distance(VERTEX,eye),.4));
	}
}
void fragment(){
	if(bulk<.03)discard;
	float f=drift(p)*.6+drift(p*2.7)*.4;
	float c=1.-texture(billow,p*.71+.37).r;
	float ragged=(f-.5)*.9+(c-.6)*.35;
	float a=smoothstep(.09,.45,bulk+ragged*max(0.,.45-bulk)*1.2);
	if(a<.004)discard;
	vec3 s=normalize((inverse(MODEL_MATRIX)*vec4(sun_dir,0.)).xyz);
	vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
	ALBEDO=blanket(p,s,eye);
	ALPHA=a*over_sea(eye,normalize(stood-eye),distance(stood,eye));
}
