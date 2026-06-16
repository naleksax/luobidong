extends Control
class_name RhythmNote

@export var phase := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(50, 50)
	size = Vector2(50, 50)

func _draw() -> void:
	var ink := Color(0.11, 0.07, 0.04)
	var gold := Color(0.88, 0.67, 0.30)
	var blue := Color(0.35, 0.73, 0.88, 0.72)
	var center := Vector2(20, 30)
	draw_circle(center, 10.0, gold)
	draw_circle(center, 6.0, Color(0.42, 0.24, 0.10))
	draw_line(Vector2(28, 28), Vector2(28, 6), ink, 4.0)
	draw_arc(Vector2(36, 10), 10.0, -PI * 0.45, PI * 0.55, 18, ink, 3.0)
	draw_arc(Vector2(22, 28), 22.0 + float(phase % 3) * 4.0, -0.55, 0.55, 18, blue, 2.0)
