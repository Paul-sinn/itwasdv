## 엔진 강화 판정. 성공 / 실패(유지) / 퍼짐 굴리기는 이 파일에만 둔다.
## 화면 코드에서는 확률 계산을 하지 말고 여기 함수를 부른다. (나중에 서버로 옮길 수 있게)
##
## 난수 생성기(RandomNumberGenerator)는 밖에서 넣어준다.
## 테스트에서는 seed를 고정한 생성기를 넣어 매번 같은 결과가 나오게 한다.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Economy = preload("res://scripts/core/economy.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Stats = preload("res://scripts/core/stats.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Tier = preload("res://scripts/core/tier.gd")
const Trip = preload("res://scripts/core/trip.gd")   # trip.gd도 이 파일을 불러옴 (company.gd ↔ trip.gd처럼 서로 불러와도 됨)
const Visitor = preload("res://scripts/core/visitor.gd")

## 강화 결과. BLOCKED = 강화할 수 없는 상태라 아무 일도 안 일어남.
enum Result { BLOCKED = -1, SUCCESS, FAIL, DESTROY }

## 강화할 수 없는 이유. NONE이면 강화 가능.
enum Block { NONE, MAX_STAR, NO_MONEY, NO_SPARE }

const RANDI_RANGE := 4294967296.0  # randi()는 0 ~ 4294967295 를 낸다 (4.6.3에서 직접 확인함)


## 0 이상 1 미만 난수 하나.
static func random01(rng: RandomNumberGenerator) -> float:
	return rng.randi() / RANDI_RANGE


## 그 단계의 확률 세 개: { "success", "fail", "destroy" } (합 = 1). 세팅 없는 엔진만의 확률 (트럭 확률은 chances_for)
## 실패(유지) = 1 - 성공 - 퍼짐
static func chances(b: Balance, star: int) -> Dictionary:
	var s := b.success[star]
	var d := b.destroy[star]
	return { "success": s, "fail": maxf(0.0, 1.0 - s - d), "destroy": d }


## v11 C6 정비소 [강화] 표기: 트럭 i가 한 단계 오르면 무엇이 오르나. { "mult_now", "mult_next", "income_gain" }
##   배수 = Trip.speed_mult_at (운전 화면 배수 글자와 같은 기준, 오버부스트 뺀 평소 값). income_gain = 성공했을 때 시간당 내 돈이
##   몇 배 − 1 (Trip.hourly_net_at: 단계만 +1, 대형·VIP 몫·구간 덤도 그 단계로). 최고 단계면 mult_next = mult_now, income_gain 0
static func preview(state: GameState, b: Balance, i: int) -> Dictionary:
	var star := state.truck(i).star
	var now := Trip.speed_mult_at(b, state, i, star)
	if star >= b.max_star:
		return { "mult_now": now, "mult_next": now, "income_gain": 0.0 }
	return { "mult_now": now, "mult_next": Trip.speed_mult_at(b, state, i, star + 1),
			"income_gain": Trip.hourly_net_at(b, state, i, star + 1) / Trip.hourly_net(b, state, i) - 1.0 }


## 트럭 i의 확률 세 개 (화면에 보여 줄 확률). 최고 단계에서는 부르지 않는다. 퍼짐·성공은 _rolled (try_enhance가 굴리는 확률).
## v11 C54 수리 스위치가 켜져 있어도 퍼짐 확률은 그대로 (퍼지는 순간 수리비를 내고 막는 것)
static func chances_for(b: Balance, state: GameState, i: int) -> Dictionary:
	return _rolled(b, state, i)


## v11 C54 보험사 수리 스위치가 지금 켜져 있나: 보험사가 와 있는 날(Visitor.today == "insurer")이고 그날 켰음 (state.repair_day == 그날).
## 기본 꺼짐. 켠 상태는 그날 동안 (저장됨, 다음 보험사 날은 다시 꺼짐)
static func repair_on(state: GameState) -> bool:
	return Visitor.today(state) == "insurer" and state.repair_day == state.visitor_day


