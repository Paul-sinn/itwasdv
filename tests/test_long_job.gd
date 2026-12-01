## v11 C15·C50 장거리 의뢰 (long_job.gd): 전화 (켜 둔 6~10시간마다, 10분 울림, 급송 중에는 시계 멈춤) → 받기 / 거절 / 안 받음.
## v11 C50: 맵은 셔플 백 (사이클마다 4맵 한 번씩, 경계 안 겹침, 저장), 운행 시간은 맵 후보 중 고르게, 의뢰 동안 내 트럭 돈은 번 돈 × 배수로 쌓였다
## 성공하면 한 번에 (세금만 뗌), 실패 (끔·포기·장 넘김·불러온 진행 중 의뢰) 면 전부 못 받음. 장 넘기기 막힘, 저장 형식 22·24·34.
## 장거리 바퀴 시간·단가(주 노선 시간당에 맞춤)는 test_long.gd
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

const H := 3600.0

var b: Balance = Balance.load_file()
## 돌발 상황 없음 (4시간 번 돈을 손 계산과 맞춤. 돌발이 있으면 30바퀴로는 ±5% 흔들림, 40시간이면 ±0.4%: C15 보고)
var b0: Balance = _no_incidents()


func _no_incidents() -> Balance:
	var d := real_balance_dict()
	d["routes"]["long"]["incidents"] = {}
	return Balance.from_dict(d)


func _errors_of(change: Callable) -> PackedStringArray:
	var d := real_balance_dict()
	change.call(d)
	return Balance.from_dict(d).errors


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 대리점 내 트럭 star (보조 트럭 helpers), 퀘스트·주간 목표 끝 (보상이 안 섞이게)
func _game(star := 10, agency := true) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if agency:
		s.company_stage = GameState.AGENCY
	return s


## 전화가 울리게 (다음 전화까지 1초 남기고 1초 진행). 울리는 의뢰는 job·운행 시간 hours로 정함 (기본 설산 4시간 ×2.5)
func _ring(s: GameState, rng: RandomNumberGenerator, job := "snow", hours := 4) -> void:
	s.long_next = 1.0
	LongJob.tick(s, b, 1.0, rng)
	assert(LongJob.ringing(s))
	s.long_offer = job
	s.long_offer_hours = hours


func _types(events: Array) -> Array:
	return events.map(func(e): return e["type"])


## json long_job 숫자 읽기 (v11 C50 맵별 운행 시간 후보·배수, 무게 없음)
func test_numbers() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([b.long_every_min_hours, b.long_every_max_hours, b.long_ring_seconds, b.long_resume_grace_seconds], [6.0, 10.0, 600.0, 3600.0],
			"전화 6~10시간마다, 10분 울림, v11 C59 꺼졌다가 1시간 안이면 이어 감")
	check_eq(b.long_jobs.map(func(j): return [j["id"], Array(j["hours"]), j["mult"]]),
			[["highway", [1, 2, 3, 4], 2.0], ["coast", [1, 2, 3, 4], 2.0], ["desert", [1, 2, 3, 4], 2.0], ["snow", [2, 3, 4], 2.5]],
			"맵 4곳: 고속도로·해안도로·사막 1~4시간 ×2, 설산 2~4시간 ×2.5")


## 틀린 숫자는 시작할 때 막힘
func test_validation() -> void:
	for c: Array in [[func(d): d["long_job"]["every_hours"] = [10, 6], "long_job.every_hours"],
			[func(d): d["long_job"]["every_hours"] = [6], "long_job.every_hours"],
			[func(d): d["long_job"]["every_hours"] = [0, 6], "long_job.every_hours"],
			[func(d): d["long_job"]["ring_minutes"] = 0, "long_job.ring_minutes"],
			[func(d): d["long_job"]["resume_grace_seconds"] = -1, "long_job.resume_grace_seconds"],
			[func(d): d.erase("long_job"), "\"long_job\" 묶음이 없음"],
			[func(d): d["long_job"].erase("jobs"), "long_job.jobs 가 없거나"],
			[func(d): d["long_job"]["jobs"] = [], "long_job.jobs 가 없거나"],
			[func(d): d["long_job"]["jobs"][1]["id"] = "highway", "long_job.jobs[1].id"],
			[func(d): d["long_job"]["jobs"][0]["hours"] = 0, "long_job.jobs[0].hours"],
			[func(d): d["long_job"]["jobs"][0]["hours"] = [], "long_job.jobs[0].hours"],
			[func(d): d["long_job"]["jobs"][1]["hours"] = [0, 2], "long_job.jobs[1].hours"],
			[func(d): d["long_job"]["jobs"][3]["hours"] = [2.5], "long_job.jobs[3].hours"],
			[func(d): d["long_job"]["jobs"][2]["mult"] = 0.5, "long_job.jobs[2].mult"]]:
		var errs := _errors_of(c[0])
		check(Array(errs).any(func(e): return e.contains(c[1])), "%s 막힘 (%s)" % [c[1], errs])


