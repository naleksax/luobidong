extends Control

const GameContentScript = preload("res://scripts/data/GameContent.gd")
const GameStateScript = preload("res://scripts/model/GameState.gd")
const EndingRulesScript = preload("res://scripts/rules/EndingRules.gd")
const GameThemeScript = preload("res://scripts/ui/GameTheme.gd")
const PaperGraphScript = preload("res://scripts/ui/PaperGraph.gd")
const EndingDialogScript = preload("res://scripts/ui/EndingDialog.gd")
const PlayerMarkerScript = preload("res://scripts/ui/PlayerMarker.gd")
const CatchDropScript = preload("res://scripts/ui/CatchDrop.gd")
const CatchPlayerScript = preload("res://scripts/ui/CatchPlayer.gd")
const StalactiteShapeScript = preload("res://scripts/ui/StalactiteShape.gd")
const TraceStoneScript = preload("res://scripts/ui/TraceStone.gd")
const TraceToolScript = preload("res://scripts/ui/TraceTool.gd")
const RhythmRingScript = preload("res://scripts/ui/RhythmRing.gd")
const RhythmNoteScript = preload("res://scripts/ui/RhythmNote.gd")
const NODE_DRAG_THRESHOLD := 6.0
const CANVAS_DRAG_THRESHOLD := 8.0
const CANVAS_PAN_MIN := Vector2(-260, -300)
const CANVAS_PAN_MAX := Vector2(260, 180)
const DEFAULT_START_NODE := "gate"
const BASE_BAG_SLOTS := 8

var links: Array = GameContentScript.get_links()
var nodes: Dictionary = GameContentScript.get_nodes()
var state = GameStateScript.new()

var graph: Control
var top_prompt: Label
var detail_panel: PanelContainer
var detail_title: Label
var detail_text: RichTextLabel
var wen_label: Label
var yuan_label: Label
var guard_label: Label
var bag_grid: GridContainer
var fragment_grid: GridContainer
var item_info_title: Label
var item_info_text: RichTextLabel
var drag_label: Label
var restart_button: Button
var end_banner: Label
var ending_dialog
var choice_panel: Control
var choice_title: Label
var choice_body: RichTextLabel
var choice_options: VBoxContainer
var minigame_panel: PanelContainer
var minigame_title: Label
var minigame_text: RichTextLabel
var minigame_choice_label: Label
var minigame_feedback: RichTextLabel
var minigame_options: VBoxContainer
var active_minigame_node := ""
var selected_minigame_option := -1
var minigame_progress: Array = []
var minigame_playfield: Control
var catch_player: Control
var catch_drops: Array = []
var catch_rng := RandomNumberGenerator.new()
var catch_active := false
var catch_elapsed := 0.0
var catch_spawn_timer := 0.0
var catch_count := 0
var catch_target := 10
var catch_duration := 20.0
var catch_drop_speed := 220.0
var trace_active := false
var trace_tool: Control
var trace_targets: Array = []
var trace_progress := 0.0
var trace_wrong_time := 0.0
var trace_required := 2.0
var trace_fail_limit := 1.0
var rhythm_active := false
var rhythm_ring: Control
var rhythm_note: Control
var rhythm_index := 0
var rhythm_target := 4
var rhythm_speed := 180.0
var rhythm_fail_margin := 54.0
var player_marker: Control
var current_node_id := ""
var active_choice_node := ""
var canvas_offset := Vector2.ZERO
var panning_canvas := false
var canvas_pan_press_global := Vector2.ZERO
var canvas_pan_last_global := Vector2.ZERO
var canvas_was_dragged := false

var node_buttons := {}
var badge_labels := {}
var item_slots := {}

func _ready() -> void:
	build_scene()
	open_node(DEFAULT_START_NODE)
	refresh_all()

func _process(delta: float) -> void:
	if state.dragging_item != "" and drag_label != null:
		drag_label.global_position = get_global_mouse_position() + Vector2(14, 12)
	if catch_active:
		update_catch_minigame(delta)
	if trace_active:
		update_trace_minigame(delta)
	if rhythm_active:
		update_rhythm_minigame(delta)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		restart_game()
		return
	if rhythm_active and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		attempt_rhythm_hit()
		return
	if rhythm_active and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		attempt_rhythm_hit()
		return
	if state.is_game_over:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		pan_canvas(Vector2(0, 54))
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		pan_canvas(Vector2(0, -54))
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if can_start_canvas_pan(get_global_mouse_position()):
			panning_canvas = true
			canvas_pan_press_global = get_global_mouse_position()
			canvas_pan_last_global = canvas_pan_press_global
			canvas_was_dragged = false
		return
	if event is InputEventMouseMotion and panning_canvas and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var current_mouse := get_global_mouse_position()
		var total_delta := current_mouse - canvas_pan_press_global
		if total_delta.length() >= CANVAS_DRAG_THRESHOLD:
			canvas_was_dragged = true
		if canvas_was_dragged:
			pan_canvas(current_mouse - canvas_pan_last_global)
		canvas_pan_last_global = current_mouse
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if panning_canvas:
			panning_canvas = false
			if canvas_was_dragged:
				refresh_all()
				return
		if state.dragging_item != "":
			finish_drag(get_global_mouse_position())
		if state.moving_node != "":
			var released_node: String = str(state.moving_node)
			state.moving_node = ""
			if not state.node_was_dragged:
				open_node(released_node)
			else:
				refresh_all()

func build_scene() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.80, 0.64, 0.36)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	graph = PaperGraphScript.new()
	graph.controller = self
	graph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	graph.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(graph)

	top_prompt = Label.new()
	top_prompt.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_prompt.offset_top = 24
	top_prompt.offset_left = 140
	top_prompt.offset_right = -140
	top_prompt.custom_minimum_size = Vector2(0, 54)
	top_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_prompt.add_theme_font_size_override("font_size", 24)
	top_prompt.add_theme_color_override("font_color", Color.WHITE)
	add_child(top_prompt)

	end_banner = Label.new()
	end_banner.visible = false
	end_banner.set_anchors_preset(Control.PRESET_TOP_WIDE)
	end_banner.offset_top = 82
	end_banner.offset_left = 250
	end_banner.offset_right = -250
	end_banner.custom_minimum_size = Vector2(0, 42)
	end_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	end_banner.add_theme_font_size_override("font_size", 22)
	end_banner.add_theme_color_override("font_color", Color(0.16, 0.09, 0.04))
	end_banner.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.92, 0.82, 0.55, 0.96), Color(0.39, 0.27, 0.12), 2, 4))
	add_child(end_banner)

	for id in nodes.keys():
		make_node(id)
	build_player_marker()

	build_detail_panel()
	build_minigame_panel()
	build_bottom_bar()
	build_choice_panel()
	build_ending_dialog()

func build_player_marker() -> void:
	player_marker = PlayerMarkerScript.new()
	player_marker.size = Vector2(46, 46)
	player_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_marker.visible = false
	add_child(player_marker)

