shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The border of a people, laid on the ground along one smooth line: a thin stroke in their two colours, then a soft
// tint that fades inland. COLOR.a fades it out where unknown country begins, COLOR.r is 0 close to the clouds there.
// NORMAL points inland; UV.y is 0 on the line, .5 at the foot of the stroke and 1 where the tint ends.
uniform vec4 tint : source_color=vec4(.1,.84,.82,1.);
// The outer half of the line wears the second colour of the people, the inner half their first.
uniform vec4 rim : source_color=vec4(0.);
uniform float ghost=1.;
uniform float reach=.05;
uniform float core=.02;
// A dotted line, for land that is held but not ruled in person. UV.x counts the dots; the colour between them may be clear.
uniform float dots=0.;
uniform vec4 between : source_color=vec4(0.);
varying float facing;
void vertex(){
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 look=CAMERA_POSITION_WORLD-at;
	float away=length(look);
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(look));
	// From far off the band widens, so that it never thins out. It is then drawn a little before the land.
	// Where the ground is seen at a slant the band is made wider by as much as the slant narrows it.
	float slant=dot(mat3(MODEL_MATRIX)*NORMAL,normalize(look));
	float full=min(1./sqrt(max(.05,1.-slant*slant)),2.2);
	VERTEX+=NORMAL*step(.25,UV.y)*(.034*smoothstep(5.,14.,away)*full+core*(full-1.));
	// Along the line of sight, so nothing moves on the screen.
	// The planet itself is turned, so the way to the eye is turned back into its own frame.
	VERTEX+=transpose(mat3(MODEL_MATRIX))*normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz)*mix(.15,1.,COLOR.r)*min(reach,away*.2);
}
void fragment(){
	float soft=clamp(fwidth(UV.y),.03,.2);
	float mid=1.-smoothstep(.48-soft,.48+soft,UV.y);
	float wash=pow(1.-smoothstep(.4,1.,UV.y),1.6);
	// Paint rather than light: a little less pure than the colour of the people, and never bright enough to glow.
	vec3 paint=mix(vec3(dot(tint.rgb,vec3(.3,.59,.11))),tint.rgb,.95)*.68;
	vec3 half_=mix(vec3(dot(rim.rgb,vec3(.3,.59,.11))),rim.rgb,.95)*.8;
	float cut=clamp(fwidth(UV.y),.01,.12);
	// The foot of the line is softened, so the first colour gets a little more room and light to look as broad.
	paint=mix(paint*mix(1.,1.3,rim.a*mid),half_,rim.a*(1.-smoothstep(.2-cut,.2+cut,UV.y)));
	if(dots>.5){
		// From further off two, four or eight dots become one, so that they never run together.
		float px=max(fwidth(UV.x),1e-5),n=exp2(clamp(ceil(log2(px*9.)),0.,3.));
		float s=abs(fract(UV.x/n)-.5)*2.,edge=clamp(px/n*2.,.04,.6);
		float on=1.-smoothstep(.56-edge,.56+edge,s);
		vec3 other=between.rgb*.8;
		paint=mix(mix(paint,other,between.a*.45*(1.-mid)),mix(other,paint*1.12,on),mid);
		mid*=mix(between.a*.95,1.,on);
	}
	ALBEDO=paint;
	ALPHA=max(mid*.92,wash*.34)*ghost*COLOR.a*smoothstep(0.,.12,facing);
}
