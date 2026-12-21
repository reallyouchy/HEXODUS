shader_type spatial;
render_mode unshaded, cull_disabled;
void vertex(){
	float f=smoothstep(.15,.55,VERTEX.y);
	VERTEX.y+=f*.126*sin(TIME*10.+VERTEX.x*17.+VERTEX.z*7.);
	VERTEX.x+=f*.055*sin(TIME*7.6+VERTEX.z*37.);
}
void fragment(){
	ALBEDO=vec3(1.,.22+.58*COLOR.g,.035);
	EMISSION=vec3(.94,.28,.014)*(.49+COLOR.g);
}
