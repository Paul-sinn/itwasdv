## 게임 숫자(data/balance.json)를 읽고 검사한다.
## 묶음은 "trip"(한 바퀴·팁), "engine"(강화·스페어), "offline"(꺼둔 동안), "setting"(세팅 돌리기),
## "driver"(기사 레벨), "abilities"(기사 능력치), "depot"(창고·야간팀), "quests"(다음 할 일 목록),
## "special"(대형·VIP), "rush"(급송 전화), "weekly"(주간 배송 목표), "master"(주간 방문 열림 단계·명장 보너스),
## "company"(회사 단계·세금·대리점·보조 트럭·순위 v7a), "visitors"(주간 방문 쿨타임·뽑힐 무게·명함 v9/v9b, NPC 효과: 보험사·마술사·중고 부품상 v7-bal),
## "routes"(노선: 동네·시내 v7-bal C2, 장거리 v7b, 한 곳 상자 수·정차 배수 v9b, 돌발 상황 v9c), "contracts"(기업 계약 v7b),
## "depot_upgrades"(물류센터 업그레이드 v8a: 없어도 됨 → 기능 꺼짐), "wraps"(랩핑 v8a), "achievements"(업적 v8a),
## "minigame"(미니게임 v11 C7: 짐 싣기 퍼즐·지름길 찾기·중고 부품 복권).
##
## 쓰는 법:
##   var b := Balance.load_file()
##   if not b.is_ok(): (b.errors에 어디가 틀렸는지 적혀 있음 → 게임을 멈춘다)
extends RefCounted

const DEFAULT_PATH := "res://data/balance.json"

# 실수 계산 찌꺼기(0.1 + 0.2 = 0.30000000000000004 같은 것) 때문에 틀렸다고 하지 않게 두는 여유
const SUM_EPSILON := 1e-9

## 세팅 등급 수 (순정·스트리트·스포츠·레이싱·프로토타입). 이름은 번역 파일에 5개라 고정. 줄 수·확률 목록 길이를 이걸로 검사
const SETTING_GRADES := 5
const OPTION_KINDS := ["common", "own", "junk", "special"]   ## v11 C13 special = 특수 옵션 (레이싱 이상, 부품 등급 줄에서만, 한 부품 1줄)
const OPTION_NEEDS := ["boxes"]   ## v11 C13 옵션 "needs": 붙는 시스템 (boxes = 택배 보관함). v11 C18부터 뽑기에 들어감 (효과는 box.gd)
const QUEST_KINDS := ["parcels", "star", "setting_rolls", "setting_grade", "part_rolled", "spares_bought", "warehouse", "night", "level",
		"agency", "helpers", "long_jobs", "contracts", "abilities", "upgrades", "junk_book", "chapter", "rank", "map_open",
		"boxes_opened", "upgrades_bought", "minigames", "rolls", "small_minutes", "tickets_used", "fusions"]
## v11 C65 부품 합성 깡스탯 칸 (Gear.value): cargo 기본 적재 +건 (Trip.cargo), fare 단가 × (1 + 값) (Trip._unit),
## fuel 기름값 × (1 − 값) (Trip._fuel), drive 달리는 초 × (1 − 값) (Trip._drive_at), tip 팁 × (1 + 값) (Trip._tip)
const GEAR_STATS := ["cargo", "fare", "fuel", "drive", "tip"]
## 회사 단계 앞 두 개 (코드가 번호로 씀: GameState.company_stage 0 = 개인 기사, 1 = 대리점). 그 뒤 단계는 세율표 공개용
const STAGES_START := ["solo", "agency"]
## 기사 능력치 id (v5b). trip.gd가 이 id로 효과를 읽어서 json에 다 있어야 하고, 모르는 id는 막는다 (효과 없이 포인트만 먹지 않게)
const ABILITY_IDS := ["unload", "kind", "nego", "knowhow", "mech"]
## 출력 제한 배송 종류 (v6b). trip.gd가 이 id로 읽음
const SPECIAL_IDS := ["large", "vip"]
## 명장 보너스 (v7-bal에서 3개로). enhance.gd가 이 id로 효과를 읽어서 다 있어야 하고, 모르는 id는 막는다
const MASTER_BONUS_IDS := ["cost_cut", "success_mult", "double_step"]   ## v11 C30: destroy_cut 뺌, cost_cut 새
## 노선 id (v7-bal C2, v7b "long", v11 C9 "downtown" = 3장 도시). trip.gd가 이 id로 읽어서 json에 다 있어야 함
const ROUTE_IDS := ["town", "city", "downtown", "long"]
## 주간 방문 NPC id (visitor.gd IDS와 같음, v9b 뽑힐 무게). visitor.gd가 balance.gd를 불러서 여기서는 거꾸로 못 부름
const VISITOR_IDS := ["master", "magician", "insurer", "dealer"]
## 물류센터 업그레이드 id (v8a, upgrade.gd IDS와 같음). trip.gd가 이 id로 읽어서 묶음이 있으면 다 있어야 함
const UPGRADE_IDS := ["zone", "sort", "box"]
## 업적 조건 종류 (v8a). achievement.gd가 이 kind로 지금 값을 읽음
## v9: setting_rolls·abilities·upgrades (퀘스트와 같은 값), quest_done (그 업적의 "quest" 퀘스트를 끝냈나: 튜토리얼 완료)
## v11 C38 엔진 구간 덤 칸 (Tier): cargo 기본 적재 +건, income 단가 +%, enhance_cut 강화비 −%, overboost 오버부스트 확률 +, long_job 글만 (장거리 의뢰는 지금 규칙)
const TIER_PERKS := ["cargo", "income", "enhance_cut", "overboost", "long_job"]
const ACHIEVEMENT_KINDS := ["parcels", "best_star", "destroys", "insured_saves", "setting_grade", "junk_triples", "junk_book", "level",
		"agency", "helpers", "contracts", "master_visits", "rank_first", "setting_rolls", "abilities", "upgrades", "quest_done", "proto_set"]

## 읽기/검사에서 나온 문제들. 비어 있으면 정상.
var errors: PackedStringArray = PackedStringArray()

# --- trip (한 바퀴) ---
var unit_price: int             ## 배송 1건 단가 (원)
var base_cargo: int             ## 한 바퀴에 싣는 개수 N
var road_length: float          ## 한 바퀴 도로 길이 (칸). 출력 1 = 1초에 1칸
var load_seconds: float         ## 물류센터에서 싣는 시간 (초)
var stop_seconds: float         ## 집 앞 정차 시간 (초)
var fuel_rate: float            ## 기름값 = 단가의 몇 % (0.1 = 10%)
var maint_rate: float           ## 정비비 = 단가의 몇 %
var tip_base_chance: float      ## 배송 1건마다 팁이 나올 기본 확률 (친절 포인트가 더해짐)
var tip_rate: float             ## 팁 = (협상이 적용된) 단가 × tip_rate. 기름값·정비비 안 뗌
var fuel_every_laps: int       ## 주유: 내 트럭이 이 바퀴 수를 끝낼 때마다 쌓인 기름값(GameState.fuel_due)을 한꺼번에 냄 (v11 C4)
var unload_zero_at: float      ## v11 C14 상하차 줄임 합(능력치 + 큐브 + 잡옵)이 이 이상이면 싣기·정차 0초 (Trip.unload_zero)
var power_on_unload: float = 0.0   ## v11 C44 싣기·정차 초 × (base_power ÷ 지금 출력)^이것. 없거나 0 = 옛 규칙 (출력은 달리기만)

# --- engine ---
var max_star: int               ## 최대 강화 단계
var base_power: int             ## +0 엔진 출력
var power_gain: PackedInt64Array    ## power_gain[단계] = 그 단계에서 한 단계 오를 때 느는 출력
var success: PackedFloat64Array     ## success[단계] = 그 단계에서 강화 성공 확률
var destroy: PackedFloat64Array     ## destroy[단계] = 그 단계에서 퍼질 확률 (0보다 크면 스페어가 있어야 누름)
var broken_drop_to: int         ## 퍼지면 내려가는 단계
var cost: PackedInt64Array      ## cost[단계] = 그 단계에서 강화 1번 기본 비용 (원, v11 C5 단계별 표. 예전 cost_base × cost_mult^단계)
var spare_price: int            ## 스페어 엔진 가격 (고정 금액, 원)
var spare_drop_chance: float    ## 배송 1건마다 스페어 엔진 +1 확률
## v11 C38 엔진 구간 보너스 (Tier): [{ "star": 구간 단계, 덤 칸(TIER_PERKS): 값 }] 단계 오름차순. json engine.tiers, 없으면 [] = 구간 없음 (숫자는 사용자 허락 뒤에 json에)
var engine_tiers: Array = []

# --- offline (꺼둔 동안). 쌓이는 시간·비율은 depot (창고·야간팀 레벨) ---
var offline_ignore_under_seconds: float   ## 이보다 짧게 꺼 뒀으면 꺼둔 동안 계산을 안 함

# --- driver (기사 레벨) ---
var driver_max_level: int
var driver_base_xp: float               ## 다음 레벨까지 = round(base_xp × 레벨 ^ exponent)
var driver_exponent: float
var driver_points_per_level: int        ## 레벨업마다 포인트
var driver_bonus_points_every_10: int   ## 오른 레벨이 10의 배수면 더 주는 포인트
var driver_xp_per_parcel: int           ## 켜 둔 동안 배송 1건 경험치
var driver_star_milestones: PackedInt64Array   ## 처음 닿으면 보너스 경험치를 주는 강화 단계들 (오름차순)
var driver_star_milestone_xp: int
var helper_xp_mult: float               ## v11 C58 보조 트럭 기사가 받는 경험치 = 내 기사 경험치 × 이것 (켜 둔 동안·꺼 둔 동안. 소수는 그 트럭 driver_xp_carry)

# --- abilities (기사 능력치 v5b) ---
var ability_ids: Array[String] = []   ## json 순서
var abilities: Dictionary = {}        ## id → { "per_point": float, "max_points": int }

# --- special (출력 제한 배송 v6b): "large" / "vip" → { "unlock_star": int, "pay_mult": float, "share": float } ---
var special: Dictionary = {}

# --- rush (급송 요청 전화 v6b) ---
var rush_min_minutes: float     ## 벨 간격 최소 (분)
var rush_max_minutes: float     ## 벨 간격 최대 (분)
var rush_ring_seconds: float    ## 벨이 울리는 시간 (초). 이 안에 받아야 함
var rush_parcels: int           ## 받으면 트럭 0의 다음 몇 건
var rush_pay_mult: float        ## 그 배송 단가 몇 배
# --- long_job (장거리 의뢰 전화 v11 C15) ---
var long_every_min_hours: float ## 다음 의뢰 전화까지 켜 둔 시간 최소 (시간)
var long_every_max_hours: float ## 최대 (그 사이 고르게)
var long_ring_seconds: float    ## 전화가 울리는 시간 (초). 이 안에 받아야 함
var long_resume_grace_seconds: float   ## v11 C59 의뢰 중 꺼졌다가 이 초 안에 다시 켜면 멈춘 자리에서 이어 감 (LongJob.resume)
# --- box (택배 보관함 v11 C18, box.gd) [초안] ---
const BOX_KINDS := ["brown", "blue", "gold"]   ## 갈색(반송) / 파란 테이프(희귀) / 황금
const BOX_ITEMS := ["money", "junk", "ticket", "spare", "wrap", "master_call"]   ## 상자 안 내용 종류
const BOX_STOP_MAPS := ["rural", "suburb", "downtown"]   ## box.per_stop 장 id (company.chapters id = Company.MAP_IDS 순서)
var box_cap: int                ## 보관함 한도 (넘치면 가장 오래된 갈색부터 열어 돈으로)
var box_first: Dictionary = {}  ## 새 게임 첫 갈색 { "parcels": 내 트럭 배송 이 수에, "tickets": 처음 여는 상자의 무료권 수 (v11 C24 내용은 이것만) }
## 종류 → { "per_hour": 배송 1시간(켜 둔 1시간 = 1, 꺼 둔 1시간 = 야간팀 비율)에 오는 평균 수,
##   "items": [{ "type": BOX_ITEMS, "weight": 뽑힐 무게, "amount": [최소, 최대] (무료권·스페어·호출권 수), "minutes": [최소, 최대] (돈 = 시간당 × 분,
##   잡동사니·랩핑은 이미 있거나 없을 때 그 돈) }] }. 상자 하나에 내용 하나
var box_kinds: Dictionary = {}
var box_lost: Dictionary = {}   ## 분실물 { "per_hour", "return_minutes": 돌려주면 시간당 × 분, "return_xp": 경험치, "items": PackedStringArray }
## v11 C18b 집마다 드롭률 [초안, 허락 전이라 json에 아직 없음]. json box.per_stop이 있으면 { "rural"/"suburb"/"downtown": 내 트럭이 서는 집마다
##   상자가 걸릴 확률 (지금 장), "weights": { "brown", "blue", "gold", "lost": 걸리면 종류를 뽑는 무게 } }. 없으면 {} = 옛 규칙 (per_hour)
var box_per_stop: Dictionary = {}
var box_offline_rate: float = 0.0   ## per_stop일 때 꺼 둔 동안 = 켜 둔 × 이것 (야간팀 비율 대신, 사용자 2026-11-24: 0.5). json box.offline_rate
var box_junk: PackedStringArray ## 도감 잡동사니 id (v11 C22 택배 도감 물건 20종)
## v11 C22 택배 도감 { "steps": [1, 5, 10, 30] 단계마다 모을 수 (오름차순), "drop_per_step": 앞 단계(맥스 말고) 하나마다 상자 드롭률 +,
##   "gold_per_max": 맥스 단계 하나마다 황금 상자 무게 +, "sets": [ { "step": 1~단계 수 (20종 전부 이 단계), "reward": 보상 id } ] } [초안]
var box_book_rule: Dictionary = {}
var box_wraps: PackedStringArray ## 상자에서 나오는 랩핑 id (json wraps에 있는 것. 비었거나 다 가졌으면 돈)
## v11 C65 부품 합성 (json fusion, 없으면 {} = 합성 없음: 드랍·깡스탯 0). Gear가 읽음
##   fusion_parts { 부품 id (setting.parts 중): { "stat": GEAR_STATS 하나, "values": [순정 0, 스트리트, 스포츠, 레이싱, 프로토] } } (json 순서 = 찾는 부품 기본 차례)
var fusion_parts: Dictionary = {}
## 드랍 간격표 (C65 덧): [[지금까지 떨어진 수 이상, 다음 드랍까지 켜 둔 분], …] 떨어진 수 오름차순, 첫 칸 0 (처음엔 잦게, 점점 느리게)
var fusion_drop_steps: Array = []
var fusion_grades: Dictionary = {}         ## 장 id → 떨어지는 등급 확률 [순정 0, 스트리트, 스포츠, 레이싱, 프로토 0] (합 1)
var fusion_fuse_n: int = 3                 ## 같은 부품·같은 등급 이만큼 → 다음 등급 1개
var fusion_wanted_share: float = 0.5       ## 떨어지는 부품 중 찾는 부품 몫 (나머지는 다른 부품에 고르게)
var fusion_sell_minutes: PackedFloat64Array ## 등급마다 팔 때 = 회사 시간당 내 돈 × 분 (졸업한 부품의 남은 것·다 졸업한 뒤 떨어지는 것)
var fusion_gift: Dictionary = {}           ## 확정 지급 { "quest": 이 할 일을 끝내면, "part", "grade", "n" }. 드랍 시계도 이 할 일 뒤부터
## v11 C50 의뢰 맵 목록 (json 순서) [{ "id": 지역 id, "hours": 운행 시간 후보 [시간, …] (그중 고르게), "mult": 총수입 배수 }].
## 맵은 셔플 백 (LongJob._pick: 한 사이클에 맵마다 한 번, 사이클 경계 안 겹침)
var long_jobs: Array = []

