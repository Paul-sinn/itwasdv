## v11 C15 장거리 의뢰 (long_job.gd): 전화 (켜 둔 6~10시간마다, 10분 울림, 급송 중에는 시계 멈춤) → 받기 / 거절 / 안 받음,
## 의뢰 4시간 (켜 둔 시간만), 배수 몫 = 내 트럭 번 돈 × (2 − 1) → 끝나면 받음 (세금만 뗌), 실패(끔·장 넘김)면 못 받음, 장 넘기기 막힘, 저장 형식 22.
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


## 전화가 울리게 (다음 전화까지 1초 남기고 1초 진행). 울리는 의뢰는 job으로 정함 (v11 C17, 기본 설산 4시간 ×2.5)
func _ring(s: GameState, rng: RandomNumberGenerator, job := "snow") -> void:
	s.long_next = 1.0
	LongJob.tick(s, b, 1.0, rng)
	assert(LongJob.ringing(s))
	s.long_offer = job


func _types(events: Array) -> Array:
	return events.map(func(e): return e["type"])


## json long_job 숫자 [초안] 읽기
func test_numbers() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([b.long_every_min_hours, b.long_every_max_hours, b.long_ring_seconds, b.long_hours, b.long_income_mult],
			[6.0, 10.0, 600.0, 4.0, 2.0], "전화 6~10시간마다, 10분 울림, 4시간, 수익 2배 [초안]")
	check_eq(b.long_jobs.map(func(j): return [j["id"], j["hours"], j["mult"], j["weight"]]),
			[["highway", 1.0, 1.5, 4.0], ["coast", 2.0, 1.75, 3.0], ["desert", 3.0, 2.0, 2.0], ["snow", 4.0, 2.5, 1.0]],
			"v11 C17 의뢰 4곳 (고속도로 1시간 ×1.5 무게 4 … 설산 4시간 ×2.5 무게 1) [초안]")


## 틀린 숫자는 시작할 때 막힘
func test_validation() -> void:
	for c: Array in [[func(d): d["long_job"]["every_hours"] = [10, 6], "long_job.every_hours"],
			[func(d): d["long_job"]["every_hours"] = [6], "long_job.every_hours"],
			[func(d): d["long_job"]["every_hours"] = [0, 6], "long_job.every_hours"],
			[func(d): d["long_job"]["ring_minutes"] = 0, "long_job.ring_minutes"],
			[func(d): d["long_job"]["hours"] = -1, "long_job.hours"],
			[func(d): d["long_job"]["income_mult"] = 0.5, "long_job.income_mult"],
			[func(d): d.erase("long_job"), "\"long_job\" 묶음이 없음"],
			[func(d): d["long_job"].erase("jobs"), "long_job.jobs 가 없거나"],
			[func(d): d["long_job"]["jobs"] = [], "long_job.jobs 가 없거나"],
			[func(d): d["long_job"]["jobs"][1]["id"] = "highway", "long_job.jobs[1].id"],
			[func(d): d["long_job"]["jobs"][0]["hours"] = 0, "long_job.jobs[0].hours"],
			[func(d): d["long_job"]["jobs"][2]["mult"] = 0.5, "long_job.jobs[2].mult"],
			[func(d): d["long_job"]["jobs"][3]["weight"] = -1, "long_job.jobs[3].weight"],
			[func(d): d["long_job"]["jobs"].map(func(j): j["weight"] = 0), "무게 합이 0"]]:
		var errs := _errors_of(c[0])
		check(Array(errs).any(func(e): return e.contains(c[1])), "%s 막힘 (%s)" % [c[1], errs])


## 잠겨 있으면(개인 기사·내 트럭 +9) 시계가 안 감. 열리면 첫 tick에서 6~10시간을 뽑고, 다 흐르면 전화 → 10분 안 받으면 끝 (벌 없음) → 다음 전화를 새로 뽑음.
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
	LongJob.tick(s, b, 599.0, rng)
	check_eq(LongJob.ring_left(s, b), 1.0, "남은 1초")
	var miss := LongJob.tick(s, b, 1.0, rng)
	check_eq(_types(miss), ["long_call_missed"], "안 받으면 끝")
	check(not LongJob.ringing(s) and not LongJob.active(s) and s.long_next >= 6 * H and s.long_next <= 10 * H, "다음 전화를 새로 뽑음")
	check_eq([s.money, s.long_bonus], [0, 0], "벌 없음")
	# 한 번에 긴 dt: 그사이 일을 차례로 (전화 → 안 받음 → 다음 전화까지)
	var g := _game()
	g.long_next = 10.0
	check_eq(_types(LongJob.tick(g, b, 10.0 + 600.0 + 5.0, rng)), ["long_call", "long_call_missed"], "긴 dt에도 차례로")
	check(g.long_next > 6 * H - 6.0, "남은 5초는 다음 전화 시계에서 뺌")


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