func build_detail_panel() -> void:
	detail_panel = PanelContainer.new()
	detail_panel.visible = false
	detail_panel.position = Vector2(290, 84)
	detail_panel.size = Vector2(700, 214)
	detail_panel.custom_minimum_size = Vector2(700, 214)
	detail_panel.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.87, 0.75, 0.53, 0.96), Color(0.42, 0.31, 0.16), 2, 4))
	add_child(detail_panel)

	var detail_margin := MarginContainer.new()
	detail_margin.add_theme_constant_override("margin_left", 18)
	detail_margin.add_theme_constant_override("margin_top", 12)
	detail_margin.add_theme_constant_override("margin_right", 18)
	detail_margin.add_theme_constant_override("margin_bottom", 12)
	detail_panel.add_child(detail_margin)

	var detail_box := VBoxContainer.new()
	detail_box.add_theme_constant_override("separation", 8)
	detail_margin.add_child(detail_box)

	var detail_head := HBoxContainer.new()
	detail_box.add_child(detail_head)
	detail_title = Label.new()
	detail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_title.add_theme_font_size_override("font_size", 22)
	detail_title.add_theme_color_override("font_color", Color(0.16, 0.11, 0.07))
	detail_head.add_child(detail_title)

	var close_button := Button.new()
	close_button.text = "收起"
	close_button.custom_minimum_size = Vector2(72, 30)
	close_button.pressed.connect(hide_detail)
	detail_head.add_child(close_button)

	detail_text = RichTextLabel.new()
	detail_text.bbcode_enabled = true
	detail_text.fit_content = false
	detail_text.custom_minimum_size = Vector2(0, 150)
	detail_text.add_theme_font_size_override("normal_font_size", 18)
	detail_text.add_theme_color_override("default_color", Color(0.13, 0.10, 0.07))
	detail_box.add_child(detail_text)

func build_minigame_panel() -> void:
	minigame_panel = PanelContainer.new()
	minigame_panel.visible = false
	minigame_panel.position = Vector2(290, 72)
	minigame_panel.size = Vector2(700, 520)
	minigame_panel.custom_minimum_size = Vector2(700, 520)
	minigame_panel.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.90, 0.78, 0.52, 0.98), Color(0.28, 0.20, 0.10), 2, 5))
	add_child(minigame_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	minigame_panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	minigame_title = Label.new()
	minigame_title.add_theme_font_size_override("font_size", 24)
	minigame_title.add_theme_color_override("font_color", Color(0.12, 0.08, 0.04))
	box.add_child(minigame_title)

	minigame_text = RichTextLabel.new()
	minigame_text.bbcode_enabled = true
	minigame_text.fit_content = false
	minigame_text.custom_minimum_size = Vector2(0, 50)
	minigame_text.add_theme_font_size_override("normal_font_size", 18)
	minigame_text.add_theme_color_override("default_color", Color(0.14, 0.10, 0.06))
	box.add_child(minigame_text)

	minigame_options = VBoxContainer.new()
	minigame_options.add_theme_constant_override("separation", 8)
	box.add_child(minigame_options)

	minigame_choice_label = Label.new()
	minigame_choice_label.custom_minimum_size = Vector2(0, 30)
	minigame_choice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	minigame_choice_label.add_theme_font_size_override("font_size", 16)
	minigame_choice_label.add_theme_color_override("font_color", Color(0.15, 0.10, 0.05))
	box.add_child(minigame_choice_label)

	minigame_feedback = RichTextLabel.new()
	minigame_feedback.bbcode_enabled = true
	minigame_feedback.fit_content = false
	minigame_feedback.custom_minimum_size = Vector2(0, 46)
	minigame_feedback.add_theme_font_size_override("normal_font_size", 16)
	minigame_feedback.add_theme_color_override("default_color", Color(0.16, 0.08, 0.04))
	box.add_child(minigame_feedback)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 10)
	box.add_child(actions)

	var cancel_button := Button.new()
	cancel_button.text = "暂不记录"
	cancel_button.custom_minimum_size = Vector2(110, 38)
	cancel_button.pressed.connect(close_minigame)
	actions.add_child(cancel_button)

func build_bottom_bar() -> void:
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 46
	bottom.offset_right = -46
	bottom.offset_top = -170
	bottom.offset_bottom = -24
	bottom.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.34, 0.27, 0.16, 0.83), Color(0.34, 0.27, 0.16, 0.83), 0, 5))
	add_child(bottom)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	bottom.add_child(h)

	var stats := VBoxContainer.new()
	stats.custom_minimum_size = Vector2(170, 0)
	stats.add_theme_constant_override("separation", 4)
	h.add_child(stats)
	wen_label = make_stat("文运：未明", stats)
	yuan_label = make_stat("仙缘：未明", stats)
	guard_label = make_stat("守护：未明", stats)

	restart_button = Button.new()
	restart_button.text = "重新开始"
	restart_button.visible = false
	restart_button.custom_minimum_size = Vector2(145, 32)
	restart_button.add_theme_font_size_override("font_size", 16)
	restart_button.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.83, 0.76, 0.62, 0.95), Color(0.30, 0.23, 0.14), 1, 2))
	restart_button.pressed.connect(restart_game)
	stats.add_child(restart_button)

	bag_grid = GridContainer.new()
	bag_grid.columns = 4
	bag_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(bag_grid)

	build_book_fragment_panel(h)
	build_item_info_panel(h)

	drag_label = Label.new()
	drag_label.visible = false
	drag_label.add_theme_font_size_override("font_size", 18)
	drag_label.add_theme_color_override("font_color", Color(0.08, 0.06, 0.04))
	drag_label.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.92, 0.83, 0.58, 0.96), Color(0.35, 0.27, 0.15), 1, 3))
	add_child(drag_label)

func build_book_fragment_panel(parent: Control) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(270, 0)
	panel.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.74, 0.64, 0.43, 0.42), Color(0.40, 0.30, 0.17), 1, 4))
	parent.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)

	var title := Label.new()
	title.text = "线装书碎片"
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.08, 0.06, 0.04))
	box.add_child(title)

	fragment_grid = GridContainer.new()
	fragment_grid.columns = 2
	box.add_child(fragment_grid)

func build_item_info_panel(parent: Control) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 0)
	panel.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.74, 0.64, 0.43, 0.42), Color(0.40, 0.30, 0.17), 1, 4))
	parent.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)

	item_info_title = Label.new()
	item_info_title.add_theme_font_size_override("font_size", 17)
	item_info_title.add_theme_color_override("font_color", Color(0.08, 0.06, 0.04))
	box.add_child(item_info_title)

	item_info_text = RichTextLabel.new()
	item_info_text.bbcode_enabled = true
	item_info_text.fit_content = false
	item_info_text.custom_minimum_size = Vector2(0, 78)
	item_info_text.add_theme_font_size_override("normal_font_size", 14)
	item_info_text.add_theme_color_override("default_color", Color(0.12, 0.09, 0.05))
	box.add_child(item_info_text)

func build_ending_dialog() -> void:
	ending_dialog = EndingDialogScript.new()
	ending_dialog.restart_requested.connect(restart_game)
	add_child(ending_dialog)

