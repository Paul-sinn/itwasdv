## 명장 열림·요일·주 (v6b, v9에서 줄임): 엔진 +10 첫 달성 때 명장(과 주간 방문 전부, visitor.gd)이 열림.
## v9: 명장 요일 고르기·전날 예고는 없앰. 누가 언제 오는지(명장 포함)·명장 보너스는 visitor.gd 주간 방문이 정한다.
## 주가 바뀌면 주간 배송 목표 0 (weekly.gd). 날짜(현지 0시)가 바뀌면 오늘 집계 0 (v7a, company.gd today).
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 시계를 직접 읽지 않는다: 현지 시각 now_local을 화면이 넘겨 준다.
## now_local = 현지 시각을 1970-01-01 0시(현지)부터 센 초 (화면: Time.get_unix_time_from_system() + 시간대 차이(초))
## 명장 보너스는 와 있는 날 셋 다 (v11 C32). 쓰는 곳(economy.gd·enhance.gd)이 Visitor.today로 본다 (Visitor.tick이 방문 날만 채움).
## 시계 조작은 허용 (기획서 4.7): 시계가 거꾸로 가거나 몇 주를 건너뛰어도 "주가 바뀜"으로 보고 멈추지 않는다.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Weekly = preload("res://scripts/core/weekly.gd")

const SECONDS_PER_DAY := 86400
## 1970-01-01은 목요일 → 월요일 = 0으로 세면 3
const EPOCH_WEEKDAY := 3


## 0 = 월 … 6 = 일
static func weekday(now_local: int) -> int:
	return posmod(_day(now_local) + EPOCH_WEEKDAY, 7)


## 월요일 0시에 바뀌는 주 번호 (1970-01-05 월요일부터 1. 그 전 날짜는 0 이하)
static func week_index(now_local: int) -> int:
	return floori((_day(now_local) + EPOCH_WEEKDAY) / 7.0)


## 엔진 +10(master.unlock_star)을 처음 달성했나
static func is_unlocked(state: GameState) -> bool:
	return state.master_unlocked


## 이번 주 명장이 왔으면 첫 보너스 id ("" = 아직 안 왔거나 명장 주가 아님. 주가 바뀌면 ""). v11 C32: 셋 다 켜짐 → Visitor.master_bonuses_on
## shortcut: 옛 화면(U54)용, U56 뒤 지움
static func week_bonus(state: GameState) -> String:
	return state.master_bonus


## 프레임마다(또는 켤 때) 부름. 켤 때는 Trip.apply_offline보다 먼저 (꺼둔 동안 배송이 새 주에 들어가게).
##   날짜가 바뀌면: 오늘 집계(GameState.today_*) 0 (처음이면 지금 집계 그대로 그날로. 켤 때 먼저 불러야 꺼둔 동안 번 것이 켠 날에)
##   주가 바뀌면: 주간 목표 0
##   대리점인데 장 시작 주를 모르면 (옛 저장·tick 전 창업) 이번 주를 그 주로 (v9 라이벌 성장, Company.rival_sales, v11 C9 chapter_week)
##   +10을 이미 넘었는데 안 열렸으면 (v6b 전 저장) 열고 { "type": "master_unlocked" }
##   끝에 Visitor.tick (주간 방문: 예고 전화·방문·놓침, state.active_bonus)
static func tick(state: GameState, b: Balance, now_local: int, rng: RandomNumberGenerator) -> void:
	if state.start_day < 0:   # v11 C8 엔딩 "걸린 날"의 시작
		state.start_day = _day(now_local)
	_roll_today(state, _day(now_local))
	var week := week_index(now_local)
	Weekly.roll_week(state, week)
	if state.company_stage >= GameState.AGENCY and state.chapter_week < 0:
		state.chapter_week = week
	check_unlock(state, b)
	Visitor.tick(state, b, now_local, rng)


## +10(master.unlock_star)을 처음 넘었으면 연다: 알림 { "type": "master_unlocked" } (그 주 첫 Visitor.tick이 명장 예고 전화). 한 번만.
## 강화 성공 뒤(enhance.gd)와 tick이 부른다. 트럭 지금 단계나 강화 첫 달성 기록(milestones_done)으로 본다 (퍼져서 내려와도 그대로 열림)
static func check_unlock(state: GameState, b: Balance) -> void:
	if state.master_unlocked:
		return
	var reached := false
	for t in state.trucks:
		reached = reached or t.star >= b.master_unlock_star
	for m in state.milestones_done:
		reached = reached or int(m) >= b.master_unlock_star
	if reached:
		state.master_unlocked = true
		state.add_event({ "type": "master_unlocked" })


## 날짜 번호가 바뀌었으면 오늘 집계 0. 처음(-1: 새 게임·형식 9까지 저장)이면 지금 집계 그대로 그날로 (시계가 거꾸로 가도 "바뀜")
static func _roll_today(state: GameState, day: int) -> void:
	if state.today_day == day:
		return
	if state.today_day != -1:
		state.today_sales = 0
		state.today_staff = 0
		state.today_tax = 0
		state.today_contract = 0
	state.today_day = day


## 1970-01-01 0시(현지)부터 며칠째 (그 전이면 음수)
static func _day(now_local: int) -> int:
	return floori(now_local / float(SECONDS_PER_DAY))
