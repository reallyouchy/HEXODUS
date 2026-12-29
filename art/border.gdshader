shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The border of a people, laid on the ground along one smooth line: a painted core of even width with a soft dark
// edge, then a thin wash of the same paint that fades inland. COLOR.a fades it out where unknown country begins, COLOR.r is 0 close to the clouds there. NORMAL points inland; UV.y is 0 on the line, .5 at the foot of the core and 1 where the wash ends.
uniform vec4 tint : source_color=vec4(.1,.84,.82,1.);
// A second colour runs along the inner side of the first, and the wash behind them both.
uniform vec4 second : source_color=vec4(.1,.84,.82,1.);
uniform vec4 glow : source_color=vec4(.1,.84,.82,1.);
uniform float born=1.;
uniform float ghost=1.;
uniform float reach=.05;
uniform float core=.02;
varying float facing;
varying vec3 spot;
float hash(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float grain(vec3 p){
	vec3 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1.,0.,0.)),f.x),mix(hash(i+vec3(0.,1.,0.)),hash(i+vec3(1.,1.,0.)),f.x),f.y),
		mix(mix(hash(i+vec3(0.,0.,1.)),hash(i+vec3(1.,0.,1.)),f.x),mix(hash(i+vec3(0.,1.,1.)),hash(i+vec3(1.)),f.x),f.y),f.z);
}
// Pigment rather than light: a little less pure and a little darker than the colour of the people itself.
vec3 paint(vec3 c){return mix(vec3(dot(c,vec3(.3,.59,.11))),c,.82)*.88;}
void vertex(){
	spot=VERTEX/core;
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 look=CAMERA_POSITION_WORLD-at;
	float away=length(look);
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(look));
	// From far off the band widens, so that it never thins out. It is then drawn a little before the land.
	// Where the ground is seen at a slant the band is made wider by as much as the slant narrows it.
	float slant=dot(mat3(MODEL_MATRIX)*NORMAL,normalize(look));
	float full=min(1./sqrt(max(.05,1.-slant*slant)),2.2);
	VERTEX+=NORMAL*step(.25,UV.y)*(.04*smoothstep(6.,18.,away)*full+core*(full-1.));
	// Along the line of sight, so nothing moves on the screen.
	// The planet itself is turned, so the way to the eye is turned back into its own frame.
	VERTEX+=transpose(mat3(MODEL_MATRIX))*normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz)*mix(.15,1.,COLOR.r)*min(reach,away*.2);
}
void fragment(){
	float worn=grain(spot*.9)*.6+grain(spot*3.1)*.4;
	float soft=max(fwidth(UV.y),.03);
	float mid=1.-smoothstep(.46-soft,.46+soft,UV.y);
	float wash=pow(1.-smoothstep(.0,1.,UV.y),1.6);
	vec3 line=mix(paint(tint.rgb),paint(second.rgb),smoothstep(.29-soft,.29+soft,UV.y));
	line*=.84+.3*worn;
	// The stroke ends in a darker rim on its inner side, where the paint gathers.
	line*=1.-.45*smoothstep(.36,.46,UV.y);
	float shade=smoothstep(.4,.5,UV.y)*(1.-smoothstep(.5,.66,UV.y));
	ALBEDO=mix(mix(paint(glow.rgb)*(.75+.3*worn),vec3(.05,.045,.04),shade*.7),line,mid);
	ALPHA=clamp(max(mid*.9,max(wash*(.2+.14*worn),shade*.34)),0.,1.)*born*ghost*COLOR.a*smoothstep(0.,.12,facing);
}
