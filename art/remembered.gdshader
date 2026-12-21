shader_type spatial;
uniform bool always_tint=false;
varying flat float memory;
void vertex(){
 memory=always_tint?1.:INSTANCE_CUSTOM.g;
}
void fragment(){
 vec3 col=COLOR.rgb;
 if(memory>.5)col=mix(col,vec3(dot(col,vec3(.3,.59,.11)))*.86+vec3(.03,.04,.06),.45);
 ALBEDO=col;
 ROUGHNESS=.88;
}
