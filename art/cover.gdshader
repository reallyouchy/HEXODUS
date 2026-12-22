shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, depth_draw_opaque, shadows_disabled;
// Unexplored country lies under a deep bank of cloud: this deck is its rolling top, drawn solid,
// and cumulus.gdshader puffs round off its edge. UV = cell, neighbour; UV2.x is 1 at a cell centre.
uniform float night;
uniform float golden;
uniform float season;
uniform float reveal=0.;
uniform float weather=.22;
uniform vec3 sun_dir=vec3(.6,.4,.7);
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
uniform sampler2D vapor : repeat_enable, filter_linear_mipmap;
varying vec3 p;
varying float rise;
float seen(int id){return texelFetch(state,ivec2(id%64,id/64),0).r;}
float puff(vec3 q){vec3 a=abs(normalize(q));a*=a;vec2 w=vec2(TIME*.003,0.);
	return dot(a,vec3(texture(vapor,q.yz*.27+w).r,texture(vapor,q.xz*.27+w).r,texture(vapor,q.xy*.27+w).r));}
void vertex(){
	p=VERTEX;
	rise=1.;
	if(reveal>.5||seen(int(UV.x+.5))>.5)VERTEX=vec3(0.);
	else if(UV2.x<.01&&seen(int(UV.y+.5))>.5){VERTEX=normalize(VERTEX)*10.;rise=0.;}
}
void fragment(){
	float f=puff(p)*.5+puff(p*2.7)*.3+puff(p*7.1)*.2;
	// Shade the folds from the slope of the vapour field.
	float e=.05;
	vec3 s=normalize((inverse(MODEL_MATRIX)*vec4(sun_dir,0.)).xyz);
	float lit=clamp(.5+(puff(p*1.4)-puff(p*1.4+s*.22))*3.2+(puff(p*4.)-puff(p*4.+s*.1))*1.6,0.,1.);
	vec3 shade=mix(vec3(.46,.55,.68),vec3(.52,.42,.55),golden);
	vec3 light=mix(vec3(.99,.975,.94),vec3(1.,.76,.52),golden);
	vec3 col=mix(shade,light,lit*.75+.25*f);
	col*=mix(.62,1.,rise);
	ALBEDO=mix(col,col*vec3(.17,.21,.34),night);
}
