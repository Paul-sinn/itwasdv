## v11 C4 주유소 (trip.gd): 배송마다 기름값을 빼지 않고 fuel_due에 쌓았다가 내 트럭 fuel_every_laps 바퀴 끝마다 한꺼번에 냄.
## 모자라면 외상 → 들어오는 배달 돈에서 먼저 갚음. 총액(돈 − fuel_due)은 예전 식과 같음. 저장 형식 16
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")

## 진짜 숫자에서 주간 목표 보상 돈만 0 (돈 합을 배송 이벤트로만 맞추려고) + C46 전 짧은 바퀴 (주유 3바퀴마다를 그대로 보려고, short_lap)
var b: Balance = _balance()


func _balance() -> Balance:
	var d := short_lap(real_balance_dict())
	d["weekly"]["reward_hours"] = 0
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


## 트럭 1대, 퀘스트 다 끝냄 (보상 돈이 안 섞이게)
func _game(star := 0) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.quest_index = Quest.count(b)
	return s


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## +0 개인 기사: 단가 2500 → 기름값 500, 정비비 125, 예전 1건 돈 1875, 이제 들어오는 돈 2375 (손 계산. 세금 0%)
func test_parcel_money_by_hand() -> void:
	var s := _game()
	check_eq([b.fuel_every_laps, Balance.load_file().fuel_every_laps], [3, 1], "시험 json 3바퀴, 진짜 json trip.fuel_every_laps 1 (v11 C46 한 바퀴 3배 → 예전 3바퀴와 같은 분)")
	check_eq(Trip.parcel_pay(b, s, 0), 1875, "예전 1건 돈 그대로 (시간당 수입이 쓰는 값)")
	check_eq(Trip._fuel(b, s, 0, 1.0), 500, "1건 기름값 = 2500 × 20%")
	var rng := _rng(1)
	var ev := []
	while ev.filter(func(e): return e["type"] == "parcel").is_empty():
		ev.append_array(Trip.advance(s, b, 0, 0.5, rng))
	var p: Dictionary = ev.filter(func(e): return e["type"] == "parcel")[0]
	check_eq([p["pay"], p["gross"]], [2375, 1875], "이벤트 pay = 기름값 안 뺀 돈, gross = 예전 번 돈")
	var tips: int = ev.filter(func(e): return e["type"] == "tip").reduce(func(a, e): return a + e["pay"], 0)
	check_eq([s.money, s.fuel_due], [2375 + tips, 500], "돈·쌓인 기름값")


## ① 같은 씨앗으로 여러 바퀴: (돈 − fuel_due) = 예전 식의 돈 (배송마다 _split(gross)의 내 돈 + 팁). 주유 이벤트 = 낸 돈
func test_total_same_as_before() -> void:
	for star in [0, 10, 18]:
		var s := _game(star)
		var rng := _rng(7 + star)
		var old := 0
		var paid := 0
		var fuels := 0
		for k in 3000:
			for e in Trip.advance(s, b, 0, 1.0, rng):
				match e["type"]:
					"parcel":
						var net: int = Trip._split(b, s, 0, e["gross"])[2]
						old += net
						var mult: float = Trip._kind_mult(b, e["kind"])
						check_eq(e["pay"] - net, Trip._fuel(b, s, 0, mult), "+%d 배송 pay − 예전 돈 = 그 건 기름값" % star)
					"tip":
						old += e["pay"]
					"fuel":
						paid += e["paid"]
						fuels += 1
		check_eq(s.money - s.fuel_due, old, "+%d 3000초: 돈 − 쌓인 기름값 = 예전 식 돈 합" % star)
		check(fuels >= 3 and paid > 0, "+%d 주유 %d번, 낸 돈 %d" % [star, fuels, paid])
		check_eq(s.fuel_debt, 0, "+%d 돈이 넉넉하면 외상 없음" % star)
		note("+%d 3000초: 예전 돈 %d, 지금 돈 %d, 쌓인 기름값 %d, 주유 %d번 낸 돈 %d" % [star, old, s.money, s.fuel_due, fuels, paid])


