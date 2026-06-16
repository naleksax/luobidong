extends Control
class_name PaperGraph

var controller: Node

func _draw() -> void:
	if controller == null:
		return
	for link in controller.links:
		if typeof(link) != TYPE_ARRAY or link.size() < 2:
			continue
		var from_id: String = link[0]
		var to_id: String = link[1]
		if not controller.should_draw_link(from_id, to_id):
			continue
		if not controller.node_buttons.has(from_id) or not controller.node_buttons.has(to_id):
			continue
		var from_button: Button = controller.node_buttons[from_id]
		var to_button: Button = controller.node_buttons[to_id]
		if not from_button.visible or not to_button.visible:
			continue
		var start_point := from_button.position + from_button.size * 0.5
		var end_point := to_button.position + to_button.size * 0.5
		draw_line(start_point + Vector2(3, 4), end_point + Vector2(3, 4), Color(0.09, 0.06, 0.035, 0.22), 5.0)
		draw_line(start_point, end_point, Color(0.31, 0.25, 0.16, 0.82), 2.6)