## 잠겨 있으면(개인 기사·내 트럭 +9) 시계가 안 감. 열리면 첫 tick에서 6~10시간을 뽑고, 다 흐르면 전화 (다음 전화 시계를 바로 뽑음).
## v11 C61 안 받은 의뢰는 10분이 지나도 남고 (뒤늦게 받을 수 있음) 다음 전화가 오면 놓침 (벌 없음).
## 알림은 돌려주고 state에도 넣음
func test_call_and_miss() -> void:
	var rng := _rng(1)
	for locked: GameState in [_game(9, false), _game(9)]:   # v11 C34b 시골도 +10부터 (시골 +30은 이제 열림)
		check_eq(LongJob.tick(locked, b, 20 * H, rng), [], "잠겼는데 알림")
		check_eq([locked.long_next, LongJob.ringing(locked)], [-1.0, false], "잠겼는데 시계가 감")
	var s := _game()
	check_eq(LongJob.tick(s, b, 1.0, rng), [], "첫 1초에 전화")
	var first := s.long_next + 1.0
	check(first >= 6 * H and first <= 10 * H, "첫 전화까지 %.2f시간 (6~10)" % (first / H))
	check_eq(LongJob.tick(s, b, s.long_next - 1.0, rng), [], "1초 전에 전화")
	check_eq(_types(LongJob.tick(s, b, 1.0, rng)), ["long_call"], "다 흐르면 전화")
	check_eq(_types(s.take_events()), ["long_call"], "state에도 알림")
	check_eq([LongJob.ringing(s), LongJob.ring_left(s, b), LongJob.active(s)], [true, 600.0, false], "10분 울림")
	var next0 := s.long_next
	check(next0 >= 6 * H and next0 <= 10 * H, "전화가 오면 다음 전화 시계를 바로 뽑음 (v11 C61)")
	LongJob.tick(s, b, 599.0, rng)
	check_eq(LongJob.ring_left(s, b), 1.0, "처음 울림 남은 1초")
	var still := LongJob.tick(s, b, 3 * H, rng)
	check_eq([_types(still), LongJob.ringing(s), LongJob.ring_left(s, b), LongJob.active(s)], [[], true, 0.0, false],
			"v11 C61 10분이 지나도 의뢰는 남음 (흔들림만 끝, 놓침 없음)")
	check_near(s.long_next, next0 - 599.0 - 3 * H, 1e-6, "의뢰가 남아 있어도 다음 전화 시계가 감")
	var miss := LongJob.tick(s, b, s.long_next, rng)
	check_eq(_types(miss), ["long_call_missed", "long_call"], "다음 전화가 오면 남은 의뢰는 놓침 + 새 의뢰")
	check(LongJob.ringing(s) and not LongJob.active(s) and s.long_next >= 6 * H and s.long_next <= 10 * H, "새 의뢰가 남고 다음 전화를 새로 뽑음")
	check_eq([s.money, s.long_bonus], [0, 0], "벌 없음")
	# 뒤늦게 받기: 울린 지 5시간 뒤에도 받으면 그 의뢰 시작
	var late := _game()
	_ring(late, rng, "coast", 2)
	LongJob.tick(late, b, 5 * H, rng)
	check(LongJob.ringing(late) and LongJob.accept(late, b), "5시간 뒤에도 받음")
	check_eq([LongJob.job_id(late), LongJob.left_seconds(late, b), LongJob.ringing(late)], ["coast", 2 * H, false], "뒤늦게 받은 의뢰 그대로 (해안도로 2시간)")
	# 한 번에 긴 dt: 그사이 일을 차례로 (전화 → 남음 → 다음 전화에 놓침 + 새 전화)
	var g := _game()
	g.long_next = 10.0
	check_eq(_types(LongJob.tick(g, b, 10.0 + 11 * H, rng)), ["long_call", "long_call_missed", "long_call"], "긴 dt에도 차례로")
	check(g.long_next > 0.0 and LongJob.ringing(g), "새 의뢰가 남고 다음 전화 시계가 감")


## 전화 간격 = 6~10시간 고르게 (5000번 평균 8시간 ±0.1)
func test_interval() -> void:
	var rng := _rng(2)
	var sum := 0.0
	var lo := INF
	var hi := 0.0
	for k in 5000:
		var v := LongJob._interval(b, rng)
		sum += v
		lo = minf(lo, v)
		hi = maxf(hi, v)
	check_near(sum / 5000.0 / H, 8.0, 0.1, "평균 8시간")
	check(lo >= 6 * H and hi <= 10 * H, "6~10시간 안 (%.2f ~ %.2f)" % [lo / H, hi / H])


