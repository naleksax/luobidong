extends Control
class_name RhythmRing

@export var pulse := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(88, 88)
	size = Vector2(88, 88)

func _process(delta: float) -> void:
	pulse = fmod(pulse + delta * 2.4, TAU)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var glow := 0.5 + sin(pulse) * 0.18
	draw_circle(center, 38.0, Color(0.22, 0.48, 0.52, 0.18 + glow * 0.10))
	draw_arc(center, 36.0, 0.0, TAU, 48, Color(0.54, 0.82, 0.82, 0.88), 3.0)
	draw_arc(center, 24.0, 0.0, TAU, 48, Color(0.91, 0.78, 0.46, 0.78), 2.0)
	draw_line(center + Vector2(-30, 0), center + Vector2(30, 0), Color(0.91, 0.78, 0.46, 0.45), 1.5)
	draw_line(center + Vector2(0, -30), center + Vector2(0, 30), Color(0.91, 0.78, 0.46, 0.45), 1.5)
