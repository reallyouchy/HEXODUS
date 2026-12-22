shader_type spatial;
uniform bool always_tint=false;
uniform sampler2D site_tex : filter_nearest;
varying flat float memory;
varying vec3 ground;
varying float low;
void vertex(){
 memory=always_tint?1.:INSTANCE_CUSTOM.g;
 int id=int(INSTANCE_CUSTOM.b+.5)+2048*int(floor((INSTANCE_CUSTOM.r+.5)/64.));
 ground=texelFetch(site_tex,ivec2(id%64,id/64),0).rgb;
 low=(1.-smoothstep(.0,.12,VERTEX.y))*(INSTANCE_CUSTOM==vec4(0.)?0.:1.);
}
void fragment(){
 vec3 col=COLOR.rgb;
 // Footings settle into the soil colour so props sit in the land, not on it.
 col=mix(col,ground*.8,low*.55);
 if(memory>.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
 ALBEDO=col*.95;
 ROUGHNESS=.88;
}
