shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A route drawn as one stroke of the brush: a muted body with a dark rim, a soft shadow on the ground beside it and
// paler strokes that travel towards the tip. UV.x runs across the ribbon, UV.y along it, UV2.x is what is left before
// the tip. Lengths are in half widths.
uniform vec4 tint : source_color=vec4(1.,.8,.2,1.);
float hash(vec2 p){p=fract(p*vec2(.1031,.1137)+.07);p+=dot(p,p.yx+19.19);return fract((p.x+p.y)*p.x*7.13);}
float grain(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	float side=UV.x*2.-1.;
	float x=abs(side);
	float head=3.6;
	// Bristles run along the stroke.
	float worn=grain(vec2(side*9.,UV.y*.7))*.6+grain(vec2(side*21.,UV.y*1.9+7.))*.4;
	float tail=smoothstep(0.,5.,UV.y);
	float edge=UV2.x<head?UV2.x/head*.84:mix(.16,.34,tail);
	float d=edge-x+(worn-.5)*.05;
	float soft=max(fwidth(x),.03);
	float body=smoothstep(-soft,soft,d);
	float shade=exp(-max(-d,0.)*7.)*(1.-smoothstep(.75,1.,x))*smoothstep(0.,1.2,UV2.x+.4);
	float c=fract((UV.y+(UV2.x<head?0.:-x*2.2))*.17-TIME*.32);
	float band=smoothstep(0.,.6,c)*(1.-smoothstep(.7,1.,c));
	vec3 paint=mix(vec3(dot(tint.rgb,vec3(.3,.59,.11))),tint.rgb,.76)*(.7+.26*worn);
	// Light from one side gives the stroke some body.
	paint*=1.+side*.22;
	paint=mix(paint,vec3(1.,.95,.84),band*.26);
	float rim=1.-smoothstep(.02,.13,d);
	paint=mix(paint,paint*.32,rim);
	ALBEDO=mix(vec3(.05,.04,.035),paint,body);
	ALPHA=clamp(max(body*(.8+.12*band),shade*.4)*smoothstep(0.,2.5,UV.y)*tint.a,0.,1.);
}
