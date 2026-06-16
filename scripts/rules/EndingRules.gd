extends RefCounted
class_name EndingRules

static func archive_unlock_text(state) -> String:
	var body := "线装书翻到最后一页。\n\n书脊里已经夹进 " + str(state.book_fragments.size()) + " / 8 枚碎片。最后一栏还空着，等我写下这次归档最稳的一笔。"
	if state.can_true_ending():
		body += "\n\n八枚纸签彼此能对上：文运、仙缘与守护都没有被挤掉。"
	else:
		body += "\n\n纸签之间仍有缝隙。最后一笔会偏向我已经整理得最清楚的部分。"
	return body

static func auto_ending_choice_after_node(_id: String, node_data: Dictionary, state) -> String:
	if node_data.has("ending_choice"):
		return str(node_data.get("ending_choice", ""))
	if state.wrong >= 3:
		return "a"
	return ""

static func pick(choice: String, state) -> Dictionary:
	if choice == "a" or state.wrong >= 3:
		return {
			"title": "误读结局：借笔不成文",
			"body": "我写下“借仙笔，一朝成名”。\n\n书页没有合上。仙墨水痕洇成一团，悬笔拓影压住旧题残字，文曲回廊那一页也卷了边。这句愿望落得太急，纸缝合不上。"
		}
	if state.can_true_ending():
		return {
			"title": "真结局：完整归档",
			"body": "线装书最后一页合上了。\n\n洞口旧牌、仙墨水痕、悬笔拓影、石砚水影、题名残字、文曲旧说、仙郎回声和护洞便笺都伏在纸里。合页时，洞里的水声还轻轻响着。"
		}
	if choice == "d" or state.yuan > state.wen and state.yuan >= state.guard:
		return {
			"title": "仙缘结局：故事有人传",
			"body": "线装书停在仙郎洞一页。\n\n回声歌句贴得很稳，仙缘本记也压住了纸角。只是文曲旧说和护栏便笺仍露在夹缝外，书脊没有完全合严。"
		}
	if choice == "c" or state.guard >= state.wen:
		return {
			"title": "守护结局：遗迹留原处",
			"body": "线装书停在保护栏前。\n\n护洞便笺贴得最平，纸上愿文也没有越出纸面。洞里的石、题刻和岩壁仍在原处，只留下我手里的拓页和抄件。"
		}
	return {
		"title": "文运结局：久读久写",
		"body": "线装书停在文曲回廊一页。\n\n仙墨水痕、悬笔拓影、石砚水影和题名残字并在一起。“日日落笔”四个字落下后，纸面终于不再起皱。"
	}