func build_choice_panel() -> void:
	choice_panel = Control.new()
	choice_panel.visible = false
	choice_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	choice_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	choice_panel.z_index = 900
	add_child(choice_panel)

	var scrim := ColorRect.new()
	scrim.color = Color(0.05, 0.04, 0.03, 0.58)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	choice_panel.add_child(scrim)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 270
	panel.offset_top = 126
	panel.offset_right = -270
	panel.offset_bottom = -130
	panel.add_theme_stylebox_override("panel", GameThemeScript.make_box(Color(0.90, 0.78, 0.53, 0.98), Color(0.34, 0.23, 0.10), 2, 5))
	choice_panel.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	choice_title = Label.new()
	choice_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choice_title.add_theme_font_size_override("font_size", 25)
	choice_title.add_theme_color_override("font_color", Color(0.17, 0.10, 0.04))
	box.add_child(choice_title)

	choice_body = RichTextLabel.new()
	choice_body.bbcode_enabled = true
	choice_body.fit_content = false
	choice_body.custom_minimum_size = Vector2(0, 155)
	choice_body.add_theme_font_size_override("normal_font_size", 19)
	choice_body.add_theme_color_override("default_color", Color(0.12, 0.08, 0.04))
	box.add_child(choice_body)

	choice_options = VBoxContainer.new()
	choice_options.add_theme_constant_override("separation", 10)
	box.add_child(choice_options)

	var cancel_button := Button.new()
	cancel_button.text = "先不下判断"
	cancel_button.custom_minimum_size = Vector2(160, 40)
	cancel_button.add_theme_font_size_override("font_size", 17)
	cancel_button.pressed.connect(close_choice_panel)
	box.add_child(cancel_button)

func hide_detail() -> void:
	detail_panel.visible = false

func get_node_data(id: String) -> Dictionary:
	if not nodes.has(id):
		push_warning("Unknown node id: %s" % id)
		return {}
	var data = nodes[id]
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("Invalid node data for id: %s" % id)
		return {}
	return data

func escape_bbcode(value: String) -> String:
	return value.replace("[", "[lb]").replace("]", "[rb]")

func set_rich_text(label: RichTextLabel, body: String, color_hex := "") -> void:
	var safe_body := escape_bbcode(body)
	if color_hex == "":
		label.text = safe_body
	else:
		label.text = "[color=#%s]%s[/color]" % [color_hex, safe_body]

func make_stat(text: String, parent: Control) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(145, 32)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color(0.08, 0.06, 0.04))
	l.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.83, 0.76, 0.62, 0.95), Color(0.30, 0.23, 0.14), 1, 2))
	parent.add_child(l)
	return l

func make_node(id: String) -> void:
	var data: Dictionary = get_node_data(id)
	if data.is_empty():
		return
	var node_type_value: String = GameContentScript.node_type(id, data)
	var b := Button.new()
	b.text = GameContentScript.node_title(id, data)
	b.position = data.get("pos", Vector2.ZERO)
	b.size = GameThemeScript.NODE_SIZE
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_stylebox_override("normal", GameThemeScript.node_box(node_type_value))
	b.add_theme_stylebox_override("hover", GameThemeScript.node_box(node_type_value, true))
	b.add_theme_color_override("font_color", Color(0.91, 0.84, 0.68))
	b.gui_input.connect(on_node_input.bind(id))
	add_child(b)
	node_buttons[id] = b

	var badge := TextureRect.new()
	var badge_kind := "手" if node_type_value == GameContentScript.TYPE_ITEM else str(data.get("badge", "查"))
	badge.texture = GameThemeScript.badge_texture(badge_kind)
	badge.position = data.get("pos", Vector2.ZERO) + GameThemeScript.BADGE_OFFSET
	badge.size = GameThemeScript.BADGE_SIZE
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(badge)
	badge_labels[id] = badge

func on_node_input(event: InputEvent, id: String) -> void:
	if state.is_game_over:
		return
	if not node_buttons.has(id):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			state.moving_node = id
			state.node_press_global = get_global_mouse_position()
			state.node_press_position = node_buttons[id].position
			state.node_was_dragged = false
		elif state.moving_node == id:
			if state.node_was_dragged:
				state.moving_node = ""
				refresh_all()
				return
			state.moving_node = ""
			open_node(id)
	elif event is InputEventMouseMotion and state.moving_node == id and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var delta: Vector2 = get_global_mouse_position() - state.node_press_global
		if delta.length() >= NODE_DRAG_THRESHOLD:
			state.node_was_dragged = true
		if state.node_was_dragged:
			move_node_to(id, state.node_press_position + delta)

func move_node_to(id: String, target_position: Vector2) -> void:
	if not node_buttons.has(id) or not badge_labels.has(id):
		return
	var button: Button = node_buttons[id]
	var viewport_size := get_viewport_rect().size
	var min_pos := Vector2(35, 78)
	var max_pos := Vector2(viewport_size.x - button.size.x - 35, viewport_size.y - 190)
	button.position = Vector2(
		clamp(target_position.x, min_pos.x, max_pos.x),
		clamp(target_position.y, min_pos.y, max_pos.y)
	)
	badge_labels[id].position = button.position + GameThemeScript.BADGE_OFFSET
	if current_node_id == id:
		move_player_to_node(id, true)
	graph.queue_redraw()

func can_start_canvas_pan(mouse_pos: Vector2) -> bool:
	if state.dragging_item != "" or state.moving_node != "":
		return false
	if minigame_panel != null and minigame_panel.visible:
		return false
	if detail_panel != null and detail_panel.visible and Rect2(detail_panel.global_position, detail_panel.size).has_point(mouse_pos):
		return false
	if choice_panel != null and choice_panel.visible:
		return false
	if ending_dialog != null and ending_dialog.visible:
		return false
	var viewport_size := get_viewport_rect().size
	if mouse_pos.y > viewport_size.y - 190:
		return false
	for id in node_buttons.keys():
		var button: Button = node_buttons[id]
		if button.visible and Rect2(button.global_position, button.size).has_point(mouse_pos):
			return false
	return true

func pan_canvas(delta: Vector2) -> void:
	if delta == Vector2.ZERO:
		return
	var target_offset := Vector2(
		clamp(canvas_offset.x + delta.x, CANVAS_PAN_MIN.x, CANVAS_PAN_MAX.x),
		clamp(canvas_offset.y + delta.y, CANVAS_PAN_MIN.y, CANVAS_PAN_MAX.y)
	)
	var applied_delta := target_offset - canvas_offset
	if applied_delta == Vector2.ZERO:
		return
	canvas_offset = target_offset
	for id in node_buttons.keys():
		var button: Button = node_buttons[id]
		button.position += applied_delta
		if badge_labels.has(id):
			badge_labels[id].position += applied_delta
	if player_marker != null and player_marker.visible:
		player_marker.position += applied_delta
	graph.queue_redraw()

