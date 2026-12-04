## 게임 상태: 돈, 스페어 엔진, 트럭들, 기사 레벨·창고·야간팀·퀘스트 진행, 화면에 띄울 알림.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙)
## 한 바퀴·배송·꺼둔 동안은 trip.gd, 강화 굴리기는 enhance.gd, 레벨은 driver.gd, 능력치는 ability.gd, 창고·야간팀은 depot.gd,
## 퀘스트는 quest.gd, 회사(대리점·보조 트럭·세금·순위)는 company.gd, 주간 방문(명장·마술사·보험사·부품상)은 visitor.gd, 미니게임은 minigame.gd에 있다.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const GameState = preload("res://scripts/core/game_state.gd")   # new_game()의 돌려주는 모양 표시용 (자기 자신)

## company_stage 값 (balance.json company.stages 순서). 2~는 업데이트용
const SOLO := 0
const AGENCY := 1
const CITY := 2                     ## v11 C56 3장 도시 (보조 트럭 기사 능력치를 찍을 수 있음)

var money: int = 0
var spares: int = 0                  ## 들고 있는 스페어 엔진
var spare_drop_carry: float = 0.0    ## 꺼둔 동안 스페어 평균값의 소수 나머지 (0 이상 1 미만)
var fuel_due: int = 0                ## 쌓인 기름값 (원, 모든 트럭. 외상 포함). 내 트럭 fuel_every_laps 바퀴마다 주유에서 냄 (v11 C4, Trip)
var fuel_debt: int = 0               ## fuel_due 중 외상 (주유 때 돈이 모자라 남은 것). 들어오는 배달 돈에서 먼저 갚음. 0 ~ fuel_due
var fuel_laps: int = 0               ## 지난 주유 뒤 내 트럭이 끝낸 바퀴 수 (0 ~ fuel_every_laps − 1)
var premium_spares: int = 0          ## 고급 스페어 엔진 (중고 부품상 선물, v7-bal). 퍼지면 premium_drop_to(+17)에서 재시작
var use_premium: bool = false        ## [고급 스페어 쓰기] 켜짐: 퍼질 때 고급을 먼저 씀 (enhance.gd)
var trucks: Array = []               ## TruckState들. 새 게임은 1대. 0 = 내 트럭, 1~ = 보조 트럭 (company.gd)

# --- v7a 회사 (company.gd). 전부 저장 ---
var company_stage: int = SOLO     ## 0 개인 기사, 1 대리점 (= 장 − 1, v11 C9: 2 = 3장 도시)
var today_day: int = -1           ## 오늘 집계가 어느 날 것인가 (현지 날짜 번호, Master.tick). -1 = 아직 모름 → 첫 tick에서 그날로
var today_sales: int = 0          ## 오늘 번 돈 (모든 트럭, 직원 몫·세금 떼기 전, 꺼둔 동안 포함)
var today_staff: int = 0          ## 오늘 직원 몫
var today_tax: int = 0            ## 오늘 세금
var rank_first_done: bool = false ## 어느 장이든 처음 1위 알림(rank_first)을 보냈나 (한 번만. 업적 "1위")
var rank_best: int = -1           ## v11 C35 지금 장에서 가장 높이 오른 순위 (1 = 1위). -1 = 모름 (새 게임·창업·도시 진출·옛 저장) → 다음 Company.check_rank_up이 지금 순위로 (보상 없음)
var chapter_week: int = -1        ## 지금 장을 시작한 주 (처음 켠 주 = 1장 시골 v11 C34·창업·도시 진출, Master.week_index, v9 라이벌 성장·v11 C9). -1 = 모름 → Master.tick이 그 주로

# --- v11 C8/C9 장 1위·엔딩 (Company.check_first·ending). 전부 저장 ---
var start_day: int = -1           ## 처음 켠 날 (현지 날짜 번호, Master.tick이 처음 채움. 옛 저장은 다음에 켠 날)
## 장(2~) → 그 장에서 처음 1위가 된 순간 { "day": today_day (−1 = 모름), "sales": 내 시간당 매출, "rival": 넘어선 가장 큰 라이벌 시간당 매출 }
var chapter_firsts: Dictionary = {}

# --- v7b 장거리 노선 (trip.gd). 전부 저장 ---
var long_laps: int = 0            ## 장거리로 출발한 바퀴 수 (모든 트럭, 켜 둔 동안만. 퀘스트용)
var long_unlocked: bool = false   ## 장거리 열림 알림을 보냈나 (한 번만)

