shader_type canvas_item;
// Tints a pane of any shape with the panels' gradient, keeping the soft edge of its outline.
uniform sampler2D pane : source_color, filter_linear, repeat_disable;
void fragment(){
	COLOR*=texture(pane,UV);
}
