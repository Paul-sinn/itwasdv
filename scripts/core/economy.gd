## 가격 계산 (강화 비용, 보험사 수리비, 스페어 가격). 숫자는 전부 Balance(data/balance.json)에서 온다.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 버는 돈은 trip.gd에 있다.
##
## 돈은 정수(원). 화면에 보이는 가격과 실제로 빠지는 돈이 같아야 하기 때문.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")   # v11 C61 economy ↔ company ↔ trip 고리 (trip ↔ box 처럼)
const GameState = preload("res://scripts/core/game_state.gd")
const Tier = preload("res://scripts/core/tier.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Visitor = preload("res://scripts/core/visitor.gd")

const SECONDS_PER_HOUR := 3600.0


## 강화 1번 기본 비용 = engine.cost[단계] (v11 C5 단계별 표). 수입과 상관없는 고정표 (보너스 없음. 시뮬·표용).
## 단계는 0 이상 max_star 미만이어야 한다 (max_star에서는 더 강화할 수 없음).
static func base_enhance_cost(b: Balance, star: int) -> int:
	assert(star >= 0 and star < b.max_star, "강화할 수 없는 단계: %d" % star)
	return b.cost[star]


## 지금 강화 1번 비용 = round(기본 × 할인들의 곱) (모든 단계). 할인: 그 트럭 구간 덤 강화비 할인 (v11 C38),
## 명장이 와 있는 날 (v11 C32: 보너스 셋 다, Visitor.today == master) 강화비 할인 (1 − cost_cut). 할인이 없으면 기본 비용 그대로.
## 화면이 보여 주는 비용 = 실제로 빠지는 돈 (Enhance.block_reason·try_enhance·tries도 이것). v11 C54 보험사 수리비는 퍼질 때만 따로 (repair_cost)
static func enhance_cost(b: Balance, star: int, s: GameState, t: TruckState = null) -> int:
	var cost := base_enhance_cost(b, star)
	var m := 1.0 - Tier.value(b, t, "enhance_cut") if t != null else 1.0   # v11 C38 그 트럭 구간 덤 강화비 할인 (t를 안 넘기면 없음)
	if Visitor.today(s) == "master":
		m *= 1.0 - b.master_bonuses["cost_cut"]
	return cost if m == 1.0 else roundi(cost * m)


## v11 C61 퍼진 뒤 화면 "다시 오르는 데 약 N시간": 트럭 i 가 지금 단계 (퍼져 내려간 단계) 에서 star (퍼지기 전 단계) 까지 다시 올라오는 평균 돈
## (climb_back_cost, 엔진만의 표) ÷ 지금 시간당 내 돈 (Company.hourly_net: 모든 트럭 + 기업 계약, 직원 몫·세금 뗀 뒤). 버는 돈이 0이면 INF, 이미 그 단계 이상이면 0
static func climb_back_hours(b: Balance, s: GameState, i: int, star: int) -> float:
	var cost := climb_back_cost(b, star, s.truck(i).star)
	if cost <= 0.0:
		return 0.0
	var net := Company.hourly_net(b, s)
	return cost / net if net > 0.0 else INF


## v11 C54 퍼진 단계 star까지 broken_drop_to(+15)부터 다시 올라오는 평균 돈 (엔진만의 표: engine.success·destroy·cost, 명장·엔진 보호·할인 없음).
## 한 단계 k → k+1 평균 = (cost[k] + destroy[k] × (+15부터 k까지 다시 오르는 평균)) ÷ success[k] (길에서 또 퍼지면 +15부터 다시. 스페어 값은 안 셈).
## star가 +15 이하면 0. 예 (json 0.65): +18 약 2.38억, +19 10.4억, +20 21.9억, +22 64.9억
## from 을 주면 그 단계부터 (v11 C61: 고급 스페어로 +17 에 떨어진 경우 등)
static func climb_back_cost(b: Balance, star: int, from: int = -1) -> float:
	var total := 0.0
	for k in range(b.broken_drop_to if from < 0 else from, mini(star, b.max_star)):
		total += (b.cost[k] + b.destroy[k] * total) / b.success[k]
	return total


## v11 C54 보험사 수리비: star에서 강화하다 퍼졌을 때 내면 단계 그대로 = round(min(그 단계 기본 강화 비용 × repair_mult, climb_back_cost × repair_cap_share)).
## 퍼질 수 없는 단계(destroy 0)·최고 단계면 0
static func repair_cost(b: Balance, star: int) -> int:
	if star < 0 or star >= b.max_star or b.destroy[star] <= 0.0:
		return 0
	return roundi(minf(b.cost[star] * b.repair_mult, climb_back_cost(b, star) * b.repair_cap_share))


## 트럭 i를 지금 돈으로 몇 번 강화할 수 있나 ("지금 돈이면 N번 시도 가능"). 지금 단계 비용이 계속 같다고 보고 센다.
##   1번 = 강화 비용. 퍼질 수 있는 단계인데 쓸 스페어(보통 + 켜 둔 고급)가 없으면 0 (퍼질 때 쓸 스페어·수리비는 안 셈). 최고 단계면 0
##   v11 C56 스페어가 없어도 보험사 수리 스위치가 켜져 있으면 (Enhance.block_reason과 같이) 수리비를 남겨 두고 floor((돈 − 수리비) ÷ 강화 비용)
static func tries(s: GameState, b: Balance, i: int) -> int:
	var t = s.truck(i)
	if t.star >= b.max_star:
		return 0
	var cost := enhance_cost(b, t.star, s, t)
	if b.destroy[t.star] > 0.0 and s.usable_spares() < 1:
		if Visitor.today(s) != "insurer" or s.repair_day != s.visitor_day:   # = Enhance.repair_on (enhance.gd가 이 파일을 불러서 여기서 못 부름)
			return 0
		return maxi(0, floori(float(s.money - repair_cost(b, t.star)) / cost))
	return floori(float(s.money) / cost)


## 스페어 엔진 가격: 단계와 상관없는 고정 금액 (balance.json engine.spare_price)
static func spare_price(b: Balance) -> int:
	return b.spare_price


## 지금 돈으로 price를 사려면 몇 초 더 벌어야 하나.
## 이미 살 수 있으면 0. 버는 돈이 0이면 INF(영원히 못 모음).
static func seconds_to_afford(price: int, money: int, hourly: float) -> float:
	if money >= price:
		return 0.0
	if hourly <= 0.0:
		return INF
	return (price - money) / hourly * SECONDS_PER_HOUR