# --- minigame (미니게임 v11 C7: minigame.gd. 숫자는 [초안]) ---
var mini_load_w: int                    ## 짐 싣기 판 가로 칸
var mini_load_h: int                    ## 짐 싣기 판 세로 칸
var mini_load_pieces: PackedInt64Array  ## [최소, 최대] 조각 수 (판마다 고르게)
var mini_load_limit: float              ## 제한 초 (화면이 셈)
var mini_load_cooldown: float           ## 쿨타임 (켜 둔 초. json은 분)
var mini_load_laps: int                 ## 적재량 버프가 가는 바퀴 수 (내 트럭)
var mini_load_tiers: Array              ## [[점수 이상, 적재량 +비율], …] 높은 점수부터. 어디에도 안 닿으면 버프 없음
var mini_route_w: int                   ## 지름길 격자 가로 칸
var mini_route_h: int                   ## 지름길 격자 세로 칸
var mini_route_points: int              ## 들를 집 수
var mini_route_tiers: Array             ## [[최단의 몇 배 이하, 급송 보상 배수], …] 짧은 쪽부터. 어디에도 안 닿으면 1.0
var mini_scratch_cards: int             ## 복권 장 수
var mini_scratch_prizes: Array = []     ## [{ "kind": "money", "minutes": float } 또는 { "kind": "spare", "count": int }, + "chance": float] 확률 합 1

# --- weekly (주간 배송 목표 v6b) ---
var weekly_target: int          ## 한 주 배송 목표 (모든 트럭, 꺼둔 동안 포함)
var weekly_xp: int              ## 달성 보상 경험치
var weekly_reward_hours: float  ## 달성 보상 돈 = 그 순간 시간당 내 돈 × 이 시간 (v7-bal: 24 = 하루치)

# --- master (주간 방문 열림 단계·명장 보너스. v6b 명장, v9 주간 방문) ---
var master_unlock_star: int             ## 이 단계를 처음 달성하면 열림 (특별 NPC도 같이: visitor.gd)
var master_bonuses: Dictionary = {}     ## 보너스 id → 수치 (cost_cut 0.2 = 엔진 강화 비용 × 0.8, success_mult 1.2배, double_step 10%)
var master_bonus_ids: Array[String] = []   ## json 순서 (v11 C32: 명장 날 셋 다 켜짐, Visitor.master_bonuses_on이 이 순서로)

# --- visitors (주간 방문 v9: visitor.gd. NPC 효과는 v7-bal 그대로) ---
var visitor_cooldown_weeks: PackedInt64Array   ## [최소, 최대]: 명장·마술사가 뽑히면 그 주 + 이 사이(고르게)째 주까지 다시 안 뽑힘
var visitor_weights: Dictionary = {}    ## NPC id → 그 주에 뽑힐 무게 (v9b: 쿨타임이 아닌 NPC 중 무게 비율로. 명장·마술사 3, 보험사·부품상 1)
var visitor_card_per_day: float         ## 놓친(no_show) 주에 켜 둔 24시간마다 그 NPC 명함이 나올 확률 (v9b: 켜 둔 t초 → 1 − (1 − 이것)^(t ÷ 86400))
var repair_mult: float                  ## v11 C54 보험사 수리비 = min(그 단계 기본 강화 비용 × 이것, 다시 올라오는 평균 값 × repair_cap_share) (Economy.repair_cost)
var repair_cap_share: float             ## v11 C54 위 식의 상한 몫 (다시 올라오는 평균 값 Economy.climb_back_cost에 곱함)
var magician_up_mult: float             ## 마술사 날 세팅 등급업 확률 × 이것 (최대 1)
var dealer_premium_spares: int          ## 중고 부품상이 주는 고급 스페어 수
var premium_drop_to: int                ## 고급 스페어를 쓰고 퍼지면 이 단계로

## 노선 id → { "price_mult": 단가 ×, "road_mult": 도로 길이 ×, "stops_mult": 한 바퀴 싣는 수(건수)·싣는 시간 × } (모두 > 0)
##   + v9b "boxes_per_stop": 한 곳에서 내리는 상자 수 (서는 곳 = 건수 ÷ 이것, 올림. json에 없으면 1),
##     "stop_time_mult": 한 곳 정차 시간 × (없으면 1.0). 장거리 5개·2배 → 멈춰 있는 시간 합 = 시내의 40%
##   + v11 C49 "boost_legs": 오버부스트를 굴리는 구간 수 (한 바퀴 길을 같게 나눔, 1 이상 정수. 없으면 1 = 바퀴마다 한 번)
## json에 있을 때만 (v7b): "xp_per_parcel" 내 트럭 배송 1건 경험치 (없으면 동네·시내 규칙), "unlock_star" 그 트럭이 이 단계부터 (없으면 0)
## v9c "incidents": 돌발 상황 id → { "chance": 바퀴 출발 때 걸릴 확률 0~1, "seconds": 늦어지는 초 ≥ 0 } (json 순서. 없으면 {} = 없음)
var routes: Dictionary = {}
const MAX_BOOST_LEGS := 12   ## v11 C49 구간 수 위 끝 (저장 boost_legs 길이도 이것까지)

## 물류센터 업그레이드 (v8a: upgrade.gd). id → { "per_level": float, "prices": PackedInt64Array (길이 = 최고 레벨) }. 묶음이 없으면 {} (꺼짐)
var depot_upgrades: Dictionary = {}

## 랩핑 (v8a: wrap.gd). json 순서. { "id": String, "price": int (보상용이면 -1), "achievement": String (구매용이면 "") }
var wraps: Array = []
## 업적 (v8a: achievement.gd). json 순서. { "id": String, "kind": String, "target": int, "quest": String (quest_done만, 아니면 "") }
var achievements: Array = []

# --- contracts (기업 계약 v7b: contract.gd). [k] = k번째 계약 (길이 = 맺을 수 있는 계약 수) ---
var contract_reputation: PackedInt64Array   ## 그 계약이 맺어지는 회사 평판 (오름차순)
var contract_shares: PackedFloat64Array     ## 맺는 순간 순위 매출(Company.hourly_sales) × 이 비율 = 그 계약 시간당 금액

# --- company (회사 단계 v7a). [단계] 0 개인 기사 / 1 대리점 / 2~ 업데이트용 (세율표 공개만) ---
var company_stages: PackedStringArray     ## 단계 id ("solo", "agency", …)
var tax_rates: PackedFloat64Array         ## [단계] = 번 돈에서 떼는 세금 비율
var agency_price: int                     ## 대리점 창업 가격
var staff_share: float                    ## 보조 트럭이 번 돈에서 떼는 직원 몫 비율
var helper_prices: PackedInt64Array       ## [이미 산 보조 트럭 수] = 다음 보조 트럭 값 (길이 = 살 수 있는 보조 트럭 수)
var city_xp_per_parcel: int               ## 대리점(시내) 뒤 내 트럭 배송 1건 경험치
## v11 C9 장 (Company.chapter): [k] = k+1장 = 회사 단계 k. { "id": String, "stage": int (= k), "route": 그 장 기본 노선 id,
##   "helpers": 그 장까지 살 수 있는 보조 트럭 수 (helper_prices 길이까지), "rivals": PackedFloat64Array 순위표 라이벌 시간당 매출 (오름차순, 다 자란 값, 1장 시골도 v11 C34),
##   "rival_trucks": PackedInt64Array 라이벌마다 보이는 트럭 수 (표시용), "rival_names": PackedStringArray 라이벌 이름 번역 키 }
var chapters: Array = []
var rival_growth: float                   ## 장을 시작한 주부터 라이벌 매출이 매주 × (1 + 이것) (복리, v9 Company.rival_sales)
var rival_growth_weeks: int               ## 장 시작 뒤 이 주 수만큼 자라고 rivals 값에서 멈춤 (시작한 주 = rivals ÷ (1 + rival_growth)^이것, v9 C4)
var rival_wobble: PackedFloat64Array      ## [최소, 최대]: 다 자란 뒤 매주 라이벌마다 ± 이 사이 (v9b. 평균은 다 자란 값 그대로, Company.rival_sales)
## v11 C35 순위 보상: 장마다 처음 그 순위에 오르면 그 순위에 있던 라이벌 시간당 매출 × 이 시간 (Company.rank_reward). 1위는 top.
## json company.rank_reward_hours·rank_reward_top_hours. 없으면 0 = 보상 없음 (v11 C36 json 0.5시간 · 1위 2시간, 사용자 허락 2026-11-28)
var rank_reward_hours: float = 0.0
var rank_reward_top_hours: float = 0.0

# --- depot (창고 확장·야간 배송팀). [레벨-1] ---
var warehouse_hours: PackedFloat64Array   ## 꺼둔 동안 쌓이는 최대 시간
var warehouse_prices: PackedInt64Array    ## [지금 레벨-1] = 다음 레벨 가격 (길이 = 레벨 수 − 1)
var warehouse_max_level_solo: int         ## 대리점 전에 살 수 있는 최고 창고 레벨
var night_rates: PackedFloat64Array       ## 꺼둔 동안 버는 비율 (켜 둔 때의 몇 배)
var night_prices: PackedInt64Array

# --- quests (다음 할 일. 순서대로 하나씩) ---
var quests: Array = []   ## { "id": String, "kind": String, "target": int, "part": String("" = 없음), "xp": int, "money": int }

# --- setting (세팅 돌리기). [등급]은 0 순정 ~ 4 프로토타입 ---
var lines_by_grade: PackedInt64Array    ## [등급] = 줄 수
var up_chance: PackedFloat64Array       ## [등급] = 한 등급 오를 확률 (최고 등급 칸은 없음)
var ceiling: PackedInt64Array           ## [등급] = 천장. 이 횟수째 돌리기는 무조건 등급업 (최고 등급 칸은 없음). 0 = 천장 없음 (확률로만 오름)
var roll_cost: PackedInt64Array         ## [등급] = 돌리기 1번 비용 (원)
var fuel_cut_cap: float                 ## 기름값 절감 합의 상한
var maint_cut_cap: float                ## 정비비 감소 합의 상한 (기름값과 따로, v7-bal)
var engine_guard_cap: float             ## 엔진 보호 합의 상한
var overboost_mult: float               ## 오버부스트: 걸린 바퀴 내내 운전 속도 몇 배
## shortcut: v11 C13에서 휴게소 패스를 지웠지만 화면 setting_tab.gd가 아직 이 이름을 읽어서 0으로 남김. U23이 화면에서 지우면 같이 지움
var rest_pass_cap: float = 0.0
var line_keep_chance: float             ## v11 C11 둘째·셋째 줄이 부품 등급으로 나올 확률 (아니면 한 단계 아래. 첫째 줄은 늘 부품 등급)
var junk_share: float                   ## v11 C13 잡옵 한 줄 = 짝 옵션("pair") 같은 등급 값 × 이것
var jackpot_mult: float                 ## v11 C13 특수 "잭팟 택배"가 터진 배송 1건의 운임 배수
var bundle_mult: float                  ## v11 C51 묶음 배송이 터진 집의 배송 돈 배수 (setting.bundle_mult)
var setting_builds: Array = []          ## v11 C13 졸업 "build" 조합: [{ "id": String, "lines": { 옵션 id: 줄 수 } }] (합 = 3줄)
var setting_parts: Dictionary = {}      ## 부품 id → { "unlock_star": int, "unlock_stage": int, "options": PackedStringArray (json 순서),
                                        ##   "weights": { 옵션 id: 그 부품에서 쓰는 가중치 } (v11 C14 json "weights", 없는 옵션은 옵션 weight) }
                                        ## json "unlock": 회사 단계 id (없으면 처음부터 = 0), "unlock_star" 없으면 0
var setting_options: Dictionary = {}    ## 옵션 id → { "kind": String, "weight": float, "values": PackedFloat64Array (잡옵 = 짝 값 × junk_share, v11 C13),
                                        ##   "route": "" / "long" / "city" (v9c 노선 꼬리표, 없으면 ""), "after": 회사 단계 번호 (v9c json "after":
                                        ##   단계 id. 그 단계 전에는 굴려도 안 뜸, 없으면 0),
                                        ##   "pair": 잡옵의 짝 옵션 id (v11 C13, 잡옵 말고는 ""), "needs": "" / "boxes" (v11 C13, 그 시스템 전엔 안 뜸) }


func is_ok() -> bool:
	return errors.is_empty()