## 급송이 울리거나 남아 있는 동안은 다음 전화 시계가 안 감 (지시서 "급송·다른 의뢰가 진행 중이면 안 옴")
func test_rush_pauses() -> void:
	var rng := _rng(3)
	var s := _game()
	LongJob.tick(s, b, 1.0, rng)
	var left := s.long_next
	s.rush_left = 10
	LongJob.tick(s, b, 20 * H, rng)
	check_eq([s.long_next, LongJob.ringing(s)], [left, false], "급송이 남은 동안 그대로")
	s.rush_left = 0
	s.rush_ring = 30.0
	LongJob.tick(s, b, 20 * H, rng)
	check_eq(s.long_next, left, "급송 벨이 울리는 동안 그대로")
	s.rush_ring = 0.0
	LongJob.tick(s, b, 100.0, rng)
	check_near(s.long_next, left - 100.0, 1e-6, "급송이 끝나면 다시 흐름")


## 받기 / 거절: 안 울리면 둘 다 아무것도 안 함. 받으면 4시간 의뢰, 거절하면 다음 전화를 새로 뽑음 (다음 tick)
func test_accept_decline() -> void:
	var rng := _rng(4)
	var s := _game()
	check(not LongJob.accept(s, b), "안 울리는데 받음")
	LongJob.decline(s)
	check_eq(s.long_next, -1.0, "안 울리는데 거절이 뭔가를 바꿈")
	_ring(s, rng)
	LongJob.decline(s)
	check_eq([LongJob.ringing(s), LongJob.active(s), s.long_next], [false, false, -1.0], "거절: 끊고 다음 tick에서 새로 뽑음")
	LongJob.tick(s, b, 1.0, rng)
	check(s.long_next >= 6 * H - 1.0, "거절 뒤 다음 전화 %.2f시간" % (s.long_next / H))
	_ring(s, rng)
	check(LongJob.accept(s, b), "울릴 때 받기")
	check_eq([LongJob.ringing(s), LongJob.active(s), LongJob.left_seconds(s, b), LongJob.bonus_so_far(s), LongJob.blocks_advance(s)],
			[false, true, 4 * H, 0, true], "받으면 4시간 의뢰, 장 넘기기 막힘")
	check_eq([next_route(s, 0), Trip.route_id(s, 0, b)], ["long", "city"], "내 트럭 다음 바퀴부터 장거리")
	check(not LongJob.accept(s, b), "두 번 받음")
	check_eq(LongJob.tick(s, b, 4 * H - 1.0, rng), [], "의뢰 중에는 다음 전화가 안 옴")


