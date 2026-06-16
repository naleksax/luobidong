extends RefCounted
class_name GameContent

const DEFAULT_ICON_PATH := "res://assets/icons/inspect.svg"
const ICON_PATHS := {
	"查": "res://assets/icons/inspect.svg",
	"判": "res://assets/icons/inspect.svg",
	"手": "res://assets/icons/hand.svg",
	"钥": "res://assets/icons/key.svg",
	"误": "res://assets/icons/wrong.svg",
	"终": "res://assets/icons/ending.svg"
}
const TYPE_PLACE := "place"
const TYPE_INTERACTION := "interaction"
const TYPE_OBJECT := TYPE_INTERACTION
const TYPE_ITEM := "item"
const PLACE_NODE_IDS := [
	"gate", "stone_steps", "water", "pen_path", "pen", "inkstone_path", "inkstone",
	"protection_rail", "wall", "corridor_gate", "corridor", "song_path", "xianlang",
	"return_path", "elder_return", "archive"
]
const NODE_PLACES := {
	"guide_item": "gate", "elder_note_item": "gate", "rain_trace_item": "stone_steps",
	"ink_drop_item": "water", "wind_page_item": "pen_path", "pen_rubbing_item": "pen",
	"inkstone_reflection_item": "inkstone", "old_marks_item": "inkstone",
	"rail_notice_item": "protection_rail", "wish_page_item": "wall",
	"wenqu_note_item": "wall", "echo_song_item": "xianlang", "love_note_item": "xianlang",
	"guide": "gate", "stele": "gate", "elder_first": "gate",
	"step_marks": "stone_steps",
	"palm_water": "water", "seven_drops": "water", "godwater": "water",
	"wind_page": "pen_path",
	"look_pen": "pen", "record_pen": "pen", "take_pen": "pen",
	"reflect_inkstone": "inkstone", "old_marks": "inkstone", "ordinary_stone": "inkstone",
	"rail_notice": "protection_rail",
	"write_wish": "wall", "wenqu_note": "wall",
	"rule_false_1": "corridor", "rule_false_2": "corridor", "rule_true": "corridor",
	"echo_song": "xianlang", "record_love": "xianlang", "ignore_love": "xianlang",
	"answer_wen": "elder_return", "answer_yuan": "elder_return", "answer_guard": "elder_return",
	"end_a": "archive", "end_b": "archive", "end_c": "archive", "end_d": "archive"
}
const DIRECT_PICKUP_ITEMS := {}
const BOOK_FRAGMENTS := [
	"洞口碎片", "仙墨碎片", "神笔碎片", "石砚碎片",
	"题名碎片", "文曲碎片", "仙缘碎片", "守护碎片"
]

static func icon_path(kind: String) -> String:
	var path := str(ICON_PATHS.get(kind, DEFAULT_ICON_PATH))
	if not ResourceLoader.exists(path):
		return DEFAULT_ICON_PATH
	return path

static func node_type(id: String, node_data: Dictionary) -> String:
	if node_data.has("node_type"):
		return str(node_data.get("node_type", TYPE_OBJECT))
	if PLACE_NODE_IDS.has(id):
		return TYPE_PLACE
	if pickup_item_for_node(id, node_data) != "":
		return TYPE_ITEM
	return TYPE_OBJECT

static func pickup_item_for_node(id: String, node_data: Dictionary) -> String:
	if node_data.has("item"):
		return str(node_data.get("item", ""))
	return str(DIRECT_PICKUP_ITEMS.get(id, ""))

static func node_type_label(node_type_value: String) -> String:
	if node_type_value == TYPE_PLACE:
		return "地"
	if node_type_value == TYPE_ITEM:
		return "物"
	return "事"

static func node_title(id: String, node_data: Dictionary) -> String:
	return node_type_label(node_type(id, node_data)) + "·" + str(node_data.get("name", id))

static func place_for_node(id: String) -> String:
	if PLACE_NODE_IDS.has(id):
		return id
	return str(NODE_PLACES.get(id, id))

static func get_book_fragments() -> Array:
	return BOOK_FRAGMENTS.duplicate()

