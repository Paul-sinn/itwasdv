## 주간 방문 (v9, 스냅샷 9번): 명장·마술사·보험사·중고 부품상 중 한 주에 한 명. 엔진 +10 첫 달성(master_unlocked) 때 열림.
## 주(월요일 0시, 현지)가 바뀌고 처음 tick에서 그 주 NPC를 굴려 저장하고 예고 전화 알림 { "type": "weekly_call", "who" }.
##   지금 올 수 있는 NPC에서 visitors.weights 무게 비율로 (v9b: 명장·마술사 3, 보험사·부품상 1 → 평균 약 5.4주·3.2주에 한 번).
##   명장·마술사는 뽑힌 주 + cooldown_weeks(3~4, 랜덤)째 주까지 다시 안 뽑힘 (방문했든 놓쳤든, 서로 따로).
##   처음 굴리는 주(열린 주, 옛 저장을 처음 켠 주)는 명장.
## 유저가 오늘~일요일 중 요일을 고름 (pick_day, 고르면 못 바꿈). 고른 날 0~24시에 처음 tick하면 방문:
##   { "type": "visitor", "who", "event": 보험사 이벤트 또는 "", "gift": 부품상 선물 수 또는 0, "bonus": 명장 보너스 또는 "" }
##   명장 → 그날 보너스 셋 다 (v11 C32, master_bonuses_on → economy.gd·enhance.gd), 보험사 → 이벤트, 부품상 → 고급 스페어 바로.
##   마술사는 그날 setting.gd가 Visitor.today로 봄. 효과는 쓰는 곳이 이 파일 함수로 읽는다 (economy.gd·enhance.gd·setting.gd)
## 놓침: 요일을 안 고르고 주가 끝남(no_call) / 고른 날 한 번도 안 켬(no_show) → 그 뒤 처음 tick에 { "type": "visit_missed", "who", "reason" } 한 번.
## 명함 (v9b): no_show로 놓친 주의 남은 날, 켜 둔 t초(on_time)마다 1 − (1 − card_per_day)^(t ÷ 86400) 확률로 놓친 NPC 명함
##   { "type": "card", "who" } (없는 것만, 안 사라짐). 24시간 켜 두면 card_per_day(4%). 꺼 둔 동안·배송 수와는 상관없음.
##   명함이 있으면 놓친 그 주 안에 recall로 다시 부를 수 있음 → 그 자리에서 오늘 방문 (자정까지). 방문을 받았으니 그 주엔 더 못 부름
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 방문 NPC·쿨타임·명장 보너스·보험사 이벤트·명함 굴리기는 이 파일에만.
## master.gd를 불러오지 않는다 (Master.tick이 끝에서 이 파일의 tick을 부름). 날짜·요일·주 계산은 Master와 같은 식을 여기에도.
## 시계 조작은 허용 (기획서 4.7): 주 번호가 달라지면(거꾸로여도) "주가 바뀜"으로 보고 멈추지 않는다.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Enhance = preload("res://scripts/core/enhance.gd")   # random01. enhance → master → visitor 고리 (Godot 4.6.3에서 됨, weekly.gd 참고)
const GameState = preload("res://scripts/core/game_state.gd")
const Stats = preload("res://scripts/core/stats.gd")

const IDS := ["master", "magician", "insurer", "dealer"]
## 뽑히면 쿨타임이 걸리는 NPC (보험사·부품상은 매주 올 수 있음)
const COOLDOWN_IDS := ["master", "magician"]
## 보험사 이벤트 (방문마다 하나 고르게)
const INSURER_EVENTS := ["partner_discount", "recovery"]
## state.visit_status: "" 아직 (안 고름 또는 고른 날 전) / VISITED 방문을 받음 / NO_SHOW·NO_CALL 놓침
const VISITED := "visited"
const NO_SHOW := "no_show"
const NO_CALL := "no_call"
const STATUSES := ["", VISITED, NO_SHOW, NO_CALL]
const SECONDS_PER_DAY := 86400
const EPOCH_WEEKDAY := 3   ## 1970-01-01은 목요일 (Master와 같음)


## = Master.is_unlocked (엔진 +10 첫 달성)
static func is_unlocked(state: GameState) -> bool:
	return state.master_unlocked


## 이번 주에 오는(올 예정이던) NPC id. 안 열렸거나 아직 안 굴렸으면 ""
static func week_who(state: GameState) -> String:
	return state.visit_who if state.master_unlocked else ""


## 이번 주 예고 전화를 아직 안 받았나 (요일을 안 고름. 주가 끝나면 no_call로 놓침)
static func call_pending(state: GameState) -> bool:
	return week_who(state) != "" and state.visit_weekday < 0 and state.visit_status == ""