# --- v11 C15 장거리 의뢰 (long_job.gd). 전부 저장 (형식 22) ---
var long_next: float = -1.0       ## 다음 의뢰 전화까지 남은 켜 둔 초 (-1 = 아직 안 굴림 → 다음 tick에서)
var long_ring: float = 0.0        ## 전화가 울리는 남은 초 (0 = 안 울림)
var long_left: float = 0.0        ## 의뢰가 끝나기까지 남은 켜 둔 초 (0 = 의뢰 없음). > 0이면 내 트럭 다음 바퀴부터 장거리 (Trip)
var long_bonus: int = 0           ## 이번 의뢰에서 쌓인 돈 (v11 C50: 내 트럭 번 돈 × 배수 = 평소 몫 + 덤, 원). 성공하면 한 번에 받고, 실패하면 전부 못 받음
var long_jobs: int = 0            ## 끝낸 의뢰 수 (할 일 "장거리 의뢰 N번 완료")
var long_offer: String = ""       ## v11 C17 울리는 전화의 의뢰 id (long_job.jobs, "" = 안 울림)
var long_job: String = ""         ## v11 C17 진행 중 의뢰 id ("" = 없음)
var long_mult: float = 1.0        ## v11 C17 진행 중 의뢰의 수익 배수 (받을 때 정해짐. v11 C50 쌓이는 돈 = 번 돈 × 이것, Trip)
# --- v11 C50 장거리 의뢰 셔플 백·운행 시간. 전부 저장 (형식 34) ---
var long_bag: Array = []          ## 이번 사이클에 아직 안 나온 맵 id (비면 다음 전화 때 새 사이클 = 전부)
var long_last: String = ""        ## 마지막으로 나온 맵 id (새 사이클 첫 맵은 이것과 다르게)
var long_offer_hours: int = 0     ## 울리는 의뢰의 운행 시간 (그 맵 hours 중 고른 것)
var long_hours: int = 0           ## 진행 중 의뢰의 운행 시간 (받을 때 정해짐. 화면 "받을 총수입"용)

# --- v11 C18 택배 보관함 (box.gd). 전부 저장 (형식 23) ---
var boxes: Array = []             ## 쌓인 상자 종류 (들어온 순서, Box.KINDS "brown"/"blue"/"gold")
var box_tickets: int = 0          ## 큐브 무료권 (세팅 돌리기 1번 = 1장, Setting.try_roll이 돈보다 먼저 씀)
var box_calls: int = 0            ## 명장 호출권 (쓰는 곳은 다음 지시서)
var box_book: Dictionary = {}     ## 택배 도감: 물건 id → 모은 수 (box.book.steps 맥스까지, v11 C22. 형식 26까지는 [id] = 1개씩)
var box_lost: String = ""         ## 기다리는 분실물 id ("" = 없음)
var box_lost_book: Array = []     ## 가진 분실물 id
var box_auto: bool = false        ## 자동 열기
var box_first: int = 0            ## 새 게임 첫 갈색: 0 아직 / 1 들어옴 (안 열음) / 2 열음

# --- v11 C65 부품 합성 (gear.gd). 전부 저장 (형식 39, 옛 저장 = 전부 순정·빈 부품함) ---
var gear_bag: Dictionary = {}     ## 부품함: 부품 id → [순정(안 씀), 스트리트, 스포츠, 레이싱, 프로토] 개수. 장착 등급 = 가진 가장 높은 등급
var gear_wanted: String = ""      ## 찾는 부품 ("" = 기본: json 순서로 졸업 안 한 첫 부품 = 적재함). Gear.wanted
var gear_clock: float = 0.0       ## 다음 드랍까지 쌓인 켜 둔 초 (꺼 둔 동안 = 창고 시간까지 × 야간팀 비율)
var gear_drops: int = 0           ## 지금까지 시계로 떨어진 수 (확정 지급 빼고). 간격표 칸을 고름 (C65 덧)
var gear_auto: bool = false       ## 자동 합성 (기본 꺼짐)
var gear_gift: bool = false       ## 확정 지급 (json fusion.gift) 을 받았나. 받은 뒤부터 드랍 시계가 돎
var fusions: int = 0              ## 합성한 수 (할 일 fusions)

