extends Control
class_name TraceTool

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(82, 68)
	size = Vector2(82, 68)

func _draw() -> void:
	var paper := Color(0.91, 0.80, 0.55, 0.78)
	var paper_edge := Color(0.36, 0.25, 0.12)
	var brush := Color(0.16, 0.09, 0.04)
	var handle := Color(0.58, 0.35, 0.16)
	draw_rect(Rect2(Vector2(4, 8), Vector2(58, 50)), paper, true)
	draw_rect(Rect2(Vector2(4, 8), Vector2(58, 50)), paper_edge, false, 2.0)
	draw_line(Vector2(18, 20), Vector2(48, 20), Color(0.50, 0.38, 0.20, 0.35), 1.0)
	draw_line(Vector2(18, 34), Vector2(46, 34), Color(0.50, 0.38, 0.20, 0.28), 1.0)
	draw_line(Vector2(58, 16), Vector2(76, 4), handle, 6.0)
	draw_line(Vector2(54, 22), Vector2(68, 42), brush, 7.0)
	draw_circle(Vector2(68, 42), 5.0, brush)
