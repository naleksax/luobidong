extends Control
class_name CatchDrop

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(28, 34)
	size = Vector2(28, 34)

func _draw() -> void:
	var outline := Color(0.10, 0.36, 0.42, 0.95)
	var body := Color(0.30, 0.76, 0.92, 0.96)
	var glow := Color(0.70, 0.96, 1.00, 0.80)
	var pts := PackedVector2Array([
		Vector2(14, 1),
		Vector2(24, 16),
		Vector2(22, 26),
		Vector2(14, 33),
		Vector2(6, 26),
		Vector2(4, 16)
	])
	draw_colored_polygon(pts, body)
	var edge := PackedVector2Array(pts)
	edge.append(pts[0])
	draw_polyline(edge, outline, 2.0, true)
	draw_circle(Vector2(15, 22), 8.0, Color(0.17, 0.58, 0.78, 0.65))
	draw_circle(Vector2(11, 13), 3.2, glow)
	draw_circle(Vector2(18, 9), 1.8, Color.WHITE)
