shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec4 deep : source_color;
uniform vec4 haze : source_color;
varying vec2 at;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	float d=length(VERTEX);
	float a=noise(at*vec2(1.5,5.4)+vec2(TIME*.18,TIME*.4)),b=noise(at*vec2(4.1,13.)-vec2(TIME*.3,TIME*.5)),c=noise(at*vec2(.12,.4)+TIME*.03);
	float w=a*.6+b*.4;
	float graze=smoothstep(4.,50.,d);
	vec3 col=mix(deep.rgb*(.55+.5*c),mix(haze.rgb,vec3(.6,.72,.86),.3),.2+.62*graze);
	col+=(w-.5)*.22*(1.-graze*.6);
	col+=haze.rgb*smoothstep(.78,.95,w)*.16;
	ALBEDO=col;
	ROUGHNESS=.25;
	SPECULAR=.4;
	NORMAL=normalize(NORMAL+vec3((a-.5)*.16,0.,(b-.5)*.16));
}
