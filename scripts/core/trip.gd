## 한 바퀴 계산: 출력 → 속도 → 한 바퀴 초 → 배송 돈 → 시간당 수입, 트럭 진행, 꺼둔 동안.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙)
## 스페어 드랍·오버부스트·적재량 소수점·팁·배송 종류(대형·VIP) 굴리기는 이 파일에만 둔다.
##
## 한 바퀴: 물류센터에서 N개 싣고(load_seconds × (1 − 상하차)) → 도로를 돌며 N집에 배송(집마다 정차 = stop_seconds × (1 − 상하차)) → 복귀.
## 속도 단위: 출력 1 = 1초에 도로 1칸. 세팅(이동 속도·적재량·기름값 절감·오버부스트)은 Setting.total로 더한다.
## i번째 집(1~N) 배송 완료 시각 = 싣기 + (그 바퀴 달리는 초) × i ÷ (N+1) + i × 정차
## 바퀴를 출발할 때 굴리는 것 (v6-bal):
##   적재량 N: 평균 cargo()의 소수점을 확률로 +1건 (21.6 → 60%로 22건, 40%로 21건). TruckState.lap_cargo에 둠
##   오버부스트: (확률 합, 최대 1)로 걸리면 그 바퀴 내내 운전 속도 overboost_mult배 = 달리는 초 ÷ overboost_mult
##   v11 C49 오버부스트는 구간마다: 한 바퀴 길을 노선 boost_legs개 구간으로 같게 나눠 바퀴 출발 때 구간마다 따로 굴림 (TruckState.boost_legs).
##     걸린 구간만 달리는 초 ÷ 배수, 니트로 운임은 그 구간에서 내린 배송만. 평균 (시간당·꺼 둔 동안·미리 보기) 식은 그대로 (구간마다 같은 확률이라 기대값 같음).
##     TruckState.boost_lap = 지금 구간이 걸렸나 (advance가 맞춤). 구간 번호·자리·결과는 boost_leg·leg_start·leg_boosted (화면 주사위)
## 평균 계산(시간당 수입, 꺼둔 동안)은 소수점 적재량과 오버부스트 확률을 그대로 쓴다.
## 배송마다 굴리는 것: 스페어 드랍, 팁 (v5b. 팁 = 협상이 적용된 단가 × tip_rate, 기름값·정비비 안 뗌)
## 기사 능력치(v5b)는 그 트럭 기사 것 (트럭 0 = 내 기사, v11 C56 보조 트럭 = 그 트럭 기사): 상하차 → 싣는 시간·정차 시간 × (1 − 값) (싣는 시간은 v7-bal), 협상 → 단가 × (1 + 값), 친절 → 팁 확률 + 값,
##   노하우 → 꺼둔 동안 배송에도 경험치 × 값, 정비 지식 → 스페어 드랍 확률 × (1 + 값). 그래서 능력치가 드는 함수는 (b, s, i)를 받는다
## v6b 배송 종류 (모든 트럭, 자기 지금 단계로): 배송마다 VIP 몫(+18부터) → 아니면 대형 몫(+15부터) → 아니면 보통.
##   대형 = 단가 × 3, VIP = × 5 (special.*.pay_mult). 협상·기름값·정비비·팁은 그 단가 기준. 평균 계산은 몫 그대로
## v6b 급송: state.rush_left > 0이면 트럭 0의 배송은 단가 × rush.pay_mult (배송 종류 배수에 곱함). 한 건마다 −1 (벨은 rush.gd)
##   v11 C7 지름길 찾기를 했으면(state.rush_route ≥ 1) 그 배수도 곱함 (minigame.gd)
## v11 C7 짐 싣기 버프: state.load_laps > 0이면 내 트럭이 바퀴를 출발할 때 실을 건수를 cargo × (1 + load_bonus)로 굴리고 load_laps −1.
##   그 바퀴만 집이 늘어남. 평균 계산(시간당 수입·꺼둔 동안)에는 안 넣음 (잠깐 하는 보너스라)
## v6b 주간 배송 목표: 배송마다(꺼둔 동안은 합) Weekly.add_parcels
## v7-bal 노선 (route_id, balance.json routes): 트럭마다 노선 하나. 장 기본 노선 (v11 C9 chapters[장].route: 시골 "town", 주택가 "city", 도시 "downtown",
##   모든 트럭) 또는 장거리. 도시 바퀴는 주택가 노선 옵션(city_fare·연속 배송)을 그대로 씀.
##   단가 × price_mult (협상·팁·대형·VIP·급송은 그 단가 기준), 도로 길이 × road_mult,
##   한 바퀴 싣는 수 = 적재량 × stops_mult (소수는 바퀴마다 확률), 싣는 시간 × stops_mult (집이 는 만큼), 정차는 실은 건수만큼
## v11 C15 장거리 = 의뢰 (long_job.gd): 의뢰 중(state.long_left > 0)인 내 트럭만 다음 바퀴부터 "long" (바퀴 출발 때 lap_route로). 보조 트럭은 늘 주 노선.
##   장거리 바퀴의 시간(도로·건수·서는 곳·정차·돌발)은 routes.long 숫자, 돈·경험치는 주 노선 시간당에 맞춤 (_long_scale: 단가·경험치 × 주 노선 시간당 배송 수
##   ÷ 장거리 시간당 배송 수 → 시간당 = 주 노선 ×1). v11 C50 의뢰 중 내 트럭 돈은 state.long_bonus에 (번 돈 × 배수) 쌓임. 꺼둔 동안은 주 노선으로 (v11 C13: 장거리 옵션 3개는 지움)
## v9b 서는 곳 (stops): 한 곳에서 노선 boxes_per_stop개(장거리 5)를 내림 → 서는 곳 = ceil(실은 건수 ÷ 그것), 한 곳 정차 × stop_time_mult(장거리 2).
##   마지막 곳은 남은 것만. 한 바퀴 = 싣기 + 달리기 + 서는 곳 × 정차. 곳 j(1~m) 도착 = 싣기 + 달리기 × j/(m+1) + (j−1) × 정차, 그 곳 상자는
##   정차가 끝날 때(+ 정차) 한꺼번에 배송. 건수로 세는 것(돈·경험치·주간·급송·스페어·퀘스트)은 상자 1개 = 1건. 동네·시내는 1개·1배라 예전과 같음
## v11 C14 상하차: 능력치 상하차 + 큐브 상하차 속도 합(사이드 스텝 줄 + 잡옵 방향제)을 더함 (unload_cut). 합이 trip.unload_zero_at(80%) 이상이면
##   싣기·정차 0초 (unload_zero), 아래면 × (1 − 합). 큐브는 모든 트럭, 능력치는 그 트럭 기사 (v11 C56). 물류센터 "분류 속도"는 따로 곱함
## v11 C44 엔진 출력이 한 바퀴 전체에: 싣기·정차 초 × (base_power ÷ 그 단계 출력)^trip.power_on_unload (_power_cut, json 1 = 반비례, 0 = 옛 규칙).
##   상하차 줄임은 그 위에 따로 곱함. 이동 속도 %·오버부스트는 지금처럼 달리기만
## v8a 물류센터 업그레이드 (upgrade.gd, 모든 트럭, 대리점 뒤에도): 단가 × (1 + 배송 구역), 싣는 시간 × (1 − 분류 속도),
##   기본 적재량 + 기본 적재함 (적재량 %·노선 stops_mult는 그 위에). 레벨 0이거나 묶음이 없으면 그대로
## v9c 노선 옵션: 단가 × (1 + 그 노선 운임 줄 합 + 전체 운임: 주택가 city_fare, 도시 downtown_fare (v11 C13), 동네·장거리 0).
## v11 C51 묶음 배송 (bundle, 모든 노선): 집마다 한 번 (그 집 첫 상자 때) bundle_chance로 굴려 터지면 그 집 배송 돈 × setting.bundle_mult (그 집 상자 전부·팁도).
##   연쇄 묶음 (bundle_chain, 특수): 바로 앞 집이 묶음이었으면 이번 집은 bundle_again_chance = 1 − (1 − 묶음)(1 − 연쇄)로 굴림. 이어진 수는 TruckState.bundle_run
##   (바퀴를 넘어 다음 바퀴 첫 집으로도 이어짐. 저장 안 함). 정차 수·시간·건수·경험치는 그대로. 평균은 묶음인 집 몫 bundle_share로 (_hourly).
##   옛 연속 배송(chain: 옆집 건너뛰기)·연쇄 배송(chain_again)은 지움
## v9c 돌발 상황 (routes.<노선>.incidents, 장거리): 바퀴 출발 때 하나씩 따로 굴림 (v11 C13 휴게소 패스는 지움).
##   걸리면 그 바퀴가 그 초만큼 길어짐 (TruckState.lap_delay, 복귀 길 한가운데에서 섬. 속도·오버부스트·상하차와 상관없음). 돈은 그대로.
##   평균 계산은 평균 늦어지는 초 (확률 × 초의 합)
## v9c 노선 스위치는 v11 C15에서 계산에서 뺌 (함수는 화면이 지울 때까지 남김)
## v7a 회사: 번 돈(배송 1건 돈·팁)마다 직원 몫(보조 트럭만, × staff_share)·세금(× 세율)을 반올림해 떼고 나머지가 내 돈 (_split).
##   오늘 집계(state.today_*)에 번 돈·직원 몫·세금을 더함. 배송 경험치는 그 트럭 기사에게 (대리점이면 시내 경험치. v11 C56 보조 트럭 = 그 트럭 기사)
## v11 C13 큐브 새 옵션: 전체 운임 fare_all = 단가에 (노선 운임과 더해서), 팁 확률 tip_chance = 팁 확률에 더함 (모든 트럭),
##   특수 잭팟 jackpot = 배송마다 그 확률로 단가 × jackpot_mult ("jackpot": true), 니트로 nitro_fare = 오버부스트 바퀴의 배송 단가 × (1 + 값),
##   풀부스트 full_boost = 오버부스트 배수 + 값, (연쇄 배송 chain_again은 v11 C51에서 연쇄 묶음 bundle_chain으로 바뀜).
##   평균 계산(시간당·꺼둔 동안)은 각각의 기대값 (_hourly)
## v11 C4 주유소: 켜 둔 동안 배송 1건은 기름값을 안 뺀 돈(예전 내 돈 + 그 건의 기름값 _fuel)이 들어오고, 그 기름값은 state.fuel_due(모든 트럭 합)에 쌓임.
##   내 트럭이 fuel_every_laps 바퀴를 끝낼 때마다(바퀴 끝, 짐 싣기 전) fuel_due를 돈에서 냄 (_fuel_stop). 모자라면 있는 만큼, 나머지는 외상(state.fuel_debt).
##   외상이 있으면 들어오는 배달 돈(배송·팁·꺼둔 동안)은 외상부터 갚음 (_take_in). 그래서 늘 (돈 − fuel_due) = 예전 식의 돈 → 총액 같음.
##   직원 몫·세금·번 돈·오늘 집계·시간당 수입·꺼둔 동안 수익은 예전 그대로 (기름값을 뺀 순수익 기준)
extends RefCounted