## 사막 3시간 ×2.0 (v11 C50): 의뢰 동안 내 트럭 배송·팁 돈은 안 들어오고 (알림 pay 0, banked = 번 돈 × 2), 기름값도 안 쌓임.
## 끝나면 쌓인 돈 (= 번 돈 × 2 ≈ 시간당 × 3 × 2) 을 한 번에 (세금만 뗌) → 중복 지급 없음. 완료 수 +1, 다음 전화를 뽑음, 이번 장거리 바퀴 뒤 시내로
func test_job_income() -> void:
	var rng := _rng(5)
	var s := _game()
	_ring(s, rng, "desert", 3)
	LongJob.accept(s, b)
	check_eq([LongJob.job_id(s), s.long_mult, LongJob.left_seconds(s, b), s.long_hours], ["desert", 2.0, 3 * H, 3], "사막 3시간 ×2")
	var hourly := Trip.hourly_income(b0, s, 0)
	check_eq(LongJob.est_total(s, b0), roundi(hourly * 3.0 * 2.0), "받을 총수입 어림 = 시간당 × 3 × 2")
	var gross := 0
	var banked := 0
	var paid := 0
	var done := []
	var step := 2.0
	for k in int(3 * H / step):
		for e in Trip.advance(s, b0, 0, step, rng):
			if e["type"] == "parcel" or e["type"] == "tip":
				gross += e["gross"]
				banked += e.get("banked", 0)
				paid += e["pay"]
		done.append_array(LongJob.tick(s, b0, step, rng))
	var rank_money := 0
	for e: Dictionary in s.take_events():
		if e["type"] == "rank_up":
			rank_money += e["money"]
	check(s.long_laps > 0, "장거리 바퀴를 탐 (%d바퀴)" % s.long_laps)
	check_eq([paid, banked], [0, gross * 2], "의뢰 동안 돈이 안 들어옴 (pay 0), 쌓인 돈 = 번 돈 × 2")
	check(absf(gross / (hourly * 3.0) - 1.0) < 0.05, "3시간 번 돈 %d ≈ 시내 시간당 × 3 = %d" % [gross, floori(hourly * 3.0)])
	var tax := roundi(banked * b.tax_rates[GameState.AGENCY])
	check_eq(done, [{ "type": "long_done", "bonus": banked, "pay": banked - tax, "id": "desert" }], "끝: 쌓인 돈을 한 번에 (세금만 뗌)")
	check_eq([s.money - rank_money, s.fuel_due, s.today_sales], [banked - tax, 0, banked], "받은 돈은 끝날 때 한 번뿐 (중복 지급 없음), 기름값 안 쌓임, 오늘 번 돈 = 쌓인 돈")
	check_eq([LongJob.active(s), LongJob.bonus_so_far(s), s.long_jobs, LongJob.blocks_advance(s), LongJob.job_id(s), s.long_hours], [false, 0, 1, false, "", 0], "끝남")
	check(s.long_next >= 6 * H and s.long_next <= 10 * H, "다음 전화를 뽑음")
	check_eq(next_route(s, 0), "city", "다음 바퀴 시내")
	var m := s.money
	var after := Trip.advance(s, b0, 0, Trip.lap_seconds_left(b0, s, 0) + 0.5, rng)
	check_eq(Trip.route_id(s, 0, b), "city", "이번 장거리 바퀴 뒤 시내")
	check(after.filter(func(e): return e["type"] == "parcel").all(func(e): return e["pay"] > 0 and not e.has("banked")) and s.money >= m, "끝난 뒤 배송은 바로 들어옴")
	note("+10 사막 의뢰 3시간: 번 돈 %d (시내 시간당 × 3 = %d), 장거리 %d바퀴, 받은 총수입 %d (세금 뒤 %d)" % [gross, floori(hourly * 3.0), s.long_laps, banked, banked - tax])


## 끝날 때 받는 돈: 배수 몫 − 세금 (내 트럭이라 직원 몫 없음) → 돈·오늘 번 돈·오늘 세금·통계 "번 돈"
func test_finish_pay() -> void:
	var rng := _rng(6)
	var s := _game()
	s.long_left = 1.0
	s.long_bonus = 100000
	var ev := LongJob.tick(s, b, 1.0, rng)
	check_eq(ev, [{ "type": "long_done", "bonus": 100000, "pay": 97000, "id": "" }], "세금 3%")
	check_eq([s.money, s.today_sales, s.today_tax, int(s.stats.get("money_earned", 0))], [97000, 100000, 3000, 100000], "돈·오늘 집계·통계")


## 실패 (끔 "quit" / 장 넘김 "leave" / v11 C50 포기 "give_up"): 쌓인 돈 전부 못 받음 (의뢰 동안 돈이 안 들어와서 받은 것도 없음), 알림,
## 다음 전화는 다음 tick에서. 진행 중이 아니면 { }
func test_fail() -> void:
	var rng := _rng(7)
	for reason in ["quit", "give_up"]:
		var s := _game()
		check_eq(LongJob.fail(s, b, reason), {}, "의뢰가 없는데 실패")
		_ring(s, rng)
		LongJob.accept(s, b)
		for k in 600:
			Trip.advance(s, b, 0, 2.0, rng)
			LongJob.tick(s, b, 2.0, rng)
		var bonus := s.long_bonus
		var rank_money := 0
		for e: Dictionary in s.take_events():
			if e["type"] == "rank_up":
				rank_money += e["money"]
		check(bonus > 0 and s.money == rank_money, "%s: 20분 동안 돈은 안 들어오고 쌓임 (%d)" % [reason, bonus])
		var e := LongJob.fail(s, b, reason)
		check_eq(e, { "type": "long_failed", "reason": reason, "lost": bonus, "id": "snow" }, "%s: 실패 알림 (잃은 돈 = 쌓인 돈 전부)" % reason)
		check_eq(s.take_events(), [e], "state에도 알림")
		check_eq([LongJob.active(s), LongJob.bonus_so_far(s), s.money, s.long_jobs, s.long_next, s.long_hours], [false, 0, rank_money, 0, -1.0, 0],
				"%s: 전부 버림, 다음 전화는 다음 tick" % reason)
		check_eq(next_route(s, 0), "city", "다음 바퀴 시내")