## ② 주유는 내 트럭 3바퀴째 끝마다 (짐 싣기 전): +0은 한 바퀴 20건이라 60건·120건째 뒤. 낸 돈 = 그때까지 쌓인 기름값 전부
func test_fuel_every_three_laps() -> void:
	var s := _game()
	var rng := _rng(3)
	var parcels := 0
	var at := []
	while at.size() < 2:
		var due_before := s.fuel_due
		var money_before := s.money
		for e in Trip.advance(s, b, 0, 0.5, rng):
			if e["type"] == "parcel":
				parcels += 1
			elif e["type"] == "fuel":
				at.append(parcels)
				check_eq(e["kind"], "fuel", "spec 약속 kind")
				check_eq([e["paid"], e["left"]], [due_before, 0], "낸 돈 = 쌓인 기름값 전부, 외상 0")
				check_eq(s.money, money_before - due_before, "돈에서 빠짐")
				check_eq([s.fuel_due, s.fuel_laps], [0, 0], "주유 뒤 쌓인 기름값·바퀴 0")
	check_eq(at, [60, 120], "주유 = 60건(3바퀴)·120건(6바퀴) 뒤")
	check_eq(s.truck(0).lap_delivered, 0, "주유한 때 = 다음 바퀴 짐 싣는 중")


## ③ 돈이 모자람 → 있는 만큼 내고 외상 → 다음 배달 돈에서 먼저 갚음. 돈은 0 아래로 안 감
func test_debt_paid_first() -> void:
	var s := _game()
	var rng := _rng(5)
	s.fuel_laps = b.fuel_every_laps - 1   # 이번 바퀴 끝에 주유
	check_eq(Trip.laps_to_fuel(b, s), 1, "이번 바퀴 끝에 주유")
	s.fuel_due = 1_000_000   # 큰 기름값 (외상이 남게)
	var fuel_ev := {}
	var money_before := 0
	while fuel_ev.is_empty():
		money_before = s.money
		for e in Trip.advance(s, b, 0, 0.5, rng):
			if e["type"] == "fuel":
				fuel_ev = e
	check_eq(fuel_ev["paid"], money_before, "가진 돈만큼만 냄")
	check_eq([s.money, s.fuel_debt, s.fuel_due], [0, fuel_ev["left"], fuel_ev["left"]], "돈 0, 남은 것 = 외상")
	check(fuel_ev["left"] > 0, "외상 %d" % fuel_ev["left"])
	check_eq(Trip.laps_to_fuel(b, s), 3, "다음 주유는 3바퀴 뒤")
	# 다음 배송: 들어온 돈 2375 전부 외상 갚기, 돈은 그대로 0, 외상만 준다 (기름값 500은 새로 쌓임)
	var first := {}
	while first.is_empty():
		var debt_before := s.fuel_debt
		var due_before := s.fuel_due
		var ev := Trip.advance(s, b, 0, 0.5, rng)
		var repaid: int = ev.reduce(func(a, e): return a + e.get("repaid", 0), 0)   # 같은 때 팁이 나오면 그것도 갚음
		var parcels := ev.filter(func(e): return e["type"] == "parcel")
		if not parcels.is_empty():
			first = parcels[0]
			check_eq(first.get("repaid", 0), 2375, "들어온 돈 전부 외상으로")
			check_eq(s.fuel_debt, debt_before - repaid, "외상 줄어듦")
			check_eq(s.fuel_due, due_before + 500 * parcels.size() - repaid, "쌓인 기름값 = + 새 기름값 − 갚은 것")
	check_eq(s.money, 0, "외상 갚는 동안 돈 0")
	# 외상이 조금만 남으면: 갚고 남는 것만 돈에
	s.fuel_debt = 1000
	s.fuel_due = maxi(s.fuel_due, 1000)
	var got := false
	while not got:
		var money0 := s.money
		var ev := Trip.advance(s, b, 0, 0.5, rng)
		var parcels := ev.filter(func(e): return e["type"] == "parcel")
		if not parcels.is_empty():
			got = true
			check_eq(parcels[0].get("repaid", 0), 1000, "외상 1000만 갚음")
			var came: int = ev.reduce(func(a, e): return a + e.get("pay", 0) - e.get("repaid", 0), 0)
			check_eq(s.money, money0 + came, "갚고 남는 것만 돈에 (배송 1375 + 같은 때 팁)")
	check_eq(s.fuel_debt, 0, "외상 다 갚음")


