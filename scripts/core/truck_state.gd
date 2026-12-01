## 트럭 1대의 상태: 강화 단계, 지금 바퀴 진행, 강화 통계, 세팅.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 한 바퀴 계산은 trip.gd, 세팅 돌리기는 setting.gd에 있다.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")

var star: int = 0              ## 강화 단계 0~max_star
var top_star: int = 0          ## v11 C38 엔진이 닿은 최고 단계 (Tier 구간 덤은 퍼져 내려가도 남음. 강화 성공 때 Tier.note가 올림)
var lap_clock: float = 0.0     ## 지금 바퀴에서 흐른 초
var lap_delivered: int = 0     ## 지금 바퀴에서 배송 끝낸 집 수
var boost_lap: bool = false    ## 지금 구간에 오버부스트가 걸렸나 (v11 C49: Trip.advance가 구간을 지날 때마다 맞춤. 화면 불꽃·배수 글자)
var boost_legs: PackedByteArray = PackedByteArray()   ## v11 C49 이번 바퀴 구간마다 굴린 오버부스트 [구간 번호] = 1 걸림 (바퀴 출발 때. 비면 없음). 저장함
var leg_now: int = -1          ## v11 C49 마지막으로 본 구간 번호 (boost_leg 알림용, 저장 안 함: −1 = 모름 → 알림 없이 맞춤)
var lap_cargo: int = 0         ## 지금 바퀴에 실은 건수 (바퀴 출발할 때 굴림). 0 = 아직 안 굴림 → 다음 Trip.advance에서 굴림
var lap_route: String = ""     ## 이번 바퀴 노선 (바퀴 출발 때 route에서 정함): "" = 기본, "long". 화면·계산은 Trip.route_id로 읽음
var bundle_run: int = 0        ## v11 C51 묶음 배송이 이어진 집 수: 지금(마지막으로 판정한) 집이 묶음이면 1~ (1 = 처음 터짐, 2~ = 연쇄 묶음으로 이어짐), 아니면 0. 저장 안 함 (불러오면 0)
## 이번 바퀴에 굴린 것 (v9c, 바퀴 출발 때. 저장 안 함: 불러오면 그 바퀴는 없이 끝까지)
var lap_delay: float = 0.0     ## 돌발 상황으로 늦어지는 초 합 (장거리. 복귀 길 한가운데에서 섬)
var wrap: String = ""          ## 입힌 랩핑 id (v8a, Wrap.wear). "" = 랩핑 없음
var view_map: String = ""      ## v11 C25 이 트럭의 보이는 동네 id (그림만, Company.truck_view_map). "" = 돈 버는 동네. 트럭 0은 GameState.view_map

## v11 C56 보조 트럭 기사 (트럭 1~. 트럭 0 = 내 기사는 GameState의 같은 이름 칸이라 여기는 안 씀). Driver.of가 고름. 저장함
var driver_level: int = 1
var driver_xp: int = 0            ## 지금 레벨에서 쌓은 경험치
var ability_points: int = 0       ## 받은 포인트 (찍어도 안 줄어듦)
var abilities: Dictionary = {}    ## 능력치 id → 찍은 포인트 (Ability. 도시를 연 뒤에만 찍음)
var driver_xp_carry: float = 0.0  ## v11 C58 경험치 × helper_xp_mult 의 소수 나머지 (0 이상 1 미만, 다음에 이어 감)

# 통계 (강화 버튼을 눌러서 나온 결과만 센다)
var success_count: int = 0
var fail_count: int = 0
var destroy_count: int = 0

## 부품 id → { "grade": int, "lines": Array(줄), "counters": Array(등급별 int), "pending": null 또는 { "grade": int, "lines": Array } }
## 줄 = { "option": 옵션 id, "grade": 줄 등급 } (v11 C11. 옛 모양 옵션 id 글자도 받음 = 부품 등급 줄: Setting.line_option·line_grade)
var settings: Dictionary = {}
## v11 C13 졸업 스티커: [{ "part": 부품 id, "kind": Setting.graduation의 kind, "perfect": bool }] (부품·kind마다 하나, perfect는 한 번 true면 남음)
var stickers: Array = []


## 부품의 세팅 상태. 없으면 처음 상태(순정, 줄 없음, 카운터 전부 0)를 만들어 돌려줌
func part(part_id: String) -> Dictionary:
	if not settings.has(part_id):
		var counters := []
		counters.resize(Balance.SETTING_GRADES)
		counters.fill(0)
		settings[part_id] = { "grade": 0, "lines": [], "counters": counters, "pending": null }
	return settings[part_id]


## 지금 쓰는 줄 중 그 옵션인 줄마다 values[그 줄 등급]을 더한 값 (상한 적용 전, v11 C11 줄 등급. 글자 줄은 부품 등급). Setting.total과 같음.
## v11 C13 잡옵 줄은 짝 옵션(pair) 합에 그 잡옵 값(= 짝 값 × junk_share)을 더함. 모르는 옵션 줄은 0
## enhance.gd가 setting.gd를 불러오면 서로 불러오는 고리가 생겨서 여기에 둔다.
func option_total(b: Balance, option: String) -> float:
	var sum := 0.0
	for p in settings.values():
		for line in p["lines"]:
			var op: String = line["option"] if line is Dictionary else line
			var o = b.setting_options.get(op)
			if o != null and (op == option or o["pair"] == option):
				sum += o["values"][line["grade"] if line is Dictionary else p["grade"]]
	return sum
