shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// A mote so near the lens that it has become a disc.
uniform vec4 tint : source_color;
uniform float soft=0.;
varying vec4 k;
void vertex(){k=COLOR;float s=length(MODEL_MATRIX[0].xyz);MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*s,INV_VIEW_MATRIX[1]*s,INV_VIEW_MATRIX[2]*s,MODEL_MATRIX[3]);}
void fragment(){
	float r=length(UV-.5)*2.;
	ALBEDO=tint.rgb;
	ALPHA=tint.a*k.a*smoothstep(1.,.82,r)*(.65+.35*smoothstep(.4,.9,r));
	if(soft>.5)ALPHA=tint.a*k.a*pow(max(0.,1.-r),1.8);
}