## 파일에서 읽는다. 파일이 없거나 JSON이 깨졌거나 숫자가 틀리면 errors에 이유가 들어간다.
static func load_file(path: String = DEFAULT_PATH) -> RefCounted:
	if not FileAccess.file_exists(path):
		var b = new()
		b.errors.append("%s 파일이 없음" % path)
		return b
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		var b = new()
		b.errors.append("%s 파일을 열 수 없음 (오류 %d)" % [path, FileAccess.get_open_error()])
		return b
	var b = from_text(f.get_as_text())
	for i in b.errors.size():
		b.errors[i] = "%s: %s" % [path, b.errors[i]]
	return b


## JSON 글자에서 읽는다.
static func from_text(text: String) -> RefCounted:
	var json := JSON.new()
	if json.parse(text) != OK:
		var b = new()
		b.errors.append("JSON 형식이 깨짐 (%d번째 줄: %s)" % [json.get_error_line() + 1, json.get_error_message()])
		return b
	if typeof(json.data) != TYPE_DICTIONARY:
		var b = new()
		b.errors.append("맨 바깥이 { } 묶음이 아님")
		return b
	return from_dict(json.data)


## 이미 읽은 묶음(Dictionary)에서 읽는다. 테스트에서 일부러 틀린 숫자를 넣어볼 때도 쓴다.
static func from_dict(d: Dictionary) -> RefCounted:
	var b = new()
	b.errors = validate(d)
	if not b.errors.is_empty():
		return b
	var trip: Dictionary = d["trip"]
	var engine: Dictionary = d["engine"]
	var offline: Dictionary = d["offline"]
	b.unit_price = int(trip["unit_price"])
	b.base_cargo = int(trip["base_cargo"])
	b.road_length = float(trip["road_length"])
	b.load_seconds = float(trip["load_seconds"])
	b.stop_seconds = float(trip["stop_seconds"])
	b.fuel_rate = float(trip["fuel_rate"])
	b.maint_rate = float(trip["maint_rate"])
	b.tip_base_chance = float(trip["tip_base_chance"])
	b.tip_rate = float(trip["tip_rate"])
	b.fuel_every_laps = int(trip["fuel_every_laps"])
	b.unload_zero_at = float(trip["unload_zero_at"])
	b.power_on_unload = float(trip.get("power_on_unload", 0.0))   # v11 C44 (없으면 0)
	b.max_star = int(engine["max_star"])
	b.base_power = int(engine["base_power"])
	b.power_gain = PackedInt64Array(engine["power_gain"])
	b.success = PackedFloat64Array(engine["success"])
	b.destroy = PackedFloat64Array(engine["destroy"])
	b.broken_drop_to = int(engine["broken_drop_to"])
	b.cost = PackedInt64Array(engine["cost"])
	b.spare_price = int(engine["spare_price"])
	b.spare_drop_chance = float(engine["spare_drop_chance"])
	for tier in engine.get("tiers", []):   # v11 C38 (없으면 구간 없음)
		var t: Dictionary = {}
		for k in tier:
			t[k] = int(tier[k]) if k == "star" else float(tier[k])
		b.engine_tiers.append(t)
	b.offline_ignore_under_seconds = float(offline["ignore_under_seconds"])
	var driver: Dictionary = d["driver"]
	b.driver_max_level = int(driver["max_level"])
	b.driver_base_xp = float(driver["base_xp"])
	b.driver_exponent = float(driver["exponent"])
	b.driver_points_per_level = int(driver["points_per_level"])
	b.driver_bonus_points_every_10 = int(driver["bonus_points_every_10"])
	b.driver_xp_per_parcel = int(driver["xp_per_parcel"])
	b.driver_star_milestones = PackedInt64Array(driver["star_milestones"])
	b.driver_star_milestone_xp = int(driver["star_milestone_xp"])
	b.helper_xp_mult = float(driver["helper_xp_mult"])
	for id in d["abilities"]:
		var ab: Dictionary = d["abilities"][id]
		b.ability_ids.append(id)
		b.abilities[id] = { "per_point": float(ab["per_point"]), "max_points": int(ab["max_points"]) }
	for k in SPECIAL_IDS:
		var sp: Dictionary = d["special"][k]
		b.special[k] = { "unlock_star": int(sp["unlock_star"]), "pay_mult": float(sp["pay_mult"]), "share": float(sp["share"]) }
	var rush: Dictionary = d["rush"]
	b.rush_min_minutes = float(rush["min_minutes"])
	b.rush_max_minutes = float(rush["max_minutes"])
	b.rush_ring_seconds = float(rush["ring_seconds"])
	b.rush_parcels = int(rush["parcels"])
	b.rush_pay_mult = float(rush["pay_mult"])
	var lj: Dictionary = d["long_job"]
	b.long_every_min_hours = float(lj["every_hours"][0])
	b.long_every_max_hours = float(lj["every_hours"][1])
	b.long_ring_seconds = float(lj["ring_minutes"]) * 60.0
	b.long_resume_grace_seconds = float(lj["resume_grace_seconds"])
	for j: Dictionary in lj["jobs"]:
		b.long_jobs.append({ "id": str(j["id"]), "hours": PackedInt64Array(j["hours"].map(func(h): return int(h))), "mult": float(j["mult"]) })
	var bx: Dictionary = d["box"]
	b.box_cap = int(bx["cap"])
	b.box_first = { "parcels": int(bx["first"]["parcels"]), "tickets": int(bx["first"]["tickets"]) }
	for k: String in BOX_KINDS:
		var items := []
		for it: Dictionary in bx["kinds"][k]["items"]:
			var am: Array = it.get("amount", [0, 0])
			var mi: Array = it.get("minutes", [0, 0])
			items.append({ "type": str(it["type"]), "weight": float(it["weight"]), "amount": [int(am[0]), int(am[1])],
					"minutes": [float(mi[0]), float(mi[1])] })
		b.box_kinds[k] = { "per_hour": float(bx["kinds"][k]["per_hour"]), "items": items }
	b.box_lost = { "per_hour": float(bx["lost"]["per_hour"]), "return_minutes": float(bx["lost"]["return_minutes"]),
			"return_xp": int(bx["lost"]["return_xp"]), "items": PackedStringArray(bx["lost"]["items"]) }
	b.box_junk = PackedStringArray(bx["junk"])
	if bx.has("per_stop"):   # v11 C18b 집마다 드롭률 (없으면 옛 per_hour 규칙)
		b.box_per_stop = { "weights": {} }
		for id: String in BOX_STOP_MAPS:
			b.box_per_stop[id] = float(bx["per_stop"][id])
		for k: String in BOX_KINDS + ["lost"]:
			b.box_per_stop["weights"][k] = float(bx["per_stop"]["weights"][k])
		b.box_offline_rate = float(bx["offline_rate"])
	var bk: Dictionary = bx["book"]
	b.box_book_rule = { "steps": PackedInt64Array(bk["steps"]), "drop_per_step": float(bk["drop_per_step"]), "gold_per_max": float(bk["gold_per_max"]),
			"sets": bk["sets"].map(func(x): return { "step": int(x["step"]), "reward": str(x["reward"]) }) }
	b.box_wraps = PackedStringArray(bx["wraps"])
	if d.has("fusion"):   # v11 C65 부품 합성 (없으면 합성 없음)
		var fu: Dictionary = d["fusion"]
		for part: String in fu["parts"]:
			b.fusion_parts[part] = { "stat": str(fu["parts"][part]["stat"]), "values": PackedFloat64Array(fu["parts"][part]["values"]) }
		b.fusion_drop_steps = fu["drop_steps"].map(func(x): return [int(x[0]), float(x[1])])
		for id: String in BOX_STOP_MAPS:
			b.fusion_grades[id] = PackedFloat64Array(fu["grade_chances"][id])
		b.fusion_fuse_n = int(fu["fuse_n"])
		b.fusion_wanted_share = float(fu["wanted_share"])
		b.fusion_sell_minutes = PackedFloat64Array(fu["sell_minutes"])
		var g: Dictionary = fu["gift"]
		b.fusion_gift = { "quest": str(g["quest"]), "part": str(g["part"]), "grade": int(g["grade"]), "n": int(g["n"]) }
	var mg: Dictionary = d["minigame"]
	b.mini_load_w = int(mg["load"]["w"])
	b.mini_load_h = int(mg["load"]["h"])
	b.mini_load_pieces = PackedInt64Array(mg["load"]["pieces"])
	b.mini_load_limit = float(mg["load"]["limit_seconds"])
	b.mini_load_cooldown = float(mg["load"]["cooldown_minutes"]) * 60.0
	b.mini_load_laps = int(mg["load"]["laps"])
	b.mini_load_tiers = mg["load"]["tiers"].map(func(t): return [float(t["score"]), float(t["bonus"])])
	b.mini_route_w = int(mg["route"]["w"])
	b.mini_route_h = int(mg["route"]["h"])
	b.mini_route_points = int(mg["route"]["points"])
	b.mini_route_tiers = mg["route"]["tiers"].map(func(t): return [float(t["within"]), float(t["mult"])])
	b.mini_scratch_cards = int(mg["scratch"]["cards"])
	for pz: Dictionary in mg["scratch"]["prizes"]:
		var prize := { "kind": pz["kind"], "chance": float(pz["chance"]) }
		if pz["kind"] == "money":
			prize["minutes"] = float(pz["minutes"])
		else:
			prize["count"] = int(pz["count"])
		b.mini_scratch_prizes.append(prize)
	var weekly: Dictionary = d["weekly"]
	b.weekly_target = int(weekly["target_parcels"])
	b.weekly_xp = int(weekly["xp"])
	b.weekly_reward_hours = float(weekly["reward_hours"])
	var master: Dictionary = d["master"]
	b.master_unlock_star = int(master["unlock_star"])
	for id in master["bonuses"]:
		b.master_bonus_ids.append(id)
		b.master_bonuses[id] = float(master["bonuses"][id])
	var visitors: Dictionary = d["visitors"]
	b.visitor_cooldown_weeks = PackedInt64Array(visitors["cooldown_weeks"])
	for id in VISITOR_IDS:
		b.visitor_weights[id] = float(visitors["weights"][id])
	b.visitor_card_per_day = float(visitors["card_per_day"])
	b.repair_mult = float(visitors["insurer"]["repair_mult"])
	b.repair_cap_share = float(visitors["insurer"]["repair_cap_share"])
	b.magician_up_mult = float(visitors["magician"]["up_mult"])
	b.dealer_premium_spares = int(visitors["dealer"]["premium_spares"])
	b.premium_drop_to = int(visitors["dealer"]["premium_drop_to"])
	for id in ROUTE_IDS:
		var r: Dictionary = d["routes"][id]
		b.routes[id] = { "price_mult": float(r.get("price_mult", 1.0)), "road_mult": float(r["road_mult"]), "stops_mult": float(r["stops_mult"]),
				"boxes_per_stop": int(r.get("boxes_per_stop", 1)), "stop_time_mult": float(r.get("stop_time_mult", 1.0)), "incidents": {},
				"boost_legs": int(r.get("boost_legs", 1)) }
		for k in r.get("incidents", {}):
			b.routes[id]["incidents"][k] = { "chance": float(r["incidents"][k]["chance"]), "seconds": float(r["incidents"][k]["seconds"]) }
		for k in ["xp_per_parcel", "unlock_star"]:
			if r.has(k):
				b.routes[id][k] = int(r[k])
	if d.has("depot_upgrades"):
		for id in UPGRADE_IDS:
			var u: Dictionary = d["depot_upgrades"][id]
			b.depot_upgrades[id] = { "per_level": float(u["per_level"]), "prices": PackedInt64Array(u["prices"]) }
	for a in d["achievements"]:
		b.achievements.append({ "id": a["id"], "kind": a["kind"], "target": int(a["target"]), "quest": a.get("quest", "") })
	for w in d["wraps"]:
		b.wraps.append({ "id": w["id"], "price": int(w.get("price", -1)), "achievement": w.get("achievement", "") })
	b.contract_reputation = PackedInt64Array(d["contracts"]["reputation"])
	b.contract_shares = PackedFloat64Array(d["contracts"]["sales_share"])
	var company: Dictionary = d["company"]
	b.company_stages = PackedStringArray(company["stages"])
	b.tax_rates = PackedFloat64Array(company["tax_rates"])
	b.agency_price = int(company["agency_price"])
	b.staff_share = float(company["staff_share"])
	b.helper_prices = PackedInt64Array(company["helper_prices"])
	b.city_xp_per_parcel = int(company["city_xp_per_parcel"])
	for k in company["chapters"].size():
		var ch: Dictionary = company["chapters"][k]
		b.chapters.append({ "id": ch["id"], "stage": k, "route": ch["route"], "helpers": int(ch["helpers"]),
				"rivals": PackedFloat64Array(ch.get("rivals", [])), "rival_trucks": PackedInt64Array(ch.get("rival_trucks", [])),
				"rival_names": PackedStringArray(ch.get("rival_names", [])) })
	b.rival_growth = float(company["rival_growth"])
	b.rival_growth_weeks = int(company["rival_growth_weeks"])
	b.rival_wobble = PackedFloat64Array(company["rival_wobble"])
	b.rank_reward_hours = float(company.get("rank_reward_hours", 0.0))   # v11 C35 (없으면 0)
	b.rank_reward_top_hours = float(company.get("rank_reward_top_hours", 0.0))
	var depot: Dictionary = d["depot"]
	b.warehouse_hours = PackedFloat64Array(depot["warehouse_hours"])
	b.warehouse_prices = PackedInt64Array(depot["warehouse_prices"])
	b.warehouse_max_level_solo = int(depot["warehouse_max_level_solo"])
	b.night_rates = PackedFloat64Array(depot["night_rates"])
	b.night_prices = PackedInt64Array(depot["night_prices"])
	for q in d["quests"]:
		b.quests.append({ "id": q["id"], "kind": q["kind"], "target": int(q["target"]), "part": q.get("part", ""),
				"xp": int(q["xp"]), "money": int(q["money"]) })
	var setting: Dictionary = d["setting"]
	b.lines_by_grade = PackedInt64Array(setting["lines_by_grade"])
	b.up_chance = PackedFloat64Array(setting["up_chance"])
	b.ceiling = PackedInt64Array(setting["ceiling"])
	b.roll_cost = PackedInt64Array(setting["roll_cost"])
	b.fuel_cut_cap = float(setting["fuel_cut_cap"])
	b.maint_cut_cap = float(setting["maint_cut_cap"])
	b.engine_guard_cap = float(setting["engine_guard_cap"])
	b.overboost_mult = float(setting["overboost_mult"])
	b.line_keep_chance = float(setting["line_keep_chance"])
	b.junk_share = float(setting["junk_share"])
	b.jackpot_mult = float(setting["jackpot_mult"])
	b.bundle_mult = float(setting["bundle_mult"])
	for bd in setting["builds"]:
		b.setting_builds.append({ "id": bd["id"], "lines": bd["lines"].duplicate() })
	for id in setting["options"]:
		var o: Dictionary = setting["options"][id]
		var values := PackedFloat64Array()
		values.resize(SETTING_GRADES)   # 잡옵은 0
		if o["kind"] != "junk":
			values = PackedFloat64Array(o["values"])
		b.setting_options[id] = { "kind": o["kind"], "weight": float(o["weight"]), "values": values, "route": o.get("route", ""),
				"after": maxi(0, b.company_stages.find(o.get("after", "solo"))), "pair": o.get("pair", ""), "needs": o.get("needs", "") }
	for id in b.setting_options:   # v11 C13 잡옵 값 = 짝 옵션 같은 등급 값 × junk_share (Setting.total이 짝 옵션 합에 더함)
		var o: Dictionary = b.setting_options[id]
		if o["kind"] == "junk":
			var values := PackedFloat64Array()
			for v in b.setting_options[o["pair"]]["values"]:
				values.append(v * b.junk_share)
			o["values"] = values
	for id in setting["parts"]:
		var pt: Dictionary = setting["parts"][id]
		b.setting_parts[id] = { "unlock_star": int(pt.get("unlock_star", 0)), "unlock_stage": b.company_stages.find(pt.get("unlock", "solo")),
				"options": PackedStringArray(pt["options"]), "weights": pt.get("weights", {}).duplicate() }
	return b