## 의뢰 중에는 장을 넘길 수 없음 (Company.advance가 막음) → fail("leave") 뒤에는 넘어감. 마을·가게는 그대로 (막는 것 없음)
func test_blocks_advance() -> void:
	var rng := _rng(8)
	var s := _game()
	s.chapter_firsts = { 2: { "day": -1, "sales": 0.0, "rival": 0.0 } }   # 주택가 1위를 함 → [도시 진출] 가능
	check(Company.can_advance(b, s), "도시 진출 가능")
	_ring(s, rng)
	LongJob.accept(s, b)
	check(Company.can_advance(b, s) and LongJob.blocks_advance(s), "누를 수는 있고(화면이 경고) 막힘")
	check(not Company.advance(b, s) and s.company_stage == GameState.AGENCY, "의뢰 중에 장을 넘김")
	check_eq(LongJob.fail(s, b, "leave")["reason"], "leave", "장 넘김 실패")
	check(Company.advance(b, s) and s.company_stage == 2, "실패 뒤 도시 진출")


## v11 C34b 시골 +10에도 의뢰가 옴 (내 트럭 다음 바퀴 장거리), 의뢰 중엔 창업도 막힘 (advance와 같음: 누를 수는 있고 found가 막음) → fail("leave") 뒤 창업
func test_rural_and_found() -> void:
	var rng := _rng(9)
	var s := _game(10, false)
	rural_first(s)
	s.money = b.agency_price * 3
	check(LongJob.unlocked(b, s), "시골 +10: 의뢰 열림")
	_ring(s, rng)
	LongJob.accept(s, b)
	check_eq([LongJob.active(s), next_route(s, 0)], [true, "long"], "시골에서도 받으면 내 트럭 다음 바퀴 장거리")
	check_eq([Company.found_lock(b, s), Company.can_found(b, s), LongJob.blocks_advance(s)], ["", true, true], "누를 수는 있고 (화면이 경고) 막힘")
	check(not Company.found(b, s) and s.company_stage == GameState.SOLO, "의뢰 중에 창업")
	check_eq(LongJob.fail(s, b, "leave")["reason"], "leave", "장 넘김 실패")
	check(Company.found(b, s) and s.company_stage == GameState.AGENCY, "실패 뒤 창업")


## 꺼 둔 동안(apply_offline)에는 의뢰 시간·전화 시계가 안 흐르고 배수 몫도 없음 (수익은 주 노선, test_long.gd)
func test_offline_no_time() -> void:
	var rng := _rng(9)
	var s := _game()
	_ring(s, rng)
	LongJob.accept(s, b)
	Trip.apply_offline(s, b, 59 * 60.0)   # v11 C59 1시간 안 (넘으면 실패: test_resume_grace)
	check_eq([LongJob.left_seconds(s, b), LongJob.bonus_so_far(s)], [4 * H, 0], "꺼 둔 59분: 의뢰 시간 그대로, 몫 없음")


## 할 일 "장거리 의뢰 1번 완료" (long_first, kind long_jobs)
func test_quest() -> void:
	var q: Dictionary = b.quests[Quest.index_of(b, "long_first")]
	check_eq([q["kind"], q["target"]], ["long_jobs", 1], "long_first = 끝낸 의뢰 1번")
	var s := _game()
	s.quest_index = Quest.index_of(b, "long_first")
	s.long_laps = 5
	check(not Quest.check(s, b), "장거리 바퀴만으로 끝남")
	s.long_jobs = 1
	check(Quest.check(s, b), "의뢰 1번 끝 → 할 일 끝")


