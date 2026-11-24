## v11 U29 [임시] 튜토리얼 진행 (C20 고침 전). 지시서 약속 `Quest.tutorial_progress(state, b) -> { done, total }`과 같은 이름·모양.
## 지시서의 튜토리얼 10개 중 끝낸 수 = json 순서에서 지금 차례보다 앞에 있는 것 (계산은 안 함, 화면 확인용 자리)
## shortcut: C20 고침이 Quest.tutorial_progress를 올리면 이 파일을 지우고 main.gd의 TutorialTemp. → Quest.
extends RefCounted

const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")

const IDS := ["first_parcel", "parcels_20", "first_enhance", "first_setting", "box_first", "map_open", "first_ability", "upgrade_3", "minigame_first", "small_10"]


static func tutorial_progress(state: GameState, b) -> Dictionary:
	var done := 0
	for id: String in IDS:
		var i := Quest.index_of(b, id)
		if i >= 0 and i < state.quest_index:
			done += 1
	return { "done": done, "total": IDS.size() }
