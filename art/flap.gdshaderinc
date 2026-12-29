// The beat of a wing: up from the shoulder, and the hand after it from the wrist. `beat` is where the stroke stands,
// `force` how hard the bird works; a bird that glides holds its wings a little raised.
void flap(inout vec3 v,inout vec3 n,float wing,float beat,float force){
	if(wing<.5)v.y-=.05*force*sin(beat);
	else{
		float s=sign(v.x),d=max(0.,abs(v.x)-.05),hand=max(0.,d-.42),arm=d-hand;
		float a=.12+force*.75*sin(beat),b=a*.55+force*(.7*sin(beat-1.1)-.12)-.1*(1.-force);
		vec2 o=vec2(.05+arm*cos(a)+hand*cos(b),arm*sin(a)+hand*sin(b));
		v.x=s*o.x;v.y+=o.y-.05*force*sin(beat);
		// On the way up the hand is drawn in.
		v.z-=hand*.35*force*max(0.,cos(beat));
		float t=hand>0.?b:a;n=normalize(vec3(-s*sin(t),cos(t),n.z*.3));
	}
}
