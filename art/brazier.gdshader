shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled;
uniform float phase;
float hash(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*4375.73);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
 float t=TIME*2.85+phase;
 vec2 p=vec2(UV.x-.5,1.-UV.y);
 float h=p.y;
 float x=p.x+.115*h*sin(t*2.-h*9.)+.23*h*(noise(vec2(p.x*5.,h*6.-t))-.5);
 float n=noise(vec2(17.*x,h*5.-t*2.))*.63+noise(vec2(x*33.,h*8.-t*3.))*.37;
 float f=(1.-h)*(.39+n*.69)-abs(x)*2.25-h*.32;
 float halo=exp(-12.*p.x*p.x-3.8*h*h);
 ALBEDO=vec3(1.,.095,.005)*(.31*halo+smoothstep(.02,.19,f))+vec3(1.,.65,.08)*smoothstep(.19,.52,f)+vec3(1.,.97,.68)*smoothstep(.51,.8,f);
 ALPHA=smoothstep(0.,.082,h)*(1.-smoothstep(.41,.5,abs(p.x)));
}