## v11 C54 [수리] 스위치 켬/끔. 보험사가 와 있는 날만 바뀌고 true, 다른 날은 아무것도 안 하고 false
static func set_repair_on(state: GameState, on: bool) -> bool:
	if Visitor.today(state) != "insurer":
		return false
	state.repair_day = state.visitor_day if on else -1
	return true


## v11 C54 트럭 i가 지금 단계에서 퍼지면 낼 수리비 (Economy.repair_cost. 퍼질 수 없는 단계면 0). 스위치·돈과 상관없는 값 (화면 "수리비 $N")
static func repair_cost(state: GameState, b: Balance, i: int) -> int:
	return Economy.repair_cost(b, state.truck(i).star)


## v11 C54 트럭 i를 지금 누르면 퍼질 때 수리로 막을 수 있나 = 스위치 켜짐 + 퍼질 수 있는 단계 + 돈 ≥ 강화 비용 + 수리비 (화면 "돈이 모자라 수리 못 함"은 이것이 false인데 스위치가 켜진 때)
static func repair_ready(state: GameState, b: Balance, i: int) -> bool:
	var t := state.truck(i)
	var cost := repair_cost(state, b, i)
	return repair_on(state) and cost > 0 and state.money >= Economy.enhance_cost(b, t.star, state, t) + cost


## 확률 세 개(chances 모양)와 난수 r(0 이상 1 미만) 하나로 결과를 정한다.
##   r < success                → 성공
##   r < success + destroy      → 퍼짐
##   그 외                      → 실패 (단계 그대로)
static func decide_chances(c: Dictionary, r: float) -> Result:
	var p_success: float = c["success"]
	if r < p_success:
		return Result.SUCCESS
	if r < p_success + c["destroy"]:
		return Result.DESTROY
	return Result.FAIL


## 그 단계의 확률로 결과를 정한다 (위와 같은 규칙)
static func decide(b: Balance, star: int, r: float) -> Result:
	return decide_chances(chances(b, star), r)


## 생성기로 난수를 뽑아 결과를 정한다. 상태는 바꾸지 않는다.
static func roll(b: Balance, star: int, rng: RandomNumberGenerator) -> Result:
	return decide(b, star, random01(rng))


## v11 C61 처음으로 퍼질 수 있는 단계 (destroy > 0 인 가장 낮은 단계 = +18). 없으면 max_star
static func first_risky_star(b: Balance) -> int:
	for k in b.max_star:
		if b.destroy[k] > 0.0:
			return k
	return b.max_star


## v11 C61 [+17까지 한 번에]: 퍼질 수 없는 단계에서 누를 수 있는 동안 try_enhance 를 이어서 (한 번씩 누른 것과 같음: 확률·비용·명장·
## 마일스톤·경험치·구간·첫 퍼짐 보호). 퍼질 수 있는 단계 (+18) 에 닿거나·최고 단계·돈이 모자라면 멈춤. 처음부터 퍼질 수 있는 단계면 아무것도 안 함.
## 돌려줌 { "presses", "success", "fail", "double" (명장 2단계 수), "spent" (쓴 돈), "from", "to", "tiers" (처음 닿은 구간 단계들), "spare_gift" }
static func bulk_safe(state: GameState, b: Balance, i: int, rng: RandomNumberGenerator) -> Dictionary:
	var t := state.truck(i)
	var out := { "presses": 0, "success": 0, "fail": 0, "double": 0, "spent": 0, "from": t.star, "to": t.star, "tiers": [], "spare_gift": false }
	var m0 := state.money
	while not needs_spare(b, t.star) and block_reason(state, b, i) == Block.NONE:
		var r := try_enhance(state, b, i, rng)
		out["presses"] += 1
		out["success" if r["result"] == Result.SUCCESS else "fail"] += 1
		out["double"] += 1 if r["double"] else 0
		out["tiers"].append_array(r["tiers"])
		out["spare_gift"] = out["spare_gift"] or r["spare_gift"]
	out["spent"] = m0 - state.money
	out["to"] = t.star
	return out