## 고를 수 있는 요일들 (0 월 … 6 일): 전화를 안 받았으면 오늘 ~ 일요일, 아니면 []
static func pick_days(state: GameState, now_local: int) -> Array:
	if not call_pending(state) or _week(now_local) != state.visit_week:
		return []
	return range(_weekday(now_local), 7)


## 요일 고르기 (pick_days 안에서만). 고르면 못 바꿈. 오늘을 고르면 다음 tick에서 바로 방문
static func pick_day(state: GameState, weekday: int, now_local: int) -> bool:
	if not pick_days(state, now_local).has(weekday):
		return false
	state.visit_weekday = weekday
	return true


## 고른 요일 (0 월 … 6 일), 안 골랐으면 −1
static func visit_day(state: GameState) -> int:
	return state.visit_weekday


## 오늘 와 있는 NPC id ("master" 포함), 없으면 "" (tick·recall이 채움)
static func today(state: GameState) -> String:
	return state.visitor_today


## 지금 켜진 명장 보너스 id (v11 C32): 명장이 와 있는 날 셋 다 (json 순서 = b.master_bonus_ids), 아니면 []
static func master_bonuses_on(state: GameState, b: Balance) -> Array[String]:
	if state.visitor_today == "master":
		return b.master_bonus_ids.duplicate()
	return []


## 이번 주에 no_show로 놓친 NPC id (고른 날이 지났는데 안 켬), 없으면 "". 다시 부르면 ""
static func missed(state: GameState) -> String:
	return state.visit_who if state.master_unlocked and state.visit_status == NO_SHOW else ""


## 명함이 있는 NPC id들 (얻은 순서)
static func cards(state: GameState) -> Array:
	return state.visit_cards.duplicate()


## 다시 부를 수 있나: 이번 주에 no_show로 놓친 바로 그 NPC이고 그 명함이 있음 (방문을 받았거나 이미 다시 불렀으면 missed가 "")
static func can_recall(state: GameState, id: String, now_local: int) -> bool:
	return id != "" and missed(state) == id and state.visit_cards.has(id) and _week(now_local) == state.visit_week


## 명함으로 다시 부르기: 되면 그 자리에서 오늘 방문 시작 (알림 visitor, 효과는 고른 날 방문과 같음) → true. 안 되면 아무것도 안 하고 false
static func recall(state: GameState, b: Balance, id: String, now_local: int, rng: RandomNumberGenerator) -> bool:
	if not can_recall(state, id, now_local):
		return false
	_visit(state, b, _day(now_local), rng)
	_fill_today(state, _day(now_local))
	return true


## 프레임마다(또는 켤 때) Master.tick 끝에서 부름 (화면이 따로 안 불러도 됨).
##   잠겼으면 아무도 없음. 주가 바뀌었으면: 지난 주 방문이 안 끝났으면 놓침 알림 → 새 주 NPC 굴림 + weekly_call
##   고른 날이면 처음 한 번 방문 (알림·효과), 고른 날이 지났는데 방문이 없으면 no_show 알림
##   state.visitor_today = 오늘 와 있는 NPC (명장이면 보너스 셋 다, master_bonuses_on)
static func tick(state: GameState, b: Balance, now_local: int, rng: RandomNumberGenerator) -> void:
	var day := _day(now_local)
	if state.master_unlocked:
		var week := _week(now_local)
		if week != state.visit_week:
			if state.visit_who != "" and state.visit_status == "":
				_miss(state, NO_CALL if state.visit_weekday < 0 else NO_SHOW)
			_roll_week(state, b, week, rng)
		if state.visit_status == "" and state.visit_weekday >= 0:
			var wd := _weekday(now_local)
			if wd == state.visit_weekday:
				_visit(state, b, day, rng)
			elif wd > state.visit_weekday:
				_miss(state, NO_SHOW)
	_fill_today(state, day)


## 켜 둔 seconds초 (Trip.advance가 트럭 0 진행 때 부름): 이번 주 no_show로 놓친 NPC의 명함이 없으면
## 1 − (1 − card_per_day)^(seconds ÷ 86400) 확률로 얻음. 놓친 주가 아니거나 이미 있으면 난수를 안 씀
static func on_time(state: GameState, b: Balance, seconds: float, rng: RandomNumberGenerator) -> void:
	var who := missed(state)
	if who == "" or seconds <= 0.0 or state.visit_cards.has(who):
		return
	if Enhance.random01(rng) < 1.0 - pow(1.0 - b.visitor_card_per_day, seconds / SECONDS_PER_DAY):
		state.visit_cards.append(who)
		state.add_event({ "type": "card", "who": who })


