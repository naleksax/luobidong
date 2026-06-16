extends Control
class_name PlayerMarker

func _ready() -> void:
	custom_minimum_size = Vector2(46, 46)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var shadow := Color(0.17, 0.11, 0.04, 0.46)
	var ink := Color(0.98, 0.93, 0.74, 1.0)
	var outline := Color(0.33, 0.22, 0.09, 1.0)
	var offset := Vector2(2, 3)
	_draw_runner(offset, shadow, 5.5)
	_draw_runner(Vector2.ZERO, outline, 6.5)
	_draw_runner(Vector2.ZERO, ink, 4.2)

func _draw_runner(offset: Vector2, color: Color, width: float) -> void:
	draw_arc(Vector2(26, 10) + offset, 6, 0, TAU, 24, color, width * 0.65)
	draw_line(Vector2(23, 18) + offset, Vector2(18, 29) + offset, color, width)
	draw_line(Vector2(18, 29) + offset, Vector2(31, 30) + offset, color, width)
	draw_line(Vector2(24, 22) + offset, Vector2(11, 18) + offset, color, width)
	draw_line(Vector2(30, 30) + offset, Vector2(40, 36) + offset, color, width)
	draw_line(Vector2(23, 30) + offset, Vector2(15, 43) + offset, color, width)
	draw_line(Vector2(15, 43) + offset, Vector2(5, 45) + offset, color, width)
	draw_line(Vector2(29, 31) + offset, Vector2(28, 43) + offset, color, width)
	draw_line(Vector2(28, 43) + offset, Vector2(42, 46) + offset, color, width)
