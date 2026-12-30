shader_type spatial;
render_mode cull_disabled;
// The plates hung round a star. The face towards the star is polished gold; the face away from it is dark metal
// cut into cells, with the light it has gathered running along the seams.
uniform float reach=2.;
uniform vec3 gold=vec3(.95,.66,.28);
uniform vec3 glow=vec3(1.,.62,.22);
// Below nothing the bright face looks away from the middle, as round a world that a star shines on from outside.
uniform float away=1.;
varying vec3 at;
varying float lot;
void vertex(){
	at=VERTEX/reach;
	lot=fract(sin(float(INSTANCE_ID)*12.9898)*43758.5453);
}
float seam(vec2 p){
	vec2 f=abs(fract(p)-.5);
	float w=max(fwidth(p.x),fwidth(p.y));
	float d=.5-max(f.x,f.y);
	return (1.-smoothstep(.03,.03+w*1.5,d))/(1.+w*6.);
}
void fragment(){
	vec3 inward=normalize((VIEW_MATRIX*vec4(NODE_POSITION_WORLD,1.)).xyz-VERTEX);
	float star=smoothstep(-.1,.3,dot(normalize(NORMAL),inward*away));
	vec2 p=at.xz;
	float r=length(p);
	float cells=seam(p*5.+.5);
	float pulse=.55+.45*sin(TIME*1.4+lot*6.28-r*5.);
	float rim=smoothstep(.8,.97,r);
	ALBEDO=mix(vec3(.05,.055,.065)*(.7+.6*lot),gold*(.75+.25*lot),star);
	METALLIC=mix(.5,.35,star);
	ROUGHNESS=mix(.45,.3,star);
	EMISSION=mix(glow*(cells*(.25+.55*pulse)+rim*.5),gold*(.35+.12*cells),star);
}
