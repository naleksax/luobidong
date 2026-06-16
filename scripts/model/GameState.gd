extends RefCounted
class_name GameState

var unlocked := []
var visited := []
var completed := []
var found_items := []
var found_clues := []
var book_fragments := []
var completed_minigames := []
var revealed_locked := []
var selected_item := ""
var dragging_item := ""
var moving_node := ""
var node_press_global := Vector2.ZERO
var node_press_position := Vector2.ZERO
var node_was_dragged := false
var is_game_over := false
var ending_title := ""
var wen := 0
var yuan := 0
var guard := 0
var wrong := 0

func _init() -> void:
	reset()

func reset() -> void:
	unlocked = ["gate"]
	visited = []
	completed = []
	found_items = []
	found_clues = []
	book_fragments = []
	completed_minigames = []
	revealed_locked = []
	selected_item = ""
	dragging_item = ""
	moving_node = ""
	node_press_global = Vector2.ZERO
	node_press_position = Vector2.ZERO
	node_was_dragged = false
	is_game_over = false
	ending_title = ""
	wen = 0
	yuan = 0
	guard = 0
	wrong = 0

func is_unlocked(id: String) -> bool:
	return unlocked.has(id)

func visit(id: String) -> void:
	add_unique(visited, id)

func reward_node(id: String, node_data: Dictionary) -> bool:
	if id == "" or node_data.is_empty():
		return false
	if completed.has(id):
		return false
	completed.append(id)
	if node_data.has("item"):
		var item := str(node_data.get("item", ""))
		if item != "":
			add_unique(found_items, item)
			selected_item = item
	if node_data.has("clue"):
		var clue := str(node_data.get("clue", ""))
		if clue != "":
			add_unique(found_clues, clue)
	add_fragments_from(node_data)
	if node_data.has("score"):
		var score = node_data.get("score", {})
		if typeof(score) == TYPE_DICTIONARY:
			apply_score(score)
	var unlocks = node_data.get("unlock", [])
	if typeof(unlocks) != TYPE_ARRAY:
		unlocks = []
	for next_id in unlocks:
		add_unique(unlocked, str(next_id))
	return true

func complete_minigame(id: String, reward: Dictionary) -> bool:
	if id == "" or completed_minigames.has(id):
		return false
	completed_minigames.append(id)
	if reward.has("item"):
		var item := str(reward.get("item", ""))
		if item != "":
			add_unique(found_items, item)
			selected_item = item
	if reward.has("clue"):
		var clue := str(reward.get("clue", ""))
		if clue != "":
			add_unique(found_clues, clue)
	add_fragments_from(reward)
	if reward.has("score"):
		var score = reward.get("score", {})
		if typeof(score) == TYPE_DICTIONARY:
			apply_score(score)
	var unlocks = reward.get("unlock", [])
	if typeof(unlocks) != TYPE_ARRAY:
		unlocks = []
	for next_id in unlocks:
		add_unique(unlocked, str(next_id))
	return true

func reveal_locked(id: String) -> void:
	add_unique(revealed_locked, id)

func craft_items(recipe: Dictionary) -> bool:
	if recipe.is_empty():
		return false
	var inputs = recipe.get("inputs", [])
	if typeof(inputs) != TYPE_ARRAY:
		return false
	var result := str(recipe.get("result", ""))
	if result == "" or inputs.size() < 2:
		return false
	for input in inputs:
		if not found_items.has(str(input)):
			return false
	for input in inputs:
		found_items.erase(str(input))
	add_unique(found_items, result)
	selected_item = result
	if recipe.has("clue"):
		var clue := str(recipe.get("clue", ""))
		if clue != "":
			add_unique(found_clues, clue)
	add_fragments_from(recipe)
	if recipe.has("score"):
		var score = recipe.get("score", {})
		if typeof(score) == TYPE_DICTIONARY:
			apply_score(score)
	return true

func apply_score(delta: Dictionary) -> void:
	wen += int(delta.get("wen", 0))
	yuan += int(delta.get("yuan", 0))
	guard += int(delta.get("guard", 0))
	wrong += int(delta.get("wrong", 0))

func mark_wrong() -> void:
	wrong += 1

func can_true_ending() -> bool:
	return book_fragments.size() >= 8 and wen >= 6 and yuan >= 3 and guard >= 3 and wrong < 3

func finish(title: String) -> void:
	is_game_over = true
	ending_title = title
	dragging_item = ""
	moving_node = ""

func should_draw_link(from_id: String, to_id: String) -> bool:
	if not is_unlocked(from_id) or not is_unlocked(to_id):
		return false
	return completed.has(from_id) or visited.has(from_id) or visited.has(to_id)

func add_unique(arr: Array, value: String) -> void:
	if not arr.has(value):
		arr.append(value)

func add_fragments_from(source: Dictionary) -> void:
	if source.has("fragment"):
		var fragment := str(source.get("fragment", ""))
		if fragment != "":
			add_unique(book_fragments, fragment)
	var fragments = source.get("fragments", [])
	if typeof(fragments) != TYPE_ARRAY:
		return
	for fragment_value in fragments:
		add_unique(book_fragments, str(fragment_value))
