extends Control
class_name CatchPlayer

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(64, 58)
	size = Vector2(64, 58)

func _draw() -> void:
	var ink := Color(0.10, 0.07, 0.04)
	var robe := Color(0.22, 0.32, 0.29)
	var robe_dark := Color(0.13, 0.20, 0.18)
	var skin := Color(0.86, 0.66, 0.45)
	var bowl := Color(0.86, 0.68, 0.34)
	var bowl_dark := Color(0.28, 0.18, 0.08)

	draw_circle(Vector2(32, 12), 9.0, skin)
	draw_circle(Vector2(28, 8), 5.0, ink)
	draw_circle(Vector2(36, 9), 4.5, ink)
	draw_line(Vector2(38, 12), Vector2(42, 12), ink, 1.4)

	var body := PackedVector2Array([
		Vector2(22, 22),
		Vector2(42, 22),
		Vector2(50, 50),
		Vector2(14, 50)
	])
	draw_colored_polygon(body, robe)
	var body_edge := PackedVector2Array(body)
	body_edge.append(body[0])
	draw_polyline(body_edge, robe_dark, 2.0, true)
	draw_line(Vector2(32, 22), Vector2(32, 49), robe_dark, 1.5)

	draw_line(Vector2(23, 28), Vector2(12, 39), skin, 5.0)
	draw_line(Vector2(41, 28), Vector2(52, 39), skin, 5.0)
	draw_line(Vector2(22, 50), Vector2(18, 57), ink, 3.0)
	draw_line(Vector2(42, 50), Vector2(48, 57), ink, 3.0)

	var bowl_pts := PackedVector2Array([
		Vector2(16, 36),
		Vector2(48, 36),
		Vector2(42, 47),
		Vector2(22, 47)
	])
	draw_colored_polygon(bowl_pts, bowl)
	var bowl_edge := PackedVector2Array(bowl_pts)
	bowl_edge.append(bowl_pts[0])
	draw_polyline(bowl_edge, bowl_dark, 2.0, true)
	draw_arc(Vector2(32, 36), 16, PI, TAU, 24, bowl_dark, 2.0)