## 저장 형식 22: 의뢰 칸 왕복, 범위로 자름, 잠긴 저장은 울림·의뢰·몫 0, 형식 21은 처음 값, 숫자가 아니면 깨진 저장.
## v11 C59 진행 중 의뢰가 있는 저장은 그대로 읽음 (이어 갈지·실패할지는 켤 때 Trip.apply_offline → test_resume_grace)
func test_save22() -> void:
	var s := _game(12)
	s.long_next = 5000.0
	s.long_ring = 0.0
	s.long_left = 7000.0
	s.long_bonus = 123456
	s.long_job = "coast"
	s.long_jobs = 3
	s.truck(0).lap_route = "long"
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 22.0, "형식 22 이상 (v11 C18 = 23)")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽힘 (%s)" % r["error"])
	var got: GameState = r["state"]
	check_eq([got.long_next, got.long_ring, got.long_left, got.long_bonus, got.long_jobs, got.long_job, got.truck(0).lap_route],
			[5000.0, 0.0, 7000.0, 123456, 3, "coast", "long"], "진행 중 의뢰 그대로 왕복 (v11 C59: 불러올 때 실패시키지 않음)")
	check_eq(got.take_events().size(), 0, "불러올 때 알림 없음")
	var dc := d.duplicate(true)
	dc["long_next"] = 1e12
	dc["long_ring"] = 9999.0
	dc["long_left"] = 0.0
	dc["long_jobs"] = -2
	var gc: GameState = Save.from_dict(dc, b)["state"]
	check_eq([gc.long_next, gc.long_ring, gc.long_jobs], [10 * H, 600.0, 0], "범위로 자름")
	var dn := d.duplicate(true)
	dn["long_next"] = -7.0
	dn["long_left"] = 0.0
	var gn: GameState = Save.from_dict(dn, b)["state"]
	check_eq([gn.long_next, gn.long_bonus], [-1.0, 0], "음수 → 안 굴림, 의뢰가 없으면 몫 0")
	var dl := d.duplicate(true)
	dl["trucks"][0]["star"] = 9   # v11 C34b 잠김 = 내 트럭 +10 전 (개인 기사여도 +10이면 열림)
	var gl: GameState = Save.from_dict(dl, b)["state"]
	check_eq([gl.long_ring, gl.long_left, gl.long_bonus, gl.long_jobs], [0.0, 0.0, 0, 3], "잠긴 저장 (+9): 울림·의뢰·몫 0, 완료 수는 그대로")
	var d21 := d.duplicate(true)
	d21["version"] = 21
	for key in Save.LONG_JOB_FIELDS:
		d21.erase(key)
	var g21: GameState = Save.from_dict(d21, b)["state"]
	check_eq([g21.long_next, g21.long_ring, g21.long_left, g21.long_bonus, g21.long_jobs], [-1.0, 0.0, 0.0, 0, 0], "형식 21: 처음 값")
	for key in Save.LONG_JOB_FIELDS:
		var db := d.duplicate(true)
		db[key] = "x"
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = x 를 못 걸러냄" % key)
	# [포기]·옛 화면처럼 fail("quit") 뒤 저장하면 의뢰 없음 (불러와도 알림 없음)
	LongJob.fail(s, b, "quit")
	var dq: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	var gq: GameState = Save.from_dict(dq, b)["state"]
	check_eq([gq.long_left, gq.long_bonus, gq.long_next, gq.take_events().size()], [0.0, 0, -1.0, 0], "끄고 저장하면 의뢰 없음")


## v11 C59 꺼졌다가 켤 때 (Trip.apply_offline 맨 앞 LongJob.resume): 꺼져 있던 시간이 0 ~ 1시간이면 멈춘 자리에서 이어 감
## (운행 시간·쌓인 돈 그대로, 알림 long_resumed, 내 트럭 꺼 둔 수입 없음, 보조 트럭은 그대로), 넘거나 시계가 거꾸로면 실패 (quit, 쌓인 돈 0) 뒤 지금처럼
func test_resume_grace() -> void:
	var mk := func() -> GameState:
		var s := _game(12)
		s.trucks.append(TruckState.new())
		s.truck(1).star = 12
		s.long_left = 5000.0
		s.long_bonus = 123456
		s.long_job = "coast"
		s.long_hours = 2
		s.long_mult = 2.0
		s.truck(0).lap_route = "long"
		return s
	for away in [59.0 * 60.0, 3600.0, 60.0]:
		var s: GameState = mk.call()
		var m0 := s.money
		var r := Trip.apply_offline(s, b, away)
		var ev := s.take_events()
		check_eq([s.long_left, s.long_bonus, s.long_job, s.truck(0).lap_route], [5000.0, 123456, "coast", "long"], "%d초: 멈춘 자리에서 이어 감 (운행 시간·쌓인 돈 그대로)" % away)
		check_eq(ev.filter(func(e): return e["type"] == "long_resumed"), [{ "type": "long_resumed", "id": "coast", "away": away }], "%d초: 알림 long_resumed" % away)
		check_eq(ev.filter(func(e): return e["type"] == "long_failed").size(), 0, "%d초: 실패 없음" % away)
		if not r["ignored"]:
			var p := _game(12)   # 의뢰 없는 같은 트럭들
			p.trucks.append(TruckState.new())
			p.truck(1).star = 12
			var rp := Trip.apply_offline(p, b, away)
			var h1 := floori(Trip.cargo(b, p, 1) * 3600.0 / Trip.avg_lap_seconds(b, p, 1) * r["hours"] * b.night_rates[0])
			check_eq([r["parcels"], r["xp"]], [h1, 0], "%d초: 꺼 둔 배송은 보조 트럭 것만, 내 기사 경험치 0" % away)
			check(r["money"] > 0 and r["money"] < rp["money"] and s.money - m0 == r["money"], "%d초: 보조 트럭 돈만 (%d < 의뢰 없으면 %d)" % [away, r["money"], rp["money"]])
	# 61분·시계를 뒤로 (음수): 실패 (quit, 쌓인 돈 0) 뒤 지금처럼 내 트럭도 꺼 둔 수입
	for away in [61.0 * 60.0, -30.0]:
		var s: GameState = mk.call()
		var r := Trip.apply_offline(s, b, away)
		var ev := s.take_events()
		check_eq([s.long_left, s.long_bonus, s.long_job], [0.0, 0, ""], "%d초: 의뢰 실패, 쌓인 돈 잃음" % away)
		check_eq(ev.filter(func(e): return e["type"] == "long_failed"), [{ "type": "long_failed", "reason": "quit", "lost": 123456, "id": "coast" }], "%d초: 실패 알림 quit" % away)
		check_eq(ev.filter(func(e): return e["type"] == "long_resumed").size(), 0, "%d초: 이어 감 없음" % away)
		if away > 0.0:
			var p := _game(12)
			p.trucks.append(TruckState.new())
			p.truck(1).star = 12
			check_eq(r["money"], Trip.apply_offline(p, b, away)["money"], "61분: 실패 뒤 꺼 둔 수입은 의뢰 없는 것과 같음 (내 트럭 포함)")
	# 의뢰가 없으면 아무것도 안 함
	var n := _game(12)
	check_eq([LongJob.resume(n, b, 60.0), n.take_events().size()], [false, 0], "의뢰 없음: 아무것도 안 함")


