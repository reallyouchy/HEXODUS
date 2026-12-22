shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Painted country behind a leader's terrace.
uniform vec4 low : source_color;
uniform vec4 high : source_color;
uniform vec4 haze : source_color;
uniform float snowline=99.;
uniform float dry=0.;
varying vec3 at;
varying vec3 up;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){at=VERTEX;up=NORMAL;}
void fragment(){
	float a=noise(at.xz*.35),b=noise(at.xz*1.9),c=noise(at.xz*11.);
	float slope=1.-normalize(up).y;
	vec3 col=mix(low.rgb,high.rgb,clamp(at.y*.09+.7*(a-.4),0.,1.));
	float fine=noise(at.xz*vec2(38.,19.)),tuft=noise(at.xz*vec2(90.,31.));
	float near=1.-smoothstep(4.,26.,length(VERTEX));
	col*=.5+.22*b+.2*c+near*(.3*fine+.26*tuft-.2);
	col=mix(col,vec3(dot(col,vec3(.33))),.12);
	col*=1.+dry*.1*sin(at.x*5.+at.z*9.+a*9.);
	vec3 rock=mix(vec3(.36,.33,.31),vec3(.58,.53,.47),b)*mix(vec3(1.),high.rgb*1.7,.4+.5*dry)*(.75+.5*noise(vec2(at.x*1.3,at.y*4.)));
	col=mix(col,rock,smoothstep(.12,.34,slope+.1*(b-.5)));
	col=mix(col,vec3(.93,.95,.99),smoothstep(-1.4,1.4,at.y-snowline+5.*(a-.5)-14.*(slope-.25)));
	float far=length(VERTEX);
	col=mix(col,mix(haze.rgb,vec3(.55,.66,.8),.35),1.-exp(-max(0.,far-9.)*.011));
	ALBEDO=col;
	ROUGHNESS=1.;
}