func move_player_to_node(id: String, instant := false) -> void:
	var place_id: String = GameContentScript.place_for_node(id)
	if not node_buttons.has(place_id):
		return
	current_node_id = place_id
	var button: Button = node_buttons[place_id]
	var target := button.position + Vector2(button.size.x - 12, -32)
	player_marker.visible = true
	if instant or player_marker.position == Vector2.ZERO:
		player_marker.position = target
		return
	var tween := create_tween()
	tween.tween_property(player_marker, "position", target, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func show_need_prompt(id: String, data: Dictionary) -> void:
	top_prompt.text = str(data.get("prompt", "这里还需要一段记录。"))
	show_detail(str(data.get("name", id)), str(data.get("locked_text", data.get("locked_hint", data.get("text", "")))))

func open_node(id: String) -> void:
	if state.is_game_over:
		return
	if not state.is_unlocked(id):
		if should_show_locked_node(id):
			show_locked_node(id)
		return
	var data: Dictionary = get_node_data(id)
	if data.is_empty():
		return
	move_player_to_node(id)
	if data.has("need") and not state.completed.has(id):
		show_need_prompt(id, data)
		refresh_all()
		return
	state.visit(id)
	if GameContentScript.node_type(id, data) == GameContentScript.TYPE_ITEM:
		pick_item_node(id, data)
		refresh_all()
		return
	if data.has("final_choice"):
		finish_game(str(data.get("final_choice", "")))
		refresh_all()
		return
	top_prompt.text = str(data.get("prompt", "这里暂时还不能整理。"))
	if data.has("minigame") and not state.completed_minigames.has(id):
		start_minigame(id)
		refresh_all()
		return
	if data.has("choice_popup") and not state.completed.has(id):
		show_choice_panel(id, data)
		refresh_all()
		return
	show_detail(str(data.get("name", id)), str(data.get("text", "")))
	apply_node_reward(id)
	refresh_all()

func should_show_locked_node(id: String) -> bool:
	if not nodes.has(id):
		return false
	var data: Dictionary = get_node_data(id)
	if not data.has("locked_hint"):
		return false
	for link in links:
		if typeof(link) != TYPE_ARRAY or link.size() < 2:
			continue
		if str(link[1]) == id and state.is_unlocked(str(link[0])):
			return true
		if str(link[0]) == id and state.is_unlocked(str(link[1])):
			return true
	return false

func show_locked_node(id: String) -> void:
	var data: Dictionary = get_node_data(id)
	state.reveal_locked(id)
	top_prompt.text = str(data.get("prompt", "这里暂时还不能整理。"))
	show_detail(str(data.get("name", id)), str(data.get("locked_hint", "这里暂时还接不上。先查看已经亮起的相邻节点。")))
	refresh_all()

func start_minigame(id: String) -> void:
	var data: Dictionary = get_node_data(id)
	var minigame = data.get("minigame", {})
	if typeof(minigame) != TYPE_DICTIONARY:
		return
	active_minigame_node = id
	selected_minigame_option = -1
	minigame_progress = []
	detail_panel.visible = false
	minigame_title.text = str(minigame.get("title", data.get("name", id)))
	set_rich_text(minigame_text, str(minigame.get("text", "")), "21190f")
	minigame_choice_label.text = str(minigame.get("status", "进度：未开始"))
	set_rich_text(minigame_feedback, str(minigame.get("hint", "点击画面中的目标完成小游戏。")), "5a3217")
	for child in minigame_options.get_children():
		child.queue_free()
	var kind := str(minigame.get("kind", "pick"))
	if kind == "catch":
		build_catch_minigame(minigame)
	elif kind == "trace":
		build_trace_minigame(minigame)
	elif kind == "rhythm":
		build_rhythm_minigame(minigame)
	else:
		build_minigame_tokens(minigame)
	minigame_panel.visible = true

func build_catch_minigame(minigame: Dictionary) -> void:
	catch_rng.randomize()
	catch_drops.clear()
	catch_elapsed = 0.0
	catch_spawn_timer = 0.0
	catch_count = 0
	catch_target = int(minigame.get("target", 10))
	catch_duration = float(minigame.get("duration", 20.0))
	catch_drop_speed = float(minigame.get("drop_speed", 220.0))
	minigame_choice_label.text = "接到：" + str(catch_count) + " / " + str(catch_target) + "    时间：" + str(int(ceil(catch_duration)))

	minigame_playfield = Control.new()
	minigame_playfield.custom_minimum_size = Vector2(640, 260)
	minigame_playfield.mouse_filter = Control.MOUSE_FILTER_STOP
	minigame_options.add_child(minigame_playfield)

	var field_bg := ColorRect.new()
	field_bg.color = Color(0.42, 0.31, 0.18, 0.92)
	field_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	minigame_playfield.add_child(field_bg)

	var ceiling := ColorRect.new()
	ceiling.color = Color(0.25, 0.18, 0.10, 0.96)
	ceiling.position = Vector2(0, 0)
	ceiling.size = Vector2(640, 36)
	minigame_playfield.add_child(ceiling)

	var stone_index := 0
	for x in [62, 165, 280, 400, 522]:
		var stone := StalactiteShapeScript.new()
		stone.variant = stone_index
		stone.position = Vector2(x, 24)
		stone.size = Vector2(58, 52)
		minigame_playfield.add_child(stone)
		stone_index += 1

	catch_player = CatchPlayerScript.new()
	catch_player.size = Vector2(58, 44)
	catch_player.position = Vector2(291, 204)
	minigame_playfield.add_child(catch_player)
	catch_active = true

func update_catch_minigame(delta: float) -> void:
	if active_minigame_node == "" or minigame_playfield == null or catch_player == null:
		catch_active = false
		return
	var field_size := Vector2(640, 260)
	var mouse_x := minigame_playfield.get_local_mouse_position().x
	catch_player.position.x = clamp(mouse_x - catch_player.size.x * 0.5, 8.0, field_size.x - catch_player.size.x - 8.0)
	catch_player.position.y = field_size.y - catch_player.size.y - 8.0

	catch_elapsed += delta
	update_catch_status()
	catch_spawn_timer -= delta
	if catch_spawn_timer <= 0.0:
		spawn_catch_drop()
		catch_spawn_timer = catch_rng.randf_range(0.28, 0.62)

	var player_rect := Rect2(catch_player.position, catch_player.size)
	for i in range(catch_drops.size() - 1, -1, -1):
		var drop_data: Dictionary = catch_drops[i]
		var drop := drop_data.get("node", null) as Control
		if drop == null or not is_instance_valid(drop):
			catch_drops.remove_at(i)
			continue
		var speed := float(drop_data.get("speed", catch_drop_speed))
		drop.position.y += speed * delta
		var drop_rect := Rect2(drop.position, drop.size)
		if drop_rect.intersects(player_rect):
			drop.queue_free()
			catch_drops.remove_at(i)
			catch_count += 1
			update_catch_status()
			if catch_count >= catch_target:
				complete_minigame(active_minigame_node)
				return
		elif drop.position.y > field_size.y + 18:
			drop.queue_free()
			catch_drops.remove_at(i)

	if catch_elapsed >= catch_duration:
		var data: Dictionary = get_node_data(active_minigame_node)
		var minigame = data.get("minigame", {})
		top_prompt.text = str(minigame.get("fail_prompt", "水声散开了。")) if typeof(minigame) == TYPE_DICTIONARY else "水声散开了。"
		reset_catch_round(str(minigame.get("fail_text", "水痕还连不成句，请重新尝试。")) if typeof(minigame) == TYPE_DICTIONARY else "水痕还连不成句，请重新尝试。")

func spawn_catch_drop() -> void:
	if minigame_playfield == null:
		return
	var drop := CatchDropScript.new()
	drop.size = Vector2(30, 30)
	drop.position = Vector2(catch_rng.randf_range(20.0, 590.0), 34.0)
	minigame_playfield.add_child(drop)
	catch_drops.append({"node": drop, "speed": catch_rng.randf_range(catch_drop_speed * 0.85, catch_drop_speed * 1.25)})

func reset_catch_round(message: String) -> void:
	for drop_data in catch_drops:
		var drop := drop_data.get("node", null) as Control
		if drop != null and is_instance_valid(drop):
			drop.queue_free()
	catch_drops.clear()
	catch_elapsed = 0.0
	catch_spawn_timer = 0.25
	catch_count = 0
	update_catch_status()
	set_rich_text(minigame_feedback, message, "7a1f12")

func update_catch_status() -> void:
	var remaining: int = max(0, int(ceil(catch_duration - catch_elapsed)))
	minigame_choice_label.text = "接到：" + str(catch_count) + " / " + str(catch_target) + "    时间：" + str(remaining)

func build_trace_minigame(minigame: Dictionary) -> void:
	trace_targets.clear()
	trace_progress = 0.0
	trace_wrong_time = 0.0
	trace_required = float(minigame.get("trace_required", 2.0))
	trace_fail_limit = float(minigame.get("trace_fail_limit", 1.0))
	minigame_choice_label.text = "拓印：0%"

	minigame_playfield = Control.new()
	minigame_playfield.custom_minimum_size = Vector2(640, 260)
	minigame_playfield.size = Vector2(640, 260)
	minigame_playfield.mouse_filter = Control.MOUSE_FILTER_STOP
	minigame_options.add_child(minigame_playfield)

	var field_bg := ColorRect.new()
	field_bg.color = Color(0.42, 0.31, 0.18, 0.92)
	field_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	minigame_playfield.add_child(field_bg)

	var ceiling := ColorRect.new()
	ceiling.color = Color(0.25, 0.18, 0.10, 0.96)
	ceiling.position = Vector2(0, 0)
	ceiling.size = Vector2(640, 42)
	minigame_playfield.add_child(ceiling)

	var specs := [
		{"pos": Vector2(72, 38), "correct": false},
		{"pos": Vector2(192, 34), "correct": true},
		{"pos": Vector2(320, 40), "correct": false},
		{"pos": Vector2(458, 36), "correct": false}
	]
	var index := 0
	for spec in specs:
		var stone := TraceStoneScript.new()
		stone.correct = bool(spec.get("correct", false))
		stone.variant = index
		stone.position = spec.get("pos", Vector2.ZERO)
		stone.size = Vector2(92, 128)
		minigame_playfield.add_child(stone)
		trace_targets.append({"node": stone, "correct": stone.correct})
		index += 1

	trace_tool = TraceToolScript.new()
	trace_tool.size = Vector2(82, 68)
	trace_tool.position = Vector2(280, 170)
	minigame_playfield.add_child(trace_tool)
	trace_active = true

func update_trace_minigame(delta: float) -> void:
	if active_minigame_node == "" or minigame_playfield == null or trace_tool == null:
		trace_active = false
		return
	var field_size := Vector2(640, 260)
	var mouse_pos := minigame_playfield.get_local_mouse_position()
	trace_tool.position = Vector2(
		clamp(mouse_pos.x - trace_tool.size.x * 0.5, 4.0, field_size.x - trace_tool.size.x - 4.0),
		clamp(mouse_pos.y - trace_tool.size.y * 0.5, 46.0, field_size.y - trace_tool.size.y - 4.0)
	)
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		update_trace_status()
		return

	var tool_rect := Rect2(trace_tool.position + Vector2(8, 8), trace_tool.size - Vector2(16, 16))
	var on_correct := false
	var on_wrong := false
	for target_data in trace_targets:
		var target := target_data.get("node", null) as Control
		if target == null or not is_instance_valid(target):
			continue
		if tool_rect.intersects(Rect2(target.position, target.size)):
			if bool(target_data.get("correct", false)):
				on_correct = true
			else:
				on_wrong = true
	if on_correct:
		trace_progress = min(trace_required, trace_progress + delta)
		trace_wrong_time = max(0.0, trace_wrong_time - delta * 0.8)
	elif on_wrong:
		trace_wrong_time += delta
		trace_progress = max(0.0, trace_progress - delta * 0.45)
	else:
		trace_wrong_time = max(0.0, trace_wrong_time - delta * 0.35)

	if trace_progress >= trace_required:
		complete_minigame(active_minigame_node)
		return
	if trace_wrong_time >= trace_fail_limit:
		var data: Dictionary = get_node_data(active_minigame_node)
		var minigame = data.get("minigame", {})
		top_prompt.text = str(minigame.get("fail_prompt", "操作没有对上。"))
		reset_trace_round(str(minigame.get("fail_text", "这道轮廓接不上纸角，再看洞顶。")) if typeof(minigame) == TYPE_DICTIONARY else "这道轮廓接不上纸角，再看洞顶。")
		return
	update_trace_status()

func reset_trace_round(message: String) -> void:
	trace_progress = 0.0
	trace_wrong_time = 0.0
	update_trace_status()
	set_rich_text(minigame_feedback, message, "7a1f12")

func update_trace_status() -> void:
	var percent := int(round((trace_progress / trace_required) * 100.0)) if trace_required > 0.0 else 0
	minigame_choice_label.text = "拓印：" + str(clamp(percent, 0, 100)) + "%"

func build_rhythm_minigame(minigame: Dictionary) -> void:
	rhythm_index = 0
	rhythm_target = int(minigame.get("target", 4))
	rhythm_speed = float(minigame.get("note_speed", 180.0))
	minigame_choice_label.text = "节拍：0 / " + str(rhythm_target)

	minigame_playfield = Control.new()
	minigame_playfield.custom_minimum_size = Vector2(640, 260)
	minigame_playfield.size = Vector2(640, 260)
	minigame_playfield.mouse_filter = Control.MOUSE_FILTER_STOP
	minigame_options.add_child(minigame_playfield)

	var field_bg := ColorRect.new()
	field_bg.color = Color(0.34, 0.25, 0.18, 0.94)
	field_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	minigame_playfield.add_child(field_bg)

	for i in range(5):
		var wave := RhythmRingScript.new()
		wave.modulate = Color(0.55, 0.78, 0.78, 0.16)
		wave.position = Vector2(42 + i * 88, 88 + (i % 2) * 12)
		wave.size = Vector2(64, 64)
		minigame_playfield.add_child(wave)

	rhythm_ring = RhythmRingScript.new()
	rhythm_ring.position = Vector2(500, 86)
	rhythm_ring.size = Vector2(88, 88)
	minigame_playfield.add_child(rhythm_ring)
	spawn_rhythm_note()
	rhythm_active = true

func update_rhythm_minigame(delta: float) -> void:
	if active_minigame_node == "" or minigame_playfield == null or rhythm_note == null:
		rhythm_active = false
		return
	rhythm_note.position.x += rhythm_speed * delta
	var note_center_x := rhythm_note.position.x + rhythm_note.size.x * 0.5
	var ring_center_x := rhythm_ring.position.x + rhythm_ring.size.x * 0.5
	if note_center_x > ring_center_x + rhythm_fail_margin:
		var data: Dictionary = get_node_data(active_minigame_node)
		var minigame = data.get("minigame", {})
		top_prompt.text = str(minigame.get("fail_prompt", "操作没有对上。"))
		reset_rhythm_round(str(minigame.get("fail_text", "节拍没有接上，请重新尝试。")) if typeof(minigame) == TYPE_DICTIONARY else "节拍没有接上，请重新尝试。")

func attempt_rhythm_hit() -> void:
	if not rhythm_active or rhythm_note == null or rhythm_ring == null:
		return
	var note_center := rhythm_note.position + rhythm_note.size * 0.5
	var ring_center := rhythm_ring.position + rhythm_ring.size * 0.5
	if abs(note_center.x - ring_center.x) <= 38.0 and abs(note_center.y - ring_center.y) <= 48.0:
		rhythm_index += 1
		minigame_choice_label.text = "节拍：" + str(rhythm_index) + " / " + str(rhythm_target)
		rhythm_note.queue_free()
		rhythm_note = null
		if rhythm_index >= rhythm_target:
			complete_minigame(active_minigame_node)
			return
		spawn_rhythm_note()
	else:
		var data: Dictionary = get_node_data(active_minigame_node)
		var minigame = data.get("minigame", {})
		top_prompt.text = str(minigame.get("fail_prompt", "操作没有对上。"))
		reset_rhythm_round(str(minigame.get("fail_text", "节拍没有接上，请重新尝试。")) if typeof(minigame) == TYPE_DICTIONARY else "节拍没有接上，请重新尝试。")

func spawn_rhythm_note() -> void:
	if minigame_playfield == null:
		return
	rhythm_note = RhythmNoteScript.new()
	rhythm_note.phase = rhythm_index
	rhythm_note.size = Vector2(50, 50)
	var y_positions := [104.0, 132.0, 92.0, 92.0]
	rhythm_note.position = Vector2(42, y_positions[rhythm_index % y_positions.size()])
	minigame_playfield.add_child(rhythm_note)

func reset_rhythm_round(message: String) -> void:
	if rhythm_note != null and is_instance_valid(rhythm_note):
		rhythm_note.queue_free()
	rhythm_index = 0
	minigame_choice_label.text = "节拍：0 / " + str(rhythm_target)
	set_rich_text(minigame_feedback, message, "7a1f12")
	spawn_rhythm_note()

func build_minigame_tokens(minigame: Dictionary) -> void:
	var tokens = minigame.get("tokens", minigame.get("options", []))
	if typeof(tokens) != TYPE_ARRAY:
		tokens = []
	var grid := GridContainer.new()
	grid.columns = int(minigame.get("columns", max(1, tokens.size())))
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	minigame_options.add_child(grid)
	for i in range(tokens.size()):
		var token = tokens[i]
		var label := "?"
		var caption := ""
		if typeof(token) == TYPE_DICTIONARY:
			label = str(token.get("mark", token.get("label", "?")))
			caption = str(token.get("caption", ""))
		else:
			label = str(token)
		var button := Button.new()
		button.text = label + ("\n" + caption if caption != "" else "")
		button.custom_minimum_size = Vector2(180, 92)
		button.add_theme_font_size_override("font_size", 24)
		button.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.55, 0.42, 0.22, 0.95), Color(0.25, 0.18, 0.09), 1, 4))
		button.add_theme_stylebox_override("hover", GameThemeScript.make_box(Color(0.66, 0.51, 0.27, 0.98), Color(0.25, 0.18, 0.09), 1, 4))
		button.add_theme_color_override("font_color", Color(0.96, 0.88, 0.68))
		button.pressed.connect(handle_minigame_token.bind(i))
		grid.add_child(button)