## 숫자 검사. 틀린 곳마다 한 줄씩 돌려준다. 비어 있으면 정상.
static func validate(d: Dictionary) -> PackedStringArray:
	var errs := PackedStringArray()

	var trip = d.get("trip")
	var engine = d.get("engine")
	var offline = d.get("offline")
	var setting = d.get("setting")
	var driver = d.get("driver")
	var depot = d.get("depot")
	var abilities = d.get("abilities")
	for pair in [["trip", trip], ["engine", engine], ["offline", offline], ["setting", setting], ["driver", driver], ["depot", depot],
			["abilities", abilities], ["special", d.get("special")], ["rush", d.get("rush")], ["long_job", d.get("long_job")], ["weekly", d.get("weekly")],
			["master", d.get("master")], ["company", d.get("company")], ["visitors", d.get("visitors")], ["routes", d.get("routes")],
			["contracts", d.get("contracts")], ["minigame", d.get("minigame")], ["box", d.get("box")]]:
		if typeof(pair[1]) != TYPE_DICTIONARY:
			errs.append("\"%s\" 묶음이 없음" % pair[0])
	if typeof(d.get("quests")) != TYPE_ARRAY or d["quests"].is_empty():
		errs.append("\"quests\" 목록이 없거나 비어 있음")
	for key in ["wraps", "achievements"]:
		if typeof(d.get(key)) != TYPE_ARRAY:
			errs.append("\"%s\" 목록이 없음" % key)
	if not errs.is_empty():
		return errs

	var whole_pos := func(v): return v >= 1.0 and v == floorf(v)
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var rate := func(v): return v >= 0.0 and v <= 1.0

	# --- trip ---
	var price_ok := _check_number(trip, "trip", "unit_price", errs, "1 이상의 정수여야 함", whole_pos)
	_check_number(trip, "trip", "base_cargo", errs, "1 이상의 정수여야 함", whole_pos)
	_check_number(trip, "trip", "road_length", errs, "0보다 커야 함", func(v): return v > 0.0)
	_check_number(trip, "trip", "load_seconds", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	_check_number(trip, "trip", "stop_seconds", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	var fuel_ok := _check_number(trip, "trip", "fuel_rate", errs, "0~1 사이여야 함", rate)
	var maint_ok := _check_number(trip, "trip", "maint_rate", errs, "0~1 사이여야 함", rate)
	if price_ok and fuel_ok and maint_ok:
		# 반올림 때문에 비율 합이 1 이하여도 마이너스가 될 수 있어서 계산식 그대로 본다 (Trip.parcel_pay)
		var u := float(trip["unit_price"])
		var pay := int(u) - roundi(u * float(trip["fuel_rate"])) - roundi(u * float(trip["maint_rate"]))
		if pay < 0:
			errs.append("trip: 배송 1건 돈 = %d (기름값·정비비가 단가보다 큼. 0 이상이어야 함)" % pay)
	var tip_ok := _check_number(trip, "trip", "tip_base_chance", errs, "0~1 사이여야 함", rate)
	_check_number(trip, "trip", "tip_rate", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	_check_number(trip, "trip", "fuel_every_laps", errs, "1 이상의 정수여야 함", whole_pos)
	_check_number(trip, "trip", "unload_zero_at", errs, "0보다 크고 1 이하여야 함", func(v): return v > 0.0 and v <= 1.0)
	if trip.has("power_on_unload"):   # v11 C44 (없어도 됨 = 0)
		_check_number(trip, "trip", "power_on_unload", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	_validate_abilities(abilities, float(trip["tip_base_chance"]) if tip_ok else 0.0, errs)

	# --- offline ---
	_check_number(offline, "offline", "ignore_under_seconds", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	_validate_depot(depot, errs)

	# --- engine ---
	_check_number(engine, "engine", "base_power", errs, "1 이상의 정수여야 함", whole_pos)
	_check_number(engine, "engine", "spare_price", errs, "0 이상의 정수여야 함", whole)
	_check_number(engine, "engine", "spare_drop_chance", errs, "0~1 사이여야 함", rate)
	var max_ok := _check_number(engine, "engine", "max_star", errs, "1 이상의 정수여야 함", whole_pos)
	if not max_ok:
		return errs  # 최대 단계를 모르면 아래 길이 검사를 할 수 없음
	var max_star := int(engine["max_star"])

	_check_number(engine, "engine", "broken_drop_to", errs, "0 이상 %d 미만의 정수여야 함" % max_star,
			func(v): return v >= 0.0 and v < max_star and v == floorf(v))

	var by_star := "max_star %d와 같아야 함" % max_star
	# 출력은 오르기만 함 (음수 없음 → 단계가 오를수록 출력이 줄지 않음)
	_check_list(engine, "engine", "power_gain", max_star, by_star, errs, "0 이상의 정수여야 함", whole)
	var success_ok := _check_list(engine, "engine", "success", max_star, by_star, errs, "0~1 사이여야 함", rate)
	var destroy_ok := _check_list(engine, "engine", "destroy", max_star, by_star, errs, "0~1 사이여야 함", rate)
	if _check_list(engine, "engine", "cost", max_star, by_star, errs, "1 이상의 정수여야 함", whole_pos):
		_check_not_decreasing(engine["cost"], "engine.cost", errs)

	_validate_tiers(engine, max_star, errs)
	if success_ok and destroy_ok:
		for s in max_star:
			var sum: float = engine["success"][s] + engine["destroy"][s]
			if sum > 1.0 + SUM_EPSILON:
				errs.append("engine.success[%d] + engine.destroy[%d] = %s (1 이하여야 함)" % [s, s, sum])

	var stages_ok := _validate_company(d["company"], errs)
	_validate_setting(setting, max_star, d["company"]["stages"] if stages_ok else [], errs)
	_validate_v6b(d, max_star, errs)
	_validate_minigame(d["minigame"], errs)
	_validate_visitors(d["visitors"], max_star, errs)
	for id in ROUTE_IDS:   # 노선마다 배수 3개, 0보다 큼
		if typeof(d["routes"].get(id)) != TYPE_DICTIONARY:
			errs.append("routes.%s 가 없거나 { } 묶음이 아님" % id)
			continue
		for k in ["price_mult", "road_mult", "stops_mult"]:
			if k == "price_mult" and id == "long":   # v11 C15 장거리 단가 = 주 노선 단가 × Trip._long_scale (json 칸 없음)
				continue
			_check_number(d["routes"][id], "routes." + id, k, errs, "0보다 커야 함", func(x): return x > 0.0)
		if d["routes"][id].has("xp_per_parcel"):
			_check_number(d["routes"][id], "routes." + id, "xp_per_parcel", errs, "0 이상의 정수여야 함", func(x): return x >= 0.0 and x == floorf(x))
		if d["routes"][id].has("unlock_star"):
			_check_number(d["routes"][id], "routes." + id, "unlock_star", errs, "0~%d 정수여야 함" % max_star,
					func(x): return x >= 0.0 and x <= max_star and x == floorf(x))
		if d["routes"][id].has("boxes_per_stop"):
			_check_number(d["routes"][id], "routes." + id, "boxes_per_stop", errs, "1 이상의 정수여야 함", func(x): return x >= 1.0 and x == floorf(x))
		if d["routes"][id].has("stop_time_mult"):
			_check_number(d["routes"][id], "routes." + id, "stop_time_mult", errs, "0보다 커야 함", func(x): return x > 0.0)
		if d["routes"][id].has("boost_legs"):   # v11 C49
			_check_number(d["routes"][id], "routes." + id, "boost_legs", errs, "1~%d 정수여야 함" % MAX_BOOST_LEGS, func(x): return x >= 1.0 and x <= MAX_BOOST_LEGS and x == floorf(x))
		var incidents = d["routes"][id].get("incidents", {})
		if typeof(incidents) != TYPE_DICTIONARY:
			errs.append("routes.%s.incidents 가 { } 묶음이 아님" % id)
			continue
		for k in incidents:
			var where := "routes.%s.incidents.%s" % [id, k]
			if typeof(incidents[k]) != TYPE_DICTIONARY:
				errs.append("%s 가 { } 묶음이 아님" % where)
				continue
			_check_number(incidents[k], where, "chance", errs, "0~1 사이여야 함", func(x): return x >= 0.0 and x <= 1.0)
			_check_number(incidents[k], where, "seconds", errs, "0 이상이어야 함", func(x): return x >= 0.0)
	var contract_count := _validate_contracts(d["contracts"], errs)
	if d.has("depot_upgrades"):
		_validate_upgrades(d["depot_upgrades"], errs)
	var quest_ids: Array = d["quests"].filter(func(q): return typeof(q) == TYPE_DICTIONARY).map(func(q): return q.get("id"))
	_validate_wraps(d["wraps"], _validate_achievements(d["achievements"], quest_ids, errs), errs)
	var max_level := _validate_driver(driver, max_star, errs)
	_validate_quests(d["quests"], max_star, max_level, setting, depot, d["company"], contract_count, d.has("depot_upgrades"), errs)
	return errs


## "contracts" 묶음 검사 (기업 계약 v7b): 평판 기준은 1 이상 정수·오름차순(같아도 됨), 비율은 같은 길이 0~1. 계약 수를 돌려준다 (틀렸으면 0)
static func _validate_contracts(c: Dictionary, errs: PackedStringArray) -> int:
	var rep = c.get("reputation")
	if typeof(rep) != TYPE_ARRAY or rep.is_empty():
		errs.append("contracts.reputation 이 없거나 빈 목록")
		return 0
	var n: int = rep.size()
	if _check_list(c, "contracts", "reputation", n, "", errs, "1 이상의 정수여야 함", func(v): return v >= 1.0 and v == floorf(v)):
		_check_not_decreasing(rep, "contracts.reputation", errs)
	_check_list(c, "contracts", "sales_share", n, "contracts.reputation %d개와 같아야 함" % n, errs, "0~1 사이여야 함",
			func(v): return v >= 0.0 and v <= 1.0)
	return n


## "depot_upgrades" 묶음 검사 (물류센터 업그레이드 v8a). id 3개 다 있고 그 밖은 없음, per_level > 0 (box 소수 건도 됨: 적재량 소수는 바퀴마다 확률, v8a C4),
## sort는 최고 레벨에서 1 이하 (싣는 시간이 0 아래로 안 감), prices는 1개 이상·0 이상 정수·오를수록 줄지 않음
static func _validate_upgrades(u, errs: PackedStringArray) -> void:
	if typeof(u) != TYPE_DICTIONARY:
		errs.append("depot_upgrades 가 { } 묶음이 아님")
		return
	for id in u:
		if not UPGRADE_IDS.has(id):
			errs.append("depot_upgrades 에 모르는 업그레이드: %s (%s 중 하나여야 함)" % [id, "/".join(UPGRADE_IDS)])
	for id in UPGRADE_IDS:
		var where := "depot_upgrades.%s" % id
		var one = u.get(id)
		if typeof(one) != TYPE_DICTIONARY:
			errs.append("%s 이 없거나 { } 묶음이 아님" % where)
			continue
		var per_ok := _check_number(one, where, "per_level", errs, "0보다 커야 함", func(v): return v > 0.0)
		var prices = one.get("prices")
		if typeof(prices) != TYPE_ARRAY or prices.is_empty():
			errs.append("%s.prices 가 없거나 빈 목록" % where)
			continue
		if _check_list(one, where, "prices", prices.size(), "", errs, "0 이상의 정수여야 함", func(v): return v >= 0.0 and v == floorf(v)):
			_check_not_decreasing(prices, where + ".prices", errs)
		if id == "sort" and per_ok and float(one["per_level"]) * prices.size() > 1.0 + SUM_EPSILON:
			errs.append("%s: per_level × 레벨 수 = %s (1 이하여야 함. 싣는 시간이 0 아래로 감)" % [where, float(one["per_level"]) * prices.size()])


## "achievements" 목록 검사 (업적 v8a): 칸마다 { id(빈 글자 아님, 겹치지 않음), kind(ACHIEVEMENT_KINDS), target(1 이상 정수) }. 맞는 id들을 돌려줌
## quest_done이면 "quest"가 quests에 있는 퀘스트 id여야 함 (v9)
static func _validate_achievements(list: Array, quest_ids: Array, errs: PackedStringArray) -> Array:
	var ids := []
	for i in list.size():
		var a = list[i]
		var where := "achievements[%d]" % i
		if typeof(a) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			continue
		var id = a.get("id")
		if typeof(id) != TYPE_STRING or id == "" or ids.has(id):
			errs.append("%s.id = %s (빈 글자가 아니고 앞과 겹치지 않는 글자여야 함)" % [where, id])
		else:
			ids.append(id)
		if not ACHIEVEMENT_KINDS.has(a.get("kind")):
			errs.append("%s.kind = %s (%s 중 하나여야 함)" % [where, a.get("kind"), "/".join(ACHIEVEMENT_KINDS)])
		elif a["kind"] == "quest_done" and not quest_ids.has(a.get("quest")):
			errs.append("%s.quest = %s (quests 에 있는 퀘스트 id여야 함)" % [where, a.get("quest")])
		_check_number(a, where, "target", errs, "1 이상의 정수여야 함", func(v): return v >= 1.0 and v == floorf(v))
	return ids


## "wraps" 목록 검사 (랩핑 v8a): 칸마다 { id(빈 글자 아님, 겹치지 않음) } + price(0 이상 정수: 구매용) 또는 achievement(있는 업적 id: 보상용) 중 하나만
static func _validate_wraps(list: Array, achievement_ids: Array, errs: PackedStringArray) -> void:
	var ids := []
	for i in list.size():
		var w = list[i]
		var where := "wraps[%d]" % i
		if typeof(w) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			continue
		var id = w.get("id")
		if typeof(id) != TYPE_STRING or id == "" or ids.has(id):
			errs.append("%s.id = %s (빈 글자가 아니고 앞과 겹치지 않는 글자여야 함)" % [where, id])
		else:
			ids.append(id)
		if w.has("price") == w.has("achievement"):
			errs.append("%s: price(구매용)와 achievement(보상용) 중 하나만 있어야 함" % where)
		elif w.has("price"):
			_check_number(w, where, "price", errs, "0 이상의 정수여야 함", func(v): return v >= 0.0 and v == floorf(v))
		elif not achievement_ids.has(w["achievement"]):
			errs.append("%s.achievement = %s (achievements 에 있는 id여야 함)" % [where, w["achievement"]])


## "driver" 묶음 검사 (기사 레벨 v5). 만렙을 돌려준다 (틀렸으면 0)
static func _validate_driver(driver: Dictionary, max_star: int, errs: PackedStringArray) -> int:
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var level_ok := _check_number(driver, "driver", "max_level", errs, "2 이상의 정수여야 함", func(v): return v >= 2.0 and v == floorf(v))
	_check_number(driver, "driver", "base_xp", errs, "0보다 커야 함", func(v): return v > 0.0)
	_check_number(driver, "driver", "exponent", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	_check_number(driver, "driver", "helper_xp_mult", errs, "0 이상이어야 함", func(v): return v >= 0.0)   # v11 C58
	for key in ["points_per_level", "bonus_points_every_10", "xp_per_parcel", "star_milestone_xp"]:
		_check_number(driver, "driver", key, errs, "0 이상의 정수여야 함", whole)
	var list = driver.get("star_milestones")
	if typeof(list) != TYPE_ARRAY:
		errs.append("driver.star_milestones 가 [ ] 목록이 아님")
	elif _check_list(driver, "driver", "star_milestones", list.size(), "", errs, "1~%d 정수여야 함" % max_star,
			func(v): return v >= 1.0 and v <= max_star and v == floorf(v)):
		for i in range(1, list.size()):
			if float(list[i]) <= float(list[i - 1]):
				errs.append("driver.star_milestones[%d] = %s (앞 값 %s보다 커야 함)" % [i, list[i], list[i - 1]])
	return int(driver["max_level"]) if level_ok else 0


## "special"·"rush"·"weekly" 묶음 검사 (v6b)
static func _validate_v6b(d: Dictionary, max_star: int, errs: PackedStringArray) -> void:
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var special: Dictionary = d["special"]
	for k in special:
		if not SPECIAL_IDS.has(k):
			errs.append("special 에 모르는 배송: %s (%s 중 하나여야 함)" % [k, "/".join(SPECIAL_IDS)])
	for k in SPECIAL_IDS:
		var where := "special.%s" % k
		var sp = special.get(k)
		if typeof(sp) != TYPE_DICTIONARY:
			errs.append("%s 이 없거나 { } 묶음이 아님" % where)
			continue
		_check_number(sp, where, "unlock_star", errs, "0~%d 정수여야 함" % max_star,
				func(v): return v >= 0.0 and v <= max_star and v == floorf(v))
		_check_number(sp, where, "pay_mult", errs, "1 이상이어야 함", func(v): return v >= 1.0)
		_check_number(sp, where, "share", errs, "0~1 사이여야 함", func(v): return v >= 0.0 and v <= 1.0)
	var rush: Dictionary = d["rush"]
	var min_ok := _check_number(rush, "rush", "min_minutes", errs, "0보다 커야 함", func(v): return v > 0.0)
	if _check_number(rush, "rush", "max_minutes", errs, "0보다 커야 함", func(v): return v > 0.0) and min_ok \
			and float(rush["max_minutes"]) < float(rush["min_minutes"]):
		errs.append("rush.max_minutes = %s (min_minutes %s 이상이어야 함)" % [rush["max_minutes"], rush["min_minutes"]])
	_check_number(rush, "rush", "ring_seconds", errs, "0보다 커야 함", func(v): return v > 0.0)
	_check_number(rush, "rush", "parcels", errs, "1 이상의 정수여야 함", func(v): return v >= 1.0 and v == floorf(v))
	_check_number(rush, "rush", "pay_mult", errs, "1 이상이어야 함", func(v): return v >= 1.0)
	var lj: Dictionary = d["long_job"]   # v11 C15 장거리 의뢰
	if _check_list(lj, "long_job", "every_hours", 2, "[최소, 최대] 2개여야 함", errs, "0보다 커야 함", func(v): return v > 0.0) \
			and float(lj["every_hours"][1]) < float(lj["every_hours"][0]):
		errs.append("long_job.every_hours = %s (최대가 최소 이상이어야 함)" % [lj["every_hours"]])
	_check_number(lj, "long_job", "ring_minutes", errs, "0보다 커야 함", func(v): return v > 0.0)
	_check_number(lj, "long_job", "resume_grace_seconds", errs, "0 이상이어야 함", func(v): return v >= 0.0)   # v11 C59
	var jobs = lj.get("jobs")   # v11 C17 의뢰 목록
	if typeof(jobs) != TYPE_ARRAY or jobs.is_empty():
		errs.append("long_job.jobs 가 없거나 의뢰 1개 이상의 [ ] 목록이 아님")
	else:
		var ids := {}
		for k in jobs.size():
			var where := "long_job.jobs[%d]" % k
			var j = jobs[k]
			if typeof(j) != TYPE_DICTIONARY:
				errs.append("%s 가 { } 묶음이 아님" % where)
				continue
			if typeof(j.get("id")) != TYPE_STRING or j["id"] == "" or ids.has(j["id"]):
				errs.append("%s.id = %s (비지 않은 글자, 겹치지 않게)" % [where, j.get("id")])
			else:
				ids[j["id"]] = true
			var hours = j.get("hours")   # v11 C50 운행 시간 후보 (그중 고르게)
			if typeof(hours) != TYPE_ARRAY or hours.is_empty() or not hours.all(func(h): return (typeof(h) == TYPE_INT or typeof(h) == TYPE_FLOAT) and h >= 1.0 and h <= 24.0 and h == floorf(h)):
				errs.append("%s.hours = %s (1~24 정수 1개 이상의 [ ] 목록이어야 함)" % [where, hours])
			_check_number(j, where, "mult", errs, "1 이상이어야 함", func(v): return v >= 1.0)
	_check_box(d, errs)
	if d.has("fusion"):
		_check_fusion(d, errs)
	var weekly: Dictionary = d["weekly"]
	_check_number(weekly, "weekly", "target_parcels", errs, "1 이상의 정수여야 함", func(v): return v >= 1.0 and v == floorf(v))
	_check_number(weekly, "weekly", "xp", errs, "0 이상의 정수여야 함", whole)
	_check_number(weekly, "weekly", "reward_hours", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	var master: Dictionary = d["master"]
	_check_number(master, "master", "unlock_star", errs, "0~%d 정수여야 함" % max_star,
			func(v): return v >= 0.0 and v <= max_star and v == floorf(v))
	var bonuses = master.get("bonuses")
	if typeof(bonuses) != TYPE_DICTIONARY:
		errs.append("master.bonuses 가 없거나 { } 묶음이 아님")
		return
	for id in bonuses:
		if not MASTER_BONUS_IDS.has(id):
			errs.append("master.bonuses 에 모르는 보너스: %s (%s 중 하나여야 함)" % [id, "/".join(MASTER_BONUS_IDS)])
	var rules := { "cost_cut": [func(v): return v >= 0.0 and v < 1.0, "0 이상 1 미만이어야 함"],   # 1이면 강화가 공짜라 막음
			"success_mult": [func(v): return v >= 1.0, "1 이상이어야 함"],
			"double_step": [func(v): return v >= 0.0 and v <= 1.0, "0~1 사이여야 함"] }
	for id in MASTER_BONUS_IDS:
		_check_number(bonuses, "master.bonuses", id, errs, rules[id][1], rules[id][0])


## "minigame" 묶음 검사 (v11 C7). 판·격자 크기·제한·바퀴·장 수는 1 이상 정수(제한은 0보다 큼, 쿨타임 0 이상), 조각 수 [최소, 최대] ≤ 판 칸 수,
## 집 수 ≤ 격자 칸 − 1(출발점)·8 (최단 길이를 전부 따져 봄). 단계표: 짐 싣기 점수 0 초과 1 이하 높은 것부터·보너스 0 이상,
## 지름길 배 1 이상 낮은 것부터·배수 1 이상 (급송 보상이 줄지 않게). 복권 상: money(분 > 0) / spare(개수 1 이상 정수), 확률 0~1·합 1
static func _validate_minigame(mg: Dictionary, errs: PackedStringArray) -> void:
	var whole_pos := func(v): return v >= 1.0 and v == floorf(v)
	for k in ["load", "route", "scratch"]:
		if typeof(mg.get(k)) != TYPE_DICTIONARY:
			errs.append("minigame.%s 가 없거나 { } 묶음이 아님" % k)
			return
	var ld: Dictionary = mg["load"]
	var size_ok := _check_number(ld, "minigame.load", "w", errs, "1 이상의 정수여야 함", whole_pos)
	size_ok = _check_number(ld, "minigame.load", "h", errs, "1 이상의 정수여야 함", whole_pos) and size_ok
	if _check_list(ld, "minigame.load", "pieces", 2, "[최소, 최대]", errs, "1 이상의 정수여야 함", whole_pos):
		if ld["pieces"][1] < ld["pieces"][0]:
			errs.append("minigame.load.pieces = %s (최대가 최소 이상이어야 함)" % [ld["pieces"]])
		elif size_ok and ld["pieces"][1] > ld["w"] * ld["h"]:
			errs.append("minigame.load.pieces = %s (최대가 판 칸 수 %d 이하여야 함)" % [ld["pieces"], ld["w"] * ld["h"]])
	_check_number(ld, "minigame.load", "limit_seconds", errs, "0보다 커야 함", func(v): return v > 0.0)
	_check_number(ld, "minigame.load", "cooldown_minutes", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	_check_number(ld, "minigame.load", "laps", errs, "1 이상의 정수여야 함", whole_pos)
	_check_tiers(ld, "minigame.load", ["score", "0 초과 1 이하여야 함", func(v): return v > 0.0 and v <= 1.0],
			["bonus", "0 이상이어야 함", func(v): return v >= 0.0], true, errs)
	var rt: Dictionary = mg["route"]
	var grid_ok := _check_number(rt, "minigame.route", "w", errs, "1 이상의 정수여야 함", whole_pos)
	grid_ok = _check_number(rt, "minigame.route", "h", errs, "1 이상의 정수여야 함", whole_pos) and grid_ok
	var most := mini(int(rt["w"]) * int(rt["h"]) - 1, 8) if grid_ok else 8
	_check_number(rt, "minigame.route", "points", errs, "1~%d 정수여야 함 (격자 칸 − 출발점, 8 이하)" % most,
			func(v): return v >= 1.0 and v <= most and v == floorf(v))
	_check_tiers(rt, "minigame.route", ["within", "1 이상이어야 함", func(v): return v >= 1.0],
			["mult", "1 이상이어야 함", func(v): return v >= 1.0], false, errs)
	var sc: Dictionary = mg["scratch"]
	_check_number(sc, "minigame.scratch", "cards", errs, "1 이상의 정수여야 함", whole_pos)
	var prizes = sc.get("prizes")
	if typeof(prizes) != TYPE_ARRAY or prizes.is_empty():
		errs.append("minigame.scratch.prizes 가 없거나 비어 있음")
		return
	var sum := 0.0
	var sum_ok := true
	for k in prizes.size():
		var where := "minigame.scratch.prizes[%d]" % k
		if typeof(prizes[k]) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			sum_ok = false
			continue
		var pz: Dictionary = prizes[k]
		if _check_number(pz, where, "chance", errs, "0~1 사이여야 함", func(v): return v >= 0.0 and v <= 1.0):
			sum += float(pz["chance"])
		else:
			sum_ok = false
		match pz.get("kind"):
			"money":
				_check_number(pz, where, "minutes", errs, "0보다 커야 함", func(v): return v > 0.0)
			"spare":
				_check_number(pz, where, "count", errs, "1 이상의 정수여야 함", whole_pos)
			_:
				errs.append("%s.kind = %s (money / spare 중 하나여야 함. 새 재화 금지)" % [where, pz.get("kind")])
	if sum_ok and absf(sum - 1.0) > SUM_EPSILON:
		errs.append("minigame.scratch.prizes 확률 합 = %s (1이어야 함)" % sum)


## 단계표 section.tiers = [{ 기준: 숫자, 값: 숫자 }, …] 검사. key·val = [이름, 규칙 글자, 규칙]. falling = 기준이 줄어드는 순서 (아니면 늘어나는 순서. 같으면 틀림)
static func _check_tiers(section: Dictionary, where: String, key: Array, val: Array, falling: bool, errs: PackedStringArray) -> void:
	var tiers = section.get("tiers")
	if typeof(tiers) != TYPE_ARRAY:
		errs.append("%s.tiers 가 [ ] 목록이 아님" % where)
		return
	var last = null
	for k in tiers.size():
		var at := "%s.tiers[%d]" % [where, k]
		if typeof(tiers[k]) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % at)
			continue
		_check_number(tiers[k], at, val[0], errs, val[1], val[2])
		if not _check_number(tiers[k], at, key[0], errs, key[1], key[2]):
			continue
		var v := float(tiers[k][key[0]])
		if last != null and (v >= last if falling else v <= last):
			errs.append("%s.%s = %s (앞 칸 %s보다 %s야 함)" % [at, key[0], v, last, "작아" if falling else "커"])
		last = v


## "visitors" 묶음 검사 (주간 방문 v9, NPC 효과 v7-bal). 쿨타임은 [최소, 최대] 1 이상 정수 (최대 ≥ 최소), 명함 확률(24시간) 0~1,
## 뽑힐 무게(v9b)는 NPC 4명 다 0보다 큼 (쿨타임 NPC가 다 막혀도 뽑을 사람이 있게), 모르는 id는 막음,
## 할인 0 이상 1 미만, 재시작 단계는 0~max_star−1 정수
static func _validate_visitors(v: Dictionary, max_star: int, errs: PackedStringArray) -> void:
	var star := func(x): return x >= 0.0 and x < max_star and x == floorf(x)
	var cd_ok := _check_list(v, "visitors", "cooldown_weeks", 2, "[최소, 최대]", errs, "1 이상의 정수여야 함", func(x): return x >= 1.0 and x == floorf(x))
	if cd_ok and float(v["cooldown_weeks"][1]) < float(v["cooldown_weeks"][0]):
		errs.append("visitors.cooldown_weeks = %s (최대가 최소 이상이어야 함)" % [v["cooldown_weeks"]])
	_check_number(v, "visitors", "card_per_day", errs, "0~1 사이여야 함", func(x): return x >= 0.0 and x <= 1.0)
	if typeof(v.get("weights")) != TYPE_DICTIONARY:
		errs.append("visitors.weights 가 없거나 { } 묶음이 아님")
	else:
		for id in VISITOR_IDS:
			_check_number(v["weights"], "visitors.weights", id, errs, "0보다 커야 함", func(x): return x > 0.0)
		for id in v["weights"]:
			if not VISITOR_IDS.has(id):
				errs.append("visitors.weights.%s 는 모르는 NPC (있는 것: %s)" % [id, VISITOR_IDS])
	for k in ["insurer", "magician", "dealer"]:
		if typeof(v.get(k)) != TYPE_DICTIONARY:
			errs.append("visitors.%s 가 없거나 { } 묶음이 아님" % k)
			return
	var ins: Dictionary = v["insurer"]
	_check_number(ins, "visitors.insurer", "repair_mult", errs, "0 이상이어야 함", func(x): return x >= 0.0)
	_check_number(ins, "visitors.insurer", "repair_cap_share", errs, "0 이상이어야 함", func(x): return x >= 0.0)
	_check_number(v["magician"], "visitors.magician", "up_mult", errs, "1 이상이어야 함", func(x): return x >= 1.0)
	_check_number(v["dealer"], "visitors.dealer", "premium_spares", errs, "0 이상의 정수여야 함", func(x): return x >= 0.0 and x == floorf(x))
	_check_number(v["dealer"], "visitors.dealer", "premium_drop_to", errs, "0~%d 정수여야 함" % (max_star - 1), star)


## "company" 묶음 검사 (v7a). stages가 맞으면 true (세팅 부품 "unlock" 검사에 씀)
## 단계 = 글자 목록, 앞 두 개는 solo·agency. 세율은 단계마다 0~1, 오를수록 줄지 않음. 직원 몫 + 가장 큰 세율 ≤ 1 (내 돈이 음수가 안 되게).
## 보조 트럭 값은 정수, 줄지 않음. 라이벌 매출은 0보다 크고 오름차순 (순위 계산이 이 순서를 씀). 오르락내리락(v9b) [최소, 최대] 0~1
static func _validate_company(c: Dictionary, errs: PackedStringArray) -> bool:
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var stages = c.get("stages")
	var stages_ok: bool = typeof(stages) == TYPE_ARRAY and stages.size() >= STAGES_START.size() 			and stages.all(func(x): return typeof(x) == TYPE_STRING) and stages.slice(0, STAGES_START.size()) == STAGES_START
	if not stages_ok:
		errs.append("company.stages = %s (글자 목록, 앞은 %s 이어야 함)" % [stages, STAGES_START])
	var n: int = stages.size() if stages_ok else 0
	var tax_ok: bool = stages_ok and _check_list(c, "company", "tax_rates", n, "company.stages %d개와 같아야 함" % n, errs, "0~1 사이여야 함",
			func(v): return v >= 0.0 and v <= 1.0)
	if tax_ok:
		_check_not_decreasing(c["tax_rates"], "company.tax_rates", errs)
	_check_number(c, "company", "agency_price", errs, "0 이상의 정수여야 함", whole)
	if _check_number(c, "company", "staff_share", errs, "0~1 사이여야 함", func(v): return v >= 0.0 and v <= 1.0) and tax_ok:
		var top := float(c["staff_share"]) + float(c["tax_rates"].max())
		if top > 1.0 + SUM_EPSILON:
			errs.append("company: staff_share + 가장 큰 세율 = %s (1 이하여야 함. 내 돈이 음수가 됨)" % top)
	var helpers = c.get("helper_prices")
	if typeof(helpers) != TYPE_ARRAY:
		errs.append("company.helper_prices 가 [ ] 목록이 아님")
	elif _check_list(c, "company", "helper_prices", helpers.size(), "", errs, "0 이상의 정수여야 함", whole):
		_check_not_decreasing(helpers, "company.helper_prices", errs)
	_check_number(c, "company", "city_xp_per_parcel", errs, "0 이상의 정수여야 함", whole)
	_check_number(c, "company", "rival_growth", errs, "0 이상 1 미만이어야 함", func(v): return v >= 0.0 and v < 1.0)
	_check_number(c, "company", "rival_growth_weeks", errs, "0 이상의 정수여야 함", whole)
	for key in ["rank_reward_hours", "rank_reward_top_hours"]:   # v11 C35 순위 보상 (없어도 됨 = 0)
		if c.has(key):
			_check_number(c, "company", key, errs, "0 이상이어야 함", func(v): return v >= 0.0)
	var wobble := -1.0   # 라이벌 간격 검사용 (틀린 값이면 −1 = 안 봄)
	if _check_list(c, "company", "rival_wobble", 2, "[최소, 최대]", errs, "0 이상 1 미만이어야 함", func(v): return v >= 0.0 and v < 1.0):
		wobble = float(c["rival_wobble"][1])
		if wobble < float(c["rival_wobble"][0]):
			errs.append("company.rival_wobble = %s (최대가 최소 이상이어야 함)" % [c["rival_wobble"]])
			wobble = -1.0
	_validate_chapters(c, stages if stages_ok else [], wobble, errs)
	return stages_ok


## company.chapters 검사 (v11 C9): 장 k = 회사 단계 k (stage = stages[k]), 2개(개인 기사·대리점) ~ 단계 수, id 겹침 없음,
## route = 장거리 말고 노선 id, helpers 0 이상 정수·줄지 않음, 장마다 라이벌 1곳 이상 (v11 C34 시골도. 0보다 큼, 오르락내리락 ±wobble에도
## 순서가 안 바뀌는 간격), rival_trucks(1 이상 정수)·rival_names(빈 글자 아님)는 라이벌 수와 같은 길이
static func _validate_chapters(c: Dictionary, stages: Array, wobble: float, errs: PackedStringArray) -> void:
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var chapters = c.get("chapters")
	if typeof(chapters) != TYPE_ARRAY or chapters.size() < STAGES_START.size() or (not stages.is_empty() and chapters.size() > stages.size()):
		errs.append("company.chapters 가 [ ] 목록이 아니거나 %d개 ~ company.stages 수가 아님" % STAGES_START.size())
		return
	var ids := {}
	var helpers_before := 0
	for k in chapters.size():
		var ch = chapters[k]
		var where := "company.chapters[%d]" % k
		if typeof(ch) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			continue
		var id = ch.get("id")
		if typeof(id) != TYPE_STRING or id == "" or ids.has(id):
			errs.append("%s.id = %s (빈 글자가 아니고 겹치지 않는 글자여야 함)" % [where, id])
		ids[id] = true
		if not stages.is_empty() and ch.get("stage") != stages[k]:
			errs.append("%s.stage = %s (company.stages[%d] = %s 여야 함: 장 k = 회사 단계 k)" % [where, ch.get("stage"), k, stages[k]])
		var route = ch.get("route")
		if not (route is String and ROUTE_IDS.has(route) and route != "long"):
			errs.append("%s.route = %s (long 말고 %s 중 하나여야 함)" % [where, route, "/".join(ROUTE_IDS)])
		if _check_number(ch, where, "helpers", errs, "0 이상의 정수여야 함", whole):
			if int(ch["helpers"]) < helpers_before:
				errs.append("%s.helpers = %s (앞 장 %d보다 줄면 안 됨)" % [where, ch["helpers"], helpers_before])
			helpers_before = int(ch["helpers"])
		var rivals = ch.get("rivals", [])
		if typeof(rivals) != TYPE_ARRAY or rivals.is_empty():
			errs.append("%s.rivals = %s (장마다 라이벌 1곳 이상, v11 C34 시골도)" % [where, rivals])
			continue
		if rivals.is_empty() or not _check_list(ch, where, "rivals", rivals.size(), "", errs, "0보다 커야 함", func(v): return v > 0.0):
			continue
		_check_not_decreasing(rivals, where + ".rivals", errs)
		var n: int = rivals.size()
		_check_list(ch, where, "rival_trucks", n, "%s.rivals %d개와 같아야 함" % [where, n], errs, "1 이상의 정수여야 함",
				func(v): return v >= 1.0 and v == floorf(v))
		var names = ch.get("rival_names")
		if typeof(names) != TYPE_ARRAY or names.size() != n or not names.all(func(x): return x is String and x != ""):
			errs.append("%s.rival_names = %s (번역 키 글자 %d개여야 함)" % [where, names, n])
		if wobble >= 0.0:   # 오르락내리락해도 순서가 안 바뀌게 (순위표·next_gap이 오름차순을 씀)
			for r in range(1, n):
				if float(rivals[r]) * (1.0 - wobble) < float(rivals[r - 1]) * (1.0 + wobble):
					errs.append("%s.rivals[%d] = %s 가 앞 라이벌 %s와 너무 가까움 (오르락내리락 ±%s에 순서가 바뀜)" % [where, r, rivals[r], rivals[r - 1], wobble])


## "abilities" 묶음 검사 (기사 능력치 v5b): ABILITY_IDS가 다 있고 그 밖은 없음, per_point ≥ 0, max_points 0 이상 정수.
## 최대로 찍어도 말이 되게: 상하차 per_point × max ≤ 1 (정차 시간이 0 아래로 안 감), 팁 기본 확률 + 친절 최대 ≤ 1
static func _validate_abilities(abilities: Dictionary, tip_base: float, errs: PackedStringArray) -> void:
	for id in abilities:
		if not ABILITY_IDS.has(id):
			errs.append("abilities 에 모르는 능력치: %s (%s 중 하나여야 함)" % [id, "/".join(ABILITY_IDS)])
	for id in ABILITY_IDS:
		var where := "abilities.%s" % id
		var ab = abilities.get(id)
		if typeof(ab) != TYPE_DICTIONARY:
			errs.append("%s 이 없거나 { } 묶음이 아님" % where)
			continue
		var per_ok := _check_number(ab, where, "per_point", errs, "0 이상이어야 함", func(v): return v >= 0.0)
		var max_ok := _check_number(ab, where, "max_points", errs, "0 이상의 정수여야 함", func(v): return v >= 0.0 and v == floorf(v))
		if not (per_ok and max_ok):
			continue
		var top := float(ab["per_point"]) * float(ab["max_points"])
		if id == "unload" and top > 1.0 + SUM_EPSILON:
			errs.append("%s: per_point × max_points = %s (1 이하여야 함. 정차 시간이 0 아래로 감)" % [where, top])
		if id == "kind" and tip_base + top > 1.0 + SUM_EPSILON:
			errs.append("%s: trip.tip_base_chance + per_point × max_points = %s (팁 확률이라 1 이하여야 함)" % [where, tip_base + top])


## "depot" 묶음 검사 (창고 확장·야간 배송팀 v5). 레벨 수 = 시간·비율 목록 길이, 가격은 그보다 1개 적음
static func _validate_depot(depot: Dictionary, errs: PackedStringArray) -> void:
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	for pair in [["warehouse_hours", "warehouse_prices", "0보다 커야 함", func(v): return v > 0.0],
			["night_rates", "night_prices", "0~1 사이여야 함", func(v): return v >= 0.0 and v <= 1.0]]:
		var list = depot.get(pair[0])
		if typeof(list) != TYPE_ARRAY or list.is_empty():
			errs.append("depot.%s 가 없거나 빈 목록" % pair[0])
			continue
		if _check_list(depot, "depot", pair[0], list.size(), "", errs, pair[2], pair[3]):
			_check_not_decreasing(list, "depot." + pair[0], errs)
		_check_list(depot, "depot", pair[1], list.size() - 1, "depot.%s 길이 − 1 = %d개여야 함" % [pair[0], list.size() - 1],
				errs, "0 이상의 정수여야 함", whole)
	var hours = depot.get("warehouse_hours")
	var top: int = hours.size() if typeof(hours) == TYPE_ARRAY else 0
	_check_number(depot, "depot", "warehouse_max_level_solo", errs, "1~%d 정수여야 함" % top,
			func(v): return v >= 1.0 and v <= top and v == floorf(v))


## "quests" 목록 검사 (다음 할 일 v5). 끝낼 수 없는 퀘스트가 있으면 그 뒤가 영영 막히므로 target이 닿을 수 있는 값인지도 본다
## v9: abilities(찍은 능력치 합)·upgrades(물류센터 업그레이드 레벨 합: depot_upgrades 묶음이 있어야 함)·junk_book(잡옵 도감 칸 수)
static func _validate_quests(list: Array, max_star: int, max_level: int, setting: Dictionary, depot: Dictionary, company: Dictionary,
		contract_count: int, has_upgrades: bool, errs: PackedStringArray) -> void:
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var parts = setting.get("parts")
	var nights = depot.get("night_rates")
	var solo = depot.get("warehouse_max_level_solo")
	var reach := {   # kind → target 최댓값 (-1 = 상한 없음)
		"parcels": -1, "setting_rolls": -1, "spares_bought": -1, "part_rolled": 1, "star": max_star,
		"setting_grade": SETTING_GRADES - 1, "level": max_level,
		"warehouse": int(solo) if _is_number(solo) else 0,
		"night": nights.size() if typeof(nights) == TYPE_ARRAY else 0,
		"agency": 1,
		"helpers": company["helper_prices"].size() if typeof(company.get("helper_prices")) == TYPE_ARRAY else 0,
		"chapter": company["chapters"].size() if typeof(company.get("chapters")) == TYPE_ARRAY else 0,
		"rank": 0,   # 장마다 다름 (아래 part)
		"long_jobs": -1,
		"contracts": contract_count,
		"abilities": -1, "junk_book": -1,
		"upgrades": -1 if has_upgrades else 0,
		"map_open": 1,
		"boxes_opened": -1, "minigames": -1, "rolls": -1, "small_minutes": -1, "tickets_used": -1, "fusions": -1,
		"upgrades_bought": -1 if has_upgrades else 0,
	}
	var seen := {}
	for i in list.size():
		var q = list[i]
		var where := "quests[%d]" % i
		if typeof(q) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			continue
		var id = q.get("id")
		if typeof(id) != TYPE_STRING or id == "":
			errs.append("%s.id 가 빈 글자이거나 글자가 아님" % where)
		elif seen.has(id):
			errs.append("%s.id = %s (앞에 같은 id가 있음)" % [where, id])
		else:
			seen[id] = true
		var kind = q.get("kind")
		if not QUEST_KINDS.has(kind):
			errs.append("%s.kind = %s (%s 중 하나여야 함)" % [where, kind, "/".join(QUEST_KINDS)])
			continue
		var top: int = reach[kind] if kind != "rank" else _chapter_rivals(company, q.get("part"))
		if kind == "rank" and top == 0:
			errs.append("%s.part = %s (라이벌이 있는 company.chapters id여야 함)" % [where, q.get("part")])
		_check_number(q, where, "target", errs, "1 이상%s의 정수여야 함" % ("" if top < 0 else " %d 이하" % top),
				func(v): return v >= 1.0 and (top < 0 or v <= top) and v == floorf(v))
		_check_number(q, where, "xp", errs, "0 이상의 정수여야 함", whole)
		_check_number(q, where, "money", errs, "0 이상의 정수여야 함", whole)
		if kind == "part_rolled" and not (typeof(parts) == TYPE_DICTIONARY and parts.has(q.get("part"))):
			errs.append("%s.part = %s (setting.parts 에 있는 부품이어야 함)" % [where, q.get("part")])


## 장 id의 라이벌 수 (v11 C9 "rank" 퀘스트 target 상한). 모르는 id·틀린 모양이면 0
static func _chapter_rivals(company: Dictionary, id) -> int:
	var chapters = company.get("chapters")
	if typeof(chapters) != TYPE_ARRAY:
		return 0
	for ch in chapters:
		if typeof(ch) == TYPE_DICTIONARY and ch.get("id") == id and typeof(ch.get("rivals")) == TYPE_ARRAY:
			return ch["rivals"].size()
	return 0


## "setting" 묶음 검사 (세팅 돌리기 v4)
static func _validate_setting(setting: Dictionary, max_star: int, stages: Array, errs: PackedStringArray) -> void:
	var g := SETTING_GRADES
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	var rate := func(v): return v >= 0.0 and v <= 1.0
	var per_grade := "등급 %d개와 같아야 함" % g
	var per_step := "등급 %d개 − 1 = %d개여야 함. 최고 등급에서는 안 오름" % [g, g - 1]
	if _check_list(setting, "setting", "lines_by_grade", g, per_grade, errs, "1 이상의 정수여야 함",
			func(v): return v >= 1.0 and v == floorf(v)):
		_check_not_decreasing(setting["lines_by_grade"], "setting.lines_by_grade", errs)
	_check_list(setting, "setting", "up_chance", g - 1, per_step, errs, "0~1 사이여야 함", rate)
	if _check_list(setting, "setting", "ceiling", g - 1, per_step, errs, "0(천장 없음) 이상의 정수여야 함",
			func(v): return v >= 0.0 and v == floorf(v)) and typeof(setting.get("up_chance")) == TYPE_ARRAY and setting["up_chance"].size() == g - 1:
		for k in g - 1:   # 천장도 없고 확률도 0이면 그 등급에서 영영 못 오름
			if float(setting["ceiling"][k]) == 0.0 and _is_number(setting["up_chance"][k]) and float(setting["up_chance"][k]) <= 0.0:
				errs.append("setting.ceiling[%d] = 0 (천장 없음)인데 up_chance[%d]도 0 → 그 등급에서 못 오름" % [k, k])
	if _check_list(setting, "setting", "roll_cost", g, per_grade, errs, "0 이상의 정수여야 함", whole):
		_check_not_decreasing(setting["roll_cost"], "setting.roll_cost", errs)
	_check_number(setting, "setting", "fuel_cut_cap", errs, "0~1 사이여야 함", rate)
	_check_number(setting, "setting", "maint_cut_cap", errs, "0~1 사이여야 함", rate)
	_check_number(setting, "setting", "engine_guard_cap", errs, "0~1 사이여야 함", rate)
	_check_number(setting, "setting", "overboost_mult", errs, "1 이상이어야 함", func(v): return v >= 1.0)
	_check_number(setting, "setting", "line_keep_chance", errs, "0~1 사이여야 함", rate)
	_check_number(setting, "setting", "junk_share", errs, "0~1 사이여야 함", rate)
	_check_number(setting, "setting", "jackpot_mult", errs, "1 이상이어야 함", func(v): return v >= 1.0)
	_check_number(setting, "setting", "bundle_mult", errs, "1 이상이어야 함", func(v): return v >= 1.0)

	var options = setting.get("options")
	if typeof(options) != TYPE_DICTIONARY or options.is_empty():
		errs.append("setting.options 가 없거나 { } 묶음이 아님")
		return
	var options_ok := true
	for id in options:
		var o = options[id]
		var where := "setting.options.%s" % id
		if typeof(o) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			options_ok = false
			continue
		if not OPTION_KINDS.has(o.get("kind")):
			errs.append("%s.kind = %s (%s 중 하나여야 함)" % [where, o.get("kind"), "/".join(OPTION_KINDS)])
			options_ok = false
			continue
		if not _check_number(o, where, "weight", errs, "0 이상이어야 함", func(v): return v >= 0.0):
			options_ok = false
		if o.has("route") and not (o["route"] is String and ROUTE_IDS.has(o["route"])):   # v9c 노선 꼬리표
			errs.append("%s.route = %s (%s 중 하나여야 함)" % [where, o["route"], "/".join(ROUTE_IDS)])
		if o.has("after") and not stages.has(o["after"]):   # v9c 이 회사 단계부터 뜸
			errs.append("%s.after = %s (company.stages 중 하나여야 함)" % [where, o["after"]])
		if o.has("needs") and not OPTION_NEEDS.has(o["needs"]):   # v11 C13
			errs.append("%s.needs = %s (%s 중 하나여야 함)" % [where, o["needs"], "/".join(OPTION_NEEDS)])
		if o["kind"] != "junk":
			if _check_list(o, where, "values", g, per_grade, errs, "0 이상이어야 함", func(v): return v >= 0.0):
				_check_not_decreasing(o["values"], where + ".values", errs)
			else:
				options_ok = false
	for id in options:   # v11 C13 잡옵 짝 = 잡옵·특수가 아닌 옵션
		var o = options[id]
		if typeof(o) == TYPE_DICTIONARY and o.get("kind") == "junk":
			var pair = o.get("pair")
			if not (pair is String and options.has(pair) and typeof(options[pair]) == TYPE_DICTIONARY and options[pair].get("kind") in ["common", "own"]):
				errs.append("setting.options.%s.pair = %s (잡옵·특수가 아닌 옵션 id여야 함)" % [id, pair])
	var builds = setting.get("builds")   # v11 C13 졸업 조합: 줄 수 합 = 최고 등급 줄 수
	if typeof(builds) != TYPE_ARRAY:
		errs.append("setting.builds 가 없거나 [ ] 목록이 아님")
	else:
		var top_lines = setting["lines_by_grade"][-1] if typeof(setting.get("lines_by_grade")) == TYPE_ARRAY and not setting["lines_by_grade"].is_empty() else 0
		for k in builds.size():
			var bd = builds[k]
			var where := "setting.builds[%d]" % k
			if typeof(bd) != TYPE_DICTIONARY or not (bd.get("id") is String) or typeof(bd.get("lines")) != TYPE_DICTIONARY:
				errs.append("%s 가 { \"id\": 글자, \"lines\": { 옵션: 줄 수 } } 모양이 아님" % where)
				continue
			var sum := 0.0
			for op in bd["lines"]:
				var n = bd["lines"][op]
				if not options.has(op) or not _is_number(n) or float(n) < 1.0 or float(n) != floorf(float(n)):
					errs.append("%s.lines.%s = %s (있는 옵션, 1 이상 정수여야 함)" % [where, op, n])
				else:
					sum += float(n)
			if _is_number(top_lines) and sum != float(top_lines):
				errs.append("%s 줄 수 합 %s (최고 등급 줄 수 %s와 같아야 함)" % [where, sum, top_lines])

	var parts = setting.get("parts")
	if typeof(parts) != TYPE_DICTIONARY or parts.is_empty():
		errs.append("setting.parts 가 없거나 { } 묶음이 아님")
		return
	for id in parts:
		var pt = parts[id]
		var where := "setting.parts.%s" % id
		if typeof(pt) != TYPE_DICTIONARY:
			errs.append("%s 가 { } 묶음이 아님" % where)
			continue
		if pt.has("unlock_star"):   # 없으면 0
			_check_number(pt, where, "unlock_star", errs, "0~%d 정수여야 함" % max_star,
					func(v): return v >= 0.0 and v <= max_star and v == floorf(v))
		if pt.has("unlock") and not stages.has(pt["unlock"]):   # 없으면 처음부터
			errs.append("%s.unlock = %s (company.stages 중 하나여야 함)" % [where, pt["unlock"]])
		var list = pt.get("options")
		if typeof(list) != TYPE_ARRAY or list.is_empty():
			errs.append("%s.options 가 없거나 빈 목록" % where)
			continue
		var known := true
		for op in list:
			if typeof(op) != TYPE_STRING or not options.has(op):
				errs.append("%s.options 에 모르는 옵션: %s" % [where, op])
				known = false
		var own_w = pt.get("weights", {})   # v11 C14 그 부품에서만 쓰는 가중치 (그 부품 옵션만, 0 이상)
		if typeof(own_w) != TYPE_DICTIONARY:
			errs.append("%s.weights 가 { 옵션: 가중치 } 묶음이 아님" % where)
			own_w = {}
		for op in own_w:
			if not list.has(op):
				errs.append("%s.weights.%s 는 이 부품 옵션이 아님" % [where, op])
				known = false
			elif not _check_number(own_w, where + ".weights", op, errs, "0 이상이어야 함", func(v): return v >= 0.0):
				known = false
		if not (known and options_ok):
			continue
		# 등급마다 뽑을 옵션이 하나는 있어야 함 (수치 0인 옵션은 그 등급에서 안 뽑힘, 잡옵은 늘 포함)
		for grade in g:
			var weight := 0.0
			for op in list:
				var o: Dictionary = options[op]
				if o["kind"] == "junk" or float(o["values"][grade]) != 0.0:
					weight += float(own_w.get(op, o["weight"]))
			if weight <= 0.0:
				errs.append("%s: 등급 %d에서 뽑을 수 있는 옵션이 없음 (가중치 합 0)" % [where, grade])


## 등급이 오를수록 줄면 안 되는 목록
static func _check_not_decreasing(list: Array, where: String, errs: PackedStringArray) -> void:
	for i in range(1, list.size()):
		if float(list[i]) < float(list[i - 1]):
			errs.append("%s[%d] = %s (앞 등급 %s보다 작음. 등급이 오를수록 줄면 안 됨)" % [where, i, list[i], list[i - 1]])


## v11 C18 택배 보관함 묶음 검사 (한도·첫 상자·종류 3개와 내용·분실물·잡동사니·랩핑 id)
## v11 C65 "fusion" 묶음 검사 (부품 합성). 있을 때만 (없으면 합성 없음)
static func _check_fusion(d: Dictionary, errs: PackedStringArray) -> void:
	var fu = d["fusion"]
	if typeof(fu) != TYPE_DICTIONARY:
		errs.append("fusion 이 { } 묶음이 아님")
		return
	var setting_parts = d["setting"].get("parts", {})
	var parts = fu.get("parts")
	if typeof(parts) != TYPE_DICTIONARY or parts.is_empty():
		errs.append("fusion.parts 가 { 부품: { stat, values } } 묶음이 아님")
	else:
		var stats := {}
		for part in parts:
			var where := "fusion.parts." + str(part)
			var p = parts[part]
			if typeof(setting_parts) != TYPE_DICTIONARY or not setting_parts.has(part):
				errs.append("%s 는 setting.parts 에 없는 부품" % where)
			if typeof(p) != TYPE_DICTIONARY:
				errs.append("%s 가 { stat, values } 묶음이 아님" % where)
				continue
			var stat = p.get("stat")
			if not GEAR_STATS.has(stat):
				errs.append("%s.stat = %s (%s 중 하나)" % [where, stat, "/".join(GEAR_STATS)])
			elif stats.has(stat):
				errs.append("%s.stat = %s (다른 부품과 겹침)" % [where, stat])
			else:
				stats[stat] = true
			var below_one: bool = stat == "fuel" or stat == "drive"
			if _check_list(p, where, "values", SETTING_GRADES, "순정·스트리트·스포츠·레이싱·프로토", errs,
					"0 이상%s이어야 함" % (" 1 미만" if below_one else ""), func(v): return v >= 0.0 and (not below_one or v < 1.0)):
				if p["values"][0] != 0:
					errs.append("%s.values[0] = %s (순정 = 부품 없음이라 0)" % [where, p["values"][0]])
				_check_not_decreasing(p["values"], where + ".values", errs)
	var steps = fu.get("drop_steps")
	var step_ok := func(x): return typeof(x) == TYPE_ARRAY and x.size() == 2 and _is_number(x[0]) and _is_number(x[1]) and x[0] >= 0 and x[0] == floorf(x[0]) and x[1] > 0
	var ok_steps: bool = typeof(steps) == TYPE_ARRAY and not steps.is_empty() and steps.all(step_ok)
	if not ok_steps:
		errs.append("fusion.drop_steps 가 [[떨어진 수 (0 이상 정수), 분 (> 0)], …] 목록이 아님")
	elif steps[0][0] != 0:
		errs.append("fusion.drop_steps 첫 칸의 떨어진 수는 0")
	else:
		for k in range(1, steps.size()):
			if steps[k][0] <= steps[k - 1][0] or steps[k][1] < steps[k - 1][1]:
				errs.append("fusion.drop_steps[%d] = %s (떨어진 수는 앞 칸보다 크고, 분은 앞 칸보다 작으면 안 됨)" % [k, steps[k]])
	var m = fu.get("grade_chances")
	if typeof(m) != TYPE_DICTIONARY:
		errs.append("fusion.grade_chances 가 { 장 id: … } 묶음이 아님")
	else:
		for id: String in BOX_STOP_MAPS:
			if _check_list(m, "fusion.grade_chances", id, SETTING_GRADES, "순정·스트리트·스포츠·레이싱·프로토", errs, "0~1 사이여야 함",
					func(v): return v >= 0.0 and v <= 1.0):
				var c: Array = m[id]
				if c[0] != 0 or c[SETTING_GRADES - 1] != 0:
					errs.append("fusion.grade_chances.%s 의 순정·프로토 칸은 0 (프로토는 합성으로만)" % id)
				if absf(c.reduce(func(a, x): return a + x, 0.0) - 1.0) > 1e-6:
					errs.append("fusion.grade_chances.%s 합이 1이 아님" % id)
	_check_number(fu, "fusion", "fuse_n", errs, "2 이상의 정수여야 함", func(v): return v >= 2.0 and v == floorf(v))
	_check_number(fu, "fusion", "wanted_share", errs, "0~1 사이여야 함", func(v): return v >= 0.0 and v <= 1.0)
	_check_list(fu, "fusion", "sell_minutes", SETTING_GRADES, "순정·스트리트·스포츠·레이싱·프로토", errs, "0 이상이어야 함", func(v): return v >= 0.0)
	var g = fu.get("gift")
	if typeof(g) != TYPE_DICTIONARY:
		errs.append("fusion.gift 가 { quest, part, grade, n } 묶음이 아님")
		return
	var quests: Array = d["quests"]
	if not quests.any(func(q): return typeof(q) == TYPE_DICTIONARY and q.get("id") == g.get("quest")):
		errs.append("fusion.gift.quest = %s (quests 에 있는 할 일 id여야 함)" % g.get("quest"))
	if typeof(parts) == TYPE_DICTIONARY and not parts.has(g.get("part")):
		errs.append("fusion.gift.part = %s (fusion.parts 에 있는 부품이어야 함)" % g.get("part"))
	_check_number(g, "fusion.gift", "grade", errs, "1~%d 정수여야 함" % (SETTING_GRADES - 2),
			func(v): return v >= 1.0 and v <= SETTING_GRADES - 2 and v == floorf(v))
	_check_number(g, "fusion.gift", "n", errs, "0 이상의 정수여야 함", func(v): return v >= 0.0 and v == floorf(v))


static func _check_box(d: Dictionary, errs: PackedStringArray) -> void:
	var bx: Dictionary = d["box"]
	var nonneg := func(v): return v >= 0.0
	var whole := func(v): return v >= 0.0 and v == floorf(v)
	_check_number(bx, "box", "cap", errs, "1 이상의 정수여야 함", func(v): return v >= 1.0 and v == floorf(v))
	var first = bx.get("first")
	if typeof(first) != TYPE_DICTIONARY:
		errs.append("box.first 가 없거나 { } 묶음이 아님")
	else:
		for key in ["parcels", "tickets"]:
			_check_number(first, "box.first", key, errs, "0 이상의 정수여야 함", whole)
	var kinds = bx.get("kinds")
	if typeof(kinds) != TYPE_DICTIONARY or kinds.size() != BOX_KINDS.size() or not BOX_KINDS.all(func(k): return kinds.has(k)):
		errs.append("box.kinds 가 %s 묶음이 아님" % "/".join(BOX_KINDS))
	else:
		for k: String in BOX_KINDS:
			var where := "box.kinds." + k
			var kd = kinds[k]
			if typeof(kd) != TYPE_DICTIONARY or typeof(kd.get("items")) != TYPE_ARRAY or kd["items"].is_empty():
				errs.append("%s 가 { per_hour, items [ ] } 묶음이 아님" % where)
				continue
			_check_number(kd, where, "per_hour", errs, "0 이상이어야 함", nonneg)
			var total := 0.0
			for n in kd["items"].size():
				var it = kd["items"][n]
				var w := "%s.items[%d]" % [where, n]
				if typeof(it) != TYPE_DICTIONARY or not BOX_ITEMS.has(it.get("type")):
					errs.append("%s.type = %s (%s 중 하나여야 함)" % [w, it.get("type") if typeof(it) == TYPE_DICTIONARY else it, "/".join(BOX_ITEMS)])
					continue
				if _check_number(it, w, "weight", errs, "0 이상이어야 함", nonneg):
					total += float(it["weight"])
				var key := "minutes" if it["type"] in ["money", "junk", "wrap"] else "amount"
				if _check_list(it, w, key, 2, "[최소, 최대] 2개여야 함", errs, "0 이상%s이어야 함" % ("" if key == "minutes" else "의 정수"),
						nonneg if key == "minutes" else whole) and float(it[key][1]) < float(it[key][0]):
					errs.append("%s.%s = %s (최대가 최소 이상이어야 함)" % [w, key, it[key]])
			if total <= 0.0:
				errs.append("%s.items 무게 합이 0 (뽑을 내용이 없음)" % where)
	var lost = bx.get("lost")
	if typeof(lost) != TYPE_DICTIONARY:
		errs.append("box.lost 가 없거나 { } 묶음이 아님")
	else:
		_check_number(lost, "box.lost", "per_hour", errs, "0 이상이어야 함", nonneg)
		_check_number(lost, "box.lost", "return_minutes", errs, "0 이상이어야 함", nonneg)
		_check_number(lost, "box.lost", "return_xp", errs, "0 이상의 정수여야 함", whole)
		_check_ids(lost.get("items"), "box.lost.items", errs, false)
	_check_ids(bx.get("junk"), "box.junk", errs, false)
	var ps = bx.get("per_stop")   # v11 C18b 집마다 드롭률: 있으면 장 3곳 확률 0~1 + 종류 무게 4개 + box.offline_rate
	if ps != null:
		if typeof(ps) != TYPE_DICTIONARY or typeof(ps.get("weights")) != TYPE_DICTIONARY:
			errs.append("box.per_stop 가 { rural, suburb, downtown, weights { } } 묶음이 아님")
		else:
			var unit := func(v): return v >= 0.0 and v <= 1.0
			for id: String in BOX_STOP_MAPS:
				_check_number(ps, "box.per_stop", id, errs, "0~1 이어야 함", unit)
			var wsum := 0.0
			for k: String in BOX_KINDS + ["lost"]:
				if _check_number(ps["weights"], "box.per_stop.weights", k, errs, "0 이상이어야 함", nonneg):
					wsum += float(ps["weights"][k])
			if wsum <= 0.0:
				errs.append("box.per_stop.weights 무게 합이 0 (뽑을 종류가 없음)")
			_check_number(bx, "box", "offline_rate", errs, "0~1 이어야 함 (per_stop일 때 꺼 둔 동안 배수)", unit)
	var bk = bx.get("book")   # v11 C22 택배 도감
	if typeof(bk) != TYPE_DICTIONARY:
		errs.append("box.book 이 없거나 { } 묶음이 아님")
	else:
		var steps = bk.get("steps")
		var ok_steps: bool = typeof(steps) == TYPE_ARRAY and not steps.is_empty()
		for k in (steps.size() if ok_steps else 0):
			var v = steps[k]
			ok_steps = ok_steps and _is_number(v) and v >= 1.0 and v == floorf(v) and (k == 0 or v > steps[k - 1])
		if not ok_steps:
			errs.append("box.book.steps = %s (1 이상 정수, 오름차순)" % [steps])
		_check_number(bk, "box.book", "drop_per_step", errs, "0 이상이어야 함", nonneg)
		_check_number(bk, "box.book", "gold_per_max", errs, "0 이상이어야 함", nonneg)
		var sets = bk.get("sets")
		if typeof(sets) != TYPE_ARRAY:
			errs.append("box.book.sets 가 [ ] 목록이 아님")
		else:
			for k in sets.size():
				var x = sets[k]
				if typeof(x) != TYPE_DICTIONARY or not _is_number(x.get("step")) or x["step"] < 1 or x["step"] != floorf(x["step"]) \
						or (ok_steps and x["step"] > steps.size()) or typeof(x.get("reward")) != TYPE_STRING or x["reward"] == "":
					errs.append("box.book.sets[%d] = %s (step 1~단계 수 정수, reward 비지 않은 글자)" % [k, x])
	if _check_ids(bx.get("wraps"), "box.wraps", errs, true):
		var known: Array = d["wraps"].map(func(x): return x.get("id") if typeof(x) == TYPE_DICTIONARY else null)
		for id in bx["wraps"]:
			if not known.has(id):
				errs.append("box.wraps 의 %s 가 wraps 에 없음" % id)


## 글자 id 목록 검사 (비지 않은 글자, 겹치지 않게. empty_ok면 빈 목록도 됨). 맞으면 true
static func _check_ids(list, where: String, errs: PackedStringArray, empty_ok: bool) -> bool:
	if typeof(list) != TYPE_ARRAY or (list.is_empty() and not empty_ok):
		errs.append("%s 가 없거나 id 1개 이상의 [ ] 목록이 아님" % where)
		return false
	var seen := {}
	for id in list:
		if typeof(id) != TYPE_STRING or id == "" or seen.has(id):
			errs.append("%s 의 %s (비지 않은 글자, 겹치지 않게)" % [where, id])
			return false
		seen[id] = true
	return true


## 숫자 하나 검사. 맞으면 true.
## v11 C38 engine.tiers (없어도 됨): [] 목록, 칸마다 { } 묶음, star = 1~max_star 정수 (앞 구간보다 큼), 나머지 칸은 TIER_PERKS 중 하나·0 이상 숫자
## (enhance_cut은 1 미만: 강화비가 0원이 안 되게)
static func _validate_tiers(engine: Dictionary, max_star: int, errs: PackedStringArray) -> void:
	if not engine.has("tiers"):
		return
	if not engine["tiers"] is Array:
		errs.append("engine.tiers 가 [ ] 목록이 아님")
		return
	var last := 0
	for k in engine["tiers"].size():
		var tier = engine["tiers"][k]
		var at := "engine.tiers[%d]" % k
		if not tier is Dictionary:
			errs.append("%s 가 { } 묶음이 아님" % at)
			continue
		if _check_number(tier, at, "star", errs, "%d 초과 %d 이하의 정수여야 함 (앞 구간보다 큼)" % [last, max_star],
				func(v): return v > last and v <= max_star and v == floorf(v)):
			last = int(tier["star"])
		for key in tier:
			if key == "star":
				continue
			if not key in TIER_PERKS:
				errs.append("%s.%s 는 모르는 덤 (%s 중 하나)" % [at, key, ", ".join(TIER_PERKS)])
			else:
				_check_number(tier, at, key, errs, "0 이상%s이어야 함" % (" 1 미만" if key == "enhance_cut" else ""),
						func(v): return v >= 0.0 and (key != "enhance_cut" or v < 1.0))


static func _check_number(section: Dictionary, section_name: String, key: String,
		errs: PackedStringArray, rule_text: String, rule: Callable) -> bool:
	if not section.has(key):
		errs.append("%s.%s 이 없음" % [section_name, key])
		return false
	var v = section[key]
	if not _is_number(v):
		errs.append("%s.%s 가 숫자가 아님: %s" % [section_name, key, v])
		return false
	if not rule.call(float(v)):
		errs.append("%s.%s = %s (%s)" % [section_name, key, v, rule_text])
		return false
	return true


## 숫자 목록 검사: 길이가 length와 같은지(length_text = 왜 그 길이인지), 칸마다 규칙에 맞는지. 맞으면 true.
static func _check_list(section: Dictionary, section_name: String, key: String, length: int, length_text: String,
		errs: PackedStringArray, rule_text: String, rule: Callable) -> bool:
	if not section.has(key):
		errs.append("%s.%s 이 없음" % [section_name, key])
		return false
	var list = section[key]
	if typeof(list) != TYPE_ARRAY:
		errs.append("%s.%s 가 [ ] 목록이 아님" % [section_name, key])
		return false
	var ok := true
	if list.size() != length:
		errs.append("%s.%s 길이가 %d개 (%s)" % [section_name, key, list.size(), length_text])
		ok = false
	for i in list.size():
		var v = list[i]
		if not _is_number(v):
			errs.append("%s.%s[%d] 가 숫자가 아님: %s" % [section_name, key, i, v])
			ok = false
		elif not rule.call(float(v)):
			errs.append("%s.%s[%d] = %s (%s)" % [section_name, key, i, v, rule_text])
			ok = false
	return ok


static func _is_number(v) -> bool:
	return typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT
