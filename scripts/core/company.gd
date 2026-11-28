## 회사 (v7a): 대리점 창업, 보조 트럭 사기, 세금 비율, 순위표, 오늘 집계.
## v11 C9 장 (json company.chapters[k] = k+1장, k = company_stage): 1장 시골 → 시골 1위 (v11 C34) → 창업 → 2장 주택가 → 그 장 1위 → [도시 진출](advance) →
##   3장 도시 → 도시 1위 = 출시 엔딩. 장마다 기본 노선(Trip.route_id)·라이벌·보조 트럭 수·세율(tax_rates[company_stage]).
## v9 라이벌 성장: 라이벌 매출 = 지금 장 rivals(다 자란 값) ÷ (1 + rival_growth)^(남은 주), 남은 주 = max(0, rival_growth_weeks − 그 장 시작 뒤 지난 주)
##   (장을 시작한 주에 낮게 시작해 매주 자라고 rival_growth_weeks주 뒤 json 값에서 멈춤. rival_sales. 순위·1위 판정도 이 값).
##   장 시작 주 = state.chapter_week (found·advance가 지금 주로, 1장(새 게임)·모르는 옛 저장은 Master.tick이 그 주로). 지금 주 = state.weekly_week (Master.tick이 채움)
## v9b 오르락내리락: 다 자란 뒤(남은 주 0)에는 라이벌 k마다 × (1 + _wobble(주, k)), ±rival_wobble[최소~최대]. 저장 없이 (주 번호, 라이벌 번호)로
##   정해짐 (같은 주에는 늘 같은 값, 부호 반반이라 평균은 다 자란 값). 자라는 동안은 안 흔들림.
##   tools/tune_sim.py rival_wobble이 같은 식 (정수 계산이 같아야 함)
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 굴리기 없음 (오르락내리락은 주 번호로 정해지는 값이라 난수 안 씀).
## 배송마다 직원 몫·세금을 떼는 것과 오늘 집계에 더하는 것은 trip.gd (_split), 날짜가 바뀌면 0으로는 master.gd tick.
## 회사 단계: GameState.company_stage (0 개인 기사 = 1장, 1 대리점 = 2장, 2 = 3장 …). 트럭 0 = 내 트럭, 1~ = 보조 트럭.
## v11 C8/C9 엔딩: 장마다 처음 1위가 된 순간 내 매출·넘어선 라이벌·날을 state.chapter_firsts[장]에 남김 (check_first). 마지막 장 1위 = 출시 엔딩 (ending)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Contract = preload("res://scripts/core/contract.gd")   # company ↔ contract 고리 (trip ↔ company처럼)
const GameState = preload("res://scripts/core/game_state.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

## v11 C19 지도 씰 동네 id (json company.chapters 앞 3개 id와 같은 순서. 그 밖은 화면의 "?" 한 곳)
const MAP_IDS := ["rural", "suburb", "downtown"]


## 지금 장 묶음 (json chapters[company_stage]): { id, stage, route, helpers, rivals, rival_trucks, rival_names }
static func _chapter(b: Balance, state: GameState) -> Dictionary:
	return b.chapters[state.company_stage]


## 라이벌마다 순위표에 보이는 트럭 수 (v9c, rival_sales와 같은 순서. 표시용).
## v11 C9: state를 넘기면 지금 장 라이벌. 안 넘기면 2장(주택가) 값 + 모자란 칸은 마지막 장 값 (옛 화면 호환)
static func rival_trucks(b: Balance, state: GameState = null) -> Array:
	if state != null:
		return Array(_chapter(b, state)["rival_trucks"])
	# shortcut: 옛 화면(U20 전)은 장을 안 넘겨 3장(라이벌 8곳)에서 칸이 모자라 순위표가 깨짐 → 가장 긴 장 길이까지 채움. U20이 state를 넘기면 지움
	var out := Array(b.chapters[GameState.AGENCY]["rival_trucks"])
	var last: PackedInt64Array = b.chapters[-1]["rival_trucks"]
	for k in range(out.size(), last.size()):
		out.append(last[k])
	return out


## v11 C9 장 번호 1~5 (= company_stage + 1): 1 시골 → 2 주택가 → 3 도시 → (업데이트) 4 전국 → 5 해외
static func chapter(state: GameState) -> int:
	return state.company_stage + 1


## v11 C9 지금 장 id "rural" / "suburb" / "downtown" (json chapters[k].id)
static func chapter_id(b: Balance, state: GameState) -> String:
	return _chapter(b, state)["id"]


## v11 C9 지금 장 라이벌의 번역 키 (rival_sales와 같은 순서, json chapters[k].rival_names). 1장 시골은 RIVAL_0~9 (v11 C34)
static func rival_names(b: Balance, state: GameState) -> Array:
	return Array(_chapter(b, state)["rival_names"])


## 0 = 개인 기사, 1 = 대리점, 2 = 3장 (도시)
static func stage(state: GameState) -> int:
	return state.company_stage


## 지금 단계 세율 (개인 기사 0, 대리점 0.03, 3장 0.05)
static func tax_rate(b: Balance, state: GameState) -> float:
	return b.tax_rates[state.company_stage]


static func agency_price(b: Balance) -> int:
	return b.agency_price


## 개인 기사이고 시골 1위를 한 적 있고 (v11 C34) 창업할 돈이 있나 (= found_lock이 "")
static func can_found(b: Balance, state: GameState) -> bool:
	return found_lock(b, state) == ""


## v11 C34 [대리점 창업]을 못 하는 까닭: "" 할 수 있음 / "founded" 이미 창업함 (대리점 뒤) / "rank1" 시골 1위를 한 적 없음 (먼저 봄) /
## "money" 1위는 했는데 돈이 agency_price보다 모자람. 1위 판정은 처음 1위 순간 기록(chapter_firsts[1])이라 그 뒤 순위가 밀려도 창업 가능.
## 장거리 의뢰 중은 까닭에 안 넣음 (v11 C34b, advance와 같음): 누를 수는 있고 found가 막음 → 화면은 LongJob.blocks_advance면 경고 → fail("leave") → found
static func found_lock(b: Balance, state: GameState) -> String:
	if state.company_stage != GameState.SOLO:
		return "founded"
	if not state.chapter_firsts.has(GameState.SOLO + 1):
		return "rank1"
	return "" if state.money >= b.agency_price else "money"


## 돈을 내고 대리점으로 (= 2장 시작). 알림 { "type": "agency_founded" }. 못 하면 아무것도 안 하고 false.
## v11 C34b: 장거리 의뢰 중(state.long_left > 0 = LongJob.blocks_advance)이면 못 함 (advance와 같음) → 화면이 LongJob.fail("leave") 먼저
static func found(b: Balance, state: GameState) -> bool:
	if not can_found(b, state) or state.long_left > 0.0:
		return false
	state.money -= b.agency_price
	state.company_stage = GameState.AGENCY
	state.chapter_week = state.weekly_week   # tick 전이라 −1이면 다음 Master.tick이 그 주로
	state.rank_best = -1   # v11 C35 새 장: 다음 check_rank_up이 지금 순위로
	_reset_view_maps(state)   # v11 C19 새 동네를 열면 보는 동네도 새 동네로 (C25 트럭마다)
	state.add_event({ "type": "agency_founded" })
	return true


## v11 C9 [도시 진출]을 누를 수 있나: 지금 장에서 1위를 한 적 있고 다음 장이 json에 있음 (1장 → 2장은 found)
static func can_advance(b: Balance, state: GameState) -> bool:
	return state.company_stage >= GameState.AGENCY and state.chapter_firsts.has(chapter(state)) \
			and state.company_stage + 1 < b.chapters.size()


## v11 C9 다음 장으로 (돈 안 받음, 자동으로 안 넘김): 장 +1, chapter_week = 이번 주, 알림 { "type": "chapter_advance", "chapter": 새 장 }.
## 못 하면 아무것도 안 하고 false. v11 C15: 장거리 의뢰 중(LongJob.blocks_advance = state.long_left > 0)이면 못 함 → 화면이 LongJob.fail("leave") 먼저
static func advance(b: Balance, state: GameState) -> bool:
	if not can_advance(b, state) or state.long_left > 0.0:
		return false
	state.company_stage += 1
	state.chapter_week = state.weekly_week
	state.rank_best = -1   # v11 C35 새 장
	_reset_view_maps(state)
	state.add_event({ "type": "chapter_advance", "chapter": chapter(state) })
	return true


## 보조 트럭 수 (트럭 0은 내 트럭)
static func helper_count(state: GameState) -> int:
	return state.trucks.size() - 1


## 다음 보조 트럭 값. 대리점 전이거나 다 샀거나 지금 장에서 더 못 사면(chapters[k].helpers) −1
static func helper_price(b: Balance, state: GameState) -> int:
	var n := helper_count(state)
	if state.company_stage < GameState.AGENCY or n >= mini(b.helper_prices.size(), _chapter(b, state)["helpers"]):
		return -1
	return b.helper_prices[n]


## v11 C9 다음 보조 트럭이 잠긴 이유 번역 키 ("" = 안 잠김, 돈이 모자란 건 안 셈): "HELPER_LOCK_<그 트럭이 열리는 장 id 대문자>"
## (개인 기사 → HELPER_LOCK_SUBURB "창업하면 열려요", 주택가 1대 뒤 → HELPER_LOCK_DOWNTOWN "도시에서 열려요"), 더 열리는 장이 없으면 OFFICE_HELPER_FULL
static func helper_lock(b: Balance, state: GameState) -> String:
	var n := helper_count(state)
	if n < b.helper_prices.size():
		for k in range(maxi(state.company_stage, GameState.AGENCY), b.chapters.size()):
			if b.chapters[k]["helpers"] > n:
				return "" if k == state.company_stage else "HELPER_LOCK_" + String(b.chapters[k]["id"]).to_upper()
	return "OFFICE_HELPER_FULL"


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


## 순위표 라이벌 시간당 매출 (지금 장 json rivals 순서 = 오름차순, 1장 시골 포함 v11 C34). json 값 ÷ (1 + rival_growth)^max(0, rival_growth_weeks − 그 장 시작 뒤 지난 주)
## (장을 시작한 주부터 매주 × (1 + rival_growth), 꺼둔 주 포함, rival_growth_weeks주 뒤 json 값에서 멈춤).
## 다 자란 뒤에는 × (1 + _wobble(지금 주, k)) (v9b). 오르락내리락해도 오름차순은 그대로 (balance.gd가 라이벌 간격을 검사).
## 장 시작 주를 모르면 (tick 전) json 그대로. 시계가 시작 주보다 앞이면 시작한 주 값
static func rival_sales(b: Balance, state: GameState) -> PackedFloat64Array:
	var rivals: PackedFloat64Array = _chapter(b, state)["rivals"]
	var left := 0
	var grown := false
	if state.chapter_week >= 0:
		left = maxi(0, b.rival_growth_weeks - maxi(0, state.weekly_week - state.chapter_week))
		grown = left == 0
	var mult := pow(1.0 + b.rival_growth, -left)
	var out := PackedFloat64Array()
	for k in rivals.size():
		out.append(rivals[k] * mult * (1.0 + (_wobble(b, state.weekly_week, k) if grown else 0.0)))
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


## 순위 1~(지금 장 라이벌 수 + 1). 나보다 매출이 큰 라이벌 수 + 1 (같으면 내가 앞). 1장 시골도 (v11 C34, 시골 라이벌 10곳 → 1~11위). 라이벌은 자란 값 (rival_sales)
static func rank(b: Balance, state: GameState) -> int:
	var mine := hourly_sales(b, state)
	var ahead := 0
	for r in rival_sales(b, state):
		if r > mine:
			ahead += 1
	return ahead + 1


## 바로 위 순위까지 모자란 시간당 매출 (자란 라이벌 기준, 1장 시골도). 1위면 0
static func next_gap(b: Balance, state: GameState) -> float:
	var mine := hourly_sales(b, state)
	for r in rival_sales(b, state):   # 오름차순 (balance.gd가 검사, 같은 배수라 그대로)
		if r > mine:
			return r - mine
	return 0.0


## v11 C35 지금 장에서 순위 r에 처음 오르면 받을 보상 (원, 버림): 그 순위에 있던 라이벌 (= 넘어설 라이벌, rival_sales[라이벌 수 − r], 지금 자란 값)의
## 시간당 매출 × b.rank_reward_hours (1위는 rank_reward_top_hours). 이 장에서 이미 오른 순위(r ≥ rank_best)·없는 순위·json 칸이 없으면 0.
## 화면: 순위표 줄마다 "넘으면 +$…" = rank_reward(b, state, 그 줄 순위)
static func rank_reward(b: Balance, state: GameState, r: int) -> int:
	var sales := rival_sales(b, state)
	var n := sales.size()
	if r < 1 or r > n or (state.rank_best >= 1 and r >= state.rank_best):
		return 0
	return floori(sales[n - r] * (b.rank_reward_top_hours if r == 1 else b.rank_reward_hours))


## v11 C35 바로 위 순위에 오르면 받을 보상 (미리 보기). 1위거나 이미 받은 순위면 0
static func next_rank_reward(b: Balance, state: GameState) -> int:
	return rank_reward(b, state, rank(b, state) - 1)


## v11 C35 순위가 이 장에서 처음 오르면 오른 칸마다 보상 (rank_reward)을 돈에 더하고 알림 { "type": "rank_up", "chapter", "rank", "money" }.
## rank_best가 모름(−1)이면 지금 순위로만 적음 (보상 없음: 새 장·옛 저장). 같은 순위를 다시 밟아도 또 안 줌. Trip.advance가 check_first 뒤에 부름
static func check_rank_up(state: GameState, b: Balance) -> void:
	var r := rank(b, state)
	if state.rank_best < 1:
		state.rank_best = r
		return
	if r >= state.rank_best:
		return
	for to in range(state.rank_best - 1, r - 1, -1):
		var money := rank_reward(b, state, to)
		state.money += money
		state.add_event({ "type": "rank_up", "chapter": chapter(state), "rank": to, "money": money })
	state.rank_best = r


## 오늘(현지 날짜) 집계 { "sales": 번 돈, "staff": 직원 몫, "tax": 세금, "profit": 순이익 = 내 돈으로 들어온 것,
##   "contract": 매출 중 기업 계약 몫 (v7b. sales에 이미 들어 있음, 그 세금도 tax에) }
static func today(state: GameState) -> Dictionary:
	return { "sales": state.today_sales, "staff": state.today_staff, "tax": state.today_tax,
			"profit": state.today_sales - state.today_staff - state.today_tax, "contract": state.today_contract }


## 지금 장에서 처음 1위가 되면 알림 { "type": "chapter_first", "chapter": 장 } 한 번 + 그 순간 날·내 매출·가장 큰 라이벌 매출을
## state.chapter_firsts[장] = { "day", "sales", "rival" }에 (축하·엔딩 화면이 나중에 다시 봐도 같은 값). Trip.advance가 부를 때마다 부름.
## 1장 시골 1위도 (v11 C34: chapter_firsts[1] = 창업 조건). 어느 장이든 처음 1위면 { "type": "rank_first" }도 한 번 (rank_first_done 저장: 업적 "1위", 옛 화면 알림)
static func check_first(state: GameState, b: Balance) -> void:
	var k := chapter(state)
	if state.chapter_firsts.has(k) or rank(b, state) != 1:
		return
	state.chapter_firsts[k] = { "day": state.today_day, "sales": hourly_sales(b, state), "rival": _top_rival(b, state) }
	state.add_event({ "type": "chapter_first", "chapter": k })
	if not state.rank_first_done:
		state.rank_first_done = true
		state.add_event({ "type": "rank_first" })


## 출시 엔딩 화면 (v11 C9): { "chapter": 지금 장, "final_chapter": 마지막 장 (json chapters 수 = 3), "done": 마지막 장 1위를 한 적 있나,
##   "my_sales": 내 시간당 매출, "top_rival_sales": 가장 큰 라이벌 시간당 매출, "days": 처음 켠 날부터 지난 날 수 }.
##   done이면 마지막 장 1위가 된 그 순간 값 (그 뒤 라이벌이 다시 앞서도 그대로), 아니면 지금 값 (진행 막대용: 오늘까지 지난 날). 날을 모르면 days 0
static func ending(state: GameState, b: Balance) -> Dictionary:
	var last := b.chapters.size()
	var snap: Dictionary = state.chapter_firsts.get(last, {})
	var done := not snap.is_empty()
	var day: int = snap["day"] if done else state.today_day
	return { "chapter": chapter(state), "final_chapter": last, "done": done,
			"my_sales": snap["sales"] if done else hourly_sales(b, state),
			"top_rival_sales": snap["rival"] if done else _top_rival(b, state),
			"days": maxi(0, day - state.start_day) if state.start_day >= 0 and day >= 0 else 0 }


## v11 C19 지도 씰 목록 (MAP_IDS 순서): [ { "id", "unlocked": 열었나 (그 장까지 왔나), "current": 돈 버는 동네, "viewing": 보는 동네 (그림),
##   "need": 안 연 곳의 여는 조건 { "kind": "agency" (have 내 돈, target 창업 값: 시골 1위 뒤) | "rank1" (have 바로 앞 장의 지금 순위 = 그 장에 있을 때, 아니면 0, target 1:
##   주택가 = 시골 1위 전 v11 C34, 도시 = 주택가 1위 전) }, 연 곳은 {} } ]
static func map_list(state: GameState, b: Balance) -> Array:
	var out := []
	for k in MAP_IDS.size():
		var need := {}
		if k > state.company_stage:
			need = { "kind": "agency", "have": state.money, "target": b.agency_price } if k == 1 and state.chapter_firsts.has(k) 					else { "kind": "rank1", "have": rank(b, state) if state.company_stage == k - 1 else 0, "target": 1 }
		out.append({ "id": MAP_IDS[k], "unlocked": k <= state.company_stage, "current": k == state.company_stage,
				"viewing": MAP_IDS[k] == view_map(state), "need": need })
	return out


## v11 C19 보는 동네를 id로 (그림만 바뀜: 돈·순위·퀘스트는 가장 앞선 동네 그대로). 안 연 곳·모르는 id면 false (그대로)
static func set_view_map(state: GameState, id: String) -> bool:
	var k := MAP_IDS.find(id)
	if k < 0 or k > state.company_stage:
		return false
	state.view_map = "" if k == state.company_stage else id
	return true


## v11 C19 보는 동네 id (배경·마을 그림을 고를 때). 고른 적 없거나 새 동네를 열면 돈 버는 동네.
## 장거리 의뢰 중 그림은 화면이 LongJob.job_id를 먼저 봄
static func view_map(state: GameState) -> String:
	return state.view_map if state.view_map != "" else MAP_IDS[mini(state.company_stage, MAP_IDS.size() - 1)]


## v11 C25 트럭 i의 보이는 동네 id (그림만: 돈·순위·집 수·단가는 모든 트럭이 회사 동네에서 그대로). i = 0은 view_map과 같음.
## 고른 적 없거나 새 동네를 열면 돈 버는 동네. 없는 트럭 번호면 트럭 0과 같음
static func truck_view_map(state: GameState, i: int) -> String:
	if i <= 0 or i >= state.trucks.size():
		return view_map(state)
	var id: String = state.truck(i).view_map
	return id if id != "" else MAP_IDS[mini(state.company_stage, MAP_IDS.size() - 1)]


## v11 C25 트럭 i의 보이는 동네를 id로 (연 동네만). i = 0은 set_view_map과 같음. 안 연 곳·모르는 id·없는 트럭이면 false (그대로)
static func set_truck_view_map(state: GameState, i: int, id: String) -> bool:
	if i == 0:
		return set_view_map(state, id)
	var k := MAP_IDS.find(id)
	if i < 0 or i >= state.trucks.size() or k < 0 or k > state.company_stage:
		return false
	state.truck(i).view_map = "" if k == state.company_stage else id
	return true


## 새 동네를 열면 모든 트럭의 보이는 동네도 새 동네로 (v11 C19, C25 트럭마다)
static func _reset_view_maps(state: GameState) -> void:
	state.view_map = ""
	for t: TruckState in state.trucks:
		t.view_map = ""


## 순위표에서 가장 큰 라이벌 시간당 매출 (자란 값. 라이벌이 없으면 0)
static func _top_rival(b: Balance, state: GameState) -> float:
	var top := 0.0
	for r in rival_sales(b, state):
		top = maxf(top, r)
	return top