## 사막 의뢰 3시간 ×2.0 (켜 둔 시간): 그동안 내 트럭 번 돈(배송·팁)을 바로 받고, 같은 만큼(× (2 − 1))이 배수 몫으로 쌓였다가 끝나면 받음.
## 번 돈 ≈ 시내 시간당 × 3 (한 바퀴 안쪽). 끝나면 완료 수 +1, 다음 전화를 뽑음, 이번 장거리 바퀴 뒤 시내로
func test_job_income() -> void:
	var rng := _rng(5)
	var s := _game()
	_ring(s, rng, "desert")
	LongJob.accept(s, b)
	check_eq([LongJob.job_id(s), s.long_mult, LongJob.left_seconds(s, b)], ["desert", 2.0, 3 * H], "사막 3시간 ×2")
	var hourly := Trip.hourly_income(b0, s, 0)
	var gross := 0
	var done := []
	var step := 2.0
	for k in int(3 * H / step):
		for e in Trip.advance(s, b0, 0, step, rng):
			if e["type"] == "parcel" or e["type"] == "tip":
				gross += e["gross"]
		done.append_array(LongJob.tick(s, b0, step, rng))
	check(s.long_laps > 0, "장거리 바퀴를 탐 (%d바퀴)" % s.long_laps)
	check(absf(gross / (hourly * 3.0) - 1.0) < 0.05, "3시간 번 돈 %d ≈ 시내 시간당 × 3 = %d" % [gross, floori(hourly * 3.0)])
	var tax := roundi(gross * b.tax_rates[GameState.AGENCY])
	check_eq(done, [{ "type": "long_done", "bonus": gross, "pay": gross - tax, "id": "desert" }], "끝: 배수 몫 = 번 돈 (세금만 뗌)")
	check_eq([LongJob.active(s), LongJob.bonus_so_far(s), s.long_jobs, LongJob.blocks_advance(s), LongJob.job_id(s)], [false, 0, 1, false, ""], "끝남")
	check(s.long_next >= 6 * H and s.long_next <= 10 * H, "다음 전화를 뽑음")
	check_eq(next_route(s, 0), "city", "다음 바퀴 시내")
	Trip.advance(s, b0, 0, Trip.lap_seconds_left(b0, s, 0) + 0.5, rng)
	check_eq(Trip.route_id(s, 0, b), "city", "이번 장거리 바퀴 뒤 시내")
	note("+10 사막 의뢰 3시간: 번 돈 %d (시내 시간당 × 3 = %d), 장거리 %d바퀴, 배수 몫 %d" % [gross, floori(hourly * 3.0), s.long_laps, gross])


## 끝날 때 받는 돈: 배수 몫 − 세금 (내 트럭이라 직원 몫 없음) → 돈·오늘 번 돈·오늘 세금·통계 "번 돈"
func test_finish_pay() -> void:
	var rng := _rng(6)
	var s := _game()
	s.long_left = 1.0
	s.long_bonus = 100000
	var ev := LongJob.tick(s, b, 1.0, rng)
	check_eq(ev, [{ "type": "long_done", "bonus": 100000, "pay": 97000, "id": "" }], "세금 3%")
	check_eq([s.money, s.today_sales, s.today_tax, int(s.stats.get("money_earned", 0))], [97000, 100000, 3000, 100000], "돈·오늘 집계·통계")