# --- v11 C19 지도 (company.gd map_list·view_map). 전부 저장 ---
var view_map: String = ""         ## 보는 동네 id (그림만, Company.MAP_IDS). "" = 돈 버는 동네를 따라감
var map_opened: bool = false      ## 지도를 연 적 있나 (Quest.note_map_open, 할 일 map_open)

# --- v11 C20 처음 2시간 할 일에 쓰는 기록. 전부 저장 ---
var boxes_opened: int = 0         ## 연 상자 수 (Box.open, 자동 열기 포함)
var tickets_used: int = 0         ## 돌리기 무료권으로 돌린 수 (Setting.try_roll, v11 C24 할 일 tickets_used)
const LOGO_COUNT := 15            ## 고를 수 있는 회사 로고 수 (v11 C31, 그림 A3)
var logo: int = 0                 ## 내 회사 로고 0~14 (v11 C31, 고르는 화면 U55). 저장함
var minigames: int = 0            ## 끝낸 미니게임 수 (짐 싣기·지름길·복권, Minigame.apply_*)
var small_seconds: float = 0.0    ## 작은 창으로 켜 둔 초 (화면이 Quest.note_small로 알림)

# --- v7b 기업 계약 (contract.gd). 전부 저장 ---
var contracts: Array = []         ## 맺은 계약마다 시간당 금액 (int, 맺을 때 정해져 그대로). 길이 = 계약 수
var contract_carry: float = 0.0   ## 켜 둔 동안 계약 수입의 소수 나머지 (0 이상 1 미만)
var today_contract: int = 0       ## 오늘 매출(today_sales) 중 기업 계약 몫

# --- 기사 레벨 (driver.gd) ---
var driver_level: int = 1
var driver_xp: int = 0            ## 지금 레벨에서 쌓은 경험치
var ability_points: int = 0       ## 받은 포인트 (v5에서는 쌓이기만)
var reputation: int = 0           ## 만렙 뒤 경험치
var abilities: Dictionary = {}    ## 능력치 id → 찍은 포인트 (없으면 0). ability.gd

# --- v6b: 주간 배송 목표 (weekly.gd), 급송 전화 (rush.gd). 전부 저장 (보험 쿠폰은 v7-bal에서 지움) ---
var weekly_week: int = -1         ## 지금 진행이 어느 주 것인가 (Master.week_index). -1 = 아직 모름 → 첫 tick에서 그 주로
var weekly_parcels: int = 0       ## 이번 주 배송 수 (모든 트럭, 꺼둔 동안 포함)
var weekly_done: bool = false     ## 이번 주 보상을 받았나
var rush_enabled: bool = true     ## [설정] 급송 요청 전화 켜기/끄기
var rush_next: float = -1.0       ## 다음 벨까지 남은 초 (-1 = 아직 안 굴림 → 다음 tick에서)
var rush_ring: float = 0.0        ## 벨이 울리는 남은 초 (0 = 안 울림)
var rush_left: int = 0            ## 남은 급송 건수 (트럭 0 배송마다 −1)
var rush_route: float = 0.0       ## 이번 급송의 지름길 찾기 배수 (v11 C7). 0 = 아직 안 함 (Rush.accept가 0으로). 남은 급송 단가에 곱함 (Trip)

# --- v11 C7 미니게임 (minigame.gd). 전부 저장 ---
var load_ready_at: float = 0.0    ## 짐 싣기 퍼즐을 다시 할 수 있는 켜 둔 시간 (stats.seconds_on 기준 초)
var load_laps: int = 0            ## 적재량 버프가 남은 바퀴 (내 트럭. Trip._start_lap이 바퀴를 출발할 때 −1)
var load_bonus: float = 0.0       ## 그 버프의 적재량 +비율 (0.2 = +20%)
var scratch_day: int = -1         ## 중고 부품 복권을 긁은 방문 날 (visitor_day. 같으면 이 방문은 긁음)

