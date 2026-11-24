## v11 U29 [임시] 할 일 "작은 창으로 10분" 자리 (C20 껍데기 전). 지시서 약속 `Quest.note_small(state, seconds)`와 같은 이름·모양.
## 계산은 안 함: 화면이 부른 작은 창 진짜 초를 모으기만 (확인용, 저장 안 함).
## shortcut: C20 껍데기(Quest.note_small)가 오면 이 파일을 지우고 main.gd의 QuestTemp. → Quest.
extends RefCounted

const GameState = preload("res://scripts/core/game_state.gd")

static var small_seconds := 0.0   ## 지금까지 받은 작은 창 진짜 초 (확인용)


static func note_small(_state: GameState, seconds: float) -> void:
	small_seconds += seconds