static func fragment_description(fragment: String) -> String:
	var descriptions := {
		"洞口碎片": "旧牌下的纸签，边缘还粘着潮湿的胶痕。",
		"仙墨碎片": "水痕纸签，纸面有一排由浅到深的滴印。",
		"神笔碎片": "拓影纸签，墨色沿着悬笔石的轮廓沉下去。",
		"石砚碎片": "水影纸签，纸角留着一小片倒映出的石尖。",
		"题名碎片": "残字纸签，旧愿和勤读二字挨得很近。",
		"文曲碎片": "回廊纸签，三句旧说只剩一处墨迹最稳。",
		"仙缘碎片": "回声纸签，纸背有一行像歌尾的淡字。",
		"守护碎片": "护栏纸签，纸面有手抄的禁触字样。"
	}
	return str(descriptions.get(fragment, "尚未读清的线装书纸签。"))

static func get_item_descriptions() -> Dictionary:
	return {
		"守洞便笺": "老人压在石边的短纸条：看清楚再写，石头别动。",
		"雨痕拓片": "从入洞石阶拓下的水痕，细线都朝洞内斜去。",
		"仙墨水痕": "洞顶滴水留下的纸面湿印，颜色像淡墨。",
		"仙墨记录": "雨痕与滴水痕并在同一页，湿线从石阶续到洞顶。",
		"风口纸角": "风口夹住的旧纸角，上面写着“笔在水声后”。",
		"悬笔拓页": "悬笔石轮廓的拓页，纸上只留形影。",
		"纸上愿文": "写在纸上的愿望，墨迹干净，没有碰到岩壁。",
		"落笔愿页": "悬笔拓页与纸上愿文并成一页，笔影落在纸面上。",
		"石砚水影": "石砚台积水中的倒影，映着洞顶的悬笔石。",
		"旧题残字": "题名墙旁辨出的残字：愿有成，须勤读。",
		"题名拓页": "水影与残字并在一处，旧愿被水光照得清楚。",
		"护洞便笺": "我从保护栏旁抄下的字：请勿触摸题刻与岩壁。",
		"文曲旁注": "一条旧旁注：文曲照读写，不照偷懒。",
		"回声歌句": "仙郎洞回声里续出的一句歌，尾音很长。",
		"仙缘本记": "仙郎洞传说的补记，写的是相遇、相知和后来人的传唱。"
	}

static func item_description(item: String) -> String:
	return str(get_item_descriptions().get(item, "这件记录还没有说明。"))

static func get_item_nodes() -> Dictionary:
	return {
		"guide_item": fragment_node("洞口碎片", Vector2(220, 120), "翻到线装书夹页。"),
		"elder_note_item": item_node("守洞便笺", Vector2(65, 370), "拾起老人压在石边的便笺。"),
		"rain_trace_item": item_node("雨痕拓片", Vector2(360, 330), "收好石阶雨痕拓片。"),
		"ink_drop_item": item_node("仙墨水痕", Vector2(350, 230), "收好仙墨水痕。"),
		"wind_page_item": item_node("风口纸角", Vector2(665, 350), "取下风口纸角。"),
		"pen_rubbing_item": item_node("悬笔拓页", Vector2(830, 285), "收好悬笔石拓页。"),
		"inkstone_reflection_item": item_node("石砚水影", Vector2(1130, 95), "记下石砚水影。"),
		"old_marks_item": item_node("旧题残字", Vector2(1160, 315), "收好旧题残字。"),
		"rail_notice_item": item_node("护洞便笺", Vector2(1170, 410), "抄下保护栏旁的便笺。"),
		"wish_page_item": item_node("纸上愿文", Vector2(810, 560), "收好纸上愿文。"),
		"wenqu_note_item": item_node("文曲旁注", Vector2(580, 515), "收好文曲旁注。"),
		"echo_song_item": item_node("回声歌句", Vector2(1030, 125), "记下回声歌句。"),
		"love_note_item": item_node("仙缘本记", Vector2(1090, 250), "补上仙缘本记。")
	}

static func item_node(item_name: String, pos: Vector2, prompt: String) -> Dictionary:
	return {
		"name": item_name, "pos": pos, "badge": "手", "node_type": TYPE_ITEM,
		"prompt": prompt,
		"text": "我收好【" + item_name + "】。\n\n" + item_description(item_name),
		"item": item_name
	}