func handle_minigame_token(token_index: int) -> void:
	if active_minigame_node == "":
		return
	var data: Dictionary = get_node_data(active_minigame_node)
	var minigame = data.get("minigame", {})
	if typeof(minigame) != TYPE_DICTIONARY:
		close_minigame()
		return
	var kind := str(minigame.get("kind", "pick"))
	if kind == "order":
		handle_order_minigame(token_index, minigame)
	else:
		resolve_minigame_option(token_index)

func handle_order_minigame(token_index: int, minigame: Dictionary) -> void:
	var order = minigame.get("order", [])
	if typeof(order) != TYPE_ARRAY or order.is_empty():
		resolve_minigame_option(token_index)
		return
	var next_index := int(order[minigame_progress.size()])
	if token_index != next_index:
		top_prompt.text = str(minigame.get("fail_prompt", "操作没有对上。"))
		minigame_progress = []
		minigame_choice_label.text = str(minigame.get("status", "进度：未开始"))
		set_rich_text(minigame_feedback, str(minigame.get("fail_text", "顺序没有接上，请重新尝试。")), "7a1f12")
		return
	minigame_progress.append(token_index)
	minigame_choice_label.text = "进度：" + str(minigame_progress.size()) + " / " + str(order.size())
	if minigame_progress.size() >= order.size():
		complete_minigame(active_minigame_node)
	else:
		set_rich_text(minigame_feedback, str(minigame.get("step_text", "继续点击下一处目标。")), "5a3217")

