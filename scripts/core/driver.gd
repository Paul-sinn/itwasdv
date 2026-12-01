## 기사 레벨: 경험치 → 레벨업 → 포인트, 만렙 뒤에는 회사 평판. 강화 단계 첫 달성 보너스.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 굴리기 없음.
## 경험치를 주는 곳: 배송 1건(trip.gd advance), 퀘스트 보상(quest.gd), 강화 첫 달성(enhance.gd → on_star_reached)
## v11 C56 기사 i: 0 = 내 기사 (GameState 칸), 1~ = 그 보조 트럭 기사 (TruckState 같은 이름 칸). 보조 기사 경험치는 그 트럭 배송만 (켜 둔 동안·꺼 둔 동안 × 그 기사 노하우)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")


static func max_level(b: Balance) -> int:
	return b.driver_max_level


## 그 레벨에서 다음 레벨까지 경험치 = round(base_xp × 레벨 ^ exponent). 만렙이면 0
static func xp_need(b: Balance, level: int) -> int:
	if level >= max_level(b):
		return 0
	return roundi(b.driver_base_xp * pow(level, b.driver_exponent))


## 기사 i의 상태 묶음 (driver_level·driver_xp·ability_points·abilities 칸): 0 = GameState, 1~ = state.truck(i)
static func of(state: GameState, i: int):
	return state if i == 0 else state.truck(i)


## 경험치를 받는다: 필요량을 넘는 동안 레벨 +1 (남는 경험치는 이어 감), 레벨마다 포인트.
## 만렙이면 받은 만큼 평판으로 (만렙이 되는 순간 남은 경험치도). 알림을 쌓는다
## v11 C56 i = 보조 트럭 기사면 같은 레벨·포인트 규칙, 알림은 helper_level_up, 만렙 뒤 경험치는 버림 (평판은 내 기사만)
## v11 C58 보조 트럭 기사는 amount × helper_xp_mult 만 받음 (소수는 그 트럭 driver_xp_carry 에 이어 감. 만렙이면 안 셈)
static func add_xp(state: GameState, b: Balance, amount: int, i: int = 0) -> void:
	if amount <= 0:
		return
	var w = of(state, i)
	if i > 0 and w.driver_level < max_level(b):
		var got: float = amount * b.helper_xp_mult + w.driver_xp_carry
		amount = floori(got + 1e-9)   # 7.5 + 0.5 같은 딱 떨어지는 합이 7.999…로 1 모자라지 않게
		w.driver_xp_carry = maxf(0.0, got - amount)
		if amount <= 0:
			return
	if w.driver_level >= max_level(b):
		if i == 0:
			state.reputation += amount
		return
	w.driver_xp += amount
	while w.driver_level < max_level(b) and w.driver_xp >= xp_need(b, w.driver_level):
		w.driver_xp -= xp_need(b, w.driver_level)
		w.driver_level += 1
		var points := b.driver_points_per_level
		if w.driver_level % 10 == 0:
			points += b.driver_bonus_points_every_10
		w.ability_points += points
		if i == 0:
			state.add_event({ "type": "level_up", "level": w.driver_level, "points": points })
		else:
			state.add_event({ "type": "helper_level_up", "truck": i, "level": w.driver_level, "points": points })
	if w.driver_level >= max_level(b):
		if i == 0:
			state.reputation += w.driver_xp
			state.add_event({ "type": "max_level" })
		w.driver_xp = 0


## 강화 성공 뒤에 Enhance가 부른다: 그 단계 이하의 보너스 단계 중 아직 안 받은 것마다 보너스 경험치 (단계마다 한 번, 어느 트럭이든)
## "이하"로 보는 이유: 보너스 단계를 건너뛴 상태(형식 4 저장에서 +20으로 시작 등)여도 다음 성공 때 받게
static func on_star_reached(state: GameState, b: Balance, star: int) -> void:
	for m in b.driver_star_milestones:
		if star >= m and not state.milestones_done.has(m):
			state.milestones_done.append(m)
			state.add_event({ "type": "milestone", "star": m, "xp": b.driver_star_milestone_xp })
			add_xp(state, b, b.driver_star_milestone_xp)
