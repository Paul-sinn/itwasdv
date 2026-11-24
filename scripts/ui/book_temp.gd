## v11 U31 [임시] 택배 도감 값 (C22 껍데기 전). 지시서 약속 `Box.book`·`book_bonus`·`book_sets`와 같은 이름·모양.
## 수는 아직 안 셈: 가진 잡동사니(state.box_book)면 1, 아니면 0. 단계·세트·보너스는 지시서 [초안] 모양 그대로 (보너스는 늘 없음)
## shortcut: C22가 Box.book·book_bonus·book_sets를 올리면 이 파일을 지우고 main.gd·check_box의 BookTemp. → Box.
extends RefCounted

const GameState = preload("res://scripts/core/game_state.gd")

const NEW_IDS := ["paper_crane", "radio", "watch", "plant_pot", "baseball", "music_box", "camera", "teddy"]   ## 지시서 새 8종 (json에 아직 없음)
const STEPS := [1, 5, 10, 30]   ## 지시서 [초안] box.book.steps
const SETS := [{ "step": 1, "reward": "truck_deco" }, { "step": 3, "reward": "rare_wrap" }, { "step": 4, "reward": "gold_wrap" }]   ## 지시서 세트 보상


static func book(state: GameState, b) -> Array:
	var ids: Array = Array(b.box_junk)
	for id: String in NEW_IDS:
		if not ids.has(id):
			ids.append(id)
	var out := []
	for id: String in ids.slice(0, 20):
		var n := 1 if state.box_book.has(id) else 0
		var step := STEPS.filter(func(s): return n >= s).size()
		out.append({ "id": id, "count": n, "step": step, "next": STEPS[step] if step < STEPS.size() else 0 })
	return out


static func book_bonus(_state: GameState, _b) -> Dictionary:
	return { "drop": 1.0, "gold": 1.0 }


static func book_sets(state: GameState, b) -> Array:
	var l := book(state, b)
	return SETS.map(func(st): return { "step": st["step"], "done": l.all(func(e): return e["step"] >= st["step"]), "reward": st["reward"] })