## 실패 (끔 "quit" / 장 넘김 "leave"): 쌓인 배수 몫만 못 받음 (그때까지 받은 돈은 그대로), 알림, 다음 전화는 다음 tick에서. 진행 중이 아니면 { }
func test_fail() -> void:
	var rng := _rng(7)
	var s := _game()
	check_eq(LongJob.fail(s, b, "quit"), {}, "의뢰가 없는데 실패")
	_ring(s, rng)
	LongJob.accept(s, b)
	for k in 600:
		Trip.advance(s, b, 0, 2.0, rng)
		LongJob.tick(s, b, 2.0, rng)
	var bonus := s.long_bonus
	var money := s.money
	check(bonus > 0, "20분 동안 배수 몫이 쌓임 (%d)" % bonus)
	s.take_events()
	var e := LongJob.fail(s, b, "quit")
	check_eq(e, { "type": "long_failed", "reason": "quit", "lost": bonus, "id": "snow" }, "실패 알림")
	check_eq(s.take_events(), [e], "state에도 알림")
	check_eq([LongJob.active(s), LongJob.bonus_so_far(s), s.money, s.long_jobs, s.long_next], [false, 0, money, 0, -1.0], "몫만 버림, 다음 전화는 다음 tick")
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
	Trip.apply_offline(s, b, 3 * H)
	check_eq([LongJob.left_seconds(s, b), LongJob.bonus_so_far(s)], [4 * H, 0], "의뢰 시간 그대로, 몫 없음")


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
## 끌 때는 화면이 fail("quit") 뒤 저장 → 저장에 의뢰 없음. 끈 표시 없이 꺼진 저장(튕김)은 의뢰가 남아 이어서
func test_save22() -> void:
	var s := _game(12)
	s.long_next = 5000.0
	s.long_ring = 0.0
	s.long_left = 7000.0
	s.long_bonus = 123456
	s.long_jobs = 3
	s.truck(0).lap_route = "long"
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 22.0, "형식 22 이상 (v11 C18 = 23)")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽힘 (%s)" % r["error"])
	var got: GameState = r["state"]
	check_eq([got.long_next, got.long_ring, got.long_left, got.long_bonus, got.long_jobs, got.truck(0).lap_route],
			[5000.0, 0.0, 7000.0, 123456, 3, "long"], "튕긴 저장: 의뢰가 남아 이어서")
	var dc := d.duplicate(true)
	dc["long_next"] = 1e12
	dc["long_ring"] = 9999.0
	dc["long_left"] = 1e9
	dc["long_jobs"] = -2
	var gc: GameState = Save.from_dict(dc, b)["state"]
	check_eq([gc.long_next, gc.long_ring, gc.long_left, gc.long_jobs], [10 * H, 600.0, 4 * H, 0], "범위로 자름")
	var dn := d.duplicate(true)
	dn["long_next"] = -7.0
	dn["long_left"] = 0.0
	var gn: GameState = Save.from_dict(dn, b)["state"]
	check_eq([gn.long_next, gn.long_bonus], [-1.0, 0], "음수 → 안 굴림, 의뢰가 없으면 몫 0")
	var dl := d.duplicate(true)
	dl["trucks"][0]["star"] = 9   # v11 C34b 잠김 = 내 트럭 +10 전 (개인 기사여도 +10이면 열림)
	var gl: GameState = Save.from_dict(dl, b)["state"]
	check_eq([gl.long_ring, gl.long_left, gl.long_bonus, gl.long_jobs], [0.0, 0.0, 0, 3], "잠긴 저장 (+9): 울림·의뢰·몫 0, 완료 수는 그대로")
	var dr := d.duplicate(true)
	dr["company_stage"] = 0
	var gr: GameState = Save.from_dict(dr, b)["state"]
	check_eq([gr.long_left, gr.long_bonus], [got.long_left, got.long_bonus], "v11 C34b 시골(개인 기사) +12 저장: 의뢰 그대로")
	var d21 := d.duplicate(true)
	d21["version"] = 21
	for key in Save.LONG_JOB_FIELDS:
		d21.erase(key)
	var g21: GameState = Save.from_dict(d21, b)["state"]
	check_eq([g21.long_next, g21.long_ring, g21.long_left, g21.long_bonus, g21.long_jobs], [-1.0, 0.0, 0.0, 0, 0], "형식 21: 처음 값")
	for key in Save.LONG_JOB_FIELDS:
		var db := d.duplicate(true)
		db[key] = "x"
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = \"x\" 를 못 걸러냄" % key)
	# 끌 때: 화면이 fail("quit") → 저장 → 의뢰 없음
	LongJob.fail(s, b, "quit")
	var dq: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	var gq: GameState = Save.from_dict(dq, b)["state"]
	check_eq([gq.long_left, gq.long_bonus, gq.long_next], [0.0, 0, -1.0], "끄고 저장하면 의뢰 없음")