## 퍼질 수 있는 단계(destroy[단계] > 0)라서 스페어를 1개 이상 들고 있어야 누를 수 있나
static func needs_spare(b: Balance, star: int) -> bool:
	return star >= 0 and star < b.max_star and b.destroy[star] > 0.0


## 트럭 i를 지금 강화할 수 있나? 못 하면 그 이유.
##   스페어: 퍼질 수 있는 단계(+18 이상)면 쓸 스페어(보통 + [고급 스페어 쓰기]가 켜져 있으면 고급)가 1개 이상.
##     v11 C56: 수리 준비됨(repair_ready: 스위치 켜짐 + 돈 ≥ 강화 비용 + 수리비)이면 스페어가 없어도 누름 (퍼지면 늘 수리라 스페어를 안 씀)
##   돈: 강화 비용
##   둘 다 모자라면 스페어부터 알려 준다 (스페어를 사는 데도 돈이 들어서, 모을 목표를 먼저 보여 줌)
static func block_reason(state: GameState, b: Balance, i: int) -> Block:
	var star := state.truck(i).star
	if star >= b.max_star:
		return Block.MAX_STAR
	if needs_spare(b, star) and state.usable_spares() < 1 and not repair_ready(state, b, i):
		return Block.NO_SPARE
	if state.money < Economy.enhance_cost(b, star, state, state.truck(i)):
		return Block.NO_MONEY
	return Block.NONE


## 트럭 i 강화 버튼 1번: 비용을 내고, 굴리고, 결과를 상태에 반영하고, 통계를 센다. 성공하면 강화 첫 달성 보너스(driver.gd),
## 명장 열림(master.gd). 퍼지면 스페어를 1개 써서 내려감 (force_destroy). 트럭은 안 멈춘다.
##   v11 C54 보험사 수리: 퍼졌는데 수리 스위치가 켜져 있고(repair_on) 돈(강화 비용을 낸 뒤) ≥ 수리비면 수리비가 나가고 실패(단계 유지)로, 스페어 안 씀.
##     스위치가 꺼져 있거나 돈이 모자라면 평소 퍼짐 (고급 스페어 → +17, 아니면 +15)
##   명장이 와 있으면 (v11 C32: 보너스 셋 다) 성공 때 double_step 확률로 한 단계 더 (+30은 안 넘음)
##   v11 C61 첫 퍼짐 보호: 어느 트럭이든 처음으로 퍼질 수 있는 단계 (first_risky_star = +18) 에 닿으면 스페어 1개 선물 (한 저장에 한 번:
##     그 전 최고 단계 Stats.best_star 가 그 아래였을 때만), 알림 { "type": "first_spare", "truck": i }
## 결과: { "result": Result, "from": 누르기 전 단계, "spare_gift": bool (v11 C61 첫 퍼짐 보호 스페어를 받았나),
##         "insured": bool (수리로 퍼짐을 막았나: result는 FAIL), "repair": int (그때 낸 수리비, 아니면 0),
##         "double": bool (2단계 올랐나), "drop_to": int (퍼졌을 때 내려간 단계, 아니면 −1), "premium": bool (고급 스페어를 썼나),
##         "tiers": Array (v11 C38 이번에 처음 닿은 구간 단계들, 보통 [] = 화면 "구간 달성" 연출) }
## 강화할 수 없는 상태면 아무것도 안 하고 result = BLOCKED.
static func try_enhance(state: GameState, b: Balance, i: int, rng: RandomNumberGenerator) -> Dictionary:
	var t := state.truck(i)
	var out := { "result": Result.BLOCKED, "from": t.star, "spare_gift": false, "insured": false, "repair": 0, "double": false, "drop_to": -1,
			"premium": false, "tiers": [] }
	if block_reason(state, b, i) != Block.NONE:
		return out
	state.money -= Economy.enhance_cost(b, t.star, state, t)
	var before := t.star
	var result := decide_chances(_rolled(b, state, i), random01(rng))
	match result:
		Result.SUCCESS:
			var best0 := Stats.best_star(state)   # 올리기 전 최고 단계 (v11 C61 첫 퍼짐 보호)
			t.star += 1
			t.success_count += 1
			Driver.on_star_reached(state, b, t.star)
			if Visitor.today(state) == "master" and t.star < b.max_star and random01(rng) < b.master_bonuses["double_step"]:
				t.star += 1
				out["double"] = true
				Driver.on_star_reached(state, b, t.star)
			Stats.note_star(state, t.star)
			out["tiers"] = Tier.note(state, b, i, before)   # v11 C38 처음 닿은 구간 (알림 tier_reached도)
			Master.check_unlock(state, b)
			var first := first_risky_star(b)
			if best0 < first and t.star >= first:   # v11 C61 처음으로 퍼질 수 있는 단계 → 스페어 1개
				state.spares += 1
				out["spare_gift"] = true
				state.add_event({ "type": "first_spare", "truck": i })
		Result.FAIL:
			t.fail_count += 1
		Result.DESTROY:
			var fix := Economy.repair_cost(b, t.star)
			if repair_on(state) and fix > 0 and state.money >= fix:   # v11 C54 수리로 막음 (단계 그대로, 스페어 안 씀)
				state.money -= fix
				result = Result.FAIL
				out["insured"] = true
				out["repair"] = fix
				t.fail_count += 1
				Stats.add(state, "insured_saves", 1)
			else:
				var d := force_destroy(state, b, i)
				out["drop_to"] = d["drop_to"]
				out["premium"] = d["premium"]
				t.destroy_count += 1
	out["result"] = result
	return out


