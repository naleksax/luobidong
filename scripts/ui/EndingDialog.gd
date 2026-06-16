extends Control
class_name EndingDialog

signal restart_requested

const GameThemeScript = preload("res://scripts/ui/GameTheme.gd")

var title_label: Label
var body_label: RichTextLabel
var built := false

func _ready() -> void:
	build_dialog()

func build_dialog() -> void:
	if built:
		return
	built = true
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	z_index = 1000

	var scrim := ColorRect.new()
	scrim.color = Color(0.04, 0.035, 0.03, 0.72)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scrim)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 230
	panel.offset_top = 118
	panel.offset_right = -230
	panel.offset_bottom = -118
	panel.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.90, 0.78, 0.54, 0.98), Color(0.33, 0.22, 0.10), 3, 6))
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)

	var status := Label.new()
	status.text = "归档完成"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 32)
	status.add_theme_color_override("font_color", Color(0.16, 0.09, 0.04))
	box.add_child(status)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 26)
	title_label.add_theme_color_override("font_color", Color(0.22, 0.13, 0.05))
	box.add_child(title_label)

	body_label = RichTextLabel.new()
	body_label.bbcode_enabled = true
	body_label.fit_content = false
	body_label.custom_minimum_size = Vector2(0, 260)
	body_label.add_theme_font_size_override("normal_font_size", 20)
	body_label.add_theme_color_override("default_color", Color(0.12, 0.08, 0.04))
	box.add_child(body_label)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(buttons)

	var restart_button := Button.new()
	restart_button.text = "重新开始"
	restart_button.custom_minimum_size = Vector2(180, 46)
	restart_button.add_theme_font_size_override("font_size", 18)
	restart_button.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.31, 0.22, 0.11, 0.96), Color(0.18, 0.12, 0.06), 1, 3))
	restart_button.add_theme_stylebox_override("hover", GameThemeScript.make_box(Color(0.42, 0.30, 0.15, 0.98), Color(0.18, 0.12, 0.06), 1, 3))
	restart_button.add_theme_color_override("font_color", Color(0.94, 0.84, 0.62))
	restart_button.pressed.connect(func() -> void:
		restart_requested.emit()
	)
	buttons.add_child(restart_button)

func show_ending(title: String, body: String) -> void:
	build_dialog()
	title_label.text = title
	body_label.text = "[center][b]归档说明[/b][/center]\n\n" + escape_bbcode(body) + "\n\n[center]本次记录已经结束。点击“重新开始”再入洞。[/center]"
	visible = true
	move_to_front()

func hide_dialog() -> void:
	visible = false

func escape_bbcode(value: String) -> String:
	return value.replace("[", "[lb]").replace("]", "[rb]")