## v11 C50 셔플 백: 4번마다 4맵이 한 번씩 (받든 거절하든·놓치든), 같은 맵이 이어서 안 나옴 (사이클 경계 포함), 처음 전화는 4맵 고르게.
## 운행 시간은 그 맵 후보 중 고르게. 알림 long_call에 id
func test_shuffle_bag() -> void:
	var rng := _rng(21)
	var s := _game()
	var seq := []
	var hours := {}
	for k in 4000:
		s.long_next = 1.0
		var ev := LongJob.tick(s, b, 1.0, rng)
		if k == 0:
			check(ev.size() == 1 and ev[0]["id"] == s.long_offer, "long_call 알림에 id")
		seq.append(s.long_offer)
		var hs: Dictionary = hours.get(s.long_offer, {})
		hs[s.long_offer_hours] = hs.get(s.long_offer_hours, 0) + 1
		hours[s.long_offer] = hs
		if k % 2 == 0:
			LongJob.decline(s)
		else:
			LongJob.tick(s, b, 600.0, rng)   # 안 받음 (v11 C61 남았다가 다음 전화에 놓침)
	var cycles := true
	for c in range(0, seq.size(), 4):
		var cyc: Array = seq.slice(c, c + 4)
		cyc.sort()
		cycles = cycles and cyc == ["coast", "desert", "highway", "snow"]
	check(cycles, "4번마다 4맵이 한 번씩")
	var repeats := 0
	for k in range(1, seq.size()):
		if seq[k] == seq[k - 1]:
			repeats += 1
	check_eq(repeats, 0, "같은 맵이 이어서 안 나옴 (사이클 경계 포함)")
	for id in ["highway", "snow"]:
		var hs: Dictionary = hours[id]
		var keys := hs.keys()
		keys.sort()
		var want: Array = [1, 2, 3, 4] if id == "highway" else [2, 3, 4]
		check_eq(keys, want, "%s 운행 시간 후보" % id)
		for h in want:
			check_near(hs[h] / 1000.0, 1.0 / want.size(), 0.06, "%s %d시간 고르게" % [id, h])
	var first := {}
	for k in 4000:
		var f := _game()
		f.long_next = 1.0
		LongJob.tick(f, b, 1.0, rng)
		first[f.long_offer] = first.get(f.long_offer, 0) + 1
	for id in ["highway", "coast", "desert", "snow"]:
		check_near(first.get(id, 0) / 4000.0, 0.25, 0.03, "처음 전화 %s 25%%" % id)
	note("셔플 백 4000번: 맵별 운행 시간 %s, 처음 전화 %s" % [hours, first])