## 오늘 보험사 이벤트: "partner_discount"(제휴 할인) / "recovery"(복구 보험) / "" (보험사가 없는 날)
static func insurer_event(state: GameState) -> String:
	return state.insurer_event if state.visitor_today == "insurer" else ""


## [예]: 보험사가 온 날만 가입하고 true (이미 가입했어도 true). 그날은 되돌릴 수 없음. 다른 날은 아무것도 안 하고 false
static func join_insurance(state: GameState, now_local: int) -> bool:
	if state.visitor_today != "insurer" or _day(now_local) != state.visitor_day:
		return false
	state.insured_day = state.visitor_day
	return true


## 오늘 보험에 가입했나 (보험사가 와 있는 날 [예]를 누름)
static func is_insured(state: GameState) -> bool:
	return state.visitor_today == "insurer" and state.insured_day == state.visitor_day


## 새 주: 요일·방문 기록을 비우고 NPC를 굴림 (처음이면 명장, 그 뒤 쿨타임이 아닌 NPC 중 무게 비율). 쿨타임 NPC면 그 주 + 3~4주째까지 막음
static func _roll_week(state: GameState, b: Balance, week: int, rng: RandomNumberGenerator) -> void:
	var who := "master"
	if state.visit_who != "":
		var can := IDS.filter(func(id): return not _cooling(state, b, id, week))
		var r: float = Enhance.random01(rng) * can.reduce(func(sum, id): return sum + b.visitor_weights[id], 0.0)
		who = can.back()   # 실수 찌꺼기로 r이 합에 닿아도 마지막 NPC
		for id in can:
			r -= b.visitor_weights[id]
			if r < 0.0:
				who = id
				break
	state.visit_week = week
	state.visit_who = who
	state.visit_weekday = -1
	state.visit_status = ""
	state.master_bonus = ""
	if COOLDOWN_IDS.has(who):
		state.visit_cooldown[who] = week + rng.randi_range(b.visitor_cooldown_weeks[0], b.visitor_cooldown_weeks[1])
	state.add_event({ "type": "weekly_call", "who": who })


## 그 주에 id가 쿨타임 중인가. 막힌 마지막 주까지 0~(최대 쿨타임−1)주 남았을 때만 (시계가 거꾸로 가서 더 멀어졌으면 풀림)
static func _cooling(state: GameState, b: Balance, id: String, week: int) -> bool:
	if not state.visit_cooldown.has(id):
		return false
	var left: int = state.visit_cooldown[id] - week
	return left >= 0 and left < b.visitor_cooldown_weeks[1]


## 방문 처리 (그날 한 번): 효과를 굴려 넣고 알림
static func _visit(state: GameState, b: Balance, day: int, rng: RandomNumberGenerator) -> void:
	state.visit_status = VISITED
	state.visitor_day = day
	var event := { "type": "visitor", "who": state.visit_who, "event": "", "gift": 0, "bonus": "" }
	match state.visit_who:
		"master":
			state.master_bonus = b.master_bonus_ids[0]   # v11 C32: 뽑기 없음 (셋 다). 옛 화면 칸 (GameState.master_bonus)
			event["bonus"] = state.master_bonus
			Stats.add(state, "master_visits", 1)
		"insurer":
			state.insurer_event = INSURER_EVENTS[rng.randi_range(0, INSURER_EVENTS.size() - 1)]
			event["event"] = state.insurer_event
		"dealer":
			state.premium_spares += b.dealer_premium_spares
			event["gift"] = b.dealer_premium_spares
	state.add_event(event)


static func _miss(state: GameState, reason: String) -> void:
	state.visit_status = reason
	state.add_event({ "type": "visit_missed", "who": state.visit_who, "reason": reason })


## 오늘(day) 방문을 받은 날이면 그 NPC가 와 있음 (명장이면 보너스도)
static func _fill_today(state: GameState, day: int) -> void:
	var here := state.master_unlocked and state.visit_status == VISITED and state.visitor_day == day
	state.visitor_today = state.visit_who if here else ""
	state.active_bonus = state.master_bonus if state.visitor_today == "master" else ""


## 1970-01-01 0시(현지)부터 며칠째 (그 전이면 음수). Master._day와 같음
static func _day(now_local: int) -> int:
	return floori(now_local / float(SECONDS_PER_DAY))


## 0 = 월 … 6 = 일. Master.weekday와 같음
static func _weekday(now_local: int) -> int:
	return posmod(_day(now_local) + EPOCH_WEEKDAY, 7)


## 월요일 0시에 바뀌는 주 번호. Master.week_index와 같음
static func _week(now_local: int) -> int:
	return floori((_day(now_local) + EPOCH_WEEKDAY) / 7.0)