## ④ 기름값 절감 옵션이 있으면 그만큼 덜 쌓임 (상한 60% 그대로)
func test_fuel_cut_reduces_due() -> void:
	var s := _game()
	var p := s.truck(0).part("cargo_box")
	p["grade"] = 4
	p["lines"] = ["fuel_cut"]   # 45%
	check_eq(Trip._fuel(b, s, 0, 1.0), 275, "2500 × 20% × (1 − 45%)")
	p["lines"] = ["fuel_cut", "fuel_cut", "fuel_cut"]   # 135% → 상한 60%
	check_eq(Trip._fuel(b, s, 0, 1.0), 200, "상한 60%: 2500 × 20% × 40%")
	var rng := _rng(9)
	var n := 0
	while n < 10:
		for e in Trip.advance(s, b, 0, 0.5, rng):
			if e["type"] == "parcel":
				n += 1
				check_eq(e["pay"] - e["gross"], 200, "pay − 예전 돈 = 줄어든 기름값")
	check_eq(s.fuel_due, n * 200, "%d건 쌓인 기름값" % n)


## ⑤ 꺼둔 동안 수익은 예전과 같음 (fuel_due 안 쌓임). 외상이 있으면 그 돈에서 먼저 갚음
func test_offline_same_and_pays_debt() -> void:
	var plain := _game(10)
	var r := Trip.apply_offline(plain, b, 3 * 3600.0)
	check(r["money"] > 0, "꺼둔 동안 번 돈 %d" % r["money"])
	check_eq([plain.money, plain.fuel_due, r["debt_paid"]], [r["money"], 0, 0], "외상 없으면 예전과 같음, 기름값 안 쌓임")
	var owed := _game(10)
	owed.fuel_due = 5000
	owed.fuel_debt = 5000
	var r2 := Trip.apply_offline(owed, b, 3 * 3600.0)
	check_eq(r2["money"], r["money"], "번 돈은 같음")
	check_eq([r2["debt_paid"], owed.money, owed.fuel_debt, owed.fuel_due], [5000, r["money"] - 5000, 0, 0], "외상 먼저 갚고 나머지가 돈에")
	check_eq(Trip.apply_offline(_game(), b, 10.0)["debt_paid"], 0, "3분 미만 무시도 같은 모양")


## ⑥ 저장 형식 16: 왕복, 옛 형식(15) = 0, 범위 밖은 자름, 숫자가 아니면 깨진 저장
func test_save_fuel_fields() -> void:
	var s := _game()
	s.fuel_due = 1234
	s.fuel_debt = 234
	s.fuel_laps = 2
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000)))
	check_eq(d["version"], float(Save.FORMAT_VERSION), "지금 저장 형식")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽기 (%s)" % r["error"])
	var t: GameState = r["state"]
	check_eq([t.fuel_due, t.fuel_debt, t.fuel_laps], [1234, 234, 2], "왕복")
	var old := d.duplicate(true)
	for k in ["fuel_due", "fuel_debt", "fuel_laps"]:
		old.erase(k)
	old["version"] = 15.0
	var ro := Save.from_dict(old, b)
	check_eq(ro["status"], Save.Status.OK, "옛 형식 15 읽기 (%s)" % ro["error"])
	var to: GameState = ro["state"]
	check_eq([to.fuel_due, to.fuel_debt, to.fuel_laps], [0, 0, 0], "옛 저장 = 0")
	var bad := d.duplicate(true)
	bad["fuel_due"] = 100.0
	bad["fuel_debt"] = 5000.0
	bad["fuel_laps"] = 7.0
	var rb: GameState = Save.from_dict(bad, b)["state"]
	check_eq([rb.fuel_due, rb.fuel_debt, rb.fuel_laps], [100, 100, b.fuel_every_laps - 1], "외상 ≤ 기름값, 바퀴 ≤ fuel_every_laps − 1")
	bad["fuel_due"] = -5.0
	check_eq(Save.from_dict(bad, b)["state"].fuel_due, 0, "음수 → 0")
	bad["fuel_due"] = "많이"
	check_eq(Save.from_dict(bad, b)["status"], Save.Status.BROKEN, "숫자가 아니면 깨진 저장")


## balance 검사: fuel_every_laps는 1 이상의 정수
func test_fuel_every_laps_validated() -> void:
	for v in [0, 1.5, -2]:
		var d := real_balance_dict()
		d["trip"]["fuel_every_laps"] = v
		var bal: Balance = Balance.from_dict(d)
		check(", ".join(bal.errors).contains("trip.fuel_every_laps"), "fuel_every_laps = %s 를 못 찾음: %s" % [v, ", ".join(bal.errors)])
	var d2 := real_balance_dict()
	d2["trip"].erase("fuel_every_laps")
	check(not Balance.from_dict(d2).is_ok(), "fuel_every_laps 없으면 막힘")
