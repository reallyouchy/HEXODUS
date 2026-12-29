shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The chosen tile: a worn gilt line laid on the ground, set off by a soft dark edge. It never rises above white, so
// nothing of it blooms over the town inside. UV.x runs along each tile edge, UV.y across from the outside in. NORMAL points inland.
uniform vec4 tint : source_color=vec4(.86,.64,.25,1.);
uniform float ghost=1.;
uniform float reach=0.;
uniform float wide=.02;
varying float facing;
varying vec3 spot;
float hash(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float grain(vec3 p){
	vec3 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1.,0.,0.)),f.x),mix(hash(i+vec3(0.,1.,0.)),hash(i+vec3(1.,1.,0.)),f.x),f.y),
		mix(mix(hash(i+vec3(0.,0.,1.)),hash(i+vec3(1.,0.,1.)),f.x),mix(hash(i+vec3(0.,1.,1.)),hash(i+vec3(1.)),f.x),f.y),f.z);
}
void vertex(){
	spot=VERTEX/wide;
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 look=CAMERA_POSITION_WORLD-at;
	float away=length(look);
	facing=dot(normalize(at-MODEL_MATRIX[3].xyz),normalize(look));
	// Wider from far off and at a slant, so that it stays one even line on the screen.
	float slant=dot(mat3(MODEL_MATRIX)*NORMAL,normalize(look));
	float full=min(1./sqrt(max(.05,1.-slant*slant)),2.);
	VERTEX+=NORMAL*(UV.y-.5)*wide*(full*(1.+smoothstep(5.,16.,away)*1.2)-1.);
	VERTEX+=transpose(mat3(MODEL_MATRIX))*normalize(look)*min(reach,away*.2);
}
void fragment(){
	float x=abs(UV.y*2.-1.);
	float worn=grain(spot*1.3)*.6+grain(spot*4.1)*.4;
	float soft=max(fwidth(x),.06);
	float line=1.-smoothstep(.5-soft,.5+soft,x+(worn-.5)*.14);
	float shade=pow(1.-smoothstep(.3,1.,x),1.3);
	vec3 gilt=tint.rgb*(.8+.34*worn);
	// The light falls along one edge of the line, as on a raised stroke of paint.
	gilt=mix(gilt,vec3(1.,.93,.74),smoothstep(.62,.4,UV.y)*smoothstep(.26,.4,UV.y)*.38);
	float beat=.95+.05*sin(TIME*2.2);
	ALBEDO=mix(vec3(.085,.06,.04),gilt*beat,line);
	ALPHA=clamp(max(line*.94,shade*.5),0.,1.)*ghost*tint.a*smoothstep(0.,.12,facing);
}
