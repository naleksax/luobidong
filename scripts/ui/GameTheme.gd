extends RefCounted
class_name GameTheme

const GameContentScript = preload("res://scripts/data/GameContent.gd")
const NODE_SIZE := Vector2(126, 44)
const BADGE_SIZE := Vector2(38, 34)
const BADGE_OFFSET := Vector2(-24, -18)

static func make_box(fill: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.border_width_left = border_width
	box.border_width_top = border_width
	box.border_width_right = border_width
	box.border_width_bottom = border_width
	box.corner_radius_top_left = radius
	box.corner_radius_top_right = radius
	box.corner_radius_bottom_left = radius
	box.corner_radius_bottom_right = radius
	return box

static func meter(value: int) -> String:
	if value <= 0:
		return "未明"
	if value <= 2:
		return "渐明"
	if value <= 5:
		return "明亮"
	return "盈满"

static func badge_texture(kind: String) -> Texture2D:
	var texture := load(GameContentScript.icon_path(kind)) as Texture2D
	if texture == null:
		texture = load(GameContentScript.DEFAULT_ICON_PATH) as Texture2D
	return texture

static func node_fill(node_type_value: String, hover := false) -> Color:
	if node_type_value == "locked":
		return Color(0.38, 0.34, 0.31, 0.86) if hover else Color(0.29, 0.27, 0.25, 0.82)
	if node_type_value == GameContentScript.TYPE_PLACE:
		return Color(0.52, 0.39, 0.20, 0.98) if hover else Color(0.43, 0.32, 0.17, 0.95)
	if node_type_value == GameContentScript.TYPE_ITEM:
		return Color(0.60, 0.48, 0.24, 0.98) if hover else Color(0.50, 0.39, 0.20, 0.95)
	return Color(0.35, 0.45, 0.38, 0.98) if hover else Color(0.27, 0.36, 0.31, 0.95)

static func node_box(node_type_value: String, hover := false) -> StyleBoxFlat:
	return make_box(node_fill(node_type_value, hover), Color(0.21, 0.15, 0.08), 1, 3)

static func locked_node_box(hover := false) -> StyleBoxFlat:
	return make_box(node_fill("locked", hover), Color(0.12, 0.10, 0.08), 1, 3)
