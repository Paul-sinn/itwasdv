## 회사 (v7a): 대리점 창업, 보조 트럭 사기, 세금 비율, 순위표, 오늘 집계.
## v9 라이벌 성장: 라이벌 매출 = json rivals(다 자란 값) ÷ (1 + rival_growth)^(남은 주), 남은 주 = max(0, rival_growth_weeks − 창업 뒤 지난 주)
##   (창업한 주에 낮게 시작해 매주 자라고 rival_growth_weeks주 뒤 json 값에서 멈춤. rival_sales. 순위·1위 판정도 이 값).
##   창업 주 = state.agency_week (found가 지금 주로, 모르는 옛 저장은 Master.tick이 그 주로). 지금 주 = state.weekly_week (Master.tick이 채움)
## v9b 오르락내리락: 다 자란 뒤(남은 주 0)에는 라이벌 k마다 × (1 + _wobble(주, k)), ±rival_wobble[최소~최대]. 저장 없이 (주 번호, 라이벌 번호)로
##   정해짐 (같은 주에는 늘 같은 값, 부호 반반이라 평균은 다 자란 값). 자라는 동안·대리점 전은 안 흔들림.
##   tools/tune_sim.py rival_wobble이 같은 식 (정수 계산이 같아야 함)
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 굴리기 없음 (오르락내리락은 주 번호로 정해지는 값이라 난수 안 씀).
## 배송마다 직원 몫·세금을 떼는 것과 오늘 집계에 더하는 것은 trip.gd (_split), 날짜가 바뀌면 0으로는 master.gd tick.
## 회사 단계: GameState.company_stage (0 개인 기사, 1 대리점). 트럭 0 = 내 트럭, 1~ = 보조 트럭.
## v11 C8 1장 엔딩: 처음 시내 1위 = 1장 끝 (ending). 그 순간 내 매출·넘어선 라이벌·날을 state.first_*에 남김 (check_first)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Contract = preload("res://scripts/core/contract.gd")   # company ↔ contract 고리 (trip ↔ company처럼)
const GameState = preload("res://scripts/core/game_state.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

## 지금 만든 장 (1장 = 시내 1위. 지역·전국·세계 최고의 택배회사는 아직 없음: QUESTIONS Q42)
const CHAPTER := 1


## 라이벌마다 순위표에 보이는 트럭 수 (v9c, rival_sales와 같은 순서. 표시용)
## v11 C9: state를 넘기면 지금 장의 라이벌 (껍데기: 아직 json 하나)
static func rival_trucks(b: Balance, state: GameState = null) -> Array:
	return Array(b.rival_trucks)


## v11 C9 장 번호 1~5 (= company_stage + 1): 1 시골 → 2 주택가 → 3 도시 → (업데이트) 4 전국 → 5 해외
static func chapter(state: GameState) -> int:
	return state.company_stage + 1


## v11 C9 지금 장 id "rural" / "suburb" / "downtown" (json company.chapters[k].id). 껍데기
static func chapter_id(b: Balance, state: GameState) -> String:
	return "rural" if state.company_stage == GameState.SOLO else "suburb"


## v11 C9 지금 장 라이벌의 번역 키 (rival_sales와 같은 순서, json chapters[k].rival_names). 1장은 빈 목록. 껍데기
static func rival_names(b: Balance, state: GameState) -> Array:
	var out := []
	if state.company_stage >= GameState.AGENCY:
		for k in b.rivals.size():
			out.append("RIVAL_%d" % k)
	return out


## v11 C9 [도시 진출]을 누를 수 있나: 지금 장에서 1위를 한 적 있고 다음 장이 json에 있음. 껍데기
static func can_advance(b: Balance, state: GameState) -> bool:
	return false


## v11 C9 다음 장으로 (돈 안 받음): 장 +1, chapter_week = 이번 주, 알림 { "type": "chapter_advance", "chapter": k }. 못 하면 false. 껍데기
static func advance(b: Balance, state: GameState) -> bool:
	return false


## v11 C9 보조 트럭 잠김 이유 번역 키 ("" = 안 잠김): "HELPER_LOCK_<그 트럭이 열리는 장 id>", 다 샀으면 "OFFICE_HELPER_FULL". 껍데기
static func helper_lock(b: Balance, state: GameState) -> String:
	return ""


## 0 = 개인 기사, 1 = 대리점
static func stage(state: GameState) -> int:
	return state.company_stage


## 지금 단계 세율 (개인 기사 0, 대리점 0.03)
static func tax_rate(b: Balance, state: GameState) -> float:
	return b.tax_rates[state.company_stage]


static func agency_price(b: Balance) -> int:
	return b.agency_price


## 개인 기사이고 창업할 돈이 있나
static func can_found(b: Balance, state: GameState) -> bool:
	return state.company_stage == GameState.SOLO and state.money >= b.agency_price


## 돈을 내고 대리점으로. 알림 { "type": "agency_founded" }. 못 하면 아무것도 안 하고 false
static func found(b: Balance, state: GameState) -> bool:
	if not can_found(b, state):
		return false
	state.money -= b.agency_price
	state.company_stage = GameState.AGENCY
	state.agency_week = state.weekly_week   # tick 전이라 −1이면 다음 Master.tick이 그 주로
	state.add_event({ "type": "agency_founded" })
	return true


## 보조 트럭 수 (트럭 0은 내 트럭)
static func helper_count(state: GameState) -> int:
	return state.trucks.size() - 1


## 다음 보조 트럭 값. 대리점 전이거나 다 샀으면 −1
static func helper_price(b: Balance, state: GameState) -> int:
	var n := helper_count(state)
	if state.company_stage < GameState.AGENCY or n >= b.helper_prices.size():
		return -1
	return b.helper_prices[n]


static func can_buy_helper(b: Balance, state: GameState) -> bool:
	var price := helper_price(b, state)
	return price >= 0 and state.money >= price


## 돈을 내고 보조 트럭 1대 (+0, 세팅 없음, 바로 달림). 알림 { "type": "helper_bought", "truck": 번호 }. 못 사면 false
static func buy_helper(b: Balance, state: GameState) -> bool:
	if not can_buy_helper(b, state):
		return false
	state.money -= helper_price(b, state)
	state.trucks.append(TruckState.new())
	state.add_event({ "type": "helper_bought", "truck": state.trucks.size() - 1 })
	return true


## 순위 기준 시간당 매출: 모든 트럭 Trip.hourly_income 합 (직원 몫·세금 떼기 전). 기업 계약은 안 넣음 (트럭 배송 매출로만 경쟁, v7b)
static func hourly_sales(b: Balance, state: GameState) -> float:
	var sum := 0.0
	for i in state.trucks.size():
		sum += Trip.hourly_income(b, state, i)
	return sum


## 켜 둔 동안 시간당 내 돈: 모든 트럭 Trip.hourly_net 합 (직원 몫·세금 뗀 뒤, 급송 뺌) + 기업 계약 × (1 − 세율) (v7b).
## "N원 모자람 · 약 N분 뒤"는 이 값을 Economy.seconds_to_afford(price, money, hourly)에 넘긴다. 주간 목표 돈 보상(weekly.reward_hours 6시간치)도 이 값
static func hourly_net(b: Balance, state: GameState) -> float:
	var sum := Contract.hourly(b, state) * (1.0 - tax_rate(b, state))
	for i in state.trucks.size():
		sum += Trip.hourly_net(b, state, i)
	return sum


## 순위표 라이벌 시간당 매출 (json rivals 순서 = 오름차순). json 값 ÷ (1 + rival_growth)^max(0, rival_growth_weeks − 창업 뒤 지난 주)
## (창업한 주부터 매주 × (1 + rival_growth), 꺼둔 주 포함, rival_growth_weeks주 뒤 json 값에서 멈춤).
## 다 자란 뒤에는 × (1 + _wobble(지금 주, k)) (v9b). 오르락내리락해도 오름차순은 그대로 (balance.gd가 라이벌 간격을 검사).
## 대리점 전·창업 주를 모름이면 json 그대로. 시계가 창업 주보다 앞이면 창업한 주 값
static func rival_sales(b: Balance, state: GameState) -> PackedFloat64Array:
	var left := 0
	var grown := false
	if state.company_stage >= GameState.AGENCY and state.agency_week >= 0:
		left = maxi(0, b.rival_growth_weeks - maxi(0, state.weekly_week - state.agency_week))
		grown = left == 0
	var mult := pow(1.0 + b.rival_growth, -left)
	var out := PackedFloat64Array()
	for k in b.rivals.size():
		out.append(b.rivals[k] * mult * (1.0 + (_wobble(b, state.weekly_week, k) if grown else 0.0)))
	return out


## 주 week에 라이벌 k의 오르락내리락 (부호 있는 비율): 크기 rival_wobble[0]~[1], + / − 반반. 저장 없이 (주, k)로 늘 같은 값.
## 31비트 정수 섞기 두 번 (곱해도 2^62 아래라 넘치지 않음). tools/tune_sim.py rival_wobble과 같은 식
static func _wobble(b: Balance, week: int, k: int) -> float:
	var x := posmod(week * 31 + k, 2147483648)
	for r in 2:
		x = (x * 1103515245 + 12345) % 2147483648
		x = x ^ (x >> 16)
	var u := x / 2147483648.0   # 0 ~ 1
	var size: float = b.rival_wobble[0] + (b.rival_wobble[1] - b.rival_wobble[0]) * fmod(u * 2.0, 1.0)
	return -size if u < 0.5 else size


## 순위 1~(라이벌 수 + 1). 나보다 매출이 큰 라이벌 수 + 1 (같으면 내가 앞). 대리점 전이면 0. 라이벌은 자란 값 (rival_sales)
static func rank(b: Balance, state: GameState) -> int:
	if state.company_stage < GameState.AGENCY:
		return 0
	var mine := hourly_sales(b, state)
	var ahead := 0
	for r in rival_sales(b, state):
		if r > mine:
			ahead += 1
	return ahead + 1


## 바로 위 순위까지 모자란 시간당 매출 (자란 라이벌 기준). 1위거나 대리점 전이면 0
static func next_gap(b: Balance, state: GameState) -> float:
	if state.company_stage < GameState.AGENCY:
		return 0.0
	var mine := hourly_sales(b, state)
	for r in rival_sales(b, state):   # 오름차순 (balance.gd가 검사, 같은 배수라 그대로)
		if r > mine:
			return r - mine
	return 0.0


## 오늘(현지 날짜) 집계 { "sales": 번 돈, "staff": 직원 몫, "tax": 세금, "profit": 순이익 = 내 돈으로 들어온 것,
##   "contract": 매출 중 기업 계약 몫 (v7b. sales에 이미 들어 있음, 그 세금도 tax에) }
static func today(state: GameState) -> Dictionary:
	return { "sales": state.today_sales, "staff": state.today_staff, "tax": state.today_tax,
			"profit": state.today_sales - state.today_staff - state.today_tax, "contract": state.today_contract }


## 처음 1위가 되면 알림 { "type": "rank_first" } 한 번 (rank_first_done 저장). Trip.advance가 부를 때마다 부름.
## v11 C8: 그 순간 날·내 매출·가장 큰 라이벌 매출을 state.first_*에 (엔딩 화면이 나중에 [기록]에서 다시 봐도 같은 값)
static func check_first(state: GameState, b: Balance) -> void:
	if not state.rank_first_done and rank(b, state) == 1:
		state.rank_first_done = true
		state.first_day = state.today_day
		state.first_sales = hourly_sales(b, state)
		state.first_rival = _top_rival(b, state)
		state.add_event({ "type": "rank_first" })


## 1장 엔딩 화면: { "chapter": 1, "done": 처음 시내 1위를 했나, "my_sales": 내 시간당 매출, "top_rival_sales": 가장 큰 라이벌 시간당 매출,
##   "days": 처음 켠 날부터 지난 날 수 }. done이면 1위가 된 그 순간 값 (그 뒤 라이벌이 다시 앞서도 그대로),
##   아니면 지금 값 (진행 막대용: 오늘까지 지난 날). 날을 모르면(옛 저장) days 0. 1위 전 옛 저장에서 done인데 그때 값이 없으면 지금 값
static func ending(state: GameState, b: Balance) -> Dictionary:
	var snap := state.rank_first_done and state.first_day >= 0
	var day := state.first_day if snap else state.today_day
	return { "chapter": CHAPTER, "done": state.rank_first_done, "final_chapter": CHAPTER,
			"my_sales": state.first_sales if snap else hourly_sales(b, state),
			"top_rival_sales": state.first_rival if snap else _top_rival(b, state),
			"days": maxi(0, day - state.start_day) if state.start_day >= 0 and day >= 0 else 0 }


## 순위표에서 가장 큰 라이벌 시간당 매출 (자란 값. 라이벌이 없으면 0)
static func _top_rival(b: Balance, state: GameState) -> float:
	var top := 0.0
	for r in rival_sales(b, state):
		top = maxf(top, r)
	return top