# --- 명장 열림 (master.gd), 주간 방문 (v9 visitor.gd). active_bonus·visitor_today만 저장 안 함 ---
var active_bonus: String = ""     ## 명장이 와 있는 날 master_bonus, 아니면 "". 저장 안 함 (Visitor.tick이 채움). 효과는 안 봄 (아래 master_bonus)
var master_unlocked: bool = false ## +10 첫 달성으로 열림 (주간 방문 전부)
## 이번 주 명장이 왔으면 첫 보너스 id ("" = 아직 안 왔거나 명장 주가 아님. 주가 바뀌면 ""). v11 C32부터 셋 다 켜지고 효과는 Visitor.today만 봄.
## shortcut: 보너스 하나만 보여 주는 옛 화면(U54)이 안 깨지게 남긴 칸, 화면이 Visitor.master_bonuses_on으로 바꾸면(U56) active_bonus와 함께 지움
var master_bonus: String = ""
var visit_week: int = -1          ## visit_who를 굴린 주 (Master.week_index). 다르면 다음 tick에서 새 주로
var visit_who: String = ""        ## 이번 주 NPC id (Visitor.IDS). "" = 한 번도 안 굴림 → 처음 굴리는 주는 명장
var visit_weekday: int = -1       ## 예고 전화에서 고른 요일 (0 월 … 6 일). -1 = 안 고름
var visit_status: String = ""     ## "" 아직 / "visited" 방문 받음 / "no_show"·"no_call" 놓침 (Visitor.STATUSES)
var visit_cooldown: Dictionary = {}  ## 명장·마술사 id → 이 주(Master.week_index)까지 다시 안 뽑힘
var visit_cards: Array = []       ## 명함이 있는 NPC id (얻은 순서, 안 사라짐)
var visitor_today: String = ""    ## 오늘 와 있는 NPC id ("master" 포함), 없으면 "". 저장 안 함 (Visitor.tick이 채움)
var visitor_day: int = -1         ## 방문을 처리한 날짜 번호 (현지, 1970-01-01 = 0). 그날 0~24시 동안 와 있음
var repair_day: int = -1          ## v11 C54 보험사 수리 스위치를 켠 날짜 번호 (visitor_day와 같으면 그날 켜짐, Enhance.repair_on). -1 = 꺼짐

# --- 물류센터 (depot.gd) ---
var warehouse_level: int = 1
var night_level: int = 1
var depot_upgrades: Dictionary = {}   ## 물류센터 업그레이드 (v8a, upgrade.gd) id → 레벨 (없으면 0). 저장

# --- 퀘스트 (quest.gd)와 그 조건에 쓰는 기록 ---
var quest_index: int = 0          ## 지금 차례인 퀘스트 번호 (목록 길이면 다 끝남)
var quest_id: String = ""         ## quest_id_at번 차례의 퀘스트 id (Quest.check가 채움, "" = 다 끝남). 저장 (형식 14)
var quest_id_at: int = -1         ## quest_id를 적은 때의 quest_index. 번호를 직접 바꿨으면 달라짐 → 저장은 번호만
var parcels_total: int = 0        ## 지금까지 배송한 건수 (켜 둔 동안 + 꺼둔 동안)
var setting_rolls: int = 0        ## 세팅 돌린 횟수
var spares_bought: int = 0        ## 스페어를 산 개수
var parts_rolled: Dictionary = {} ## 부품 id → true (돌린 적 있는 부품)
var milestones_done: Array = []   ## 보너스를 이미 받은 강화 단계들

# --- v8a 랩핑 (wrap.gd), 통계·도감 (stats.gd), 업적 (achievement.gd). 전부 저장 ---
var wraps: Array = []             ## 가진 랩핑 id (산 것 + 업적 보상). 입힌 랩핑은 TruckState.wrap
var stats: Dictionary = {}        ## 다른 칸에 없는 통계 (Stats.COUNTERS: money_earned, seconds_on(소수), best_star, insured_saves, tips, master_visits). 없으면 0
var junk_seen: Dictionary = {}    ## 잡옵 도감: "옵션 id/등급" → 본 횟수 (세팅 결과에 나온 줄 수)
var junk_triples: Array = []      ## 한 결과에 같은 잡옵 3줄이 나온 칸 ("옵션 id/등급")
var achievements_done: Array = [] ## 달성한 업적 id (달성 순서)

var _events: Array = []           ## 화면에 띄울 알림 (저장 안 함). add_event로 쌓고 take_events로 꺼냄


## 트럭 1대(번호 0)짜리 새 상태
static func new_game() -> GameState:
	var s := GameState.new()
	s.trucks.append(TruckState.new())
	return s


func truck(i: int) -> TruckState:
	return trucks[i]


## 스페어 엔진은 언제든 고정가로 살 수 있다
## 지금 퍼졌을 때 쓸 수 있는 스페어 수: 보통 + ([고급 스페어 쓰기]가 켜져 있으면) 고급. "+18 이상은 스페어 1개" 조건에 씀
func usable_spares() -> int:
	return spares + (premium_spares if use_premium else 0)