static func fragment_node(fragment_name: String, pos: Vector2, prompt: String) -> Dictionary:
	return {
		"name": fragment_name, "pos": pos, "badge": "查", "node_type": TYPE_OBJECT,
		"prompt": prompt,
		"text": "线装书里多了一枚纸签：【" + fragment_name + "】。\n\n" + fragment_description(fragment_name),
		"fragment": fragment_name
	}

static func get_crafting_recipes() -> Array:
	return [
		{"inputs": ["仙墨水痕", "雨痕拓片"], "result": "仙墨记录", "prompt": "两道水痕并到了一处。", "text": "我把雨痕拓片和仙墨水痕并在一起。石阶上的细线接向洞顶滴印，像同一场水汽留下的前后两段。", "clue": "仙墨与雨痕相照", "score": {"wen": 1}},
		{"inputs": ["悬笔拓页", "纸上愿文"], "result": "落笔愿页", "prompt": "愿文找到了落笔的位置。", "text": "我把悬笔拓页与纸上愿文并在一起。石影像笔，愿望落在纸上；岩壁仍旧干净。", "clue": "笔形与愿文相照", "score": {"guard": 1, "wen": 1}},
		{"inputs": ["石砚水影", "旧题残字"], "result": "题名拓页", "prompt": "旧题和水影互相照亮。", "text": "我把石砚水影和旧题残字并在一起。水中有悬笔，墙上有旧愿；“愿有成，须勤读”在纸面上连成一行。", "clue": "水影与旧题相照", "score": {"wen": 1, "guard": 1}}
	]

static func find_crafting_recipe(item_a: String, item_b: String) -> Dictionary:
	for recipe in get_crafting_recipes():
		var inputs = recipe.get("inputs", [])
		if typeof(inputs) == TYPE_ARRAY and inputs.has(item_a) and inputs.has(item_b):
			return recipe
	return {}

static func get_links() -> Array:
	return [
		["gate", "guide_item"], ["gate", "elder_note_item"],
		["stone_steps", "rain_trace_item"], ["water", "ink_drop_item"],
		["pen_path", "wind_page_item"], ["pen", "pen_rubbing_item"],
		["inkstone", "inkstone_reflection_item"], ["inkstone", "old_marks_item"],
		["protection_rail", "rail_notice_item"], ["wall", "wish_page_item"],
		["wall", "wenqu_note_item"], ["xianlang", "echo_song_item"], ["xianlang", "love_note_item"],
		["gate", "stone_steps"], ["stone_steps", "water"], ["water", "pen_path"],
		["pen_path", "pen"], ["pen", "inkstone_path"], ["inkstone_path", "inkstone"],
		["inkstone", "protection_rail"], ["protection_rail", "wall"],
		["wall", "corridor_gate"], ["corridor_gate", "corridor"],
		["corridor", "song_path"], ["song_path", "xianlang"],
		["xianlang", "return_path"], ["return_path", "elder_return"], ["elder_return", "archive"],
		["gate", "guide"], ["gate", "stele"], ["gate", "elder_first"],
		["stone_steps", "step_marks"],
		["water", "palm_water"], ["water", "seven_drops"], ["water", "godwater"],
		["pen_path", "wind_page"], ["pen", "look_pen"], ["pen", "record_pen"], ["pen", "take_pen"],
		["inkstone", "reflect_inkstone"], ["inkstone", "old_marks"], ["inkstone", "ordinary_stone"],
		["protection_rail", "rail_notice"], ["wall", "write_wish"], ["wall", "wenqu_note"],
		["corridor", "rule_false_1"], ["corridor", "rule_false_2"], ["corridor", "rule_true"],
		["xianlang", "echo_song"], ["xianlang", "record_love"], ["xianlang", "ignore_love"],
		["elder_return", "answer_wen"], ["elder_return", "answer_yuan"], ["elder_return", "answer_guard"],
		["archive", "end_a"], ["archive", "end_b"], ["archive", "end_c"], ["archive", "end_d"]
	]