## v11 C17 전화마다 의뢰가 랜덤 (무게 4·3·2·1 → 40·30·20·10%, 1만 번 ±2%p). 알림 long_call에 id, offer = 시간·배수·예상 보너스,
## 받으면 그 의뢰의 시간·배수, job_id = 진행 중 의뢰 (끝·실패·안 울림이면 ""), 안 받으면 offer 비움
func test_offer() -> void:
	var rng := _rng(11)
	var s := _game()
	check_eq([LongJob.offer(s, b), LongJob.job_id(s)], [{}, ""], "안 울림")
	var got := {}
	var n := 10000
	for k in n:
		s.long_next = 1.0
		var ev := LongJob.tick(s, b, 1.0, rng)
		got[s.long_offer] = got.get(s.long_offer, 0) + 1
		if k == 0:
			check(ev.size() == 1 and ev[0]["id"] == s.long_offer, "long_call 알림에 id")
		LongJob.decline(s)
	for j: Dictionary in b.long_jobs:
		check_near(got.get(j["id"], 0) / float(n), j["weight"] / 10.0, 0.02, "%s %.0f%%" % [j["id"], j["weight"] * 10.0])
	note("의뢰 1만 번: %s" % [got])
	_ring(s, rng, "coast")
	var hourly := Trip.hourly_income(b, s, 0)
	check_eq(LongJob.offer(s, b), { "id": "coast", "hours": 2.0, "mult": 1.75, "est_bonus": roundi(hourly * 2.0 * 0.75) }, "해안도로 2시간 ×1.75, 예상 보너스 = 시간당 × 2 × 0.75")
	check(LongJob.accept(s, b), "받기")
	check_eq([LongJob.job_id(s), LongJob.left_seconds(s, b), s.long_mult, s.long_offer, LongJob.offer(s, b)], ["coast", 2 * H, 1.75, "", {}], "받은 의뢰")
	for k in 600:   # 20분: 배수 몫 = 번 돈 × 0.75
		Trip.advance(s, b, 0, 2.0, rng)
	check(s.long_bonus > 0, "배수 몫이 쌓임")
	LongJob.fail(s, b, "quit")
	check_eq(LongJob.job_id(s), "", "실패 뒤 없음")
	_ring(s, rng, "highway")
	var t := LongJob.tick(s, b, 600.0, rng)
	check_eq([_types(t), s.long_offer], [["long_call_missed"], ""], "안 받으면 offer 비움")


## 배수 몫은 그 의뢰의 배수 (고속도로 ×1.5 → 번 돈의 0.5배)
func test_job_mult() -> void:
	var rng := _rng(12)
	var s := _game()
	_ring(s, rng, "highway")
	LongJob.accept(s, b0)
	var gross := 0
	for k in 900:
		for e in Trip.advance(s, b0, 0, 2.0, rng):
			if e["type"] == "parcel" or e["type"] == "tip":
				gross += e["gross"]
	check(absf(s.long_bonus - gross * 0.5) <= 900.0, "배수 몫 %d ≈ 번 돈 %d × 0.5 (반올림만)" % [s.long_bonus, gross])


## 저장 형식 24: 울리는 의뢰·진행 중 의뢰·배수 왕복, 모르는 id는 "", 배수 1 이상, 형식 23까지 진행 중이던 의뢰는 옛 배수(2)로, 틀린 모양은 깨진 저장
func test_save24() -> void:
	var s := _game(12)
	s.long_ring = 300.0
	s.long_offer = "desert"
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 24.0, "형식 24 이상")
	var g: GameState = Save.from_dict(d, b)["state"]
	check_eq([g.long_offer, g.long_job, g.long_mult, LongJob.offer(g, b)["id"]], ["desert", "", 1.0, "desert"], "울리는 의뢰 왕복")
	s.long_ring = 0.0
	s.long_offer = ""
	s.long_left = 3000.0
	s.long_job = "coast"
	s.long_mult = 1.75
	d = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	g = Save.from_dict(d, b)["state"]
	check_eq([g.long_job, g.long_mult, LongJob.job_id(g)], ["coast", 1.75, "coast"], "진행 중 의뢰 왕복")
	var dx := d.duplicate(true)
	dx["long_job"] = "moon"
	dx["long_mult"] = 0.2
	var gx: GameState = Save.from_dict(dx, b)["state"]
	check_eq([gx.long_job, gx.long_mult], ["", 1.0], "모르는 id → \"\", 배수 1 이상")
	var d23 := d.duplicate(true)
	d23["version"] = 23
	for key in Save.LONG_PICK_FIELDS:
		d23.erase(key)
	var g23: GameState = Save.from_dict(d23, b)["state"]
	check_eq([g23.long_job, g23.long_mult, g23.long_left], ["", 2.0, 3000.0], "형식 23: 진행 중 의뢰는 옛 배수 2로")
	for bad in [["long_offer", 1], ["long_job", null], ["long_mult", "x"]]:
		var db := d.duplicate(true)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)