func resolve_minigame_option(option_index: int) -> void:
	if active_minigame_node == "":
		return
	var data: Dictionary = get_node_data(active_minigame_node)
	var minigame = data.get("minigame", {})
	if typeof(minigame) != TYPE_DICTIONARY:
		close_minigame()
		return
	if option_index < 0:
		set_rich_text(minigame_feedback, "请先选择一条记录。", "7a1f12")
		return
	var correct_index := int(minigame.get("correct", -1))
	if option_index == correct_index:
		complete_minigame(active_minigame_node)
	else:
		top_prompt.text = str(minigame.get("fail_prompt", "操作没有对上。"))
		set_rich_text(minigame_feedback, str(minigame.get("fail_text", "顺序没有接上，请重新尝试。")), "7a1f12")
		selected_minigame_option = -1
		refresh_all()

func complete_minigame(id: String) -> void:
	var data: Dictionary = get_node_data(id)
	var minigame = data.get("minigame", {})
	var reward = data.get("minigame_reward", {})
	if typeof(reward) != TYPE_DICTIONARY:
		reward = {}
	state.visit(id)
	state.reward_node(id, data)
	state.complete_minigame(id, reward)
	top_prompt.text = str(minigame.get("success_prompt", data.get("prompt", "")))
	show_detail(str(data.get("name", id)), str(minigame.get("success_text", data.get("text", ""))))
	close_minigame()
	refresh_all()

func close_minigame() -> void:
	catch_active = false
	trace_active = false
	rhythm_active = false
	for drop_data in catch_drops:
		var drop := drop_data.get("node", null) as Control
		if drop != null and is_instance_valid(drop):
			drop.queue_free()
	catch_drops.clear()
	trace_targets.clear()
	if rhythm_note != null and is_instance_valid(rhythm_note):
		rhythm_note.queue_free()
	rhythm_note = null
	active_minigame_node = ""
	selected_minigame_option = -1
	minigame_progress = []
	minigame_panel.visible = false

func show_detail(title: String, body: String) -> void:
	detail_title.text = title
	set_rich_text(detail_text, body, "21190f")
	detail_panel.visible = true