## 전화 내용 (offer): 맵·운행 시간·배수·받을 총수입·그중 덤, 받으면 그 운행 시간·배수, job_id = 진행 중 의뢰 (끝·실패·안 울림이면 ""), 안 받으면 offer 비움
func test_offer() -> void:
	var rng := _rng(11)
	var s := _game()
	check_eq([LongJob.offer(s, b), LongJob.job_id(s), LongJob.est_total(s, b)], [{}, "", 0], "안 울림")
	_ring(s, rng, "coast", 2)
	var hourly := Trip.hourly_income(b, s, 0)
	check_eq(LongJob.offer(s, b), { "id": "coast", "hours": 2, "mult": 2.0, "est_total": roundi(hourly * 2.0 * 2.0), "est_bonus": roundi(hourly * 2.0 * 1.0) },
			"해안도로 2시간 ×2: 받을 총수입 = 시간당 × 2 × 2, 덤 = × (2 − 1)")
	check(LongJob.accept(s, b), "받기")
	check_eq([LongJob.job_id(s), LongJob.left_seconds(s, b), s.long_mult, s.long_hours, s.long_offer, LongJob.offer(s, b)], ["coast", 2 * H, 2.0, 2, "", {}], "받은 의뢰")
	LongJob.fail(s, b, "quit")
	check_eq(LongJob.job_id(s), "", "실패 뒤 없음")
	_ring(s, rng, "highway", 1)
	var t := LongJob.tick(s, b, 600.0, rng)
	check_eq([_types(t), s.long_offer, LongJob.offer(s, b)["id"]], [[], "highway", "highway"], "v11 C61 10분이 지나도 offer 남음")
	t = LongJob.tick(s, b, s.long_next, rng)
	check_eq(_types(t), ["long_call_missed", "long_call"], "다음 전화가 오면 놓침 + 새 offer")


## 쌓이는 돈은 그 의뢰의 배수 (설산 ×2.5 → 번 돈의 2.5배, 반올림만)
func test_job_mult() -> void:
	var rng := _rng(12)
	var s := _game()
	_ring(s, rng, "snow", 2)
	LongJob.accept(s, b0)
	var gross := 0
	var n := 0
	for k in 900:
		for e in Trip.advance(s, b0, 0, 2.0, rng):
			if e["type"] == "parcel" or e["type"] == "tip":
				gross += e["gross"]
				n += 1
	check(absf(s.long_bonus - gross * 2.5) <= n * 0.5, "쌓인 돈 %d ≈ 번 돈 %d × 2.5 (반올림만)" % [s.long_bonus, gross])


## 저장 형식 24·34: 울리는 의뢰 (맵·운행 시간) 왕복, 그 맵 후보가 아닌 운행 시간은 첫 후보, 셔플 백·마지막 맵 왕복 (다시 켜도 사이클 이어짐),
## 모르는 id·겹친 id는 버림, 형식 33까지는 빈 백, 틀린 모양은 깨진 저장
func test_save24() -> void:
	var s := _game(12)
	s.long_ring = 300.0
	s.long_offer = "desert"
	s.long_offer_hours = 3
	s.long_bag = ["snow", "coast"]
	s.long_last = "desert"
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 34.0, "형식 34 이상")
	var g: GameState = Save.from_dict(d, b)["state"]
	check_eq([g.long_offer, g.long_offer_hours, g.long_job, g.long_mult, LongJob.offer(g, b)["hours"]], ["desert", 3, "", 1.0, 3], "울리는 의뢰 왕복 (사막 3시간)")
	check_eq([g.long_bag, g.long_last], [["snow", "coast"], "desert"], "셔플 백·마지막 맵 왕복")
	var rng := _rng(13)
	g.long_ring = 0.0
	g.long_offer = ""
	var next := []
	for k in 2:
		g.long_next = 1.0
		LongJob.tick(g, b, 1.0, rng)
		next.append(g.long_offer)
		LongJob.decline(g)
	next.sort()
	check_eq(next, ["coast", "snow"], "불러온 뒤 남은 두 맵부터")
	var dh := d.duplicate(true)
	dh["long_offer_hours"] = 9
	check_eq((Save.from_dict(dh, b)["state"] as GameState).long_offer_hours, 1, "후보가 아닌 운행 시간 → 첫 후보")
	var dx := d.duplicate(true)
	dx["long_bag"] = ["moon", "snow", "snow"]
	dx["long_last"] = "moon"
	var gx: GameState = Save.from_dict(dx, b)["state"]
	check_eq([gx.long_bag, gx.long_last], [["snow"], ""], "모르는 id·겹친 id는 버림")
	var d33 := d.duplicate(true)
	d33["version"] = 33
	for key in Save.LONG_BAG_FIELDS:
		d33.erase(key)
	var g33: GameState = Save.from_dict(d33, b)["state"]
	check_eq([g33.long_bag, g33.long_last, g33.long_offer_hours], [[], "", 1], "형식 33: 빈 백, 울리는 의뢰는 그 맵 첫 후보")
	for bad in [["long_offer", 1], ["long_job", null], ["long_mult", "x"], ["long_bag", "snow"], ["long_bag", [1]], ["long_last", 3], ["long_offer_hours", "x"]]:
		var db := d.duplicate(true)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)
