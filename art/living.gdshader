shader_type canvas_item;
// One frame of a filmed loop melting into the next, so eight pictures a second move smoothly.
uniform float at=0.;
const vec2 GRID=vec2(8.,4.);
vec4 cell(sampler2D t,float i,vec2 uv,vec2 px){
	i=mod(i,GRID.x*GRID.y);
	vec2 c=vec2(mod(i,GRID.x),floor(i/GRID.x));
	return textureLod(t,(c+clamp(uv,px*GRID,1.-px*GRID))/GRID,0.);
}
void fragment(){
	float i=floor(at);
	COLOR=mix(cell(TEXTURE,i,UV,TEXTURE_PIXEL_SIZE),cell(TEXTURE,i+1.,UV,TEXTURE_PIXEL_SIZE),smoothstep(0.,1.,at-i));
}