func show_choice_panel(id: String, data: Dictionary) -> void:
	var choice_data = data.get("choice_popup", {})
	if typeof(choice_data) != TYPE_DICTIONARY:
		show_detail(str(data.get("name", id)), str(data.get("text", "")))
		return
	active_choice_node = id
	choice_title.text = str(choice_data.get("title", data.get("name", id)))
	set_rich_text(choice_body, str(choice_data.get("text", data.get("text", ""))), "21190f")
	for child in choice_options.get_children():
		child.queue_free()
	var options = choice_data.get("options", [])
	if typeof(options) != TYPE_ARRAY:
		options = []
	for option in options:
		if typeof(option) != TYPE_DICTIONARY:
			continue
		var button := Button.new()
		button.text = str(option.get("label", "记录这一笔"))
		button.custom_minimum_size = Vector2(0, 44)
		button.add_theme_font_size_override("font_size", 17)
		button.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.32, 0.24, 0.13, 0.96), Color(0.18, 0.12, 0.06), 1, 3))
		button.add_theme_stylebox_override("hover", GameThemeScript.make_box(Color(0.43, 0.31, 0.16, 0.98), Color(0.18, 0.12, 0.06), 1, 3))
		button.add_theme_color_override("font_color", Color(0.94, 0.84, 0.62))
		button.pressed.connect(resolve_choice.bind(option))
		choice_options.add_child(button)
	detail_panel.visible = false
	choice_panel.visible = true
	choice_panel.move_to_front()

func close_choice_panel() -> void:
	active_choice_node = ""
	choice_panel.visible = false

func resolve_choice(option: Dictionary) -> void:
	if active_choice_node == "":
		close_choice_panel()
		return
	var node_id := active_choice_node
	var data: Dictionary = get_node_data(node_id)
	var reward = option.get("reward", {})
	if typeof(reward) == TYPE_DICTIONARY:
		state.reward_node(node_id, reward)
	close_choice_panel()
	top_prompt.text = str(option.get("prompt", data.get("prompt", "")))
	if option.has("ending_choice"):
		finish_game(str(option.get("ending_choice", "")))
		return
	show_detail(str(option.get("title", data.get("name", node_id))), str(option.get("text", data.get("text", ""))))
	refresh_all()

func apply_node_reward(id: String) -> void:
	var data: Dictionary = get_node_data(id)
	if data.is_empty():
		return
	var rewarded: bool = state.reward_node(id, data)
	if not rewarded:
		return
	var ending_choice: String = EndingRulesScript.auto_ending_choice_after_node(id, data, state)
	if ending_choice != "":
		finish_game(ending_choice)

func pick_item_node(id: String, data: Dictionary) -> void:
	var item_name := GameContentScript.pickup_item_for_node(id, data)
	if item_name == "":
		return
	if state.completed.has(id):
		state.selected_item = item_name
		top_prompt.text = "已获得记录材料：" + item_name
		show_detail(item_name, "这件记录材料已经在背包里。\n\n" + GameContentScript.item_description(item_name))
		return
	state.reward_node(id, data)
	state.add_unique(state.found_items, item_name)
	state.selected_item = item_name
	top_prompt.text = "已获得记录材料：" + item_name
	show_detail("获得记录材料：" + item_name, "我把【" + item_name + "】收进背包。\n\n" + GameContentScript.item_description(item_name))

func use_item_on_node(item: String, id: String) -> void:
	if state.is_game_over:
		return
	if item == "" or not state.found_items.has(item):
		refresh_all()
		return
	if not state.is_unlocked(id):
		if should_show_locked_node(id):
			show_locked_node(id)
		return
	var data: Dictionary = get_node_data(id)
	if data.is_empty():
		refresh_all()
		return
	move_player_to_node(id)
	if GameContentScript.node_type(id, data) == GameContentScript.TYPE_ITEM:
		top_prompt.text = "这件材料已经可以收起。"
		show_detail(str(data.get("name", id)), "这是可以带走的记录材料。直接收进背包即可，别的材料暂时帮不上忙。")
		refresh_all()
		return
	if not data.has("need"):
		top_prompt.text = "这件材料暂时用不上。"
		show_detail(str(data.get("name", id)), "我把【" + item + "】贴近这里看了看。\n\n纸面没有新的反应，洞里的痕迹也没有接上。")
		refresh_all()
		return
	if item != str(data.get("need", "")):
		top_prompt.text = "这件材料和此处的痕迹对不上。"
		show_detail(str(data.get("name", id)), "我把【" + item + "】放上去比了比。这里等的是【" + str(data.get("need", "")) + "】，当前材料接不上。")
		refresh_all()
		return
	state.visit(id)
	top_prompt.text = str(data.get("prompt", "材料对上了。"))
	if data.has("minigame") and not state.completed_minigames.has(id):
		start_minigame(id)
		refresh_all()
		return
	show_detail(str(data.get("name", id)), str(data.get("text", "")))
	apply_node_reward(id)
	if id == "archive":
		show_archive_unlock()
	refresh_all()

func show_archive_unlock() -> void:
	top_prompt.text = "归档页已经露出最后一栏。"
	show_detail("线装书归档", EndingRulesScript.archive_unlock_text(state))

func finish_game(choice: String) -> void:
	var result: Dictionary = EndingRulesScript.pick(choice, state)
	state.finish(str(result.get("title", "")))
	detail_panel.visible = false
	end_banner.text = "本次归档已结束  |  点击底部“重新开始”或按 R 再入洞"
	end_banner.visible = false
	top_prompt.text = str(result.get("title", ""))
	show_ending_dialog(str(result.get("title", "")), str(result.get("body", "")))
	refresh_all()

func show_ending_dialog(title: String, body: String) -> void:
	ending_dialog.show_ending(title, body)

func should_draw_link(from_id: String, to_id: String) -> bool:
	if not nodes.has(from_id) or not nodes.has(to_id):
		return false
	var from_data: Dictionary = get_node_data(from_id)
	var to_data: Dictionary = get_node_data(to_id)
	if from_data.is_empty() or to_data.is_empty():
		return false
	var from_is_place := GameContentScript.node_type(from_id, from_data) == GameContentScript.TYPE_PLACE
	var to_is_place := GameContentScript.node_type(to_id, to_data) == GameContentScript.TYPE_PLACE
	if not from_is_place and not to_is_place:
		return false
	if state.is_unlocked(from_id) and should_show_locked_node(to_id):
		return true
	if state.is_unlocked(to_id) and should_show_locked_node(from_id):
		return true
	return state.should_draw_link(from_id, to_id)

