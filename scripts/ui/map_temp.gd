## v11 U28 [임시] 지도 계산 자리 (C19 껍데기가 10분 안에 안 와서 사용자 지시대로 임시 값으로 먼저).
## 지시서 코드 약속과 같은 이름·모양: map_list / view_map / set_view_map / note_map_open. 값은 지금 있는 Company 함수로만 (장·창업 값·순위),
## 보는 동네는 저장 안 함 (static, 껐다 켜면 지금 동네).
## shortcut: C19 껍데기(Company.map_list·set_view_map·view_map, Quest.note_map_open)가 오면 이 파일을 지우고 main.gd의 MapTemp. → Company./Quest.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")

const IDS := ["rural", "suburb", "downtown"]   ## 장 1·2·3

static var _view := ""   ## 고른 동네 ("" = 지금 동네)
static var _view_at := 0  ## 고를 때 장 (새 동네가 열리면 = 장이 바뀌면 지금 동네로 자동)


## [ { id, unlocked, current, viewing, need: { kind, have, target } } ]
static func map_list(state: GameState, b: Balance) -> Array:
	var now := Company.chapter(state)
	var out := []
	for k in IDS.size():
		var id: String = IDS[k]
		var need := {}
		if id == "suburb":
			need = { "kind": "agency", "have": state.money, "target": Company.agency_price(b) }
		elif id == "downtown":
			need = { "kind": "rank1", "have": Company.rank(b, state) if now == 2 else 0, "target": 1 }
		out.append({ "id": id, "unlocked": k + 1 <= now, "current": k + 1 == now, "viewing": id == view_map(state), "need": need })
	return out


static func view_map(state: GameState) -> String:
	var now := Company.chapter(state)
	if _view != "" and _view_at == now:
		return _view
	return IDS[clampi(now, 1, IDS.size()) - 1]


static func set_view_map(state: GameState, id: String) -> bool:
	if IDS.find(id) < 0 or IDS.find(id) + 1 > Company.chapter(state):
		return false
	_view = "" if IDS.find(id) + 1 == Company.chapter(state) else id
	_view_at = Company.chapter(state)
	return true


static func note_map_open(_state: GameState) -> void:
	pass