## 퍼짐 처리: 스페어 1개를 쓰고 단계를 내린다 (그보다 낮으면 그대로). 돌려줌 { "drop_to": 내려간 뒤 단계, "premium": 고급을 썼나 }
##   [고급 스페어 쓰기]가 켜져 있고 고급이 있으면 고급 1개 → premium_drop_to(+17), 아니면 보통 1개(없으면 0 그대로) → broken_drop_to(+15)
## 강화에서 퍼졌을 때와 치트 F5 "강제로 퍼지게 하기"에서 같이 쓴다. 통계는 안 센다 (강화 버튼 결과만 셈).
static func force_destroy(state: GameState, b: Balance, i: int) -> Dictionary:
	var premium := _premium_now(state)
	var to := drop_to(state, b, i)
	if premium:
		state.premium_spares -= 1
	else:
		state.spares = maxi(0, state.spares - 1)
	state.truck(i).star = to
	return { "drop_to": to, "premium": premium }


## 트럭 i가 지금 퍼지면 내려갈 단계 (아무것도 안 바꿈. force_destroy와 같은 규칙, 화면 안내 줄용):
##   고급 스페어 켜짐 + 남음 → premium_drop_to(+17), 아니면 broken_drop_to(+15). 지금 단계보다 높으면 지금 단계
static func drop_to(state: GameState, b: Balance, i: int) -> int:
	var to := b.premium_drop_to if _premium_now(state) else b.broken_drop_to
	return mini(state.truck(i).star, to)


static func _premium_now(state: GameState) -> bool:
	return state.use_premium and state.premium_spares > 0


## 굴리는 확률 세 개 (보험 전):
##   퍼짐 = destroy[단계] × (1 − min(엔진 보호 합, engine_guard_cap)) (v11 C30: 명장 "퍼짐 감소" 뺌)
##   성공 = success[단계] × (명장이 와 있으면 success_mult, v11 C32: 보너스 셋 다). 성공 + 퍼짐이 1을 넘으면 성공을 자름
##   줄어든 만큼 실패(유지). 명장이 와 있나는 Visitor.today (Visitor.tick이 방문 날만 채움)
static func _rolled(b: Balance, state: GameState, i: int) -> Dictionary:
	var t := state.truck(i)
	var s := b.success[t.star]
	var d := b.destroy[t.star] * (1.0 - minf(t.option_total(b, "engine_guard"), b.engine_guard_cap))
	if Visitor.today(state) == "master":
		s = minf(s * b.master_bonuses["success_mult"], 1.0 - d)
	return { "success": s, "fail": maxf(0.0, 1.0 - s - d), "destroy": d }