func can_buy_spare(b: Balance) -> bool:
	return money >= b.spare_price   # = Economy.spare_price (economy.gd가 이 파일을 불러서 여기서는 안 부름)


## 돈을 내고 스페어 +1. 돈이 모자라면 아무것도 안 하고 false.
func buy_spare(b: Balance) -> bool:
	if not can_buy_spare(b):
		return false
	money -= b.spare_price
	spares += 1
	spares_bought += 1
	return true


## 알림 하나를 쌓는다 (driver.gd, quest.gd가 부름)
func add_event(event: Dictionary) -> void:
	_events.append(event)


## 쌓아 둔 알림을 순서대로 꺼내고 비운다. 화면이 프레임마다 부른다
##   { "type": "level_up", "level": int, "points": int } / { "type": "max_level" }
##   { "type": "helper_level_up", "truck": int, "level": int, "points": int } (v11 C56 보조 트럭 기사 레벨업: 조용한 알림. 만렙 알림 따로 없음 = level == 만렙)
##   { "type": "quest_done", "id": String, "xp": int, "money": int } / { "type": "milestone", "star": int, "xp": int }
##   { "type": "weekly_done", "money": int, "xp": int } / { "type": "rush_call" } / { "type": "rush_missed" } (v6b, 돈 보상은 v7-bal)
##   { "type": "master_unlocked" } (v6b)
##   { "type": "agency_founded" } / { "type": "helper_bought", "truck": int } / { "type": "rank_first" } (v7a)
##   { "type": "rank_up", "chapter": 장, "rank": 처음 오른 순위, "money": 받은 보상 (json 칸이 없으면 0) } (v11 C35. 한 번에 여러 칸 오르면 칸마다)
##   { "type": "long_unlocked" } (v7b: 대리점 + 처음 +10 → 장거리·터보 열림. 한 번만. v11 C15: 내 트럭만 = 의뢰 전화가 올 수 있게 됨. v11 C34b: 시골 +10부터 (터보는 그대로 대리점))
##   v11 C15 장거리 의뢰 (long_job.gd): { "type": "long_call" } / { "type": "long_call_missed" } /
##     { "type": "long_done", "bonus": int(배수 몫 번 돈), "pay": int(세금 뗀 내 돈) } / { "type": "long_failed", "reason": "quit"|"leave"|"give_up", "lost": int, "id" } /
##     { "type": "long_resumed", "id": String, "away": float(꺼져 있던 초) } (v11 C59 꺼졌다가 1시간 안에 켜서 의뢰를 이어 감)
##   v11 C18 택배 보관함 (box.gd): { "type": "box", "kind", "count"(꺼 둔 동안 여러 개면), "items"(자동 열기면 Box.open 내용) } / { "type": "lost_found", "id" }
##   { "type": "contract", "index": int, "hourly": int } (v7b: 기업 계약 체결. Contract.tick)
##   v9 주간 방문 (visitor.gd): { "type": "weekly_call", "who": String } (그 주 예고 전화) /
##     { "type": "visitor", "who": String, "gift": int(부품상 선물, 아니면 0), "bonus": String(명장 보너스 또는 "") } /
##     { "type": "visit_missed", "who": String, "reason": "no_call" | "no_show" } / { "type": "card", "who": String } (명함)
##   { "type": "achievement", "id": String, "wrap": String(보상 랩핑 id 또는 "") } (v8a: Achievement.check)
##   v11 C65 부품 합성 (gear.gd): { "type": "part_drop", "part", "grade", "gift": bool(확정 지급), "level_from", "level_to" (장착 등급, 처음 얻으면 오름) } (켜 둔 동안만. 꺼 둔 동안은 Trip.apply_offline 결과 "gear") /
##     { "type": "fusion_ready", "part", "grade": 재료 등급 (그 개수가 딱 fuse_n이 됨, 자동 합성 꺼졌을 때) } /
##     { "type": "fused", "part", "grade": 나온 등급, "level_from", "level_to", "stat", "value_from", "value_to", "gain": 회사 시간당 내 돈 +N } /
##     { "type": "part_graduated", "part" } / { "type": "part_sold", "part"("" = 다 졸업한 뒤 드랍), "count", "money" } / { "type": "wanted_changed", "part"("" = 다 졸업) }
func take_events() -> Array:
	var out := _events
	_events = []
	return out
