shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, depth_draw_opaque, shadows_disabled;
// The solid part: only over country that is still wholly hidden, so nothing below it can ever be seen.
#include "res://art/mist.gdshaderinc"
void vertex(){
	p=VERTEX;
	bulk=1.;
	if(reveal>.5||lies(UV.x).r<.999)VERTEX=vec3(0.);
	else{
		vec2 much=spread(UV,UV2,COLOR.rgb);
		bulk=much.x;
		VERTEX=stand(VERTEX,much);
	}
}
void fragment(){
	vec3 s=normalize((inverse(MODEL_MATRIX)*vec4(sun_dir,0.)).xyz);
	ALBEDO=vapour(p,drift(p)*.6+drift(p*2.7)*.4,s);
}