static func get_story_nodes() -> Dictionary:
	return {
		"gate": {"name": "洞口旧牌", "pos": Vector2(65, 150), "badge": "查", "prompt": "我来到落笔洞入口。", "text": "旧牌被水汽浸得发暗，只有“落笔洞”三字还清楚。\n\n牌下压着一本线装书，空页上留着几处旧胶痕。我接过书时，纸页微微起皱，像刚从潮湿的石缝里醒来。", "clue": "入洞记录", "unlock": ["guide", "stele", "elder_first"]},
		"guide": {"name": "线装书", "pos": Vector2(220, 70), "badge": "查", "prompt": "检查线装书。", "text": "书脊还算完整，内页缺了几枚纸签。空白处有水痕、石粉和纸角压过的浅印。\n\n我翻到夹页，纸缝里还能闻到一点潮旧的浆糊味。", "unlock": ["stone_steps", "guide_item"]},
		"stele": {"name": "洞口石碑", "pos": Vector2(205, 145), "badge": "查", "prompt": "辨认洞口石碑。", "text": "石碑上的残字提到“仙墨”“神笔”和“落笔”。后半截被水汽蚀开，只剩几道断笔。\n\n我沿着碑面摸到一层凉湿的石粉，字口里还有旧苔。", "clue": "洞口石碑", "score": {"wen": 1}, "unlock": ["stone_steps"]},
		"elder_first": {"name": "守洞老人", "pos": Vector2(70, 300), "badge": "查", "prompt": "听老人说洞里的规矩。", "text": "老人把灯往洞口照了照，说：“看清楚再写，石头别动。”\n\n他把一张折过很多次的便笺压在石边，便笺角已经磨软。", "clue": "记录和遗迹分开", "score": {"guard": 1}, "unlock": ["elder_note_item"]},
		"stone_steps": {"name": "入洞石阶", "pos": Vector2(250, 240), "badge": "查", "prompt": "查看入洞石阶。", "text": "石阶潮湿，细细的水痕从洞口往里延伸。几处浅线绕过石缝，又在下一阶重新并拢。\n\n我蹲下去看，水痕的方向都朝着洞内。", "clue": "雨痕指向滴水", "score": {"guard": 1}, "unlock": ["step_marks"]},
		"step_marks": {"name": "拓下雨痕", "pos": Vector2(245, 330), "badge": "查", "prompt": "拓下石阶雨痕。", "text": "我用纸轻轻覆上石阶，只拓下水痕的走向。纸可以收起，石阶仍留在原处。\n\n拓片干透后，浅线像一串往洞里走的脚印。", "clue": "雨痕拓片", "score": {"guard": 1}, "unlock": ["water", "rain_trace_item"]},
		"water": {"name": "仙墨听滴", "pos": Vector2(410, 190), "badge": "钥", "prompt": "接住洞顶滴水。", "text": "线装书的水痕纸签贴回夹页。", "locked_text": "洞顶滴水落得很稳，纸页边的湿痕却仍断在半截。\n\n空白处有一排细小凹印，像等着另一段同样细的水纹。", "locked_hint": "水声已经很近，书页边的湿痕还断着。夹页上有一处细长空印，形状像石阶上拓过的水纹。", "need": "雨痕拓片", "minigame": {"title": "仙墨听滴", "text": "移动下方人物，接住从洞顶落下的水滴。", "kind": "catch", "status": "接到：0 / 10    时间：20", "hint": "看准落点，让水痕连成一段。", "target": 10, "duration": 20.0, "drop_speed": 230.0, "success_prompt": "仙墨纸签贴回书页。", "success_text": "我接住足够的滴水，纸面留下一排淡墨似的湿印。石阶拓片的细线，在这里续到了洞顶。", "fail_prompt": "水声散开了。", "fail_text": "水滴落得太乱，纸面只剩零散湿点。我得再听一次洞顶的节拍。"}, "minigame_reward": {"fragment": "仙墨碎片", "clue": "仙墨水痕", "score": {"wen": 1}, "unlock": ["palm_water", "seven_drops", "godwater", "ink_drop_item", "pen_path"]}},
		"palm_water": {"name": "掌心水", "pos": Vector2(330, 315), "badge": "查", "prompt": "检查掌心水。", "text": "掌心里的水很快散去，只剩一圈淡痕。\n\n“仙墨”二字还在耳边，可水没有停留太久，只留下一点凉意。", "clue": "仙墨不是捷径", "score": {"guard": 1}},
		"seven_drops": {"name": "第七滴", "pos": Vector2(470, 315), "badge": "查", "prompt": "数到第七滴。", "text": "第七滴落下时，回声抬向洞顶。水声后方有一块细长的钟乳石，轮廓像垂下来的笔尖。", "clue": "滴水指向悬笔", "score": {"wen": 1}},
		"godwater": {"name": "神水岔解", "pos": Vector2(470, 80), "badge": "判", "prompt": "有人把仙墨说成神水。", "text": "水痕旁夹着一张旧签，墨迹被潮气晕开，只剩“得此水者……”几字。\n\n掌心水已经散去，洞顶滴水仍一下一下落着。", "choice_popup": {"title": "神水岔解", "text": "旧签没有写完。我看见掌心水很快散去，也看见滴水把回声托向洞顶。\n\n这一页该怎样补？", "options": [{"label": "写作：得此水者，文章自成", "prompt": "这一笔落得太急。", "title": "神水误读", "text": "我把仙墨写成能替人落笔的神水。墨迹一落，纸页边缘立刻皱起，前面的湿痕也散了。", "reward": {"clue": "误读仙墨", "score": {"wrong": 1}}, "ending_choice": "a"}, {"label": "写作：水痕入洞，声在石上", "prompt": "仙墨这一页暂时归稳。", "title": "仙墨旁记", "text": "我把旧签补成旁记：水痕从石阶入洞，滴声落在洞顶石上。\n\n纸页重新伏平，只余一圈淡淡水印。", "reward": {"clue": "仙墨旁记", "score": {"wen": 1, "guard": 1}}}]}},
		"pen_path": {"name": "听水石径", "pos": Vector2(565, 255), "badge": "查", "prompt": "沿水声往洞顶看。", "text": "石径通向洞顶钟乳石。风口夹着一张旧纸角，边缘被吹得卷起。", "clue": "前往悬笔石", "score": {"wen": 1}, "unlock": ["wind_page"]},
		"wind_page": {"name": "风口纸角", "pos": Vector2(560, 350), "badge": "查", "prompt": "查看风口纸角。", "text": "纸角上写着：笔在水声后。\n\n我抬头看，滴水后方的石影正垂在暗处。", "clue": "笔在水声后", "score": {"wen": 1}, "unlock": ["pen", "wind_page_item"]},
		"pen": {"name": "悬笔拓影", "pos": Vector2(725, 170), "badge": "钥", "prompt": "拓印悬笔石轮廓。", "locked_text": "洞顶石影像笔，书页却被一圈未干的水痕卡住。\n\n水痕旁还缺一页能说明来路的湿印。", "text": "线装书的拓影纸签贴回夹页。", "need": "仙墨记录", "minigame": {"title": "悬笔拓影", "text": "拖动拓印纸，覆盖洞顶真正像笔尖的石影。", "kind": "trace", "status": "拓印：0%", "hint": "顺着像笔尖的轮廓慢慢走，偏离太久会散墨。", "trace_required": 2.0, "trace_fail_limit": 1.0, "success_prompt": "神笔纸签贴回书页。", "success_text": "我拓下悬笔石轮廓，只取其形，没有碰到石体。墨迹干后，纸上留下一枚垂笔似的影子。", "fail_prompt": "墨痕没有贴住石影。", "fail_text": "这道轮廓和风口纸角上的字合不上。我得再从滴水传来的方向看洞顶。"}, "minigame_reward": {"fragment": "神笔碎片", "clue": "悬笔石拓影", "score": {"wen": 1, "guard": 1}, "unlock": ["look_pen", "record_pen", "take_pen", "inkstone_path", "pen_rubbing_item"]}},
		"look_pen": {"name": "仰看石尖", "pos": Vector2(830, 80), "badge": "查", "prompt": "观察悬笔石。", "text": "悬笔石是洞顶钟乳石，石尖收得很细。水光扫过时，它像一支悬着未落的笔。", "clue": "悬笔石观察", "score": {"wen": 1}},
		"record_pen": {"name": "记录形状", "pos": Vector2(825, 230), "badge": "查", "prompt": "核对悬笔石形状。", "text": "我把拓下的轮廓和洞顶石尖对照。纸上能留下形，洞顶的石体仍在原处。", "clue": "悬笔拓页", "score": {"guard": 1}},
		"take_pen": {"name": "取走神笔", "pos": Vector2(675, 315), "badge": "误", "prompt": "把神笔当成可拿走的东西。", "text": "我把悬笔石写成可取之物。纸页刚落墨，老人压下灯，说：“石头一动，洞就少一截。”", "clue": "误读神笔", "score": {"wrong": 1}, "ending_choice": "a"},
		"inkstone_path": {"name": "砚影岔路", "pos": Vector2(880, 255), "badge": "查", "prompt": "前往石砚台。", "text": "悬笔石下方有一组平整石面，低处积着浅水。水面暗着，像一方没有磨开的砚。", "clue": "前往石砚台", "score": {"wen": 1}, "unlock": ["inkstone"]},
		"inkstone": {"name": "石砚台", "pos": Vector2(1010, 175), "badge": "查", "prompt": "检查石砚台。", "text": "石面宽平，积水正好映出洞顶悬笔石。\n\n笔在洞顶，砚在脚下；水面把两处影子连在一起。线装书里添了一枚水影纸签。", "fragment": "石砚碎片", "clue": "石砚台", "score": {"wen": 1}, "unlock": ["reflect_inkstone", "old_marks", "ordinary_stone"]},
		"reflect_inkstone": {"name": "水面倒影", "pos": Vector2(1080, 95), "badge": "查", "prompt": "记录水面倒影。", "text": "水面映出悬笔石，风一过，笔影就碎成几截。\n\n我等水面重新静下来，才抄下这一页。", "clue": "石砚水影", "score": {"wen": 1}, "unlock": ["inkstone_reflection_item"]},
		"old_marks": {"name": "旧题痕", "pos": Vector2(1120, 255), "badge": "查", "prompt": "辨认旧题残字。", "text": "题名墙边缘还能辨出残字：愿有成，须勤读。\n\n字口很浅，像被许多人看过，又被潮气慢慢抹平。线装书里添了一枚残字纸签。", "fragment": "题名碎片", "clue": "旧题残字", "score": {"wen": 1}, "unlock": ["protection_rail", "old_marks_item"]},
		"ordinary_stone": {"name": "普通石面", "pos": Vector2(945, 340), "badge": "查", "prompt": "只把石面当作普通石头。", "text": "我多看了一会儿石面。除去名字，它仍是一块被水磨平的洞石。\n\n这样的平常，反倒让那些旧称呼有了落处。", "clue": "传说和地点", "score": {"guard": 1}},
		"protection_rail": {"name": "保护栏前", "pos": Vector2(1060, 330), "badge": "查", "prompt": "查看保护栏。", "text": "保护栏挡在题刻前，栏杆上有手摸出的暗光。\n\n栏下贴着旧纸，墨色已经褪淡。线装书里添了一枚护栏纸签。", "fragment": "守护碎片", "clue": "遗迹守护", "score": {"guard": 1}, "unlock": ["rail_notice"]},
		"rail_notice": {"name": "保护提示", "pos": Vector2(1120, 410), "badge": "查", "prompt": "抄下保护提示。", "text": "便笺写着：请勿触摸题刻与岩壁。\n\n我只抄下内容。纸被风一吹，贴回栏边。", "clue": "保护提示", "score": {"guard": 1}, "unlock": ["wall", "rail_notice_item"]},
		"wall": {"name": "题名墙", "pos": Vector2(900, 420), "badge": "查", "prompt": "查看题名墙。", "text": "题名墙上有旧时求学愿望。深一些的字已经发黑，浅一些的只剩影子。\n\n墙边放着几张空纸，纸面干净。", "clue": "题名墙", "score": {"wen": 1}, "unlock": ["write_wish", "wenqu_note"]},
		"write_wish": {"name": "纸上愿文", "pos": Vector2(760, 500), "badge": "查", "prompt": "把愿文写在纸上。", "text": "我把愿望写在纸上，没有碰题名墙。\n\n墨迹停在纸面，墙上的旧字仍安静地留在原处。", "clue": "纸上愿文", "score": {"guard": 1}, "unlock": ["corridor_gate", "wish_page_item"]},
		"wenqu_note": {"name": "文曲旁注", "pos": Vector2(600, 455), "badge": "查", "prompt": "阅读文曲旁注。", "text": "旁注写得很细：文曲照读写，不照偷懒。\n\n末尾一笔被潮气晕开，像有人写完后很快合上了纸。", "clue": "文曲旁注", "score": {"wen": 1}, "unlock": ["corridor_gate", "wenqu_note_item"]},
		"corridor_gate": {"name": "回廊入口", "pos": Vector2(720, 390), "badge": "查", "prompt": "进入文曲回廊。", "text": "回廊入口挂着三条旧说。纸条被风吹得相互碰撞，墨迹有深有浅。\n\n最下面一条旁边，留着一个像笔尖压过的空白。", "clue": "文曲入口", "score": {"wen": 1}, "unlock": ["corridor"]},
		"corridor": {"name": "文曲回廊", "pos": Vector2(540, 335), "badge": "钥", "prompt": "判断文曲说法。", "locked_text": "回廊口的旧纸卷起半边，三句话互相挤着。\n\n纸卷边缘的空白像一枚未落下的笔影，还没有贴稳。", "text": "三条旧说里，只有“文曲所照，在久读久写”旁的墨迹没有散。\n\n线装书里添了一枚回廊纸签。", "need": "落笔愿页", "fragment": "文曲碎片", "clue": "文曲判断", "score": {"wen": 1}, "unlock": ["rule_false_1", "rule_false_2", "rule_true"]},
		"rule_false_1": {"name": "必中文章", "pos": Vector2(380, 505), "badge": "误", "prompt": "接仙墨者，必中文章。", "text": "我照这句写下去，纸面忽然洇开。水痕乱成一团，前面抄过的残字也被挤到页边。", "score": {"wrong": 1}, "ending_choice": "a"},
		"rule_false_2": {"name": "可不勤学", "pos": Vector2(500, 575), "badge": "误", "prompt": "见神笔者，可不勤学。", "text": "我照这句写下去，悬笔拓影变得很重，压住了题名墙上的“须勤读”。纸页合不上了。", "score": {"wrong": 1}, "ending_choice": "a"},
		"rule_true": {"name": "久读久写", "pos": Vector2(650, 505), "badge": "查", "prompt": "文曲所照，在久读久写。", "text": "我抄下这一句。旧题、愿文和旁注挨在同一页，墨色终于稳了。\n\n洞里的水声还在，像替最后一笔收尾。", "clue": "久读久写", "score": {"wen": 2}, "unlock": ["song_path"]},
		"song_path": {"name": "听歌小径", "pos": Vector2(660, 200), "badge": "查", "prompt": "前往仙郎洞。", "text": "小径通向主洞旁的支洞。洞壁变窄，风声里夹着断续歌尾。\n\n这一段不再说功名，只剩人声在石缝里转。", "clue": "前往仙郎洞", "score": {"yuan": 1}, "unlock": ["xianlang"]},
		"xianlang": {"name": "回声续句", "pos": Vector2(820, 95), "badge": "钥", "prompt": "续上仙郎洞回声。", "text": "线装书的回声纸签贴回夹页。", "minigame": {"title": "回声续句", "text": "在音符进入回声圈时点击或按空格。", "kind": "rhythm", "status": "节拍：0 / 4", "hint": "等回声回到圈里，再续下一拍。", "target": 4, "note_speed": 180.0, "success_prompt": "仙缘纸签贴回书页。", "success_text": "我续上回声，得到一句歌。歌尾在洞壁上转了几圈，才慢慢落回纸面。", "fail_prompt": "回声散了。", "fail_text": "节拍没接上，歌尾碎在洞壁之间。我得再听一次回声的来处。"}, "minigame_reward": {"fragment": "仙缘碎片", "clue": "仙郎洞故事", "score": {"yuan": 2}, "unlock": ["echo_song", "record_love", "ignore_love", "return_path", "echo_song_item"]}},
		"echo_song": {"name": "洞中回声", "pos": Vector2(980, 80), "badge": "查", "prompt": "记录回声歌句。", "text": "我记录了仙郎洞的回声歌句。字写完后，纸面像还留着一点振动。", "clue": "回声歌句", "score": {"yuan": 1}},
		"record_love": {"name": "记录仙缘", "pos": Vector2(1045, 200), "badge": "查", "prompt": "补充仙缘故事。", "text": "我补上一行：闻歌入洞，隔石相答。\n\n旧传说没有写得很满，只把相遇和相知留在回声里。", "clue": "仙缘本记", "score": {"yuan": 2}, "unlock": ["love_note_item"]},
		"ignore_love": {"name": "无关故事", "pos": Vector2(930, 35), "badge": "误", "prompt": "把仙郎洞当成无关故事。", "text": "我把这一页略过去，回声立刻空了。线装书最后一栏也跟着暗下去。", "score": {"wrong": 1}, "ending_choice": "a"},
		"return_path": {"name": "归洞小路", "pos": Vector2(980, 290), "badge": "查", "prompt": "返回主洞。", "text": "我回到主洞。水声、拓影、题名和回声都夹在书里，纸页比入洞时厚了许多。", "clue": "返回主洞", "score": {"guard": 1}, "unlock": ["elder_return"]},
		"elder_return": {"name": "老人讲述台", "pos": Vector2(1110, 390), "badge": "查", "prompt": "请守洞老人核对记录。", "text": "老人翻了翻线装书，没有替我落最后一笔。\n\n他说：“书会自己露出缺口。你只管看，哪一页还在等声，哪一页已经收稳。”", "unlock": ["answer_wen", "answer_yuan", "answer_guard"]},
		"answer_wen": {"name": "神笔仙墨", "pos": Vector2(820, 435), "badge": "查", "prompt": "以文运传说为重点。", "text": "我把仙墨、悬笔石、石砚台、题名墙和文曲回廊并在同一页。墨色沿着“久读久写”停住。", "score": {"wen": 1}, "unlock": ["archive"]},
		"answer_yuan": {"name": "仙缘故事", "pos": Vector2(970, 555), "badge": "查", "prompt": "以仙缘传说为重点。", "text": "我把仙郎洞回声与仙缘本记并在同一页。歌尾很轻，却压住了最后一处空白。", "score": {"yuan": 1}, "unlock": ["archive"]},
		"answer_guard": {"name": "不能带走", "pos": Vector2(1110, 535), "badge": "查", "prompt": "以遗迹守护为重点。", "text": "我把护栏便笺、纸上愿文和悬笔拓影并在同一页。能收起的是纸，留在洞里的是石。", "score": {"guard": 2}, "unlock": ["archive"]},
		"archive": {"name": "线装书归档", "pos": Vector2(615, 250), "badge": "钥", "prompt": "整理线装书。", "locked_text": "线装书还合不上。最后一页留着一条窄窄的空格，像少了一句从仙郎洞传回来的声音。", "text": "线装书纸签已经合成一册。\n\n最后一栏露出来，纸面干净，等我落笔。", "need": "回声歌句", "unlock": ["end_a", "end_b", "end_c", "end_d"]},
		"end_a": {"name": "借仙笔", "pos": Vector2(160, 505), "badge": "终", "prompt": "写下：借仙笔，一朝成名。", "text": "我写下这一句，书页没有合上。水痕、拓影和旧题都被挤到页边。", "final_choice": "a"},
		"end_b": {"name": "日日落笔", "pos": Vector2(345, 535), "badge": "终", "prompt": "写下：日日落笔。", "text": "我写下这一句，文曲回廊那枚纸签稳稳贴住。", "final_choice": "b"},
		"end_c": {"name": "山石长存", "pos": Vector2(530, 535), "badge": "终", "prompt": "写下：山石长存。", "text": "我写下这一句，护栏旁的纸角伏平了。", "final_choice": "c"},
		"end_d": {"name": "故事有人传", "pos": Vector2(715, 535), "badge": "终", "prompt": "写下：故事有人传。", "text": "我写下这一句，仙郎洞的回声像又轻轻响了一次。", "final_choice": "d"}
	}

static func get_nodes() -> Dictionary:
	var nodes := get_item_nodes()
	var story_nodes := get_story_nodes()
	for id in story_nodes.keys():
		nodes[id] = story_nodes[id]
	return nodes
