shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Water that mirrors its own leader's sky, with the light laid across it.
uniform vec4 deep : source_color;
uniform vec4 far : source_color;
uniform vec4 high : source_color;
uniform vec4 sun_col : source_color;
uniform vec3 sun_dir;
uniform float chop=1.;
uniform float glint=1.;
uniform float swell=0.;
varying vec3 at;
float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float wave(vec2 p){return noise(p*vec2(.7,1.5)+TIME*vec2(.22,.4))*.5+noise(p*vec2(2.1,4.6)-TIME*vec2(.5,.7))*.3+noise(p*vec2(6.,13.)+TIME*vec2(.9,1.2))*.2;}
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(swell>0.){float w=sin(at.x*.35+TIME*.9)+sin(at.z*.5+at.x*.12-TIME*1.1)+.6*sin(at.z*1.1-at.x*.7+TIME*1.6);VERTEX.y+=w*swell;at.y+=w*swell;}
}
void fragment(){
	vec3 v=normalize(CAMERA_POSITION_WORLD-at);
	float l=length(CAMERA_POSITION_WORLD-at);
	float e=.03+l*.004;
	float w=wave(at.xz),wx=wave(at.xz+vec2(e,0.))-w,wz=wave(at.xz+vec2(0.,e))-w;
	float soft=1./(1.+l*.045);
	vec3 n=normalize(vec3(-wx/e*.13*chop*soft,1.,-wz/e*.13*chop*soft));
	float f=pow(1.-max(0.,dot(n,v)),4.);
	vec3 r=reflect(-v,n);
	vec3 sky=mix(far.rgb,high.rgb,smoothstep(0.,.55,r.y));
	vec3 c=mix(deep.rgb*(.6+.7*w),sky,clamp(.12+.88*f,0.,1.));
	float g=max(0.,dot(normalize(r*vec3(1.,.7,1.)),normalize(sun_dir)));
	c+=sun_col.rgb*(pow(g,60.)*.35+pow(g,420.)*1.4)*glint;
	c+=vec3(.8,.87,.92)*smoothstep(.78,.92,w+swell*.35*sin(at.x*.35+TIME*.9))*chop*.22*(1.-f)*step(.05,swell);
	ALBEDO=mix(c,far.rgb,1.-exp(-l*.008));
}
