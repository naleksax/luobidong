extends Control
class_name StalactiteShape

@export var variant := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(58, 52)
	size = Vector2(58, 52)

func _draw() -> void:
	var rock := Color(0.53, 0.38, 0.20)
	var rock_dark := Color(0.24, 0.16, 0.08)
	var rock_light := Color(0.72, 0.58, 0.35, 0.75)
	var w := size.x
	var h := size.y
	var tip_x := w * (0.48 + float((variant % 3) - 1) * 0.08)
	var pts := PackedVector2Array([
		Vector2(2, 0),
		Vector2(w - 3, 0),
		Vector2(w * 0.72, h * 0.32),
		Vector2(tip_x, h - 2),
		Vector2(w * 0.30, h * 0.34)
	])
	draw_colored_polygon(pts, rock)
	var outline := PackedVector2Array(pts)
	outline.append(pts[0])
	draw_polyline(outline, rock_dark, 2.0, true)
	draw_line(Vector2(w * 0.35, 4), Vector2(tip_x - 4, h - 7), rock_dark, 1.3)
	draw_line(Vector2(w * 0.62, 5), Vector2(tip_x + 3, h - 10), rock_dark, 1.1)
	draw_line(Vector2(w * 0.20, 7), Vector2(w * 0.38, h * 0.34), rock_light, 1.0)