func refresh_all() -> void:
	wen_label.text = "文运：" + GameThemeScript.meter(state.wen)
	yuan_label.text = "仙缘：" + GameThemeScript.meter(state.yuan)
	guard_label.text = "守护：" + GameThemeScript.meter(state.guard)
	restart_button.visible = state.is_game_over
	refresh_bag()
	refresh_fragments()
	for id in node_buttons.keys():
		var data: Dictionary = get_node_data(id)
		if data.is_empty():
			continue
		var unlocked_node: bool = state.is_unlocked(id)
		var locked_visible: bool = not unlocked_node and should_show_locked_node(id)
		var pickup_item := GameContentScript.pickup_item_for_node(id, data)
		var is_item_node: bool = GameContentScript.node_type(id, data) == GameContentScript.TYPE_ITEM
		var is_collected_item: bool = is_item_node and (state.completed.has(id) or (pickup_item != "" and state.found_items.has(pickup_item)))
		var b: Button = node_buttons[id]
		b.visible = (unlocked_node or locked_visible) and not is_collected_item
		b.disabled = state.is_game_over or is_collected_item
		b.modulate = Color(0.72, 0.66, 0.55, 0.65) if state.is_game_over else Color(1, 1, 1, 1)
		if locked_visible:
			b.add_theme_stylebox_override("normal", GameThemeScript.locked_node_box())
			b.add_theme_stylebox_override("hover", GameThemeScript.locked_node_box(true))
		else:
			var node_type_value: String = GameContentScript.node_type(id, data)
			b.add_theme_stylebox_override("normal", GameThemeScript.node_box(node_type_value))
			b.add_theme_stylebox_override("hover", GameThemeScript.node_box(node_type_value, true))
		if badge_labels.has(id):
			badge_labels[id].visible = (unlocked_node or locked_visible) and not state.completed.has(id) and not state.is_game_over and not is_collected_item
	graph.queue_redraw()

func refresh_bag() -> void:
	item_slots.clear()
	for child in bag_grid.get_children():
		child.queue_free()
	var slot_count: int = max(BASE_BAG_SLOTS, state.found_items.size())
	for i in range(slot_count):
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(104, 40)
		slot.add_theme_font_size_override("font_size", 16)
		slot.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.45, 0.36, 0.21, 0.75), Color(0.38, 0.29, 0.16), 1, 2))
		slot.add_theme_stylebox_override("hover", GameThemeScript.make_box(Color(0.57, 0.46, 0.27, 0.92), Color(0.38, 0.29, 0.16), 1, 2))
		slot.add_theme_color_override("font_color", Color(0.12, 0.09, 0.05))
		if i < state.found_items.size():
			var item: String = state.found_items[i]
			slot.text = item
			slot.modulate = Color(1.0, 0.96, 0.78) if item == state.selected_item else Color(0.86, 0.78, 0.58)
			slot.disabled = state.is_game_over
			item_slots[item] = slot
			if not state.is_game_over:
				slot.gui_input.connect(on_item_slot_input.bind(item))
		else:
			slot.text = ""
			slot.disabled = true
			slot.modulate = Color(0.45, 0.37, 0.24, 0.20)
		bag_grid.add_child(slot)
	refresh_item_info()

func refresh_fragments() -> void:
	if fragment_grid == null:
		return
	for child in fragment_grid.get_children():
		child.queue_free()
	var all_fragments := GameContentScript.get_book_fragments()
	var slot_count: int = max(8, all_fragments.size())
	for i in range(slot_count):
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(118, 30)
		slot.add_theme_font_size_override("font_size", 13)
		slot.add_theme_stylebox_override("normal", GameThemeScript.make_box(Color(0.48, 0.38, 0.22, 0.75), Color(0.35, 0.26, 0.14), 1, 2))
		slot.add_theme_stylebox_override("hover", GameThemeScript.make_box(Color(0.58, 0.46, 0.27, 0.92), Color(0.35, 0.26, 0.14), 1, 2))
		slot.add_theme_color_override("font_color", Color(0.12, 0.09, 0.05))
		if i < all_fragments.size():
			var fragment: String = all_fragments[i]
			if state.book_fragments.has(fragment):
				slot.text = fragment
				slot.disabled = false
				slot.modulate = Color(1.0, 0.94, 0.72)
				slot.tooltip_text = GameContentScript.fragment_description(fragment)
			else:
				slot.text = ""
				slot.disabled = true
				slot.modulate = Color(0.45, 0.37, 0.24, 0.20)
		else:
			slot.text = ""
			slot.disabled = true
			slot.modulate = Color(0.45, 0.37, 0.24, 0.20)
		fragment_grid.add_child(slot)

func refresh_item_info() -> void:
	if item_info_title == null or item_info_text == null:
		return
	if state.selected_item == "":
		item_info_title.text = "背包"
		set_rich_text(item_info_text, "背包还是空的。先在洞里找能带走的纸条、拓片或记录。", "1f170c")
		return
	item_info_title.text = "背包"
	set_rich_text(item_info_text, GameContentScript.item_description(state.selected_item), "1f170c")

func on_item_slot_input(event: InputEvent, item: String) -> void:
	if state.is_game_over:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		state.selected_item = item
		state.dragging_item = item
		drag_label.text = "【" + item + "】"
		drag_label.visible = true
		drag_label.global_position = get_global_mouse_position() + Vector2(14, 12)
		refresh_all()

func finish_drag(mouse_pos: Vector2) -> void:
	var item: String = str(state.dragging_item)
	state.dragging_item = ""
	drag_label.visible = false
	if item == "" or not state.found_items.has(item):
		refresh_all()
		return
	for other_item in item_slots.keys():
		if other_item == item:
			continue
		var slot: Button = item_slots[other_item]
		var item_rect := Rect2(slot.global_position, slot.size)
		if item_rect.has_point(mouse_pos):
			if try_combine_items(item, str(other_item)):
				return
			break
	for id in node_buttons.keys():
		var b: Button = node_buttons[id]
		if not b.visible:
			continue
		var rect := Rect2(b.global_position, b.size)
		if rect.has_point(mouse_pos):
			use_item_on_node(item, id)
			return
	refresh_all()

func try_combine_items(item_a: String, item_b: String) -> bool:
	if item_a == item_b or not state.found_items.has(item_a) or not state.found_items.has(item_b):
		refresh_all()
		return true
	var recipe: Dictionary = GameContentScript.find_crafting_recipe(item_a, item_b)
	if recipe.is_empty():
		top_prompt.text = "这两件材料暂时照不出新页。"
		show_detail("记录未整理", "我把【" + item_a + "】和【" + item_b + "】并在一起看了看。\n\n它们各有来处，只是此刻还没有咬合成一页完整记录。")
		refresh_all()
		return true
	if state.craft_items(recipe):
		top_prompt.text = str(recipe.get("prompt", ""))
		show_detail("整理完成：" + str(recipe.get("result", "")), str(recipe.get("text", "")))
		refresh_all()
		return true
	return false

func restart_game() -> void:
	state.reset()
	current_node_id = ""
	canvas_offset = Vector2.ZERO
	panning_canvas = false
	canvas_pan_press_global = Vector2.ZERO
	canvas_pan_last_global = Vector2.ZERO
	canvas_was_dragged = false
	close_choice_panel()
	detail_panel.visible = false
	close_minigame()
	end_banner.visible = false
	ending_dialog.hide_dialog()
	for id in node_buttons.keys():
		var data: Dictionary = get_node_data(id)
		if data.is_empty() or not badge_labels.has(id):
			continue
		var node_position: Vector2 = data.get("pos", Vector2.ZERO)
		node_buttons[id].position = node_position
		badge_labels[id].position = node_position + GameThemeScript.BADGE_OFFSET
	open_node(DEFAULT_START_NODE)
	refresh_all()