const Company = preload("res://scripts/core/company.gd")
const Contract = preload("res://scripts/core/contract.gd")

const Ability = preload("res://scripts/core/ability.gd")
const Weekly = preload("res://scripts/core/weekly.gd")

const Balance = preload("res://scripts/core/balance.gd")
const Box = preload("res://scripts/core/box.gd")   # trip ↔ box 고리 (trip ↔ company처럼)
const LongJob = preload("res://scripts/core/long_job.gd")   # v11 C59 trip ↔ long_job 고리 (위와 같음)
const Depot = preload("res://scripts/core/depot.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Gear = preload("res://scripts/core/gear.gd")   # v11 C65 부품 합성 깡스탯 (trip ↔ gear ↔ company 고리)
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Tier = preload("res://scripts/core/tier.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Upgrade = preload("res://scripts/core/upgrade.gd")
const Visitor = preload("res://scripts/core/visitor.gd")


## 엔진 출력 = base_power + power_gain[0] + … + power_gain[단계-1]
static func power(b: Balance, star: int) -> int:
	assert(star >= 0 and star <= b.max_star, "없는 단계: %d" % star)
	var p := b.base_power
	for s in star:
		p += b.power_gain[s]
	return p


## 속도 = 출력 × (1 + 이동 속도 % 합)
static func speed(b: Balance, t: TruckState) -> float:
	return _speed_at(b, t, t.star)


## 트럭 i의 진짜 속도 배수 (v10b 화면 "×12.4") = 지금 바퀴 속도 ÷ 처음 속도(+0, 큐브 없음) × (오버부스트 바퀴면 boost_mult).
## 능력치는 이동 속도에 안 닿음 (상하차는 싣기·정차 시간만)
static func speed_mult(b: Balance, s: GameState, i: int) -> float:
	var t := s.truck(i)
	return speed_mult_at(b, s, i, t.star) * (boost_mult(b, t) if t.boost_lap else 1.0)


## 트럭 t의 오버부스트 바퀴 운전 속도 배수 = overboost_mult + 풀부스트 줄 합 (v11 C13: 2배 → 3배)
static func boost_mult(b: Balance, t: TruckState) -> float:
	return b.overboost_mult + Setting.total(b, t, "full_boost")


## 트럭 t의 바퀴마다 오버부스트 확률 = min(큐브 오버부스트 줄 합 + 구간 덤 overboost (v11 C38), 1)
static func overboost_chance(b: Balance, t: TruckState) -> float:
	return minf(Setting.total(b, t, "overboost") + Tier.value(b, t, "overboost"), 1.0)


## 트럭 i가 단계 star일 때의 평소 속도 배수 (speed_mult에서 오버부스트를 뺀 것. v11 C6 정비소 "속도 ×1.90 → ×2.00")
static func speed_mult_at(b: Balance, s: GameState, i: int, star: int) -> float:
	return _speed_at(b, s.truck(i), star) / power(b, 0)


## 트럭 i의 이번 바퀴 노선 "town" / "city" / "downtown" / "long" (계산·화면 모두 이것). 장거리 바퀴가 아니면 지금 장의 노선
## (v11 C9 chapters[장].route: 1장 "town", 2장 주택가 "city", 3장 도시 "downtown". 창업·도시 진출하면 그 바퀴부터).
## b를 안 넘기면 옛 화면 호환: 개인 기사 "town", 그 뒤는 "city" (U20에서 b를 넘김)
static func route_id(s: GameState, i: int, b: Balance = null) -> String:
	if s.truck(i).lap_route == "long":
		return "long"
	if b == null:
		return "city" if s.company_stage >= GameState.AGENCY else "town"
	return b.chapters[s.company_stage]["route"]


## 트럭 i가 장거리를 갈 수 있나: 그 트럭 지금 단계 ≥ routes.long.unlock_star (v11 C34b: 시골에서도. 전에는 대리점부터)
static func can_long(b: Balance, s: GameState, i: int) -> bool:
	return s.truck(i).star >= b.routes["long"].get("unlock_star", 0)


## 트럭 i의 이번 바퀴 남은 초 ("장거리 배송 중 · 남은 시간"). 0 이상
static func lap_seconds_left(b: Balance, s: GameState, i: int) -> float:
	return maxf(0.0, lap_seconds(b, s, i) - s.truck(i).lap_clock)


## 트럭 i의 평균 한 바퀴 싣는 수 = (기본 적재량 + 기본 적재함 업그레이드 + 구간 덤 + 부품 등급 적재함 (v11 C65)) × (1 + 적재량 % 합) × 노선 stops_mult. 소수점 그대로 (예: 21.6, 시내 32.4).
## bonus = 짐 싣기 버프 (_roll_cargo만 넘김, v11 C7)
## 실제로 싣는 건수(= 그 바퀴 집 수)는 lap_cargo
static func cargo(b: Balance, s: GameState, i: int, bonus := 0.0) -> float:
	var c: float = (b.base_cargo + Upgrade.value(b, s, "box") + Tier.value(b, s.truck(i), "cargo") + Gear.value(b, s, "cargo")) * (1.0 + Setting.total(b, s.truck(i), "cargo")) * _route(b, s, i)["stops_mult"] * (1.0 + bonus)
	# 20 × 1.4처럼 딱 떨어져야 할 곱이 27.999…로 나와 정수가 아니게 되지 않게 (실수 찌꺼기만 막음)
	return float(roundi(c)) if absf(c - roundi(c)) < 1e-9 else c


## 트럭 i가 지금 바퀴에 실은 건수 = 이번 바퀴 집 수 (TruckState.lap_cargo). 아직 안 굴렸으면(새 트럭·옛 저장, 첫 advance 전) ceil(평균)
static func lap_cargo(b: Balance, s: GameState, i: int) -> int:
	var t := s.truck(i)
	return t.lap_cargo if t.lap_cargo > 0 else ceili(cargo(b, s, i))


## 트럭 i가 이번 바퀴에 서는 곳 수 (v9b, 화면이 집·창고를 그릴 때) = ceil(실은 건수 ÷ 노선 boxes_per_stop). 동네·시내는 실은 건수와 같음.
## 연속 배송(v9c)으로 안 서고 지나가는 곳도 셈 (집 자리 수)
static func stops(b: Balance, s: GameState, i: int) -> int:
	return ceili(lap_cargo(b, s, i) / float(_route(b, s, i)["boxes_per_stop"]))


## 트럭 i의 지금 바퀴 초 (오버부스트가 걸린 바퀴면 짧음, 정차는 실제로 서는 곳만큼, 상하차 능력치 반영, 돌발 상황 초 더함)
static func lap_seconds(b: Balance, s: GameState, i: int) -> float:
	return _lap_end(s.truck(i), _load(b, s, i), stops(b, s, i), _lap_drive(b, s, i), _stop(b, s, i))


## 화면 트럭 자리: 트럭 i가 지금 바퀴의 어디쯤인가 (0 = 물류센터 출발 → 1 = 복귀). 싣는 동안은 0, 그 뒤 바퀴 끝까지 고르게.
## 싣는 시간은 _load (상하차·노선 반영). 이번 바퀴 집 수는 lap_cargo
static func lap_progress(b: Balance, s: GameState, i: int) -> float:
	var load_s := _load(b, s, i)
	return clampf((s.truck(i).lap_clock - load_s) / maxf(lap_seconds(b, s, i) - load_s, 0.001), 0.0, 1.0)


## 화면 트럭 자리를 집 기준으로: 지난 집 수 + 다음 집까지 달린 몫 (0 ~ n+1, n = stops: 동네·시내는 lap_cargo, 장거리는 서는 곳). 싣는 동안 0,
## 집 앞에 서 있는 동안 그 집 번호(정수), 마지막 집 뒤 복귀 구간은 n ~ n+1. 시간은 _drive와 같은 식:
## 구간 하나 = 달리기/(n+1) 달리고 그 집에서 정차. 연속 배송(v9c)으로 건너뛰는 집은 안 서고 지나감.
## 돌발 상황(v9c)이 걸린 바퀴는 복귀 길 한가운데(n + 0.5)에 lap_delay초 동안 서 있음
static func lap_stop_progress(b: Balance, s: GameState, i: int) -> float:
	return _where(b, s, i)[1]


## 트럭 i가 지금 "load"(싣는 중) / "drive" / "stop"(집·창고 앞) / "incident"(돌발 상황으로 섬, v10b).
## lap_stop_progress와 같은 시간 식. 돌발 종류는 바퀴 출발 때의 incident 이벤트 kind
static func phase(b: Balance, s: GameState, i: int) -> String:
	return _where(b, s, i)[0]


## [phase, lap_stop_progress] 를 한 번에 (두 함수가 같은 시간 식을 쓰게)
static func _where(b: Balance, s: GameState, i: int) -> Array:
	var t := s.truck(i)
	var n := stops(b, s, i)
	var plain := _drive_at(b, s, i, t.star, false)
	var legs := leg_count(b, s, i)
	var bm := boost_mult(b, t)
	var stop := _stop(b, s, i)
	var tau := t.lap_clock - _load(b, s, i)   # 달린 초 (선 초는 빼 감)
	if tau < 0.0:
		return ["load", 0.0]
	for h in range(1, n + 1):
		var at := _drive_to(t, float(h) / (n + 1), plain, legs, bm)
		if tau < at:
			return ["drive", _road_at(t, tau, plain, legs, bm) * (n + 1)]
		if tau < at + stop:
			return ["stop", float(h)]
		tau -= stop
	var into := tau - _drive_to(t, (n + 0.5) / (n + 1), plain, legs, bm)   # 복귀 길 한가운데 뒤로 지난 초
	if into > 0.0:
		if into < t.lap_delay:
			return ["incident", n + 0.5]
		tau -= t.lap_delay
	return ["drive", minf(_road_at(t, tau, plain, legs, bm) * (n + 1), n + 1.0)]


## v11 C49 트럭 i 노선의 오버부스트 구간 수 (routes.<노선>.boost_legs, 없으면 1 = 바퀴마다 한 번)
static func leg_count(b: Balance, s: GameState, i: int) -> int:
	return _route(b, s, i)["boost_legs"]


## v11 C49 지금 구간 번호 (0 ~ leg_count − 1, 싣는 동안 0) = 달린 길 몫 × 구간 수 (lap_stop_progress 기준)
static func boost_leg(b: Balance, s: GameState, i: int) -> int:
	var legs := leg_count(b, s, i)
	return clampi(floori(lap_stop_progress(b, s, i) * legs / (stops(b, s, i) + 1)), 0, legs - 1)   # 곱하기 먼저 (경계 집 14 × 3 ÷ 21 = 2 딱)


## v11 C49 구간 j가 시작하는 자리 (lap_stop_progress 단위 0 ~ 서는 곳 + 1) = j ÷ 구간 수 × (서는 곳 + 1). 화면 주사위 자리
static func leg_start(b: Balance, s: GameState, i: int, j: int) -> float:
	return float(j * (stops(b, s, i) + 1)) / leg_count(b, s, i)


## v11 C49 이번 바퀴 구간 j에 오버부스트가 걸렸나
static func leg_boosted(s: GameState, i: int, j: int) -> bool:
	return _boosted(s.truck(i), j)


static func _boosted(t: TruckState, j: int) -> bool:
	return j >= 0 and j < t.boost_legs.size() and t.boost_legs[j] == 1


## 트럭 i의 평균 한 바퀴 초 = 안 걸린 바퀴 × (1 − p) + 걸린 바퀴 × p,  p = min(오버부스트 합, 1)
static func avg_lap_seconds(b: Balance, s: GameState, i: int) -> float:
	return _avg_lap_at(b, s, i, s.truck(i).star)


## 트럭 i의 보통 배송 1건 돈 = 단가 − round(단가 × fuel_rate × (1 − f)) − round(단가 × maint_rate × (1 − m))
##   단가 = round(unit_price × 노선 price_mult × (1 + 협상)) (협상은 트럭 0만). f = min(기름값 절감 합, fuel_cut_cap), m = min(정비비 감소 합, maint_cut_cap)
##   (각자 따로 자름, v7-bal). 팁은 따로 (tip_pay). 대형·VIP·급송은 _pay(배수)
static func parcel_pay(b: Balance, s: GameState, i: int) -> int:
	return _pay(b, s, i, 1.0)


## 트럭 i의 팁 확률 (배송 1건마다) = min(1, tip_base_chance + 친절 + 큐브 팁 확률 줄 합). 친절은 트럭 0만, 큐브는 그 트럭 (v11 C13)
static func tip_chance(b: Balance, s: GameState, i: int) -> float:
	return minf(1.0, b.tip_base_chance + _ability(b, s, i, "kind") + Setting.total(b, s.truck(i), "tip_chance"))


## 트럭 i의 보통 배송 팁 1번 = round(협상이 적용된 단가 × tip_rate). 기름값·정비비 안 뗌. 대형·VIP·급송은 그 단가 기준 (_tip)
static func tip_pay(b: Balance, s: GameState, i: int) -> int:
	return _tip(b, s, i, 1.0)


## 트럭 i의 스페어 드랍 확률 (배송 1건마다, 꺼둔 동안도 같음) = spare_drop_chance × (1 + 정비 지식). 정비 지식은 트럭 0만
static func spare_chance(b: Balance, s: GameState, i: int) -> float:
	return b.spare_drop_chance * (1.0 + _ability(b, s, i, "mech"))


## 트럭 i의 지금 바퀴 수입 = 실은 건수 × 배송 1건 돈 (팁 뺌)
static func lap_income(b: Balance, s: GameState, i: int) -> int:
	return lap_cargo(b, s, i) * parcel_pay(b, s, i)


## 트럭 i의 시간당 수입 = 평균 적재량 × 배송 1건 평균 돈 × 3600 ÷ 평균 한 바퀴 초 (소수. 화면에는 버림)
##   배송 1건 평균 돈 = 종류(보통·대형·VIP) 몫마다 (그 종류 1건 돈 + 팁 확률 × 그 종류 팁)의 합. 급송은 안 들어감 (잠깐이라)
##   번 돈 기준 (직원 몫·세금 떼기 전. 순위·강화 칸 표시용). 떼고 난 내 돈은 hourly_net
static func hourly_income(b: Balance, s: GameState, i: int) -> float:
	return _hourly(b, s, i, s.truck(i).star, false)


## 단계만 star로 바꿨을 때의 시간당 수입 ("성공하면 시간당": +15·+18이면 대형·VIP 몫도 그 단계로, v11 C43 그 단계까지의 구간 덤도). 세팅·능력치는 그대로
static func hourly_income_at(b: Balance, s: GameState, i: int, star: int) -> float:
	return _at_star(s, i, star, func(): return _hourly(b, s, i, star, false))


## 트럭 i의 시간당 내 돈 (hourly_income과 같은 식, 배송 1건 돈·팁마다 직원 몫·세금을 뗀 뒤)
static func hourly_net(b: Balance, s: GameState, i: int) -> float:
	return _hourly(b, s, i, s.truck(i).star, true)


## 단계만 star로 바꿨을 때의 시간당 내 돈 (hourly_net과 같은 식, 구간 덤도 그 단계까지. v11 C6 Enhance.preview)
static func hourly_net_at(b: Balance, s: GameState, i: int, star: int) -> float:
	return _at_star(s, i, star, func(): return _hourly(b, s, i, star, true))


## v11 C43 트럭 i가 단계 star에 닿았다고 치고 f를 부른 뒤 되돌림: 구간 덤(Tier, 닿은 최고 단계 기준)이 그 단계까지 붙음 (강화 성공 때 Tier.note처럼).
## 더 낮은 단계면 닿은 구간은 그대로 (퍼져 내려가도 남는 것과 같음). 상태는 안 바뀜
static func _at_star(s: GameState, i: int, star: int, f: Callable) -> Variant:
	var t := s.truck(i)
	var keep := t.top_star
	t.top_star = maxi(keep, star)
	var v = f.call()
	t.top_star = keep
	return v


## 트럭 i를 dt초 진행. 그사이 끝난 배송마다 돈을 더하고 이벤트를 돌려준다 (dt가 길면 여러 바퀴).
##   { "type": "parcel", "pay": int, "gross": int, "house": int(0~서는 곳−1. 장거리는 한 곳에 상자 5개 = 같은 house로 5번), "kind": "normal"/"large"/"vip", "rush": bool }
##     v11 C51 묶음 배송이 터진 집의 배송은 "bundle": n 이 더 붙음 (n = TruckState.bundle_run: 1 = 처음 터짐, 2~ = 연쇄 묶음으로 n번째 이어짐.
##     그 집 상자가 여럿이면 다 같은 n). pay·gross·fuel·banked·팁은 이미 × bundle_mult. 묶음이 아니면 칸 없음
##   { "type": "spare" } (바로 앞 배송에서 나옴)
##   { "type": "tip", "pay": int, "gross": int } (바로 앞 배송에서 나옴. 돈은 이미 더해짐. 순서: parcel → spare(있으면) → tip(있으면))
##   pay = 들어온 금액 (직원 몫·세금 뗀 뒤. 배송은 기름값을 안 뺀 금액, v11 C4), gross = 번 돈 (예전과 같음: 기름값·정비비 뺀 단가)
##   배송의 "fuel" = 그 건 기름값 (fuel_due에 쌓인 것. pay − fuel = 예전 식 내 돈)
##   외상이 있어 그 돈에서 먼저 갚았으면 "repaid": 갚은 금액 이 더 붙음 (돈에 더해진 것 = pay − repaid)
##   { "type": "fuel", "kind": "fuel", "paid": int, "left": int } (v11 C4: 내 트럭 i = 0의 fuel_every_laps번째 바퀴 끝, 짐 싣기 전.
##     paid = 돈에서 낸 기름값, left = 남은 외상 (= 그 뒤 fuel_due). 새 바퀴 이벤트(incident·boost)보다 먼저)
##   { "type": "boost" } (새 바퀴를 출발할 때 오버부스트가 걸림. v11 C49 = 첫 구간이 걸림)
##   { "type": "boost_leg", "leg": int } (v11 C49: 바퀴 중간 구간 leg(1~)에 들어섬 + 그 구간이 걸림. 진행 한 번에 여러 구간을 넘으면 그만큼, 진행 끝에 냄)
##   { "type": "incident", "kind": "flat"/"drowsy", "seconds": float } (v9c: 새 바퀴를 출발할 때 돌발 상황이 걸림. 둘 다면 2개, boost보다 먼저.
##     실제로 서는 때는 그 바퀴 복귀 길 한가운데 = lap_stop_progress가 n + 0.5에 머무는 동안)
## 바퀴 중간에 단계·세팅이 바뀌면 남은 집은 새 속도로 계산한다 (이미 지난 집은 바로 배송). 실은 건수는 다음 바퀴부터.
## 배송마다 parcels_total +1, 기사 경험치. 부를 때마다 끝에 Quest.check 한 번, 트럭 0이면 Company.check_first·check_rank_up 한 번 (알림은 state.take_events)
## v9b: 트럭 0이면 켜 둔 dt초로 Visitor.on_time (놓친 주 명함. 놓친 주가 아니면 난수를 안 씀. 트럭 수만큼 굴리지 않게 트럭 0만)
## 새 바퀴는 _next_lap_route로 출발 (장거리면 long_laps +1). 내 트럭이 처음 장거리를 갈 수 있게 되면(= 의뢰 전화가 올 수 있음, v11 C34b 시골 +10부터)
## 알림 { "type": "long_unlocked" } 한 번 (v11 C15: 보조 트럭은 장거리를 안 감)
## v11 C18 배송마다 Box.tick_parcel (상자·분실물, 내 트럭만. 난수를 씀. 집마다 드롭률 C18b면 서는 집의 첫 배송인지도 넘김)
## v11 C50 의뢰 중(state.long_left > 0) 내 트럭 배송·팁은 돈이 안 들어옴 (내 돈·오늘 집계·세금·기름값 쌓기 없음): 번 돈 × 그 의뢰 배수를 state.long_bonus에 쌓고
##   알림 "pay"·"fuel" 0, "banked" = 쌓인 금액. 경험치·배송 수·주간·스페어·급송 건수는 그대로. 받는 것·실패는 LongJob
static func advance(state: GameState, b: Balance, i: int, dt: float, rng: RandomNumberGenerator) -> Array:
	var events := []
	if dt > 0.0:
		_drive(state, b, i, dt, rng, events)
		if i == 0:
			Visitor.on_time(state, b, dt, rng)
			Gear.on_time(b, state, dt, rng)   # v11 C65 부품 드랍 (회사 하나의 켜 둔 시계)
	Quest.check(state, b)
	if i == 0 and not state.long_unlocked and can_long(b, state, 0):
		state.long_unlocked = true
		state.add_event({ "type": "long_unlocked" })
	if i == 0:   # 순위는 모든 트럭 시간당 매출을 다시 계산해서, 프레임마다 트럭 수만큼 하지 않게 내 트럭 진행 때만
		Company.check_first(state, b)
		Company.check_rank_up(state, b)   # v11 C35 순위 보상
	return events


static func _drive(state: GameState, b: Balance, i: int, dt: float, rng: RandomNumberGenerator, events: Array) -> void:
	var t := state.truck(i)
	t.lap_clock += dt
	if t.lap_cargo <= 0:
		_start_lap(state, b, i, rng, events)
	var n := t.lap_cargo
	var per_stop: int = _route(b, state, i)["boxes_per_stop"]
	var places := ceili(n / float(per_stop))   # 서는 곳
	var stop := _stop(b, state, i)
	var load_s := _load(b, state, i)
	var drop := spare_chance(b, state, i)
	var tip_p := tip_chance(b, state, i)
	var vip_p: float = b.special["vip"]["share"] if t.star >= b.special["vip"]["unlock_star"] else 0.0
	var large_p: float = b.special["large"]["share"] if t.star >= b.special["large"]["unlock_star"] else 0.0
	var money_of := {}   # 배수 → [1건 번 돈, 그 _split, 팁 번 돈, 그 _split, 1건 기름값] (이번 호출 안에서 같은 배수는 한 번만 계산)
	var xp := _xp_per_parcel(b, state, i)
	var boost_chance := overboost_chance(b, t)
	var jackpot := minf(Setting.total(b, t, "jackpot"), 1.0)
	var nitro := 1.0 + Setting.total(b, t, "nitro_fare")
	var bundle_q := bundle_chance(b, state, i)   # v11 C51 (진행 한 번에 한 번)
	var bundle_r := bundle_again_chance(b, state, i)
	var plain := _drive_at(b, state, i, t.star, false)   # v11 C49 안 걸린 바퀴 달리는 초 (걸린 구간은 _drive_to가 ÷ bm)
	var legs := leg_count(b, state, i)
	var bm := boost_mult(b, t)
	var box_p: Array = Box.parcel_chances(b, state) if i == 0 and state.box_first > 0 else []   # v11 C18 진행 한 번에 한 번
	while true:
		if t.lap_delivered < n:
			var k := floori(t.lap_delivered / float(per_stop)) + 1   # 다음 상자를 내리는 곳 (1~m)
			if t.lap_clock < _house_done(t, k, places, load_s, plain, legs, bm, stop):
				break
			var kind := "normal"   # VIP 몫 → 아니면 대형 몫 (열린 것만 굴림)
			if vip_p > 0.0 and Enhance.random01(rng) < vip_p:
				kind = "vip"
			elif large_p > 0.0 and Enhance.random01(rng) < large_p:
				kind = "large"
			var mult := _kind_mult(b, kind)
			var hit := jackpot > 0.0 and Enhance.random01(rng) < jackpot   # 잭팟 택배 (확률 0이면 난수를 안 씀)
			if hit:
				mult *= b.jackpot_mult
			if t.lap_delivered % per_stop == 0:   # v11 C51 묶음 배송: 집마다 한 번 (그 집 상자 전부 같이). 확률 0이면 난수를 안 씀
				var bp := bundle_r if t.bundle_run > 0 else bundle_q
				t.bundle_run = t.bundle_run + 1 if bp > 0.0 and Enhance.random01(rng) < bp else 0
			if t.bundle_run > 0:
				mult *= b.bundle_mult
			if _boosted(t, mini(floori(float(k * legs) / (places + 1)), legs - 1)):   # v11 C49 그 곳이 걸린 구간 (경계 집은 다음 구간)
				mult *= nitro
			var rush := i == 0 and state.rush_left > 0
			if rush:
				mult *= b.rush_pay_mult * maxf(state.rush_route, 1.0)
				state.rush_left -= 1
			if not money_of.has(mult):
				var pay_g := _pay(b, state, i, mult)
				var tip_g := _tip(b, state, i, mult)
				money_of[mult] = [pay_g, _split(b, state, i, pay_g), tip_g, _split(b, state, i, tip_g), _fuel(b, state, i, mult)]
			var m: Array = money_of[mult]
			var bank := i == 0 and state.long_left > 0.0   # v11 C50 의뢰 중 내 트럭: 돈은 안 들어오고 번 돈 × 배수로 쌓임 (성공하면 LongJob이 한 번에)
			var repaid := 0
			if bank:
				state.long_bonus += roundi(m[0] * state.long_mult)
			else:
				repaid = _earn(state, m[0], m[1], m[4])
			state.parcels_total += 1
			Box.tick_parcel(state, b, i, rng, box_p, t.lap_delivered % per_stop == 0)   # v11 C18 택배 보관함 (내 트럭 배송만, C18b 서는 집마다)
			Driver.add_xp(state, b, xp, i)   # v11 C56 그 트럭 기사 (보조 트럭 = 그 트럭 기사)
			var e := { "type": "parcel", "pay": 0 if bank else m[1][2] + m[4], "fuel": 0 if bank else m[4], "gross": m[0], "house": k - 1, "kind": kind, "rush": rush }
			if repaid > 0:
				e["repaid"] = repaid
			if bank:
				e["banked"] = roundi(m[0] * state.long_mult)
			if t.bundle_run > 0:
				e["bundle"] = t.bundle_run
			if hit:
				e["jackpot"] = true
			events.append(e)
			t.lap_delivered += 1
			Weekly.add_parcels(state, b, 1)
			if Enhance.random01(rng) < drop:
				state.spares += 1
				events.append({ "type": "spare" })
			if tip_p > 0.0 and Enhance.random01(rng) < tip_p:
				var tip_repaid := 0
				if bank:
					state.long_bonus += roundi(m[2] * state.long_mult)
				else:
					tip_repaid = _earn(state, m[2], m[3])
				Stats.add(state, "tips", 1)
				var te := { "type": "tip", "pay": 0 if bank else m[3][2], "gross": m[2] }
				if tip_repaid > 0:
					te["repaid"] = tip_repaid
				if bank:
					te["banked"] = roundi(m[2] * state.long_mult)
				events.append(te)
		elif t.lap_clock >= _lap_end(t, load_s, places, _drive_to(t, 1.0, plain, legs, bm), stop):
			t.lap_clock -= _lap_end(t, load_s, places, _drive_to(t, 1.0, plain, legs, bm), stop)
			t.lap_delivered = 0
			if i == 0:
				_fuel_stop(state, b, events)
			_start_lap(state, b, i, rng, events)
			n = t.lap_cargo
			per_stop = _route(b, state, i)["boxes_per_stop"]
			places = ceili(n / float(per_stop))
			stop = _stop(b, state, i)
			legs = leg_count(b, state, i)   # 노선이 바뀌었을 수 있음
			t.boost_legs = _roll_legs(boost_chance, legs, rng)   # v11 C49 구간마다 (구간 1개면 예전 바퀴마다와 같은 난수)
			t.leg_now = 0
			t.boost_lap = _boosted(t, 0)
			if t.boost_lap:
				events.append({ "type": "boost" })
			plain = _drive_at(b, state, i, t.star, false)
			load_s = _load(b, state, i)   # 노선이 바뀌었을 수 있음 (싣는 시간·단가·경험치)
			xp = _xp_per_parcel(b, state, i)
			money_of = {}
		else:
			break
	var j := boost_leg(b, state, i)   # v11 C49 구간을 넘었으면 그 구간 오버부스트 알림, 지금 구간 불꽃
	if t.leg_now >= 0:
		for k in range(t.leg_now + 1, j + 1):
			if _boosted(t, k):
				events.append({ "type": "boost_leg", "leg": k })
	t.leg_now = j
	t.boost_lap = _boosted(t, j)


## 꺼둔 동안을 상태에 반영(모든 트럭 + 기업 계약)하고 돌려준다:
##   { "money": int, "staff": int, "tax": int, "parcels": int, "spares": int, "hours": float, "xp": int, "full": bool, "ignored": bool,
##     "contract": int, "debt_paid": int }
##   꺼둔 초 < offline.ignore_under_seconds(3분)면 아무것도 안 함: ignored = true, 나머지 0 (시계가 거꾸로 간 음수도)
##   v11 C4: 기름값은 예전처럼 뺀 순수익 (fuel_due 안 쌓임). 외상(fuel_debt)이 있으면 트럭 돈에서 먼저 갚음 = debt_paid
##   (money는 예전과 같은 번 내 돈. 실제로 돈에 더해진 것 = money − debt_paid)
##   시간 = min(꺼둔 초 ÷ 3600, 창고 시간). full = 창고 시간에 닿음
##   번 돈 = 트럭마다 floor(시간당 수입 × 시간 × 야간팀 비율) (시간당 수입은 오버부스트·팁·대형·VIP 평균, 능력치 포함. 급송 없음)
##   → 트럭마다 직원 몫·세금을 켜 둔 때와 같은 비율로 떼고(_split) 합. money = 내 돈 합, staff·tax = 뗀 합. 오늘 집계에도 더함
##   배송 = 트럭마다 floor(평균 적재량 × 3600 ÷ 평균 한 바퀴 초 × 시간 × 야간팀 비율)의 합 → parcels_total에도 더함
##   스페어 = 트럭마다 배송 × 그 트럭 드랍 확률(spare_chance)을 spare_drop_carry에 더하고 정수 부분만큼 (나머지는 다음에 이어짐)
##   경험치 = floor(트럭 0 배송 × 배송 1건 경험치(노선 경험치) × 노하우) → Driver.add_xp (만렙이면 평판으로). 노하우 0이면 0. "xp" = 내 기사 몫
##     v11 C56 보조 트럭도 트럭마다 floor(그 트럭 배송 × 배송 1건 경험치 × 그 트럭 기사 노하우) → 그 기사 (만렙이면 버림)
##   기업 계약 (v7b) = floor(Contract.hourly × 시간 × 야간팀 비율) = "contract" (번 돈). 세금을 떼고 money에, 뗀 세금은 tax에 (Contract.offline)
##   주간 배송 목표에 배송 합을 더함 (Weekly.add_parcels. 주가 바뀐 뒤 켰으면 Master.tick을 먼저 불러 새 주에)
##   노선은 트럭마다 지금 장의 주 노선 (v11 C15: 장거리 의뢰는 꺼 둔 동안 안 흐름. 이번 바퀴가 장거리여도)
##   v11 C59 맨 앞에서 LongJob.resume: 진행 중 의뢰가 있고 꺼져 있던 초가 0 ~ 유예 (1시간) 면 이어 감 + 내 트럭 (트럭 0) 몫은 0 (보조 트럭·계약은 그대로),
##     넘거나 음수면 의뢰 실패 ("quit") 뒤 지금처럼 모든 트럭
## 트럭의 바퀴 진행(lap_clock·이번 바퀴 노선)은 그대로 둔다.
static func apply_offline(state: GameState, b: Balance, seconds_away: float) -> Dictionary:
	var paused := LongJob.resume(state, b, seconds_away)   # v11 C59 멈춘 의뢰: 1시간 안이면 이어 감 (내 트럭 꺼 둔 수입 없음), 넘거나 시계가 거꾸로면 실패
	if seconds_away < b.offline_ignore_under_seconds:
		return { "money": 0, "staff": 0, "tax": 0, "parcels": 0, "spares": 0, "hours": 0.0, "xp": 0, "full": false, "ignored": true,
				"contract": 0, "debt_paid": 0 }
	var cap := Depot.cap_hours(b, state)
	var rate := Depot.rate(b, state)
	var hours := minf(seconds_away / Economy.SECONDS_PER_HOUR, cap)
	var money := 0
	var staff := 0
	var tax := 0
	var parcels := 0
	var xp := 0
	var debt_paid := 0
	for i in state.trucks.size():
		if i == 0 and paused:   # 멈춘 의뢰 중 내 트럭: 꺼 둔 동안 배송·돈·스페어·경험치 없음
			continue
		var v: Array = _as_route(state, i, "", func(): return [hourly_income(b, state, i),
				cargo(b, state, i) * Economy.SECONDS_PER_HOUR / avg_lap_seconds(b, state, i), _xp_per_parcel(b, state, i)])
		var gross := floori(v[0] * hours * rate)
		var parts := _split(b, state, i, gross)
		debt_paid += _earn(state, gross, parts)
		staff += parts[0]
		tax += parts[1]
		money += parts[2]
		var n := floori(v[1] * hours * rate)
		parcels += n
		state.spare_drop_carry += n * spare_chance(b, state, i)
		# 1e-9: 1080 × 10 × 0.175처럼 딱 떨어져야 할 곱이 1889.999…로 1 모자라지 않게 (실수 찌꺼기만 막음)
		var got := floori(n * v[2] * Ability.value(b, state, "knowhow", i) + 1e-9)
		if i == 0:
			xp = got
		else:
			Driver.add_xp(state, b, got, i)   # v11 C56 보조 트럭 기사 (그 기사 노하우)
	var con := Contract.offline(b, state, hours, rate)
	tax += con[1]
	money += con[0] - con[1]
	var spares := floori(state.spare_drop_carry)
	state.spare_drop_carry -= spares
	state.spares += spares
	state.parcels_total += parcels
	Driver.add_xp(state, b, xp)
	Weekly.add_parcels(state, b, parcels)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return { "money": money, "staff": staff, "tax": tax, "parcels": parcels, "spares": spares, "hours": hours, "xp": xp,
			"full": hours >= cap, "ignored": false, "contract": con[0], "debt_paid": debt_paid,
			"gear": Gear.apply_offline(b, state, hours * rate, rng) }   # v11 C65 꺼 둔 동안 부품 { count, parts, money }


## 속도 = 출력 × (1 + 이동 속도 %). %끼리 더함
static func _speed_at(b: Balance, t: TruckState, star: int) -> float:
	return power(b, star) * (1.0 + Setting.total(b, t, "speed"))


## 트럭 i의 달리는 초 = 도로(× 노선 road_mult) ÷ 속도. 오버부스트가 걸린 바퀴는 ÷ boost_mult (바퀴 내내 운전 속도 boost_mult배)
static func _drive_at(b: Balance, s: GameState, i: int, star: int, boosted: bool) -> float:
	var drive: float = b.road_length * _route(b, s, i)["road_mult"] / _speed_at(b, s.truck(i), star) * (1.0 - Gear.value(b, s, "drive"))   # v11 C65 터보 부품 등급
	return drive / boost_mult(b, s.truck(i)) if boosted else drive


## v11 C49 이번 바퀴 길 몫 x(0~1)까지 달리는 초: 길을 구간 legs개로 같게 나눠 걸린 구간(boost_legs)만 ÷ bm. plain = 안 걸린 바퀴 달리는 초
static func _drive_to(t: TruckState, x: float, plain: float, legs: int, bm: float) -> float:
	var sum := 0.0
	for j in legs:
		var part := clampf(x * legs - j, 0.0, 1.0)
		if part <= 0.0:
			break
		sum += part * plain / legs / (bm if _boosted(t, j) else 1.0)
	return sum


## _drive_to의 거꾸로: 달린 초 d → 길 몫 (0~1)
static func _road_at(t: TruckState, d: float, plain: float, legs: int, bm: float) -> float:
	for j in legs:
		var leg := plain / legs / (bm if _boosted(t, j) else 1.0)
		if d < leg:
			return (j + d / leg) / legs
		d -= leg
	return 1.0


## v11 C49 트럭 i 이번 바퀴 달리는 초 (걸린 구간만 빠름)
static func _lap_drive(b: Balance, s: GameState, i: int) -> float:
	var t := s.truck(i)
	return _drive_to(t, 1.0, _drive_at(b, s, i, t.star, false), leg_count(b, s, i), boost_mult(b, t))


## v11 C49 구간마다 오버부스트 굴림 (확률 0이면 난수를 안 씀 → 빈 배열)
static func _roll_legs(p: float, legs: int, rng: RandomNumberGenerator) -> PackedByteArray:
	var out := PackedByteArray()
	if p <= 0.0:
		return out
	out.resize(legs)
	for j in legs:
		out[j] = 1 if Enhance.random01(rng) < p else 0
	return out


## 한 바퀴 초 = 싣기 + 달리기 + n곳 × 정차 (n은 서는 곳, 평균 계산에서는 _avg_stops. 싣기는 _load, 정차는 _stop)
static func _lap_from_drive(load_s: float, n: float, drive: float, stop: float) -> float:
	return load_s + drive + n * stop


## 이번 바퀴가 끝나는 바퀴 시계 초 (v9c): 돌발 상황 초를 더함. places = 서는 곳 수
static func _lap_end(t: TruckState, load_s: float, places: int, drive: float, stop: float) -> float:
	return _lap_from_drive(load_s, places, drive, stop) + t.lap_delay


## 이번 바퀴 곳 k(1~places)의 배송이 끝나는 바퀴 시계 초 = 싣기 + 길 몫 k/(places+1)까지 달리는 초 (v11 C49 걸린 구간만 빠름) + k × 정차
static func _house_done(t: TruckState, k: int, places: int, load_s: float, plain: float, legs: int, bm: float, stop: float) -> float:
	return load_s + _drive_to(t, float(k) / (places + 1), plain, legs, bm) + k * stop


## 트럭 i가 물류센터에서 싣는 초 = load_seconds × 노선 stops_mult × 상하차 남는 몫 × (1 − 분류 속도) × 출력 몫 (v11 C44).
## star = 미리 보기 단계 (−1이면 그 트럭 지금 단계)
static func _load(b: Balance, s: GameState, i: int, star := -1) -> float:
	return b.load_seconds * _route(b, s, i)["stops_mult"] * unload_left(b, s, i) * (1.0 - Upgrade.value(b, s, "sort")) * _power_cut(b, s, i, star)


## 트럭 i가 한 곳에 서는 초 = stop_seconds × 노선 stop_time_mult (장거리 2배, v9b) × 상하차 남는 몫 × 출력 몫 (v11 C44)
static func _stop(b: Balance, s: GameState, i: int, star := -1) -> float:
	return b.stop_seconds * _route(b, s, i)["stop_time_mult"] * unload_left(b, s, i) * _power_cut(b, s, i, star)


## v11 C44 싣기·정차에 드는 출력 몫 = (base_power ÷ 단계 star 출력)^power_on_unload (+0이면 1, 0이면 옛 규칙 1). star −1 = 지금 단계
static func _power_cut(b: Balance, s: GameState, i: int, star := -1) -> float:
	if b.power_on_unload == 0.0:
		return 1.0
	return pow(float(b.base_power) / power(b, star if star >= 0 else s.truck(i).star), b.power_on_unload)


## v11 C14 트럭 i의 상하차 줄임 합계 0~1 = 능력치 상하차 + 큐브 상하차 속도 합 (사이드 스텝 줄 + 잡옵 방향제, Setting.total)
static func unload_cut(b: Balance, s: GameState, i: int) -> float:
	return clampf(_ability(b, s, i, "unload") + Setting.total(b, s.truck(i), "unload_speed"), 0.0, 1.0)


## v11 C14 트럭 i의 싣기·정차가 0초인가 (줄임 합 ≥ trip.unload_zero_at. 1e-9 = 더하기 실수 찌꺼기, tune_sim과 같음)
static func unload_zero(b: Balance, s: GameState, i: int) -> bool:
	return unload_cut(b, s, i) >= b.unload_zero_at - 1e-9


## 트럭 i의 싣는 시간·정차 시간이 남는 몫 = 0초면 0, 아니면 1 − 줄임 합 (v11 C14 더하기. 예전 v9는 능력치와 큐브를 곱함)
static func unload_left(b: Balance, s: GameState, i: int) -> float:
	return 0.0 if unload_zero(b, s, i) else 1.0 - unload_cut(b, s, i)


## 트럭 i의 배송 단가 = round(unit_price × 노선 price_mult × (1 + 노선 운임 + 전체 운임) × (1 + 협상) × (1 + 배송 구역))
## 노선 운임(v9c) = 옵션 "<노선 id>_fare" 줄 합 (주택가 city_fare, 도시 downtown_fare: v11 C13. 동네는 그런 옵션이 없어 0)
## v11 C15 장거리 바퀴 = round(주 노선 단가 × _long_scale) → 장거리 바퀴 시간당 = 주 노선 시간당 (routes.long.price_mult는 안 씀)
static func _unit(b: Balance, s: GameState, i: int) -> int:
	var t := s.truck(i)
	if t.lap_route == "long":
		return roundi(_as_route(s, i, "", func(): return _unit(b, s, i)) * _long_scale(b, s, i))
	var fare := Setting.total(b, t, route_id(s, i, b) + "_fare") + Setting.total(b, t, "fare_all")
	return roundi(b.unit_price * _route(b, s, i)["price_mult"] * (1.0 + fare) * (1.0 + _ability(b, s, i, "nego")) * (1.0 + Upgrade.value(b, s, "zone"))
			* (1.0 + Tier.value(b, t, "income")) * (1.0 + Gear.value(b, s, "fare")))   # v11 C38 구간 덤 수익, C65 ECU 부품 등급


## v11 C15 장거리 바퀴 단가·경험치 배수 = 주 노선 시간당 배송 수 ÷ 장거리 시간당 배송 수 (둘 다 평균: 적재량 ÷ 평균 한 바퀴 초.
## 장거리 평균 한 바퀴에 돌발 상황 평균 초가 들어가서 돌발로 손해 없음). 상태는 안 바꿈
static func _long_scale(b: Balance, s: GameState, i: int) -> float:
	var per_s := func(): return cargo(b, s, i) / avg_lap_seconds(b, s, i)
	return _as_route(s, i, "", per_s) / _as_route(s, i, "long", per_s)


## 트럭 i의 노선 숫자 { price_mult, road_mult, stops_mult, boxes_per_stop, stop_time_mult, incidents }
static func _route(b: Balance, s: GameState, i: int) -> Dictionary:
	return b.routes[route_id(s, i, b)]


## 단가 × mult(대형·VIP·급송)인 배송 1건 돈. 기름값·정비비는 그 단가의 %
static func _pay(b: Balance, s: GameState, i: int, mult: float) -> int:
	var m := minf(Setting.total(b, s.truck(i), "maint_cut"), b.maint_cut_cap)   # 정비비 감소 (타이어·휠, v7a)
	var u := roundi(_unit(b, s, i) * mult)
	return u - _fuel(b, s, i, mult) - roundi(u * b.maint_rate * (1.0 - m))


## 단가 × mult인 배송 1건의 기름값 = round(그 단가 × fuel_rate × (1 − min(기름값 절감 합, fuel_cut_cap))). _pay가 빼는 값 그대로
static func _fuel(b: Balance, s: GameState, i: int, mult: float) -> int:
	var f := minf(Setting.total(b, s.truck(i), "fuel_cut"), b.fuel_cut_cap)
	return roundi(roundi(_unit(b, s, i) * mult) * b.fuel_rate * (1.0 - f) * (1.0 - Gear.value(b, s, "fuel")))   # v11 C65 타이어 부품 등급 (절감 상한과 따로)


## 트럭 0이 이번 바퀴를 포함해 몇 바퀴 뒤 끝에서 주유하나 (1 = 이번 바퀴 끝, v11 C4. 화면이 주유소 조각을 미리 깔 때)
static func laps_to_fuel(b: Balance, s: GameState) -> int:
	return maxi(1, b.fuel_every_laps - s.fuel_laps)


## 주유 (v11 C4): 트럭 0의 바퀴 끝마다 부름. fuel_every_laps번째면 fuel_due를 돈에서 냄 (돈이 모자라면 있는 만큼, 나머지는 외상).
## 돈은 0 아래로 안 감. 이벤트 { "type": "fuel", "kind": "fuel", "paid", "left" }
static func _fuel_stop(s: GameState, b: Balance, events: Array) -> void:
	s.fuel_laps += 1
	if s.fuel_laps < b.fuel_every_laps:
		return
	s.fuel_laps = 0
	var paid := clampi(s.fuel_due, 0, maxi(s.money, 0))
	s.money -= paid
	s.fuel_due -= paid
	s.fuel_debt = s.fuel_due
	events.append({ "type": "fuel", "kind": "fuel", "paid": paid, "left": s.fuel_debt })


## 들어온 배달 돈 amount를 상태에: 외상(fuel_debt)부터 갚고 나머지를 돈에. 갚은 금액을 돌려줌
static func _take_in(s: GameState, amount: int) -> int:
	var repaid := clampi(s.fuel_debt, 0, maxi(amount, 0))
	s.fuel_debt -= repaid
	s.fuel_due -= repaid
	s.money += amount - repaid
	return repaid


## 단가 × mult인 배송의 팁 = round(그 단가 × tip_rate)
static func _tip(b: Balance, s: GameState, i: int, mult: float) -> int:
	return roundi(roundi(_unit(b, s, i) * mult) * b.tip_rate * (1.0 + Gear.value(b, s, "tip")))   # v11 C65 사이드 스텝 부품 등급


## 그 단계의 배송 종류 몫 { "normal", "large", "vip" } (합 1). VIP 몫 먼저, 아니면 대형 몫 (열린 것만)
static func _kind_shares(b: Balance, star: int) -> Dictionary:
	var vip: float = b.special["vip"]["share"] if star >= b.special["vip"]["unlock_star"] else 0.0
	var large: float = b.special["large"]["share"] if star >= b.special["large"]["unlock_star"] else 0.0
	return { "normal": (1.0 - vip) * (1.0 - large), "large": (1.0 - vip) * large, "vip": vip }


## 배송 종류의 단가 배수 (보통 1)
static func _kind_mult(b: Balance, kind: String) -> float:
	return 1.0 if kind == "normal" else b.special[kind]["pay_mult"]


## 트럭 i가 번 돈 gross → [직원 몫, 세금, 내 돈]. 직원 몫 = round(gross × staff_share) (보조 트럭만), 세금 = round(gross × 세율).
## 내 돈 = 나머지 (소수는 내 돈 쪽에서 버림). 세금은 직원 몫을 뗀 나머지를 넘지 않음 (내 돈이 음수가 안 되게)
static func _split(b: Balance, s: GameState, i: int, gross: int) -> Array:
	var staff := roundi(gross * b.staff_share) if i > 0 else 0
	var tax := mini(roundi(gross * b.tax_rates[s.company_stage]), gross - staff)
	return [staff, tax, gross - staff - tax]


## 번 돈 gross와 그 _split을 상태에: 내 돈 + 오늘 집계 + 통계 "번 돈". fuel(v11 C4, 켜 둔 동안 배송만) = 안 뺀 기름값:
## fuel_due에 쌓고 내 돈과 같이 들어옴. 외상이 있으면 들어온 돈에서 먼저 갚음 (_take_in). 갚은 금액을 돌려줌
static func _earn(s: GameState, gross: int, parts: Array, fuel := 0) -> int:
	Stats.add(s, "money_earned", gross)
	s.fuel_due += fuel
	var repaid := _take_in(s, parts[2] + fuel)
	s.today_sales += gross
	s.today_staff += parts[0]
	s.today_tax += parts[1]
	return repaid


## 배송 1건 경험치 (트럭 i 기사에게. v11 C56 보조 트럭도 같은 값). 대리점이면 시내 경험치. v11 C15 장거리 바퀴는 round(그것 × _long_scale) (시간당 경험치 = 주 노선)
static func _xp_per_parcel(b: Balance, s: GameState, i: int) -> int:
	var xp := b.city_xp_per_parcel if s.company_stage >= GameState.AGENCY else b.driver_xp_per_parcel
	return roundi(xp * _long_scale(b, s, i)) if s.truck(i).lap_route == "long" else xp


## 다음 바퀴가 탈 lap_route: 장거리 의뢰 중(state.long_left > 0, LongJob)인 내 트럭이면 "long", 아니면 "" (기본) (v11 C15)
static func _next_lap_route(s: GameState, i: int) -> String:
	return "long" if i == 0 and s.long_left > 0.0 else ""


## 새 바퀴 출발: 이번 바퀴 노선을 정하고(장거리면 long_laps +1) 실을 건수를 굴림 (건수는 노선 stops_mult를 따름).
## v11 C62 새 판의 첫 바퀴 (내 트럭, parcels_total 0) 는 싣기 초만큼 시계를 앞당겨 바로 출발 (+0 싣기 30초를 기다리지 않게)
## v9c: 돌발 상황(json 순서로 하나씩, 이벤트)을 굴림. 확률 0이면 난수를 안 씀
static func _start_lap(s: GameState, b: Balance, i: int, rng: RandomNumberGenerator, events: Array) -> void:
	var t := s.truck(i)
	t.lap_route = _next_lap_route(s, i)
	if t.lap_route == "long":
		s.long_laps += 1
	t.lap_cargo = _roll_cargo(b, s, i, rng)
	if i == 0 and s.parcels_total == 0:   # v11 C62 새 판 첫 바퀴 (아직 배송 0건): 짐이 실린 채로 바로 출발 = 싣기 구간을 건너뜀 (한 저장에 한 번)
		t.lap_clock += _load(b, s, i)
	if i == 0 and s.load_laps > 0:
		s.load_laps -= 1
		if s.load_laps == 0:
			s.load_bonus = 0.0
	t.lap_delay = 0.0
	var incidents: Dictionary = _route(b, s, i)["incidents"]
	for kind: String in incidents:
		var q: float = incidents[kind]["chance"]
		if q > 0.0 and Enhance.random01(rng) < q:
			t.lap_delay += incidents[kind]["seconds"]
			events.append({ "type": "incident", "kind": kind, "seconds": incidents[kind]["seconds"] })


## v11 C51 트럭 i의 묶음 배송 확률 (앞 집이 묶음이 아닐 때) = min(묶음 배송 줄 합, 1). 모든 노선
static func bundle_chance(b: Balance, s: GameState, i: int) -> float:
	return minf(Setting.total(b, s.truck(i), "bundle"), 1.0)


## v11 C51 바로 앞 집이 묶음이었을 때 이번 집이 묶음일 확률 = 1 − (1 − 묶음 배송)(1 − 연쇄 묶음).
## 묶음 배송 줄이 없으면 0 (연쇄 묶음만으로는 아무 일도 안 함)
static func bundle_again_chance(b: Balance, s: GameState, i: int) -> float:
	var q := bundle_chance(b, s, i)
	return 0.0 if q <= 0.0 else 1.0 - (1.0 - q) * (1.0 - minf(Setting.total(b, s.truck(i), "bundle_chain"), 1.0))


## v11 C51 길게 본 묶음인 집 몫 = q ÷ ((1 − q)(1 − c) + q) (q = bundle_chance, 1 − (1 − q)(1 − c) = bundle_again_chance). 평균 계산 (_hourly)
static func bundle_share(b: Balance, s: GameState, i: int) -> float:
	var q := bundle_chance(b, s, i)
	return 0.0 if q <= 0.0 else q / (1.0 - bundle_again_chance(b, s, i) + q)


## 트럭 i의 이번 노선 평균 늦어지는 초 = 돌발 상황마다 확률 × 초의 합
static func _avg_delay(b: Balance, s: GameState, i: int) -> float:
	var sum := 0.0
	for inc: Dictionary in _route(b, s, i)["incidents"].values():
		sum += inc["chance"] * inc["seconds"]
	return sum


## 트럭 i의 이번 바퀴 노선을 잠깐 lap_route(""/"long")로 바꿔 f를 부르고 되돌림 (다른 노선으로 돌 때의 평균 계산용. 상태는 그대로)
static func _as_route(s: GameState, i: int, lap_route: String, f: Callable) -> Variant:
	var t := s.truck(i)
	var keep := t.lap_route
	t.lap_route = lap_route
	var v = f.call()
	t.lap_route = keep
	return v


## 시간당 수입 (hourly_income·hourly_net). net = 배송 1건 돈·팁마다 직원 몫·세금을 뗀 내 돈으로
## v11 C13 잭팟(배송마다 확률)·니트로(오버부스트 바퀴의 배송 = 오버부스트 확률 몫)는 배수마다 몫으로 나눠 평균. v11 C51 묶음 배송도 (묶음인 집 몫 bundle_share)
static func _hourly(b: Balance, s: GameState, i: int, star: int, net: bool) -> float:
	var t := s.truck(i)
	if t.lap_route == "long":   # v11 C15 장거리 바퀴 시간당 = 주 노선 (_long_scale. 반올림 찌꺼기 없이 그대로)
		return _as_route(s, i, "", func(): return _hourly(b, s, i, star, net))
	var tip_p := tip_chance(b, s, i)
	var shares := _kind_shares(b, star)
	var jp := minf(Setting.total(b, t, "jackpot"), 1.0)
	var nm := 1.0 + Setting.total(b, t, "nitro_fare")
	var np := overboost_chance(b, t) if nm > 1.0 else 0.0
	var extras := [[1.0, (1.0 - jp) * (1.0 - np)], [b.jackpot_mult, jp * (1.0 - np)], [nm, (1.0 - jp) * np], [b.jackpot_mult * nm, jp * np]]
	var bs := bundle_share(b, s, i)
	var bundles := [[1.0, 1.0 - bs], [b.bundle_mult, bs]]
	var per_parcel := 0.0
	for kind: String in shares:
		for ex: Array in extras:
			for bx: Array in bundles:
				if ex[1] <= 0.0 or bx[1] <= 0.0:
					continue
				var mult: float = _kind_mult(b, kind) * ex[0] * bx[0]
				var pay := _pay(b, s, i, mult)
				var tip := _tip(b, s, i, mult)
				if net:
					pay = _split(b, s, i, pay)[2]
					tip = _split(b, s, i, tip)[2]
				per_parcel += shares[kind] * ex[1] * bx[1] * (pay + tip_p * tip)
	return cargo(b, s, i) * per_parcel * Economy.SECONDS_PER_HOUR / _avg_lap_at(b, s, i, star)


## 능력치 효과: 트럭 i에는 그 트럭 기사 값 (트럭 0 = 내 기사, v11 C56 보조 트럭 = 그 트럭 기사)
static func _ability(b: Balance, s: GameState, i: int, id: String) -> float:
	return Ability.value(b, s, id, i)


## 이번 바퀴에 실을 건수: floor(평균) + (소수점 확률로 1). 평균이 정수면 난수를 안 씀. 내 트럭 짐 싣기 버프가 남았으면 평균 × (1 + load_bonus)
static func _roll_cargo(b: Balance, s: GameState, i: int, rng: RandomNumberGenerator) -> int:
	var c := cargo(b, s, i, s.load_bonus if i == 0 and s.load_laps > 0 else 0.0)
	var n := floori(c)
	if c > n and Enhance.random01(rng) < c - n:
		n += 1
	return n


## 평균 한 바퀴 초 = 안 걸린 바퀴 × (1 − p) + 걸린 바퀴 × p,  p = min(오버부스트 합, 1). 정차는 평균 서는 곳 (_avg_stops).
## + 평균 늦어지는 초 (돌발 상황, v9c)
static func _avg_lap_at(b: Balance, s: GameState, i: int, star: int) -> float:
	var t := s.truck(i)
	var p := overboost_chance(b, t)
	var drive := _drive_at(b, s, i, star, false) * (1.0 - p) + _drive_at(b, s, i, star, true) * p
	return _lap_from_drive(_load(b, s, i, star), _avg_stops(b, s, i), drive, _stop(b, s, i, star)) + _avg_delay(b, s, i)


## 평균 서는 곳 = 실은 건수(floor / ceil, 소수점 확률 _roll_cargo)마다 서는 곳 ceil(건수 ÷ 한 곳 상자)의 기대값. 1개씩이면 평균 적재량 그대로
static func _avg_stops(b: Balance, s: GameState, i: int) -> float:
	var c := cargo(b, s, i)
	var per: float = _route(b, s, i)["boxes_per_stop"]
	if per == 1.0:
		return c
	var lo := floori(c)
	var f := c - lo
	return (1.0 - f) * ceili(lo / per) + f * ceili((lo + 1) / per)
