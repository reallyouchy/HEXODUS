shader_type spatial;
render_mode cull_back;
// Rock that has drifted since the worlds were made. Each piece turns in its own time and is made of its own stuff:
// most are grey stone, some rust with iron, and a few glint with ice or metal.
varying vec3 at;
varying flat float seed;
varying flat vec3 tone;
varying vec3 ta;
varying vec3 tb;
float hash(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float noise(vec3 p){
	vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1.,0.,0.)),f.x),mix(hash(i+vec3(0.,1.,0.)),hash(i+vec3(1.,1.,0.)),f.x),f.y),
		mix(mix(hash(i+vec3(0.,0.,1.)),hash(i+vec3(1.,0.,1.)),f.x),mix(hash(i+vec3(0.,1.,1.)),hash(i+vec3(1.,1.,1.)),f.x),f.y),f.z);
}
// Pits of one size: the floor is low, the lip stands up.
float pits(vec3 p){
	vec3 i=floor(p),f=fract(p);
	float d=9.;
	for(int k=0;k<8;k++){vec3 o=vec3(float(k&1),float((k>>1)&1),float((k>>2)&1));vec3 c=o+vec3(hash(i+o),hash(i+o+7.1),hash(i+o+3.7))*.7-.35-f;d=min(d,length(c)/(.35+.4*hash(i+o+9.3)));}
	return smoothstep(.0,.9,d)*1.2-.55*smoothstep(.85,1.25,d);
}
float high(vec3 p){return pits(p*1.5)*.62+noise(p*4.)*.3+noise(p*11.)*.14;}
void vertex(){
	seed=fract(float(INSTANCE_ID)*.61803);
	tone=COLOR.rgb;
	float a=TIME*(.05+.22*seed)+seed*6.283;
	mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
	// One scale for the grain, whatever the size of the mesh.
	at=normalize(VERTEX)*(1.6+seed)+seed*31.;
	ta=normalize(cross(NORMAL,vec3(.31,.9,.2)));
	tb=cross(NORMAL,ta);
	VERTEX.xz=r*VERTEX.xz;
	NORMAL.xz=r*NORMAL.xz;
	TANGENT=ta;TANGENT.xz=r*TANGENT.xz;
	BINORMAL=tb;BINORMAL.xz=r*BINORMAL.xz;
}
void fragment(){
	float h=high(at);
	// Seen from close by the pits and ridges catch the light; from afar they would only flicker.
	float near=smoothstep(.12,.02,length(fwidth(at)));
	if(near>.01){
		const float e=.045;
		vec2 g=vec2(high(at+normalize(ta)*e),high(at+normalize(tb)*e))-h;
		NORMAL=normalize(NORMAL-(normalize(TANGENT)*g.x+normalize(BINORMAL)*g.y)/e*.3*near);
	}
	vec3 col=max(tone,vec3(.2))*(.42+.62*h);
	col*=mix(vec3(1.),vec3(1.2,.86,.66),step(.72,seed)*.8);
	float vein=smoothstep(.06,.0,abs(noise(at*3.3+5.)-.5))*step(.55,seed);
	float ice=step(.9,seed);
	col=mix(col,mix(vec3(.95,.72,.38),vec3(.75,.9,1.),ice),vein*.75);
	ALBEDO=col;
	ROUGHNESS=mix(.95,.3,vein);
	METALLIC=vein*(1.-ice)*.7;
	EMISSION=mix(vec3(0.),vec3(.35,.6,.8),vein*ice)*.35+col*.03;
}
