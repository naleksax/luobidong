extends Control
class_name TraceStone

@export var correct := false
@export var variant := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(92, 128)
	size = Vector2(92, 128)

func _draw() -> void:
	var rock := Color(0.49, 0.36, 0.20)
	var rock_dark := Color(0.20, 0.13, 0.07)
	var rock_light := Color(0.72, 0.58, 0.35, 0.65)
	var ink_shadow := Color(0.07, 0.05, 0.04, 0.35)
	var w := size.x
	var h := size.y
	var pts := PackedVector2Array()
	if correct:
		pts = PackedVector2Array([
			Vector2(w * 0.44, 2),
			Vector2(w * 0.64, 3),
			Vector2(w * 0.70, h * 0.30),
			Vector2(w * 0.62, h * 0.55),
			Vector2(w * 0.54, h - 5),
			Vector2(w * 0.37, h - 4),
			Vector2(w * 0.34, h * 0.56),
			Vector2(w * 0.24, h * 0.31)
		])
	else:
		var lean := float((variant % 3) - 1) * 0.08
		pts = PackedVector2Array([
			Vector2(w * (0.18 + lean), 2),
			Vector2(w * (0.78 + lean), 4),
			Vector2(w * 0.68, h * 0.33),
			Vector2(w * (0.52 - lean), h - 8),
			Vector2(w * 0.30, h * 0.36)
		])
	draw_colored_polygon(pts, rock)
	var edge := PackedVector2Array(pts)
	edge.append(pts[0])
	draw_polyline(edge, rock_dark, 2.0, true)
	draw_line(Vector2(w * 0.28, h * 0.08), Vector2(w * 0.42, h * 0.72), ink_shadow, 2.0)
	draw_line(Vector2(w * 0.62, h * 0.10), Vector2(w * 0.55, h * 0.78), rock_dark, 1.4)
	draw_line(Vector2(w * 0.36, h * 0.16), Vector2(w * 0.48, h * 0.46), rock_light, 1.2)
	if correct:
		draw_circle(Vector2(w * 0.50, h * 0.77), 8.0, Color(0.08, 0.06, 0.04, 0.22))
