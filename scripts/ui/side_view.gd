## v11 옆 화면 (횡스크롤, docs/PROTOTYPE_V11.md · UI_PLAN 결정 로그 2026-11-19). 캔버스 480x270 한 장에 층을 다른 빠르기로 흘림
## (Feel.SIDE_LAYERS: 하늘 0.05 → 먼 산 → 먼 마을 → 바탕 들판·집 줄 0.8 → 길 1 → 트럭 → 앞쪽 1.3). 트럭은 왼쪽 3분의 1쯤 제자리, 배경이 왼쪽으로.
## 작은 창은 town.gd가 이 그림을 붙임 (같은 그림).
## 그림 = Feel.SIDE_DIR <이름>.png + manifest.json (자리 숫자는 manifest에서, 코드에 안 박음). 파일·manifest가 없으면 Feel 기본 자리·도형.
## U2 배달: 서는 곳 = 집 줄 조각 그림 속 문. 땅 거리(travel)는 서는 곳마다 "다음 서는 곳에서 문이 트럭 옆에 오는 거리"로 계획(plan)해 그 사이를
##   진행에 따라 곧게 감 (_follow). 계획 거리는 U14b 이상 거리(ideal: 진행 × Road.leg_length → 3배 상한·움직임 줄이기 1배)에서 가장 가까운 문,
##   단 이상의 1 ± SIDE_LEG_FIT배·앞 구간 배수 ± SIDE_LEG_FIT·화면 흐름 상한 안에서만 (U5: 땅 빠르기가 구간마다 거의 같게. 못 찾으면 이상 거리 =
##   문 없는 자리에 섬). 서 있으면 진행이 안 늘어 다 멈춤. 속도 단계 효과·돌발은 Road.acts 그대로 옆 화면 자리로, 조각 위 낱개(고양이 등)는 1칸씩 들썩
## U7 배달 [사용자 2026-11-20]: 기사 없음. 배달 모습 0·1 = 트럭만 멈췄다 감 ("+돈"·말풍선은 town). 2·3 (STOP_FLOW > 0: 속도만 줄이고 던짐·안 서고 날림) =
##   선 곳에서도 땅이 STOP_FLOW × 달리던 빠르기로 계속 흐르고 (진행은 안 늘어도), 닿는 순간 가장 가까운 문 쪽으로 상자를 뿌림 (집 줄과 같이 흐르며 끝까지 날아감). U10부터 흐를지는 배수로 (아래)
## U8 [사용자 플레이 2026-11-20]: 사이 구간에서는 안 섬 (선 곳이어도 땅이 달리던 빠르기 그대로). 바퀴 끝(진행 n + 1) = 물류센터: 바퀴를 떠날 때 그 바퀴 끝 자리
##   (이상 거리)에 가장 가까운 집 줄 조각을 화면 밖 앞에서 물류센터 조각(SIDE_DEPOT)으로 바꾸고, 그 바퀴 구간들이 그 문까지 고르게 맞춰 감 (±SIDE_LEG_FIT 안)
##   → 짐 싣는 동안 트럭이 물류센터 앞. "짐 싣는 중"·막대는 town (글자 층)
## U10 [진짜 창 녹화 2026-11-20]: 선 곳에서 땅이 흐르나는 배달 모습(STOP_FLOW)이 아니라 진짜 배수로 — SIDE_SPRAY_MULT 이상이면 안 섬 (spray: 선 동안에도
##   달리던 빠르기 그대로, 닿는 순간 상자를 뿌림, 연출·지나가는 차도 달리는 모습, 문 맞추기 없음, 남은 정차 동안 더 갈 땅을 물류센터 맞추기에 셈), 그 아래는 멈췄다 감.
##   녹화 도우미(cruise)는 일정한 빠르기로만 (사이 구간 정차에서 또 더해 2배가 되던 것)
## U11 주유소: 주유하는 바퀴 끝(fuel_next)이면 물류센터 조각 바로 앞 조각을 주유소(SIDE_GAS)로 → 바퀴 끝에 주유기 옆에 서고, 짐 싣기 처음 SIDE_GAS_SECONDS 뒤
##   SIDE_GAS_MOVE초 동안 물류센터 셔터로 (계산 시간은 그대로, 화면만). 배수가 바뀌어 진행도가 새 시간 식으로 뛰어도 땅은 그 자리에서 이어감 (QA)
## U3 마을: 집 줄 조각 k의 자리(section) = 마을 SIDE_VILLAGE_PIECES개 → 사이 구간 SIDE_GAP_PIECES개를 마을 3개 차례로 되풀이 (k만으로 정해짐).
##   바탕·앞쪽도 그 마을 것, 먼 층(산 ↔ 바다, 먼 마을)은 화면 가운데가 사이 구간을 지나는 동안 겹쳐 바뀜 (fade_now), 이음매에 담 끝, 사이 구간 가운데 표지판
##   (마을 이름 글자는 town이 원래 해상도 층에 sign_board 자리로). 사이 구간에서도 계산대로 섬 (문이 없어 길가에)
## U3 지나가는 차 (연출 난수): 자전거·경운기·라이벌 트럭은 위쪽 차선, (그 차 배수 − 우리 진짜 배수) × SIDE_PASS_PX로 (3배 상한 없음), 보조 트럭을 샀으면 가끔 반대로.
## U3 로고: 우리 트럭 옆면·보조 트럭 = 우리 회사, 라이벌 트럭 = 시골 라이벌, 2번 마을 게시판에 둘의 포스터 (U55: 우리 = GameState.logo, 시골 라이벌 = Logos.rival rural)
## U4 진짜 그림 (그림 페인 manifest): 로고 자리는 singles, 낱개 자리는 집 줄 항목 키 (cat·laundry …, [그림 왼쪽 x, 맨 아래 줄 y], <키>_behind = 집 줄 뒤),
##   이음매 담 끝은 ends (wall ↔ grass)·cap_bottom, 바퀴·낱개 y = 그림 맨 아래 줄. 사이 구간은 조각 1개, 거기서는 상자를 안 뿌림,
##   표지판이 트럭을 지나면 sign_passed → town이 위쪽 가운데에 마을 이름
## U15 노선 [지시서 v11 U15]: 보이는 트럭의 노선(Trip.route_id)대로 Feel.SIDE_ROUTE_VILLAGES의 마을·사이 구간·물류센터·주유소·하늘·길 조각을 깜.
##   노선이 바뀌면 이번 바퀴 끝 물류센터 조각 뒤 (지금 화면 밖) 조각부터 새 노선 구간 (segs) — 사이 구간 하나를 거쳐 먼 층·하늘·길이 겹쳐 바뀜 (화면 가운데서 툭 안 바뀜).
##   고속도로 (노선 stop > 0): 집 줄 조각은 문이 없고, 서는 곳마다 화면 밖 앞 조각 하나를 서는 곳 조각(<앞글자>_stop_*)으로 바꿔 그 문에만 섬 (_place_stop).
##   그림 파일이 없으면 도형 (주택가 = 색색 집, 고속도로 = 가드레일 + 들판, 서는 곳 = 휴게소 건물), 파일이 들어오면 코드 그대로 그림
## U16 도시 [지시서 v11 U16]: 시내 노선이 시골처럼 동네를 번갈아 지남 (주택가 s1 → 사이 구간 → 도시 d1 → …). 하늘·길도 동네마다 (마을 칸 6·7),
##   전환 바탕은 그 노선 사이 구간 앞글자 (sgap_mid_to_d1), 물류센터·주유소는 지금 지나는 동네 것 (place_art). 그림이 없으면 높은 건물 도형
## U26 장거리 의뢰 지역 [지시서 v11 U26]: 노선 키 coast·desert·snow (town이 의뢰 id → Feel.SIDE_LONG_JOBS). 길 숫자는 그 키의 "road" (고속도로).
##   그 지역 그림(<앞글자>_*)이 아직 없으면 Feel.SIDE_BORROW: 고속도로 h1 그림·manifest 자리를 빌려 그 색으로 곱해 그림 (임시). 그림이 오면 그대로 씀.
##   thumb(노선) = 전화 창 작은 그림 (그 지역 첫 마을 한 장면: 하늘·먼 층·바탕·집 줄 첫 조각·길·앞쪽)
## U89 터널 [지시서 v11 U89, A14 조각 → U89 덧 A14b 둥근 입구]: 몇몇 사이 구간을 SIDE_TUNNEL_PIECES조각 터널로 (section 8번째 칸). 집 줄 = 입구·출구 + 노선 둘레,
##   길·앞 층 = 터널 것 (입구 기둥·산 앞면·출구 기둥, 앞 층의 노선 그림은 머리벽 사이를 잘라 냄), 트럭 앞이 입구·출구 기둥에 닿으면 옆 화면만 잠깐 어두워지고 (dim_alpha)
##   가장 진할 때 화면 전체가 터널 안 그림 ↔ 바깥 그림으로 바뀜 (inside_look).
##   사이 구간이라 문·물류센터·서는 곳이 안 놓이고, 터널 안에서는 돌발 정차도 안 섬 (나올 때까지 달리던 빠르기로)
## v11 U112 넓은 작은 창 [지시서 v11 다듬기 25]: 화면 폭 view_w (큰 화면 480, 작은 창은 가로를 늘린 폭)만큼 조각을 더 이어 그림 (트럭은 왼쪽 그 자리).
##   "화면 밖 앞" (물류센터·서는 곳·노선 바꾸기)·들러리가 나타나고 사라지는 끝·먼 층 겹쳐 바꾸기 가운데도 그 폭. 터널: 입구 조각 오른쪽 끝이 화면 오른쪽 끝에
##   닿으면 카메라가 멈추고 (480이면 지금처럼 입구 조각 왼쪽 = 화면 왼쪽), 넓으면 트럭만 SIDE_TUNNEL_RUN_SECONDS 만에 구멍까지 달려 땅을 건너뜀 (_run_in)
## 그리기만 한다. 계산은 town.set_drive가 넘긴 값(Trip)만 씀
extends Node2D

signal sign_passed(village: int)   ## 사이 구간 표지판 가운데가 트럭 옆(door_x)을 지남 → 다음 마을 (SIDE_VILLAGES 번호)

const PartIcon = preload("res://scripts/ui/part_icon.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Road = preload("res://scripts/ui/road.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const Power = preload("res://scripts/ui/power.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const Gauge = preload("res://scripts/ui/gauge.gd")   # U46 오라 그림도 art/style/fx (같은 manifest·그림 읽기)

var view_w := float(Feel.BIG_CANVAS.x)   ## v11 U112 화면 폭 (캔버스 칸. town.layout이 넣음: 큰 화면 480, 늘린 작은 창은 그 폭)
var travel := 0.0        ## 화면 땅 거리 (길 층 칸). 서는 곳마다 문에 맞춘 계획(plan) 위
var ideal := 0.0         ## U14b 땅 거리 그대로 (진행이 는 만큼 × 구간 길이. 확인 ⑤의 흐름 배수는 이걸로)
var leg_len := 0.0       ## 구간 하나 이상 땅 길이 (칸. 0 = 아직 상태를 안 받음)
var lap_route := ""      ## v11 U65 구간 길이(땅 빠르기)를 잡는 노선 = 돈 버는 노선 (Trip.route_id, main → town). 진행도·서는 곳 수가 그 노선 것이라
                         ## 다른 동네를 볼 때도 초당 흐르는 칸이 같게 (그림 조각만 보는 동네). "" = 그림 노선 그대로
var mult := 1.0          ## 그리는 배수 (진짜 배수, 움직임 줄이기면 1까지)
var phase := "drive"     ## 보이는 트럭이 하는 일 (Trip.phase)
var delivery := 0        ## 배달 모습 0~3 (Road.delivery_stage)
var acts: Array[String] = []   ## 지금 그리는 연출 이름들 (Road.acts)
var plan := []           ## 지금 구간 [시작 진행 누계, 시작 땅, 설 진행 누계, 설 땅, 그때 구간 길이, 문에 서나, 찾은 범위 아래 배수, 위 배수] (확인 ④⑤)
var last_stop := []      ## 마지막으로 닿은 서는 곳까지의 구간 (plan과 같은 모양) (확인 ④)
var tossed_to: Array = []  ## v11 U72 뿌린 상자가 간 문 자리 (그 그림의 doors_shown 안 문) (확인)
var shuffle_seed := 0    ## 조각 섞기 씨앗 (연출용 난수, main이 켤 때마다 다르게)
var box_color := Feel.COLOR_TRUCK_BOX   ## 트럭 그림이 없을 때 도형 짐칸 색·랩핑 (보이는 트럭 것, town이 넣음)
var wrap := ""
var dir := Feel.SIDE_DIR ## 그림 폴더 (use_dir)
var man := {}            ## manifest: { "files": 그림 이름 → {w, h, y, doors, …}, "road": 길 숫자 }
var road := {}           ## 길 숫자 (Feel.SIDE_ROAD 위에 manifest 값)
var drawn := {}          ## 이번 그림에 쓴 것: 그림 경로, 또는 도형이면 "shape:층" (확인용)
var layers_shown: Array = []   ## 층마다 [이름, 빠르기, 흐른 칸 (정수), 위 y], 그린 순서 (확인 ①⑤)
var pieces_shown: Array = []   ## 그린 조각마다 [층, 조각 번호 k, 그림 이름, Rect2] (확인 ③)
var boats_shown: Array = []    ## v11 U76 그린 배마다 [그림, Rect2, 바다 조각 왼쪽 x, 투명도] (확인)
var doors_shown: Array = []    ## 이번 그림의 문 (캔버스 자리 = 문 가운데 아래) (확인 ④)
var props_shown: Array = []    ## 이번 그림의 낱개 [그림 이름, Rect2, 움직인 칸 Vector2] (확인)
var truck_fx_shown: Array = []  ## v11 U110 이번 그림의 트럭 단계 겉모습 [누구 "me"/"helper", "glow"/"flame"/"wheel", 그림, 장 번호, 자리] (확인)
var night := 0.0               ## v11 U110 밤 정도 (0 낮 ~ 1 밤. U108 set_hour가 정함): +18부터 차체 아래 빛, U108 밤 불빛 세기
var day_tint := Color.WHITE    ## v11 U108 화면 색조 (Feel.DAY_KEYS, 곱하기. main이 시각마다 set_hour). 흰색 = 낮
var lights_shown: Array = []   ## v11 U108 이번 프레임 밤 불빛 (확인) ["window", 조각 이름, Rect2] / ["lamp", 조각 이름, Vector2] / ["head", 차 종류, Vector2] / ["spill", who, Rect2]
var _shade: Node2D             ## U108 곱하기 겹 (색조): 옆 화면을 다 그린 뒤 위에
var _glow: Node2D              ## U108 더하기 겹 (밤 불빛): 색조 위에
var _night_art := {}           ## U108 조각 이름 → 창문 불빛 그림 (dir + Feel.NIGHT_DIR, 없으면 null)
var _lamps = null              ## U108 dir + Feel.NIGHT_DIR + lamps.json (처음 쓸 때 읽음)
var _truck_r := Rect2()        ## U108 이번 프레임 내 트럭 자리 (창문 불빛이 트럭 위로 안 비치게)
var stars: Array = []          ## v11 U110 트럭마다 강화 단계 (town.set_truck_stars)
var view_i := 0                ## 보는 트럭 (town.view_truck)
var _fx_art := {}              ## U110 그림 캐시
var fx_shown: Array = []       ## 이번 그림의 연출 [이름, 자리 …] ("parcel", "smoke", "bounce" …) (확인 ④)
var truck_drawn := Rect2()     ## 이번에 그린 트럭 (통통 포함)
var hover_truck := false       ## v11 U66 마우스가 트럭 위 (옅은 테두리, 누르면 스펙 판. main이 넣음)
var log = null           ## 미리보기(tests/preview_side.gd)가 배열을 넣으면 그린 것을 ["tex"/"rect"/"poly"/"circle", …]로 적음
var _p := -1.0           ## 지금 구간 진행도 (Trip.lap_stop_progress. −1 = 아직 안 받음)
var _n := 0              ## 이번 바퀴 서는 곳 수 (Trip.stops)
var _g := 0.0            ## 진행 누계 (바퀴가 바뀌어도 이어 셈. 계획은 이걸로)
var _t := 0.0            ## 연출 시계 (진짜 초)
var _v := 0.0            ## U7: 달리는 동안 땅 빠르기 (칸/게임 초, 지난 프레임에서 잰 것) → 빠른 배달로 선 곳을 지나갈 때
var _last_travel := 0.0
var _coasted := false    ## U7: 선 곳에서 땅이 흘렀음 → 다음 set_state가 그 자리에서 다시 계획
var _toss_pending := false   ## U7: 빠른 배달로 선 곳을 지남 → 이번 그림에서 상자를 뿌림
var _toss_since := -1.0       ## v11 U72 뿌릴 상자가 손 닿는 문을 기다리기 시작한 옆 화면 시계 (−1 = 없음). SIDE_TOSS_WAIT초 넘으면 안 뿌림 (풀숲에 안 던짐)
var _tosses := []        ## U7: 날아가는 상자 [뿌린 때 (_t), 집 줄 위 목표 x (흐른 칸 더함), 목표 y, 나는 초]
var parcel_art = null    ## U59 상자 그림 [날아가는 4장, 놓인 것] (하나라도 없으면 [] = 네모). 처음 그릴 때 읽음 (확인은 []로 바꿔 봄)
var depots := {}         ## U8: 물류센터 조각으로 바꾼 집 줄 조각 번호 k → true (확인)
var _depot_g := -1.0     ## U8: 이번 바퀴 끝 물류센터의 진행 누계 (−1 = 아직 안 정함)
var _depot_t := 0.0      ## U8: 그 물류센터 문이 트럭 옆에 오는 땅 거리 (구간 계획이 여기로 맞춰 감)
var spray := false       ## U10: 진짜 배수 ≥ SIDE_SPRAY_MULT → 선 곳에서도 안 섬 (확인)
var zero_unload := false ## v11 U107 ① 보는 트럭 상하차 0초 (town.set_drive): 배수와 상관없이 spray (서는 곳에서 안 서고 상자를 문 앞으로 포물선)
var look := "drive"      ## U10: 보이는 하는 일 (안 서는 정차·녹화 도우미면 "drive") → 연출·지나가는 차
var _stopped := 0.0      ## U10: 지금 정차가 이어진 게임 초
var _stop_s := 0.0       ## U10: 지난 정차 게임 초 (안 서는 정차 동안 더 갈 땅 = _coast)
var fuel_next := false   ## U11: 이번 바퀴 끝에 주유 (town: 보이는 트럭이 내 트럭이고 Trip.laps_to_fuel == 1)
var gases := {}          ## U11: 주유소 조각으로 바꾼 집 줄 조각 번호 k → true (확인)
var _gas := false        ## U11: 이번 바퀴 끝(_depot_g)이 주유 → _depot_t = 주유기 옆, _dock_t = 그다음 물류센터 셔터
var _dock_t := 0.0
var _gas_now := []       ## U11: 지금 짐 싣기 땅 [도착한 땅, 주유기 옆 땅 (주유 아니면 셔터), 물류센터 셔터 땅] (도착이 셔터와 같고 주유도 아니면 빈 것)
var _m := 0.0            ## U11: 지난 set_state의 진짜 배수
var _gas_seen := false   ## v11 U81 이번 바퀴 끝 옮겨 대기(_gas_now)를 짐 싣기에서 시작했나
var _stop_used := 0.0    ## v11 U81 이번 바퀴 끝 물류센터를 놓을 때 쓴 정차 초 (_stop_s)
var _refit := false      ## v11 U84 덧 2 남은 구간으로는 바퀴 끝 셔터(주유기)에 못 맞춤 (구간 길이가 바뀜 등) → _process가 화면 밖이면 다시 놓음
var _was_coast := false  ## v11 U81 지난 프레임이 안 서는 정차였나
var _dg := 0.0           ## v11 U81 지난 set_state에서 는 진행 누계 (땅을 다시 계획할 때 그 프레임 몫을 새 계획 위에서 가게. 바퀴 시간 식이 바뀐 프레임은 0)
var _pass_t := 0.0       ## v11 U81 지난 프레임 길 층 흐른 칸 (travel × 길 층 빠르기): 지나가는 차는 땅이 실제로 흐른 만큼 같이 밀림
var route_now := "town"  ## U15: 지금 노선 (set_state, 보이는 트럭의 Trip.route_id)
var segs := [[0, "town", -1]]   ## U15: 집 줄 조각 노선 구간 [시작 조각 번호, 노선, 앞 노선에서 떠나는 마을 (−1 = 처음 구간)], 차례로 (확인)
var stops_at := {}       ## U15: 서는 곳 조각으로 바꾼 집 줄 조각 번호 k → 섞기 번호 (고속도로: 문은 이 조각에만) (확인)
var _depot_k := 0        ## U15: 이번 바퀴 끝 물류센터 조각 번호 (노선이 바뀌면 그 뒤 조각부터)
var _tex := {}           ## 그림 이름 → Texture2D (없는 파일은 null). 파일마다 한 번만 읽음
var _tint := {}          ## U26 빌린 그림 이름 → 곱할 색 (Feel.SIDE_BORROW)
var _lift := {}          ## 그림 → 아래 투명 줄 수 (트럭 바퀴 바닥 맞추기)
var _used := {}          ## 로고 그림 → 보이는 칸 (투명 테두리 뺌)
# U3
var rank := 0            ## 우리 순위 (town.set_rank, 0 = 창업 전) → 게시판 포스터
var helpers := 0         ## 보조 트럭 수 (town.set_truck_count) → 반대 차선으로 가끔
var cruise := 0.0        ## 녹화 도우미(record_drive --gap)만: 0보다 크면 진행 대신 이 땅 칸/초로 달림 (게임은 0)
var runners: Array = []  ## v11 U90 도시 인도 러닝하는 사람 [{ name, x (캔버스 왼쪽), t0 (뛰기 시작한 옆 화면 시계) }] (한두 명)
var runners_shown: Array = []   ## U90 이번 그림의 러닝하는 사람 [이름, 칸 번호, Rect2] (확인)
var _runner_px := 0.0    ## U90 지난 프레임 앞 층 흐른 칸 (러닝하는 사람은 인도와 같이 밀림)
var _runner_wait := -1.0 ## U90 다음 사람까지 남은 진짜 초 (−1 = 아직 안 정함)
var passer := {}         ## 지금 지나가는 차 { kind, helper, v (칸/초, + = 오른쪽으로 = 우리를 추월), x (캔버스 왼쪽) } (없으면 빈 것)
var fades_shown: Array = []    ## 먼 층 겹쳐 바꾸기 [층, 앞 마을 그림, 뒤 마을 그림, 뒤 그림 비율 0~1] (확인 ⑥)
var marks_shown: Array = []    ## v11 U73 이번 그림의 도로 띠 [그림 이름, 캔버스 칸, 투명도] (확인)
var sway_x := 0.0              ## v11 U73 이번 그림 트럭 앞뒤 칸 (출발·섬·달림, 기준 자리 truck_rect에서)
var _moving := false           ## U73 지난 그림에서 달리던 중
var _move_at := -1000.0        ## U73 달림 ↔ 섬이 바뀐 옆 화면 시계
var _marks := {}               ## U73 도로 띠 그림 (이름 → Texture2D 또는 null)
var caps_shown: Array = []     ## 담 끝 [그림, Rect2, 뒤집음] (확인 ⑥)
var sign_board := Rect2()      ## 화면 속 표지판 초록 판 (캔버스, 없으면 크기 0) → town이 그 위에 마을 이름 글자
var sign_village := -1         ## 그 표지판이 알리는 다음 마을 (SIDE_VILLAGES 번호)
var posters_shown: Array = []  ## 게시판 포스터 [회사, 그림 이름, Rect2], 그린 순서 (뒤가 위) (확인)
var logos_shown: Array = []    ## 로고 [회사, Rect2, 그림 경로 또는 "color"] (확인)
var my_logo := 0               ## v11 U55 우리 회사 로고 번호 (GameState.logo, town.set_logo가 매 프레임)
var kick_left := 0.0           ## U40 강화 성공 뒤 치고 나감 남은 진짜 초 (kick)
var glint_left := 0.0          ## v11 U67 강화 성공 반짝임 남은 진짜 초 (kick(true))
var spin := 0.0                ## v11 U78 우리 트럭 바큇살 각도 (라디안, 땅이 흐른 만큼)
var road_rival := {}          ## v11 U48 길 라이벌 트럭 = 순위표 내 바로 위 회사 (1위면 바로 아래) { name, logo (그림 번호, −1 = 없음), ratio } (main → town). 비면 예전 (시골 라이벌 고정 배수)
var overtake := {}            ## U48 순위를 올린 순간 넘은 회사 { name, logo, rank, ratio (v11 U84) }: 다음 라이벌 트럭 = 그 회사 (v11 U86 들러리: "추월!" 글은 town이 순위가 오른 때)
var surge_until := 0          ## U48 강화 성공 뒤 이 벽시계까지 (Time.get_ticks_msec) 길 라이벌 트럭과 거리가 눈에 띄게 좁혀짐 (surge)
var aura_tier := 0            ## v11 U46 보이는 트럭의 강화 단계 구간 (0~6, town.set_truck_stars)
var _flash_at := -1            ## U46 구간을 처음 넘은 번쩍임이 시작된 벽시계 (Time.get_ticks_msec, −1 = 없음. 배속·멈춤과 상관없이)
var _flash_color := Color.WHITE
var proto_trail := false       ## U37 보이는 트럭의 프로토타입 부품이 Feel.PROTO_TRAIL_PARTS개 이상 → 트럭 뒤 금빛 꼬리 (main이 넣음)
var stickers: Array = []       ## U23 졸업 스티커 (보이는 트럭 TruckState.stickers 차례, main이 넣음) [졸업 종류, perfect]
var stickers_shown: Array = [] ## 이번 그림의 스티커 [종류, perfect, Rect2] (확인)
var passers_shown: Array = []  ## 이번 그림의 지나가는 차 [그림 이름, Rect2, 바퀴 바닥 y, 뒤집음] (확인 ⑦)
var _ours := 0.0         ## 우리 트럭 진짜 배수 (달릴 때만, 섰으면 0) → 지나가는 차 상대 빠르기
var _rng := RandomNumberGenerator.new()   ## 지나가는 차 (연출용 난수, 게임 난수 아님)
var _pass_wait := -1.0   ## 다음 차까지 남은 진짜 초 (−1 = 아직 안 정함)
var _helper_turn := 0    ## v11 U104 지나가는 보조 트럭 차례 (passer["turn"]: town이 몇 호차인지 고름. 난수를 안 써서 다른 차 순서는 그대로)
var _sign_at := 0.0      ## U4: 지난 프레임 트럭 옆 (집 줄 칸) → 표지판 (U89 터널이면 출구 기둥) 자리를 넘으면 sign_passed. 처음엔 아직 모름
var _sign_known := false
var _no_tunnel := {}   ## U89 덧 바퀴 끝 물류센터·주유소를 맞출 자리가 없어 보통 사이 구간으로 바꾼 터널 이음 { Vector2i(구간 첫 조각, 이음 번호): true } (화면 밖 앞에서만)
var tunnels_shown: Array = []  ## v11 U89 이번 그림의 터널 덧그림 [층, 조각 번호 k, 그림 이름, Rect2] (확인)
var dims_shown: Array = []     ## v11 U89 어두워짐 [들어감(true)·나옴(false), 시작한 옆 화면 시계 _t] (확인, 차례로)
var _in_tunnel := false        ## U89 지난 프레임 트럭 앞이 터널 안 (입구 기둥 ~ 출구 기둥)
var _tc_k0 := -1               ## U89 덧 4 지금 안에 있는 터널 첫 조각 (−1 = 없음)
var _tc_in := -100.0           ## 그 터널 안 장면이 시작된 때 (_t, 들어가는 어두워짐이 가장 진할 때)
var _tc_out := -1              ## 안 장면 시간이 다 돼 나온 터널 첫 조각 (땅은 아직 안이어도 in_tunnel 거짓)
var _tc_skip := false          ## 나오는 어두워짐이 가장 진할 때 땅을 출구로 건너뛸 것
var _hold_debt := 0.0          ## U89 덧 4 이번 터널 안 장면 동안 출구 앞에 붙잡아 못 간 땅 칸 (안 그림은 이만큼 더 흐름)
var skips_shown: Array = []    ## U89 덧 4 건너뛴 땅 [때, 칸] (확인)
var _tunnel_known := false
var _dim_at := -100.0          ## U89 어두워짐이 시작한 옆 화면 시계
var _run_k0 := -1              ## v11 U112 넓은 화면 터널 입구에서 카메라가 멈춰 트럭만 달려 들어가는 터널 첫 조각 (−1 = 아님)
var _run_t0 := 0.0             ## 그 달리기 시작 (_t)
var _run_from := 0.0           ## 그때 트럭 밀림 (캔버스 칸)
var _run_now := 0.0            ## 지금 달리기 트럭 밀림 (truck_shift가 땅 밀림과 큰 쪽)
var part_pops: Array = []      ## v11 U114 떨어진 부품이 문 → 트럭으로 [부품, 등급, 시작 _t, 문 땅 x (집 줄 칸), 문 y] (확인: pops_shown)
var pops_shown: Array = []     ## U114 확인: 그린 아이콘 [부품, 등급, 캔버스 자리]
var _stop_k0 := -1             ## 다듬기 26 카메라가 멈출 자리를 정해 둔 터널 첫 조각 (_pin_stop)
var _stop_x0 := 0.0            ## 그 터널 입구에서 카메라가 멈출 땅 (집 줄 칸, INF = 안 멈추고 땅대로)
var _stop_w := 0.0             ## 그때 화면 폭
var runs_shown: Array = []     ## U112 [터널 첫 조각, 시작 _t, 구멍에 닿은 _t (−1 = 아직), 건너뛴 땅 칸] (확인)
## v11 U79 얇은 길 시험판 (실행 인자 Feel.SIDE_THIN_ARG, 시골·주택가 조각만). 확인은 직접 켬
var thin_road: bool = Feel.SIDE_THIN_ARG in OS.get_cmdline_args() or Feel.SIDE_THIN_ARG in OS.get_cmdline_user_args()


func _init() -> void:
	use_dir(Feel.SIDE_DIR)


func _ready() -> void:
	_rng.seed = hash([shuffle_seed, "passer"])
	_shade = _blend_layer(CanvasItemMaterial.BLEND_MODE_MUL, _draw_shade)   # v11 U108 (자식은 이 노드 그림 뒤에 그려짐: 색조 → 불빛)
	_glow = _blend_layer(CanvasItemMaterial.BLEND_MODE_ADD, _draw_glow)


func _blend_layer(mode: CanvasItemMaterial.BlendMode, paint: Callable) -> Node2D:
	var n := Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = mode
	n.material = mat
	n.visible = false
	n.draw.connect(paint)
	add_child(n)
	return n


## v11 U108 hour시 (0~24, 넘으면 돌림)의 [색조, 밤 정도, 이름 키] (Feel.DAY_KEYS 사이를 선형으로)
static func day_look(hour: float) -> Array:
	var h := fposmod(hour, 24.0)
	var keys: Array = Feel.DAY_KEYS
	for i in keys.size() - 1:
		var a: Array = keys[i]
		var b: Array = keys[i + 1]
		if h <= b[0]:
			var f: float = 0.0 if b[0] <= a[0] else (h - a[0]) / (b[0] - a[0])
			return [(a[1] as Color).lerp(b[1], f), lerpf(a[2], b[2], f), a[3] if f < 0.5 else b[3]]
	return [keys[-1][1], keys[-1][2], keys[-1][3]]


## v11 U108 main이 매 프레임: 지금 시각 → 색조·밤 정도
func set_hour(hour: float) -> void:
	var look := day_look(hour)
	day_tint = look[0]
	night = look[1]


## 그림 폴더 (<이름>.png + manifest.json). 확인 스크립트가 없는 폴더·시험 manifest로 바꿔 봄 (문 자리가 바뀌니 계획도 다시)
func use_dir(d: String) -> void:
	dir = d
	man = read_manifest(d + "manifest.json")
	for head: String in Feel.SIDE_BORROW:   # U26 그 지역 manifest 항목이 없으면 빌린 그림 항목 (문·y·끝 자리)
		var from: String = Feel.SIDE_BORROW[head][0]
		for k: String in man["files"].keys():
			if k.begins_with(from + "_") and not man["files"].has(head + k.substr(from.length())):
				man["files"][head + k.substr(from.length())] = man["files"][k]
	road = Feel.SIDE_ROAD.merged(man["road"], true)
	_tex.clear()
	_tint.clear()
	_lift.clear()
	_night_art.clear()
	_lamps = null
	plan = []


## manifest.json → { "files": 그림 이름(확장자 뺀 파일 이름) → 항목, "road": 아는 길 숫자만 }. 층 그림 "files"와 낱개 그림 "singles"(트럭 로고 자리 등)를 한 묶음으로.
## 각각 [{file, …}] 목록 또는 {이름: {…}} 둘 다, 길 숫자는 맨 위·"road" 묶음·road 그림 항목 어디든. 파일이 없거나 깨지면 빈 것 (기본 숫자·도형, 깨졌으면 경고)
static func read_manifest(path: String) -> Dictionary:
	var out := { "files": {}, "road": {} }
	if not FileAccess.file_exists(path):
		return out
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("옆 화면 manifest를 못 읽음 (기본 자리·도형으로): %s" % path)
		return out
	var j: Dictionary = json.data
	for group in [j.get("files", {}), j.get("singles", {})]:
		if group is Array:
			for e in group:
				if e is Dictionary and e.has("file"):
					out["files"][String(e["file"]).get_file().get_basename()] = e
		elif group is Dictionary:
			for k in group:
				if group[k] is Dictionary:
					out["files"][String(k).get_file().get_basename()] = group[k]
	for src in [j, j.get("road"), out["files"].get("road")]:
		if src is Dictionary:
			for k in Feel.SIDE_ROAD:
				if src.get(k) is float:
					out["road"][k] = src[k]
	return out


## 그림 (없으면 null = 도형). U26: 그림이 아직 없는 지역 조각이면 빌린 그림 (색은 tint_of)
func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		var t := Truck.load_art(dir + name + ".png")
		var lend := borrowed(name)
		if t == null and lend != "":
			t = tex(lend)
			if t != null:
				_tint[name] = Feel.SIDE_BORROW[name.get_slice("_", 0)][1]
		_tex[name] = t
	return _tex[name]


## U26 그림 name이 Feel.SIDE_BORROW 지역 것이면 빌릴 그림 이름 (c1_row_1 → h1_row_1), 아니면 ""
static func borrowed(name: String) -> String:
	var head := name.get_slice("_", 0)
	return Feel.SIDE_BORROW[head][0] + name.substr(head.length()) if Feel.SIDE_BORROW.has(head) else ""


## U26 그림 name에 곱할 색 (빌린 그림이면 그 지역 색, 아니면 흰색)
func tint_of(name: String) -> Color:
	tex(name)
	return _tint.get(name, Color.WHITE)


## U26 전화 창 작은 그림: 노선 r의 첫 마을 한 장면 [[그림, 캔버스 칸, 색], …] (먼 층부터. 그림이 없는 층은 빠짐 = 창이 바탕색)
func thumb(r: String) -> Array:
	var v: Array = Feel.SIDE_VILLAGES[Feel.SIDE_ROUTE_VILLAGES.get(r, Feel.SIDE_ROUTE_VILLAGES["town"])["villages"][0]]
	var out := []
	for layer: Array in Feel.SIDE_LAYERS:
		var img: String = { "sky": v[6], "mountain": v[2], "far": v[3], "mid": v[4], "row": v[1] + "_row_1", "road": v[7], "front": v[1] + "_front_1" }[layer[0]]
		var t := tex(img)
		if t != null:
			out.append([t, Rect2(Vector2(0, _top(img, layer[3])), t.get_size()), tint_of(img)])
	return out


## town.set_drive가 매 프레임 (보이는 트럭: 노선 Trip.route_id, 진짜 배수 Trip.speed_mult, 진행도 Trip.lap_stop_progress, 서는 곳 수 Trip.stops,
## 하는 일 Trip.phase, 배달 모습 Road.delivery_stage, 돌발 "flat"/"drowsy"/"", 이번 바퀴 연속 배송 곳).
## 진행이 는 만큼 누계를 더하고 (바퀴가 바뀌어 0으로 돌아가면 지난 바퀴 남은 몫 + 새 진행도 → 안 튐) 땅 거리는 계획 위 그 누계 자리.
## U11: clock = 바퀴 시계 (주유 뒤 물류센터로 가는 때), fuel = 이번 바퀴 끝에 주유
func set_state(route: String, m: float, progress := 0.0, places := 0, p := "drive", d := 0, incident := "", clock := 0.0, fuel := false) -> void:
	if not Feel.SIDE_ROUTE_VILLAGES.has(route):
		route = "town"
	if _p < 0.0:   # U15 처음 (또는 보는 트럭을 바꿈 = cut): 다 그 노선으로
		segs = [[0, route, -1]]
		_no_tunnel.clear()
	elif route != segs[-1][1]:
		_switch_route(route)
	var turned := route != route_now
	route_now = route
	var reduce: bool = Prefs.get_value("ui/reduce_motion")
	mult = minf(m, 1.0) if reduce else m
	var road: String = lap_route if lap_route != "" else Feel.SIDE_ROUTE_VILLAGES[route].get("road", route)   # U26 지역은 고속도로 길, U65 돈 버는 노선 길이
	leg_len = Road.leg_length(Road.map(road)["lap"] * Feel.SIDE_GROUND_PX, places, mult, m)
	spray = zero_unload or m >= Feel.SIDE_SPRAY_MULT - 0.0001 or leg_len < Feel.SIDE_SPRAY_LEG_PX   # v11 U81 짧은 구간도 (가다 서기 되풀이 = 멈칫), U107 상하차 0초
	if not spray:
		_toss_since = -1.0   # v11 U72 뿌리기에서 내려오면 기다리던 상자는 안 뿌림
	look = "drive" if cruise > 0.0 or (p == "stop" and spray) or (p == "incident" and in_tunnel_slot()) else p   # v11 U89 터널 안 돌발은 나올 때까지 달림
	_ours = mult if look == "drive" else 0.0
	phase = p
	delivery = d
	fuel_next = fuel
	var dp := 0.0
	var wrap := progress < _p and (p == "load" or (_p >= _n - 0.000001 and progress < 1.0))   # 바퀴가 바뀜 (복귀 길 → 다음 바퀴 처음)
	if _p >= 0.0:
		dp = _n + 1.0 - _p + progress if wrap else progress - _p
	# U11 [QA]: 엔진 단계·옵션으로 진짜 배수가 바뀌면 같은 바퀴 시계의 진행도가 새 시간 식으로 크게 뜀 (줄면 바퀴가 바뀐 것으로 읽어 마을 하나) →
	# 진행 누계는 따라가고 (바퀴 끝 물류센터 자리가 그대로 맞음) 땅은 그 자리에서 다시 계획
	var anchor := _p >= 0.0 and not wrap and (m != _m or dp < 0.0 or turned)   # U15: 창업으로 주택가가 되면 바퀴 중간에 시간 식이 바뀜
	_m = m
	_p = progress
	_n = places
	_g += dp
	_dg = 0.0 if anchor else dp
	if anchor:
		_coasted = true
	else:
		ideal += dp * leg_len
	if cruise > 0.0:   # 녹화 도우미: 땅은 _process가 (계획은 끝나면 그 자리에서 다시)
		acts = Road.acts(mult, look, 0, "", route)
		return
	_follow((1.0 if reduce else Feel.ROAD_FLOW_CAP) / Road.flow_mult(mult))
	if p == "load" and not _gas_now.is_empty():   # v11 U72 처음 SIDE_DOCK_MOVE초 동안 도착한 자리 → 셔터 (주유면 주유기). U11 주유: SIDE_GAS_SECONDS 뒤 SIDE_GAS_MOVE초 동안 셔터로
		var from: float = gas_arrive_at() + Feel.SIDE_GAS_SECONDS   # v11 U84 덧 2 주유는 주유기 앞에 선 뒤부터 SIDE_GAS_SECONDS초
		travel = ease_move(_gas_now[0], _gas_now[1], 0.0, _gas_now[4], clock) if clock < from or not _gas_now[3] else ease_move(_gas_now[1], _gas_now[2], from, _gas_now[5], clock)
		_coasted = true   # 다음 바퀴 첫 구간은 지금 자리에서 (U81: 옮겨 대기가 다 안 끝났어도 툭 안 옮김)
		_gas_seen = true
	elif not _gas_now.is_empty() and not _gas_seen:   # v11 U81 바퀴 끝에 닿았는데 아직 싣기가 아님 → 도착한 자리
		travel = _gas_now[0]
		if _g > plan[0] + 0.000001:   # 싣기 없이 다음 바퀴로 감 (상하차 0초): 거기서 이어서 (전엔 셔터로 순간 이동)
			_gas_now = []
			_coasted = true
	elif p != "load":
		_gas_now = []
	acts = Road.acts(mult, look, d, incident, route)


## 땅 거리 = 지금 계획 위 (진행 누계로 곧게). 설 곳에 닿으면 그 자리에서 다음 계획 (한 번에 여러 곳을 지나도 차례로),
## 구간 길이가 바뀌면 (단계·노선·움직임 줄이기) 지금 자리에서 다시 → 안 튐. stretch = 화면 흐름 상한까지 남은 배수.
## U6: 배수가 올라도 상한 아래면 구간 길이가 그대로라, 계획 빠르기가 지금 상한(stretch)을 넘으면 그것도 지금 자리에서 다시
func _follow(stretch: float) -> void:
	var eps := 0.000001   # 진행 누계는 소수 더하기라 설 곳에 아주 조금 모자랄 수 있음 → 닿은 것으로
	if plan.is_empty():   # U8 처음·밖에서 땅을 옮김 (확인·녹화 도우미): 물류센터를 다시 정함. 싣는 중이면 가장 가까운 조각을 물류센터로 하고 땅을 그 문에
		depots.clear()
		gases.clear()
		stops_at.clear()
		_no_tunnel.clear()   # v11 U89 덧 뺀 터널도 다시 (물류센터를 다시 정하며 필요하면 또 뺌)
		_gas_now = []
		_depot_g = -1.0
		if phase == "load":
			_place_depot(_g, travel, -INF, 1.0)
			travel = _depot_t
	if _coasted and not plan.is_empty():   # U7: 빠른 배달로 선 곳을 지나며 간 만큼 → 지금 자리에서 다시
		plan = _plan_from(_g - _dg, travel, stretch, leg_ratio(plan))   # v11 U81 이번 프레임 진행(_dg)은 새 계획 위에서 감 (전엔 버려져 뿌린 곳마다 한 프레임 멈칫)
	_coasted = false
	if plan.is_empty() or (_g < plan[2] - eps and (absf(leg_len - plan[4]) > plan[4] * 0.01 or leg_ratio(plan) > stretch + 0.0001)):
		plan = _plan_from(_g, travel, stretch, 1.0 if plan.is_empty() else leg_ratio(plan))
	var guard := 0
	while _g >= plan[2] - eps and guard < 1000:
		last_stop = plan
		_toss_pending = _toss_pending or (spray and plan[2] < _depot_g - 0.000001)   # U10: 안 서는 정차는 닿는 순간 뿌림 (선 프레임이 없어도). 바퀴 끝 물류센터는 싣는 곳이라 안 뿌림
		var x1: float = plan[3]
		if plan[2] >= _depot_g - 0.000001:   # U11: 바퀴 끝 = 이번 짐 싣기 자리. 주유면 주유기 옆 → 물류센터 셔터 (다음 바퀴는 셔터에서 계획)
			# v11 U72: 도착한 땅(x1)이 셔터(주유기)와 다르면 (배수 범위에 잘려 못 맞춘 구간) 짐 싣기 처음에 셔터로 옮겨 댐 = 언제나 셔터 앞에서 싣기
			# v11 U81 옮겨 대는 초 = 거리 ÷ 흐름 상한 + SIDE_MOVE_RAMP (ease_move 가운데 빠르기 ≤ 상한), SIDE_DOCK_MOVE·SIDE_GAS_MOVE 이상.
			# 싣기가 없는 바퀴 끝 (상하차 0초) = 옮겨 댈 틈이 없음 → 도착한 자리에서 다음 바퀴 (set_state, 전엔 셔터로 순간 이동)
			var cap := move_cap()
			_gas_now = [x1, _depot_t, _dock_t, _gas, maxf(Feel.SIDE_DOCK_MOVE, absf(x1 - _depot_t) / cap + Feel.SIDE_MOVE_RAMP),
					maxf(Feel.SIDE_GAS_MOVE, absf(_dock_t - _depot_t) / cap + Feel.SIDE_MOVE_RAMP)] if _gas or absf(x1 - _depot_t) > 0.5 else []
			_gas_seen = false
			x1 = _dock_t
		plan = _plan_from(plan[2], x1, stretch, leg_ratio(plan))
		guard += 1
	travel = lerpf(plan[1], plan[3], (_g - plan[0]) / (plan[2] - plan[0]))


## 진행 누계 g0, 땅 x0에서 다음 서는 곳까지: [g0, x0, g1, x1, 구간 길이, 문에 서나, 찾은 범위 아래 배수, 위 배수].
## 찾는 범위 = 이상 거리의 1 ± SIDE_LEG_FIT배 ∩ 앞 구간 배수(prev) ± SIDE_LEG_FIT ∩ 흐름 상한(stretch, 늘 1 이상) → 구간이 바뀌어도 빠르기가 툭 안 바뀜.
## 그 안의 문 중 이상에 가장 가까운 곳, 없으면 범위 안에서 이상에 가장 가까운 자리
func _plan_from(g0: float, x0: float, stretch: float, prev: float) -> Array:
	var q := _p - (_g - g0)   # 계획 시작 자리의 이번 바퀴 진행
	if absf(q - roundf(q)) < 0.000001:
		q = roundf(q)
	var g1 := g0 + next_stop(q, _n) - q
	var want := (g1 - g0) * leg_len
	var lap_q := q - (_n + 1.0) if q >= _n + 1.0 - 0.000001 else q   # 이번 바퀴 진행 (물류센터 = 0)
	if _depot_g < g0 + 0.000001:   # U8: 지난 물류센터를 떠남 (또는 처음) → 이번 바퀴 끝 물류센터를 화면 밖 앞에
		_place_depot(g0 + _n + 1.0 - lap_q, x0 + (_n + 1.0 - lap_q) * leg_len + _coast(lap_q), x0, stretch, fuel_next)
	var aim := 1.0   # U8: 물류센터까지 남은 구간들이 고르게 나눠 맞출 배수 (마지막 구간은 그 문). U10: 남은 안 서는 정차 동안 갈 땅은 빼고
	if g1 <= _depot_g + 0.000001:
		aim = (_depot_t - x0 - _coast(lap_q)) / ((_depot_g - g0) * leg_len)
	var fit := Feel.SIDE_LEG_FIT
	var hi := minf(1.0 + fit, minf(prev * (1.0 + fit), stretch))
	var lo := minf(maxf(1.0 - fit, prev / (1.0 + fit)), hi)   # 다듬기 26 문워크: 앞 구간이 상한보다 빨랐으면 (60배속 등) lo > hi → 새 계획도 상한을 넘어 매 프레임 다시 계획 = 트럭이 선 채 진행만 가다 물류센터를 지나쳐 거꾸로 옮겨 댐
	var x1 := x0 + want * clampf(aim, lo, hi)
	if g1 >= _depot_g - 0.000001 and aim < lo:   # 다듬기 26 마지막 구간은 느려져도 셔터에 (지나쳐 뒤로 옮겨 대지 않게. 이미 지났으면 그 자리)
		x1 = x0 + want * maxf(aim, 0.0)
	if g1 < _depot_g - 0.000001 and (aim < lo - 0.001 or aim > hi + 0.001):
		_refit = true
	var door := false
	# U15 고속도로: 서는 곳 조각을 놓고 그 문에 (안 서고 뿌리면 놓기만). 다듬기 26 문은 흐름 상한 (stretch) 안만: 넓은 화면은 화면 밖 첫 조각이 멀어
	# 상한 넘는 문에 맞추면 매 프레임 다시 계획 (선 채 진행만 감) → 한 번에 튀어 감·물류센터를 지나쳐 뒤로 옮겨 댐. 그 안에 문이 없으면 길에 섬
	var stop := _place_stop(x1, x0, x0, x0 + want * stretch) if g1 < _depot_g - 0.000001 else []
	var g2 := g1 + next_stop(q + g1 - g0, _n) - (q + g1 - g0)
	if g2 < _depot_g - 0.000001:   # 다듬기 26 다음 구간 서는 곳은 아직 화면 밖일 때 미리 놓음 (넓은 화면은 그 구간을 계획할 때 이미 화면 안)
		var x2 := x1 + (g2 - g1) * leg_len
		_place_stop(x2, x0, x2 - (g2 - g1) * leg_len * fit, x2 + (g2 - g1) * leg_len * fit)
	if not stop.is_empty():
		if not spray:
			x1 = stop[0]
			door = true
	else:
		var last := g1 >= _depot_g - 0.000001   # v11 U72 바퀴 끝 = 물류센터 셔터 (aim): 근처 집 문에 맞추면 셔터를 지나쳐 섬 → 안 맞춤
		for t: float in ([] if spray or last else door_travels(x0 + want * lo, x0 + want * hi)):   # U10: 안 서면 문에 맞출 까닭이 없음 (빠르기만 고르게)
			if not door or absf(t - x0 - want * aim) < absf(x1 - x0 - want * aim):
				x1 = t
				door = true
	return [g0, x0, g1, x1, leg_len, door, lo, hi]


## U15 고속도로 (그 자리 노선 stop > 0): 땅 x(문이 트럭 옆에 오길 바라는 자리)에 가장 가까운 문이 오게, 화면 밖 앞 집 줄 조각 하나를 서는 곳 조각
## (<앞글자>_stop_<섞기>)으로 바꿈 → [그 문이 트럭 옆에 오는 땅]. 사이 구간·물류센터·주유소 조각과 지금(땅 x0) 화면에 보이는 조각은 안 바꿈.
## 그 자리 노선에 서는 곳 조각이 없으면 (시골·주택가) 빈 것 → 집 줄 문 찾기 그대로
func _place_stop(x: float, x0: float, a := -INF, b := INF) -> Array:
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var at := door_x()
	var kf := floori((x * v + at) / w)
	if Feel.SIDE_ROUTE_VILLAGES[section(kf)[5]]["stop"] <= 0:
		return []
	var first := maxi(kf - 2, ceili((floorf(x0 * v) + view_w) / w))
	var best := []
	var ks: Array = range(first, first + 5)
	ks.append_array(stops_at.keys().filter(func(k): return k < first and k >= kf - 3))   # 다듬기 26 이미 놓은 (화면에 보이는) 서는 곳도
	for k: int in ks:
		var s := section(k)
		var n: int = Feel.SIDE_ROUTE_VILLAGES[s[5]]["stop"]
		if s[1] or n <= 0 or depots.has(k) or gases.has(k):
			continue
		var pick: int = stops_at.get(k, piece(shuffle_seed + 503, k, n))
		for d: Vector2 in doors("%s_stop_%d" % [Feel.SIDE_VILLAGES[s[0]][1], pick + 1], pick, row[3]):
			var t := (k * w + d.x - at + 0.5) / v
			if t < a or t > b:   # 다듬기 26 이 구간 범위 밖
				continue
			if best.is_empty() or absf(t - x) < absf(best[0] - x):
				best = [t, k, pick]
	if best.is_empty():
		return []
	for k: int in stops_at.keys():   # 화면 왼쪽으로 다 지나간 것은 지움
		if (k + 1) * w < floorf(x0 * v):
			stops_at.erase(k)
	stops_at[best[1]] = best[2]
	return [best[0]]


## U15 노선이 바뀜 (다음 바퀴부터 = 바퀴 끝 물류센터에서): 이번 바퀴 끝 물류센터 조각 뒤, 지금 화면 밖 첫 조각부터 새 노선 구간 (사이 구간부터).
## 아직 화면에 안 나온 앞 구간은 지움 (바꿨다가 되돌리면 그대로 이어짐). 화면 왼쪽으로 다 지나간 구간도 지움
func _switch_route(r: String) -> void:
	var row := _layer("row")
	var w := _piece_w(row)
	var off := floorf(travel * row[1])
	var k := ceili((off + view_w) / w)
	if _depot_g >= 0.0:
		k = maxi(k, _depot_k + 1)
	while segs.size() > 1 and segs[-1][0] >= k:
		segs.pop_back()
	while segs.size() > 1 and segs[1][0] < floori(off / w) - 2:
		segs.pop_front()
	if segs[-1][1] == r:
		return
	var s := section(k - 1)
	segs.append([k, r, s[4] if s[1] else s[0]])


## U15 보는 트럭을 바꿈 (town.pick_truck): 다음 set_state를 처음처럼 (그 트럭 노선으로 다, 땅은 그 자리에서 다시 계획)
func cut() -> void:
	_p = -1.0
	plan = []
	_tunnel_known = false   # v11 U89 그 자리에서 다시 그리면 터널 안이어도 안 어두워짐
	_dim_at = -100.0   # U89 덧 하던 어두워짐도 끝 (안·바깥 그림을 그 자리 것으로 바로)
	_tc_k0 = -1   # U89 덧 4 안 장면 시계·나온 터널·건너뛰기도 처음부터
	_tc_out = -1
	_tc_skip = false
	_hold_debt = 0.0
	_stop_k0 = -1   # 다듬기 26
	runners.clear()   # v11 U90 다른 트럭·동네 = 다른 인도
	passer = {}   # v11 U81 다른 트럭 = 다른 길 (지나가던 차는 그 땅과 같이 툭 옮겨지므로 지움)


## v11 U81 주유 바퀴 짐 싣기: 주유기 → 셔터 옮겨 대기가 끝나는 바퀴 시계 (town: 가는 동안 말풍선 없음). 주유 옮겨 대기가 아니면 SIDE_GAS_SECONDS + SIDE_GAS_MOVE
func gas_done_at() -> float:
	if _gas_now.size() > 5 and _gas_now[3]:
		return gas_arrive_at() + Feel.SIDE_GAS_SECONDS + _gas_now[5]
	return Feel.SIDE_GAS_SECONDS + Feel.SIDE_GAS_MOVE


## v11 U84 덧 2 주유 바퀴 짐 싣기: 주유기 앞에 서는 바퀴 시계 (도착한 자리가 주유기면 0, 아니면 주유기로 옮겨 대기가 끝날 때). town: "주유 중"·"-N원"은 이때부터
func gas_arrive_at() -> float:
	if _gas_now.size() > 5 and _gas_now[3] and absf(_gas_now[0] - _gas_now[1]) > 0.5:
		return _gas_now[4]
	return 0.0


## v11 U81 a → b 옮겨 대기 (t0초부터 dur초, 지금 t초): 처음·끝 SIDE_MOVE_RAMP초는 고르게 빨라지고 느려짐, 가운데는 일정 = 거리 ÷ (dur − ramp)
static func ease_move(a: float, b: float, t0: float, dur: float, t: float) -> float:
	var u := clampf(t - t0, 0.0, dur)
	var r := minf(Feel.SIDE_MOVE_RAMP, dur / 2.0)
	var vc := (b - a) / (dur - r)
	if u < r:
		return a + 0.5 * vc / r * u * u
	if u > dur - r:
		return b - 0.5 * vc / r * (dur - u) * (dur - u)
	return a + vc * (u - r / 2.0)


## v11 U81 옮겨 대기 땅 빠르기 상한 (칸/초) = 화면 흐름 상한 배수 × SIDE_PASS_PX (움직임 줄이기면 1배)
func move_cap() -> float:
	return (1.0 if Prefs.get_value("ui/reduce_motion") else Feel.ROAD_FLOW_CAP) * Feel.SIDE_PASS_PX


## U10 안 서는 정차(spray)면 진행 q 뒤 이번 바퀴에 남은 서는 곳마다 선 동안 더 갈 땅 (달리던 빠르기 × 지난 정차 초), 아니면 0
## shortcut: 정차 초를 지난 정차로 잼 (켜고 첫 정차 전엔 0 → 그 바퀴는 물류센터를 조금 지나칠 수 있음). Trip에 정차 초 약속 함수가 생기면 그것으로
func _coast(q: float) -> float:
	if not spray:
		return 0.0
	return _v * _stop_s * maxi(0, _n + 1 - maxi(1, floori(q) + 1))   # 남은 서는 곳 수 (v11 C51: 모든 곳에 섬)


## 구간 계획의 땅 빠르기 배수 (이상 거리에 대한 계획 거리. 1 = U14b 그대로)
static func leg_ratio(p: Array) -> float:
	return (p[3] - p[1]) / ((p[2] - p[0]) * p[4])


## 진행 q 다음에 서는 곳 (이번 바퀴 진행 값): 연속 배송으로 건너뛰는 곳은 안 섬, 이번 바퀴에 더 없으면 물류센터 = n + 1 (U8: 짐 싣는 자리),
## 물류센터에서는 다음 바퀴 1번 = n + 2 (다음 바퀴 연속 배송은 아직 모름 → 섬). q가 음수(큰 걸음으로 지난 바퀴에서 계획)면 이번 바퀴 1번
static func next_stop(q: float, n: int) -> float:
	var h := 1 if q < 0.0 else floori(q) + 1
	if h <= n:
		return float(h)
	return n + 1.0 if q < n + 1.0 - 0.000001 else n + 2.0


## U8 물류센터 조각 안에서 트럭(가운데)이 설 자리 x = manifest "dock" (열린 셔터 가운데), 없으면 조각 가운데 (도형 셔터)
func dock_x(img := Feel.SIDE_DEPOT) -> float:
	var d = man["files"].get(img, {}).get("dock")
	return float(d[0]) if d is Array and not d.is_empty() else Feel.BIG_CANVAS.x / 2.0


## U11 주유소 조각 안에서 트럭(가운데)이 설 자리 x = manifest "pump" (주유기), 없으면 Feel.SIDE_GAS_PUMP_X (도형 주유기)
func pump_x(img := Feel.SIDE_GAS) -> float:
	var d = man["files"].get(img, {}).get("pump")
	return float(d[0]) if d is Array and not d.is_empty() else Feel.SIDE_GAS_PUMP_X


## U8 물류센터 자리: 땅 x (이상으로 바퀴 끝에 닿는 곳) 근처 집 줄 조각 중, 그 셔터(dock)까지 가려면 남은 구간들이 평균 몇 배로 가야 하나(r)가
## 맞출 수 있는 범위 (1 ± SIDE_LEG_FIT의 0.8, 흐름 상한 stretch 아래) 안에서 1에 가장 가까운 것 (범위 안에 없으면 범위에 가장 가까운 것).
## 사이 구간 조각과 지금(땅 x0) 화면에 보이는 조각은 안 바꿈 (x0 = −INF면 화면 상관없이 x에 가장 가까운 것). 화면 왼쪽으로 다 지나간 물류센터는 지움
## (떠나는 순간에는 싣는 물류센터가 아직 화면에 있어서 남음). U11 gas = 주유: 고르는 조각 k = 주유소 (트럭 가운데 = 주유기), 물류센터는 k + 1
func _place_depot(g: float, x: float, x0: float, stretch: float, gas := false) -> void:
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var center := truck_rect().get_center().x
	var kf := (x * v + center - Feel.BIG_CANVAS.x / 2.0) / w   # 고르기 시작 자리 (셔터가 조각 가운데쯤이라고 봄)
	var first := floori(kf) - 2 if x0 == -INF else maxi(floori(kf) - 2, ceili((floorf(x0 * v) + view_w) / w))
	var lo := 1.0 - Feel.SIDE_LEG_FIT * 0.8
	var hi := minf(1.0 + Feel.SIDE_LEG_FIT * 0.8, stretch)
	var best := first
	var best_cost := INF
	var best_at := 0.0
	for again in 2:   # v11 U89 덧: 화면 밖 앞 터널 (3조각)에 막혀 맞출 자리가 없으면 그 터널을 보통 이음으로 바꾸고 한 번 더 (이어 달린 바퀴만: 켤 때·땅을 옮긴 뒤 첫 바퀴는 그대로)
		for k in range(first, first + 12):
			if section(k)[1] or (gas and section(k + 1)[1]):
				continue
			# U16: 그 조각에 놓일 물류센터·주유소 그림 (지금 지나는 동네 것)의 셔터·주유기 자리 → 조각 왼쪽이 화면 여기 오면 트럭 가운데 = 셔터 가운데 (주유기)
			var at := center - (pump_x(_art_at(k, "gas")) if gas else dock_x(_art_at(k, "depot")))
			var cost := absf(k - (x * v + at) / w)   # 화면 상관없이 (켤 때·땅을 옮겼을 때 싣는 자리)
			if x0 != -INF:
				var r := ((k * w - at + 0.5) / v - x0) / maxf(x - x0, 1.0)
				cost = absf(r - 1.0) if r >= lo and r <= hi else 10.0 + minf(absf(r - lo), absf(r - hi))
			if cost < best_cost:
				best = k
				best_cost = cost
				best_at = at
		if best_cost < 10.0 or again > 0 or _depot_g < 0.0 or not _drop_tunnels(floori(kf), maxi(first, ceili((floorf(travel * v) + view_w) / w))):
			break
		best_cost = INF
	for list: Dictionary in [depots, gases]:   # U11: 주유 뒤 계획은 셔터 자리(x0)에서지만 화면은 아직 주유기 옆 → 지금 땅과 x0 중 앞 것으로
		for k: int in list.keys():
			if (k + 1) * w < floorf(minf(x0, travel) * v):
				list.erase(k)
	depots[best + (1 if gas else 0)] = true
	if gas:
		gases[best] = true
	_depot_g = g
	_stop_used = _stop_s
	_depot_k = best + (1 if gas else 0)
	_depot_t = (best * w - best_at + 0.5) / v
	_gas = gas
	_dock_t = ((best + 1) * w - center + dock_x(_art_at(best + 1, "depot")) + 0.5) / v if gas else _depot_t


## v11 U89 덧 조각 k0 둘레 (−3 ~ +3)의 마을 이음 터널 중 첫 조각이 lim 이상 (화면 밖 앞)인 것을 보통 이음으로 바꿈 (_no_tunnel). 바꾼 것이 있나
## (3조각 터널은 짧은 시골 바퀴 (약 7조각) 끝 물류센터를 ±12% 안에 못 맞추게 막음. 노선이 바뀌는 터널은 물류센터 뒤라 안 건드림)
func _drop_tunnels(k0: int, lim: int) -> bool:
	var did := false
	var wide := maxi(0, ceili(view_w / _piece_w(_layer("row"))) - 1)   # v11 U112 넓은 화면은 입구 앞 (화면 폭 − 1조각)에서 카메라가 멈춰 트럭이 건너뛰므로 그만큼 앞 터널도
	for k in range(k0 - Feel.SIDE_TUNNEL_PIECES, k0 + 4 + wide):   # U89 덧 4 바퀴 끝 둘레 = 터널 조각 수만큼 (조각 수를 바꿔도)
		var s := section(k)
		if s[1] and s[7] and s[9].y >= 0 and k - s[2] >= lim:
			_no_tunnel[s[9]] = true
			did = true
	return did


## v11 U81 안 서는 정차 동안 더 갈 땅(_coast)을 모르고 (켤 때·보는 트럭을 바꿨을 때 _stop_s가 0이거나 다른 트럭 것) 물류센터를 놓았으면,
## 첫 정차를 잰 뒤 아직 화면 밖인 그 물류센터(주유소)를 새 정차 초로 다시 놓음 → 바퀴 끝에 셔터를 수백 칸 지나쳐 거꾸로 옮겨 대지 않게.
## v11 U84 덧 2: 남은 구간으로 못 맞출 때 (_refit)·주유 여부가 바뀔 때도 (gas = 새로 놓을 것이 주유소인가)
func _replace_depot(gas: bool) -> void:
	var row := _layer("row")
	var w := _piece_w(row)
	var first := _depot_k - (1 if _gas else 0)
	if _depot_g <= _g or plan.is_empty() or first * w < floorf(travel * row[1]) + view_w:
		return
	depots.erase(_depot_k)
	gases.erase(first)
	var lap_q := _p - (_n + 1.0) if _p >= _n + 1.0 - 0.000001 else _p
	var stretch := (1.0 if Prefs.get_value("ui/reduce_motion") else Feel.ROAD_FLOW_CAP) / Road.flow_mult(mult)
	var x0: float = _gas_now[2] if phase == "load" and _gas_now.size() > 2 else travel   # v11 U89 싣는 중이면 옮겨 대기가 끝날 셔터 자리에서 (다음 바퀴 시작)
	_place_depot(_depot_g, x0 + (_depot_g - _g) * leg_len + _coast(lap_q), x0, stretch, gas)
	_coasted = true   # 남은 구간을 새 자리로


## U15 노선 r의 물류센터("depot")·주유소("gas") 조각 그림 이름: 그 노선 그림 파일이 있으면 그것, 없으면 시골 것 (SIDE_DEPOT·SIDE_GAS. 그것도 없으면 도형)
func route_art(r: String, key: String) -> String:
	var name: String = Feel.SIDE_ROUTE_VILLAGES[r][key]
	return name if tex(name) != null else (Feel.SIDE_DEPOT if key == "depot" else Feel.SIDE_GAS)


## U16 마을 v (노선 r)에 놓는 물류센터·주유소 그림: 그 동네 것 (Feel.SIDE_VILLAGE_ART, 그림 파일이 있을 때), 없으면 노선 것 (route_art)
func place_art(v: int, r: String, key: String) -> String:
	var name: String = Feel.SIDE_VILLAGE_ART.get(Feel.SIDE_VILLAGES[v][1], {}).get(key, "")
	return name if name != "" and tex(name) != null else route_art(r, key)


## 집 줄 조각 k 자리에 놓는 물류센터·주유소 그림 (place_art)
func _art_at(k: int, key: String) -> String:
	var s := section(k)
	return place_art(s[0], s[5], key)


## U15 집 줄 조각 그림 종류: "depot"·"gas" (어느 노선 것이든) / "gap" (사이 구간 앞글자) / "stop" (서는 곳 조각) / "open" (서는 곳 조각이 있는 노선의
## 마을 집 줄 = 문 없음) / "house"
static func piece_kind(img: String) -> String:
	if img.begins_with("tunnel_") or img.ends_with("_join_row"):   # v11 U89 터널 조각 = 사이 구간 (문 없음, 끝 풀). U89 덧 사막·설산 언덕 (tunnel_desert_* 등)도. U91 마을 이음
		return "gap"
	if img == Feel.SIDE_DEPOT:
		return "depot"
	if img == Feel.SIDE_GAS:
		return "gas"
	for a: Dictionary in Feel.SIDE_VILLAGE_ART.values():   # U16 동네 물류센터·주유소
		if img == a.get("depot", ""):
			return "depot"
		if img == a.get("gas", ""):
			return "gas"
	var head := img.get_slice("_", 0)
	for r: Dictionary in Feel.SIDE_ROUTE_VILLAGES.values():
		if img == r["depot"]:
			return "depot"
		if img == r["gas"]:
			return "gas"
		if head == r["gap"]:
			return "gap"
		if r["stop"] > 0:
			for v: int in r["villages"]:
				if Feel.SIDE_VILLAGES[v][1] == head:
					return "stop" if img.contains("_stop_") else "open"
	return "house"


## 문이 오는 트럭 옆 x (캔버스)
func door_x() -> float:
	var r := truck_rect()
	return r.position.x + r.size.x * Feel.SIDE_DOOR_AT


## 땅 거리 a 초과 ~ b 이하에서 집 줄의 문이 트럭 옆(door_x)에 오는 땅 거리들 (흐른 칸 = 내림(땅 × 빠르기)이라 + 0.5칸)
func door_travels(a: float, b: float) -> Array:
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var at := door_x()
	var out := []
	for k in range(floori((a * v + at) / w) - 1, floori((b * v + at) / w) + 1):
		var pc := layer_piece(row, k)
		for d: Vector2 in doors(pc[0], pc[1], row[3]):
			var t := (k * w + d.x - at + 0.5) / v
			if t > a and t <= b:
				out.append(t)
	return out


## 조각 그림 img(섞기 번호 pick)의 문 자리들 (조각 왼쪽 위 기준, 문 가운데 아래). manifest "doors" ([문 가운데 x, 문 아래 y] 그림 안)가 먼저,
## 없으면 도형 집의 문. 사이 구간처럼 집이 없는 조각은 빈 목록 (manifest 빈 목록 그대로)
func doors(img: String, pick: int, shape: Array) -> Array:
	var out := []
	var list = man["files"].get(img, {}).get("doors")
	if list is Array:
		for d in list:
			if d is Array and d.size() >= 2:
				out.append(Vector2(d[0], d[1]))
		return out
	match piece_kind(img):
		"gap", "depot", "gas", "open":   # 사이 구간 도형 = 집 없음, U8 물류센터·U11 주유소는 배달 문이 없음 (트럭은 dock_x·pump_x에 섬), U15 고속도로 집 줄 = 가드레일·들판
			return out
		"stop":   # U15 도형 휴게소·물류 창고: 문 하나
			return [Vector2(Feel.SIDE_STOP_DOOR_X, shape[1] - shape[0] - 6.0)]
	for i in Feel.SIDE_HOUSES:
		out.append(Vector2(_house_x(i, pick) + Feel.SIDE_HOUSE_SIZE.x / 2.0, shape[1] - shape[0] - 6.0))
	return out


## 도형 집 i의 벽 왼쪽 (조각 안 x)
func _house_x(i: int, pick: int) -> float:
	return float(Feel.BIG_CANVAS.x) * i / Feel.SIDE_HOUSES + Feel.SIDE_HOUSE_X0 + Feel.SIDE_HOUSE_JITTER * pick


## 조각 위 낱개 [[낱개 그림 이름, 조각 왼쪽 위 기준 발 자리 (가운데, 그림 아래 끝 바로 아래 줄), 집 줄 뒤에 그리나], …].
## manifest에 그 조각 항목이 있으면 그 안의 자리 후보: 키 "cat" → <마을>_cat (SIDE_PROP_SHAPES에 있는 낱개만), 값 [그림 왼쪽 x, 맨 아래 줄 y], "<키>_behind": true = 집 줄 뒤.
## 항목이 없는 도형 조각은 Feel.SIDE_PROPS (마을 낱개 SIDE_PROP_KINDS)
func props(img: String, shape: Array) -> Array:
	var village := img.get_slice("_", 0)
	var out := []
	if man["files"].has(img):
		var e: Dictionary = man["files"][img]
		for k: String in e:
			var name := village + "_" + k
			if Feel.SIDE_PROP_SHAPES.has(name) and e[k] is Array and e[k].size() >= 2:
				out.append([name, Vector2(e[k][0] + floorf(prop_size(name).x / 2.0), e[k][1] + 1.0), e.get(k + "_behind") == true])
		return out
	var kinds: Dictionary = Feel.SIDE_PROP_KINDS.get(village, {})
	var top := _top(img, shape)
	for p: Array in Feel.SIDE_PROPS:
		if Feel.SIDE_PROP_SHAPES.has(kinds.get(p[0], "")):
			out.append([kinds[p[0]], Vector2(p[1], p[2] - top), false])
	return out


## 낱개 그림 크기 (없으면 도형 크기)
func prop_size(name: String) -> Vector2:
	var t := tex(name)
	return Vector2(t.get_size()) if t != null else Feel.SIDE_PROP_SHAPES[name][0]


func _process(delta: float) -> void:
	var real := delta / Engine.time_scale if Engine.time_scale > 0.0 else delta
	_t += real
	kick_left = maxf(0.0, kick_left - real)
	glint_left = maxf(0.0, glint_left - real)
	if not Prefs.get_value("ui/reduce_motion"):   # v11 U78 바퀴가 땅 빠르기만큼 구름
		spin += minf(ground_px() / Feel.SIDE_WHEEL_R["truck"], Feel.SIDE_SPIN_MAX) * real
	if cruise > 0.0:   # 녹화 도우미: 땅은 이 빠르기로만 (U10: 사이 구간 정차에서 아래처럼 또 더해 2배가 됐음)
		travel += cruise * real
		plan = []
	elif delta > 0.0:   # U7: 달리는 빠르기를 재 두고, 안 서는 정차면 선 곳에서도 그 빠르기로 흐름 (게임 초 = delta, 진행과 같은 시계)
		var moved := travel - _last_travel
		var coast := (phase == "stop" and (spray or in_gap())) or (phase == "incident" and in_tunnel_slot())   # U8 사이 구간·U10 진짜 배수 SIDE_SPRAY_MULT 이상 (U81 짧은 구간도)은 안 섬. v11 U89 터널 안에서는 돌발로도 안 섬
		if coast or (_was_coast and phase == "drive"):   # v11 U81 그 정차에 들어가고 나오는 프레임도: 계획이 간 몫이 모자라면 달리던 빠르기만큼 채움 (전엔 한 프레임 튐·멈칫)
			if moved >= 0.0 and moved < _v * delta:   # 밖에서 땅을 옮긴 프레임 (확인·녹화 도우미, 뒤로)은 안 채움
				var was := travel
				travel += _v * delta - moved
				if _depot_g > _g + 0.000001 and travel > _depot_t:   # 다듬기 26 바퀴 끝 물류센터 셔터 (주유기)를 지나쳐 흐르지 않음 (터널 안 돌발·60배속에 지나쳐 뒤로 옮겨 댔음)
					travel = maxf(_depot_t, was)
				_coasted = true
		elif phase == "drive" and moved >= 0.0:   # 밖에서 땅을 뒤로 옮긴 프레임 (확인·녹화 도우미)은 안 잼 (−수만 칸/초로 재서 바퀴 끝 자리가 틀어졌음)
			_v = moved / delta
		_was_coast = coast
		if phase == "stop":
			_stopped += delta
		elif _stopped > 0.0:
			_stop_s = _stopped
			_stopped = 0.0
			if spray and absf(_stop_s - _stop_used) > 0.05:
				_replace_depot(_gas)
		# v11 U84 덧 2: 바퀴 끝 자리를 화면 밖에 있는 동안 다시 맞춤 → 주유기(셔터)에 바로 닿음 (옮겨 대기 ≈ 0).
		# 주유 여부가 바뀜 = 주유 바퀴 끝에 닿는 프레임에 다음 바퀴 끝을 놓으면 아직 "이번 바퀴 주유"라 다음 바퀴에도 주유소가 놓였음 (U81 보고)
		# v11 U89: 짐 싣는 중에도 (주유가 끝나 fuel_next가 바뀌는 때). 주유기 → 셔터 옮겨 대기 동안 화면이 앞으로 가서, 다 싣고 나면 짧은 바퀴 (주택가 +0 = 2~3조각)는
		# 다음 바퀴 끝 주유소가 이미 화면에 들어와 못 고쳤음 (터널 칸을 피하느라 한 조각 앞당겨지면 늘)
		if _refit or fuel_next != _gas:
			_refit = false
			_replace_depot(fuel_next)
	_hold_tunnel(real)   # U89 덧 4
	_pin_stop()   # 다듬기 26
	_run_in()   # v11 U112
	_last_travel = travel
	var rest := 0.0 if _parcels().is_empty() else Feel.SIDE_PARCEL_REST   # U59 닿은 뒤 놓인 그림을 잠깐
	_tosses = _tosses.filter(func(k): return _t - k[0] < k[3] + rest)
	_move_passer(real)
	_move_runners(real)
	_watch_sign()
	_watch_tunnel()
	queue_redraw()
	if _shade != null:   # v11 U108 이 노드 다음에 (같은 프레임 기록으로 그림)
		_shade.visible = day_tint != Color.WHITE
		_glow.visible = night > 0.0
		if not _glow.visible:
			lights_shown.clear()   # 숨긴 겹은 안 그려져서 지난 밤 기록이 남음
		if _shade.visible:
			_shade.queue_redraw()
		if _glow.visible:
			_glow.queue_redraw()


## 사이 구간 표지판 가운데 (U89 터널이면 출구 기둥 오른쪽)가 트럭 옆(door_x)을 지나면 sign_passed (한 조각 안쪽으로 움직였을 때만:
## 확인·녹화 도우미가 땅을 크게 옮기면 안 냄)
func _watch_sign() -> void:
	var row := _layer("row")
	var w := _piece_w(row)
	var now := floorf(travel * row[1]) + door_x()
	if _sign_known and now > _sign_at and now - _sign_at < w:
		var k := floori(now / w)
		var s := section(k)
		if s[1]:
			var k0: int = k - s[2]
			var mark: float = (k0 + s[6] - 1) * w + float(portal("out")["wall"]) if s[7] else k0 * w + w * s[6] / 2.0
			if _sign_at < mark and now >= mark:
				sign_passed.emit(s[4])
	_sign_at = now
	_sign_known = true


## 조각 섞기: k번째 조각이 그림 몇 번인가 (0 ~ n − 1). n개 한 묶음씩 섞고 (씨앗 + 묶음 번호), 묶음 첫 조각이 앞 묶음 끝과 같으면 둘째와 바꿈
## → 무작위 순서인데 같은 조각이 바로 이어 나오지 않음. k만으로 정해져서 몇 번을 다시 그려도 같음. 둘이면 번갈아, 하나면 늘 0
static func piece(seed: int, k: int, n: int) -> int:
	if n <= 2:
		return posmod(k + seed, n) if n == 2 else 0
	var b := floori(float(k) / n)
	var bag := _bag(seed, b, n)
	if bag[0] == _bag(seed, b - 1, n)[n - 1]:
		bag[0] = bag[1]
		bag[1] = _bag(seed, b - 1, n)[n - 1]
	return bag[posmod(k, n)]


static func _bag(seed: int, b: int, n: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed, b])
	var out := range(n)
	for i in range(n - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = out[i]
		out[i] = out[j]
		out[j] = t
	return out


## 층 layer의 k번째 조각 [그림 이름, 섞기 번호]. 집 줄·바탕은 마을·사이 구간대로 (_row_piece), 앞쪽은 그 자리 마을 것 (_front_piece), 나머지는 섞기
func layer_piece(layer: Array, k: int) -> Array:
	var name: String = layer[0]
	if name == "row" or name == "mid":
		return _row_piece(k, name == "mid")
	if name == "front":
		return _front_piece(k)
	var names: Array = layer[2]
	var pick := piece(shuffle_seed + name.hash(), k, names.size())
	return [names[pick], pick]


## 앞쪽 조각 j가 따르는 집 줄 조각 = 앞쪽 조각이 화면을 채울 때 화면 가운데에 있는 집 줄 조각
func front_k(j: int) -> int:
	var front := _layer("front")
	var row := _layer("row")
	return floori((j * _piece_w(front) / float(front[1]) * row[1] + Feel.BIG_CANVAS.x / 2.0) / _piece_w(row))


## U3 집 줄 조각 k의 자리 [마을 번호 (SIDE_VILLAGES), 사이 구간인가, 그 마을(사이 구간) 안 번호, 몇 바퀴째 (그 노선 마을 한 바퀴),
## U15 다음 마을 (사이 구간 뒤), 노선, U89 사이 구간 조각 수 (마을 조각이면 그 뒤 사이 구간 것), U89 그 사이 구간이 터널인가,
## U89 덧 그 마을 조각 수 (보통 SIDE_VILLAGE_PIECES, 터널을 뺀 이음 앞 마을은 + 터널 − 사이 구간), 그 이음 열쇠 (구간 첫 조각, 이음 번호. 노선 바뀐 첫 터널은 −1)].
## U89 덧 터널을 뺀 이음 (_no_tunnel)은 보통 사이 구간이 되고 남는 조각은 앞 마을에 붙임 → 조각 수가 같아 뒤 조각 번호가 안 밀림
## 노선 구간(segs)마다 그 노선 마을 SIDE_VILLAGE_PIECES개 → 사이 구간 (SIDE_GAP_PIECES개, 터널이면 SIDE_TUNNEL_PIECES개) (→ 다음 마을)를 되풀이.
## 사이 구간의 마을 번호 = 그 앞 마을. 노선을 바꾼 구간은 사이 구간부터 (앞 노선에서 떠나는 마을 → 이 노선 첫 마을, U89 터널). 구간이 그대로면 k만으로 정해짐.
## U89 터널은 이음 tunnel_every(노선)개 묶음마다 SIDE_TUNNEL_AT번째 → 묶음 길이가 같아 묶음 번호 + 묶음 안 몇 칸만 셈
func section(k: int) -> Array:
	var seg: Array = segs[0]
	for sg: Array in segs:
		if k >= sg[0]:
			seg = sg
	var route: String = seg[1]
	var vs: Array = Feel.SIDE_ROUTE_VILLAGES[route]["villages"]
	var n := vs.size()
	var gp := Feel.SIDE_GAP_PIECES
	var tun0 := has_tunnels()
	var tp := Feel.SIDE_TUNNEL_PIECES if tun0 else gp
	var r0: int = k - seg[0]
	if seg[2] >= 0:   # 노선을 바꾼 첫 이음: U89 덧 3 시골·장거리가 한쪽이면 터널, 주택가 ↔ 도시는 보통 사이 구간
		var sw := tun0 and (Feel.SIDE_TUNNEL_ROUTES.has(route) or Feel.SIDE_TUNNEL_ROUTES.has(route_of(seg[2])))
		var sl := tp if sw else gp
		if r0 >= 0 and r0 < sl:
			return [seg[2], true, r0, 0, vs[0], route, sl, sw, Feel.SIDE_VILLAGE_PIECES, Vector2i(seg[0], -1)]
		r0 -= sl
	var every := tunnel_every(route)
	var many := maxi(every, 1)
	var at := posmod(Feel.SIDE_TUNNEL_AT, many)
	var vp := Feel.SIDE_VILLAGE_PIECES
	var size := many * (vp + gp) + (tp - gp if every > 0 else 0)
	var b := floori(float(r0) / size)
	var o := r0 - b * size
	for i in many:
		var q := b * many + i   # 이 구간에서 몇 번째 마을 (= 그 뒤 이음)
		var key := Vector2i(seg[0], q)
		var tun := every > 0 and i == at
		var vlen := vp
		if tun and _no_tunnel.has(key):   # U89 덧 바퀴 끝 물류센터 자리 때문에 뺀 터널 → 보통 사이 구간 + 앞 마을이 그만큼 김
			tun = false
			vlen += tp - gp
		var glen := tp if tun else gp
		var here := [vs[posmod(q, n)], false, o, floori(float(q) / n), vs[posmod(q + 1, n)], route, glen, tun, vlen, key]
		if o < vlen:
			return here
		o -= vlen
		if o < glen:
			here[1] = true
			here[2] = o
			return here
		o -= glen
	return [vs[0], false, 0, 0, vs[0], route, gp, false, vp, Vector2i(seg[0], -1)]   # 닿지 않음 (묶음 길이 = 위 칸 합)


## v11 U89 덧 3 터널 s (section) 끝 그림을 정할 노선: 입구 ("in", 가운데 산 앞면도) = 떠나는 노선, 출구 ("out") = 들어가는 노선.
## 그 노선이 터널 노선 (시골·장거리)이 아니면 다른 쪽 노선 (시골 → 주택가 출구도 시골 언덕·둘레, 주택가·도시 둘레는 안 씀)
func tunnel_route(s: Array, end: String) -> String:
	var a := route_of(s[0])
	var b: String = s[5]
	var r := b if end == "out" else a
	return r if Feel.SIDE_TUNNEL_ROUTES.has(r) else (a if end == "out" else b)


## v11 U89 덧 A14c 터널 조각 이름 (key = Feel.SIDE_TUNNEL 열쇠): 노선 r이 Feel.SIDE_TUNNEL_THEME (사막·설산)이면 그 언덕 그림
## (입구·입구 앞면·산 앞면·출구·출구 앞면, 그림이 있을 때만), 아니면 풀 언덕 그대로. 길·안 조각은 같이 씀
func tunnel_img(key: String, r: String) -> String:
	var img: String = Feel.SIDE_TUNNEL[key]
	var theme: String = Feel.SIDE_TUNNEL_THEME.get(r, "")
	if theme != "" and key in ["in", "front_in", "face", "out", "front_out"]:
		var themed := img.replace("tunnel_", "tunnel_%s_" % theme)
		if tex(themed) != null:
			return themed
	return img


## v11 U89 터널 그림 (입구·출구)이 있나. 없으면 터널 없음 (사이 구간 그대로)
func has_tunnels() -> bool:
	return Feel.SIDE_TUNNEL_PIECES >= 2 and tex(Feel.SIDE_TUNNEL["in"]) != null and tex(Feel.SIDE_TUNNEL["out"]) != null


## U89 노선 r에서 터널이 몇 번 이음마다 한 번인가 (0 = 없음): 사이 구간 그림이 없는 노선 (장거리 hgap = 도형이던 곳)은 이음마다, 그 밖은 SIDE_TUNNEL_EVERY
func tunnel_every(r: String) -> int:
	if not has_tunnels() or not Feel.SIDE_TUNNEL_ROUTES.has(r):   # U89 덧 3 주택가·도시는 0
		return 0
	return 1 if tex("%s_row_1" % Feel.SIDE_ROUTE_VILLAGES[r]["gap"]) == null else Feel.SIDE_TUNNEL_EVERY


## U89 터널 입구 ("in")·출구 ("out") 자리 { wall, hole [왼쪽, 오른쪽) } (조각 안 x, Feel.SIDE_TUNNEL_PORTAL 뜻): manifest "portal", 없으면 Feel
func portal(way: String) -> Dictionary:
	var p = man["files"].get(Feel.SIDE_TUNNEL[way], {}).get("portal")
	return p if p is Dictionary and p.has("wall") and p.has("hole") else Feel.SIDE_TUNNEL_PORTAL[way]


## U89 집 줄 조각 k가 터널이면 그 터널 [첫 조각 번호, 조각 수, 입구 머리벽 시작, 출구 머리벽 끝 (앞 층 노선 그림을 잘라 내는 사이), 앞 노선, 뒤 노선,
## U89 덧 입구 기둥 왼쪽, 출구 기둥 오른쪽 (트럭·러닝하는 사람이 가려지는 사이)] (x = 집 줄 칸), 아니면 []
func tunnel_at(k: int) -> Array:
	var s := section(k)
	if not s[1] or not s[7]:
		return []
	var w := _piece_w(_layer("row"))
	var k0: int = k - s[2]
	var x0 := k0 * w
	var x1: float = (k0 + s[6] - 1) * w
	var pin := portal("in")
	var pout := portal("out")
	return [k0, s[6], x0 + float(pin["wall"]), x1 + float(pout["wall"]), route_of(s[0]), s[5], x0 + float(pin["hole"][1]), x1 + float(pout["hole"][0])]


## 집 줄(mid = 바탕) 조각 k: 마을이면 <앞글자>_row_<섞기> (바탕 = 그 마을 바탕), 사이 구간이면 gap_row_<섞기> (바탕 = gap_mid). 섞기는 마을마다·사이 구간끼리 이어서 (바로 이어 같은 조각 없음).
## 마을 마지막 조각 바탕: 그 마을에서 나오는 전환 바탕이 있는데 사이 구간이 다음 마을로 들어가는 전환을 쓰면 여기서 나옴 (사이 구간 1조각, 2번 → 바닷가)
func _row_piece(k: int, mid: bool) -> Array:
	if not mid and (depots.has(k) or gases.has(k)):   # U8 물류센터 (바탕은 그 자리 마을 것 그대로)·U11 주유소 (물류센터 바로 앞). U16 지금 지나는 동네 것
		return [_art_at(k, "depot" if depots.has(k) else "gas"), 0]
	var s := section(k)
	var info: Dictionary = Feel.SIDE_ROUTE_VILLAGES[s[5]]
	var v: Array = Feel.SIDE_VILLAGES[s[0]]
	if not s[1]:
		if mid:
			var leave := _transition("from", s[0])
			return [leave if s[2] == s[8] - 1 and leave != "" and join_row(s[4]) == "" and gap_mid(s[0], 0, s[4], s[5], s[6]) != leave else v[4], 0]
		if stops_at.has(k):   # U15 고속도로 서는 곳 (휴게소·물류 창고)
			return ["%s_stop_%d" % [v[1], stops_at[k] + 1], stops_at[k]]
		var pick := piece(shuffle_seed + 7919 * (s[0] + 1), s[3] * Feel.SIDE_VILLAGE_PIECES + s[2], info["rows"])
		return ["%s_row_%d" % [v[1], pick + 1], pick]
	if mid:
		return [gap_mid(s[0], s[2], s[4], s[5], s[6]), 0]
	if s[7]:   # U89 터널: 입구 → 안 → 출구 (U89 덧 A14c 입구는 떠나는 노선, 출구는 들어가는 노선 언덕)
		return [tunnel_img("in", tunnel_route(s, "in")) if s[2] == 0 else (tunnel_img("out", tunnel_route(s, "out")) if s[2] == s[6] - 1 else Feel.SIDE_TUNNEL["inside"]), 0]
	var join := join_row(s[4])
	if join != "":   # v11 U91 다음 마을 이음 그림
		return [join, 0]
	var gp := piece(shuffle_seed + 104729, (s[3] * info["villages"].size() + s[0]) * Feel.SIDE_GAP_PIECES + s[2], info["gap_rows"])
	return ["%s_row_%d" % [info["gap"], gp + 1], gp]


## 마을 a 뒤 사이 구간 j번째 조각 바탕 (다음 마을 nxt, 노선 r, U89 사이 구간 조각 수 glen): 마지막 조각은 다음 마을로 들어가는 전환 (gap_mid_to_<전환>)이 먼저,
## 첫 조각은 a에서 나오는 전환, 없으면 그 노선 사이 구간 바탕 (시골 = 들판 SIDE_GAP_MID)
func gap_mid(a: int, j: int, nxt: int, r: String, glen := Feel.SIDE_GAP_PIECES) -> String:
	if join_row(nxt) != "":   # v11 U91 이음 그림 뒤는 다음 마을 바탕 그대로
		return Feel.SIDE_VILLAGES[nxt][4]
	var into := _transition("to", nxt)
	var leave := _transition("from", a)
	if j == glen - 1 and into != "":
		return into
	if j == 0 and leave != "":
		return leave
	return Feel.SIDE_ROUTE_VILLAGES[r]["gap_mid"]


## v11 U91 마을 v로 들어가는 이음 그림 <앞글자>_join_row (문 없는 집 줄 조각, A13), 그림이 없으면 ""
func join_row(v: int) -> String:
	var name := "%s_join_row" % Feel.SIDE_VILLAGES[v][1]
	return name if tex(name) != null else ""


## 마을 v의 전환 바탕 gap_mid_<to|from>_<전환> (그림이 있거나 도형 색이 있을 때만, 아니면 ""). 2번 마을 것은 Codex가 그리는 중 → 파일이 오면 씀
func _transition(way: String, v: int) -> String:
	var t: String = Feel.SIDE_VILLAGES[v][5]
	var name := "%s_mid_%s_%s" % [Feel.SIDE_ROUTE_VILLAGES[route_of(v)]["gap"], way, t]   # U16: 그 노선 사이 구간 앞글자 (시골 gap, 시내 sgap)
	return name if t != "" and (tex(name) != null or Feel.SIDE_SHAPE_COLORS.has(name)) else ""


## 앞쪽 조각 j (빠르기가 달라 집 줄과 칸이 안 맞음): 그 조각이 화면 왼쪽 끝에 올 때 화면 가운데 집 줄 자리의 마을 → <앞글자>_front_1~2 번갈아,
## 사이 구간이면 SIDE_GAP_FRONT
func _front_piece(j: int) -> Array:
	var k := front_k(j)
	var s := section(k)
	var pick := piece(shuffle_seed + 31, j, Feel.SIDE_VILLAGE_FRONTS)
	var village := "%s_front_%d" % [Feel.SIDE_VILLAGES[s[0]][1], pick + 1]   # 사이 구간이면 s[0] = 그 앞 동네
	if s[1] and s[7]:   # v11 U89 터널: 입구 쪽은 떠나는 동네 앞 층, 출구 쪽은 다음 동네 앞 층 (안쪽은 _tunnel_spans로 잘라 냄. 노선이 바뀌는 이음도)
		return ["%s_front_%d" % [Feel.SIDE_VILLAGES[s[4] if s[2] == s[6] - 1 else s[0]][1], pick + 1], pick]
	if s[1] or depots.has(k) or gases.has(k):   # 사이 구간·U8 물류센터·U11 주유소 앞은 사이 구간 앞쪽 (그림 페인 확인 그림과 같음). U15 그 노선 것
		var gap := "%s_front_1" % Feel.SIDE_ROUTE_VILLAGES[s[5]]["gap"]
		# U18: 그 사이 구간 앞쪽 그림이 없으면 (sgap·hgap) 들어오기 전 동네 앞쪽 그림을 이어서 (도형 초록 + 울타리 대신). 그 그림도 없으면 도형 그대로
		if tex(gap) != null or tex(village) == null:
			return [gap, 0]
	return [village, pick]


## 지금 먼 층 겹쳐 바꾸기 [앞 마을, 뒤 마을, 뒤 마을 비율 0~1]: 화면 가운데 집 줄 자리가 사이 구간을 지나는 만큼 (마을 안이면 [그 마을, 그 마을, 0])
func fade_now() -> Array:
	var row := _layer("row")
	var w := _piece_w(row)
	var c := floorf(travel * row[1]) + view_w / 2.0
	var k := floori(c / w)
	var s := section(k)
	if not s[1]:
		return [s[0], s[0], 0.0]
	return [s[0], s[4], clampf((c - (k - s[2]) * w) / (s[6] * w), 0.0, 1.0)]


## 지금 노선(마지막 구간)의 v번째 마을 (0 = 그 노선 첫 마을)의 첫 조각이 화면 왼쪽 끝에 오는 땅 거리 (녹화 도우미 --village·확인용), gap = 그 마을 뒤 사이 구간 첫 조각
func travel_at(v: int, gap := false) -> float:
	var row := _layer("row")
	var seg: Array = segs[-1]
	var k: int = seg[0]
	while section(k)[1]:   # 노선을 바꾼 구간 첫 사이 구간 (U89 터널이면 그 조각 수)
		k += 1
	for i in v:
		k += section(k)[8] + section(k)[6]   # U89 마을 조각 + 그 뒤 사이 구간 (터널이면 길음, U89 덧 터널을 뺀 이음 앞 마을은 김)
	k += section(k)[8] if gap else 0
	return (k * _piece_w(row) + 0.5) / float(row[1])   # + 반 칸: 흐른 칸(내림)이 딱 그 조각 끝


func _layer(name: String) -> Array:
	for l: Array in Feel.SIDE_LAYERS:
		if l[0] == name:
			return l
	return []


## 층 조각 폭 = 첫 그림 폭 (없으면 캔버스 폭)
## shortcut: 한 층의 조각은 다 첫 그림과 같은 폭이라고 봄 (그림 페인 = 화면 한 장 폭 480). 폭이 다른 조각이 생기면 조각마다 누적 자리로
func _piece_w(layer: Array) -> float:
	var first := tex(layer[2][0])
	return float(first.get_width()) if first != null else float(Feel.BIG_CANVAS.x)


func _draw() -> void:
	var real_travel := travel   # U89 덧 4 그리는 동안만 카메라 자리 (그림 기록·흐른 칸이 다 그 자리)
	var vt := view_travel()
	var shift := truck_shift()
	travel = vt
	_draw_all(shift)
	travel = real_travel


func _draw_all(shift: float) -> void:
	drawn.clear()
	layers_shown.clear()
	pieces_shown.clear()
	pops_shown.clear()
	boats_shown.clear()
	doors_shown.clear()
	props_shown.clear()
	fx_shown.clear()
	truck_fx_shown.clear()
	fades_shown.clear()
	marks_shown.clear()
	caps_shown.clear()
	posters_shown.clear()
	logos_shown.clear()
	stickers_shown.clear()
	passers_shown.clear()
	tunnels_shown.clear()
	runners_shown.clear()
	_truck_r = Rect2()
	var inside := inside_look()   # v11 U89 덧 터널 안 그림 (바깥을 그린 위에 덮음: 확인용 기록은 그대로)
	var fade := fade_now()
	# v11 U74 바다가 낀 바꾸기 (어촌·해안): 산·먼 마을 층은 앞 그림이 다 진 뒤에 뒤 그림이 떠오름 (겹쳐 녹이면 바다 위로 산이 비침)
	var sea: bool = Feel.SIDE_SEA_ART.has(_fade_img("mountain", fade[0])) != Feel.SIDE_SEA_ART.has(_fade_img("mountain", fade[1]))
	for layer: Array in Feel.SIDE_LAYERS:
		if layer[0] in ["sky", "mountain", "far", "road"]:   # 먼 층 (U15 하늘·길도 노선마다): 앞 마을 그림 위에 뒤 마을 그림을 비율만큼 (같은 그림이면 한 번)
			var a := _fade_img(layer[0], fade[0])
			var b := _fade_img(layer[0], fade[1])
			var f: float = fade[2] if b != a else 0.0
			var alphas := [1.0, f]
			if sea and layer[0] in ["mountain", "far"]:
				alphas = [clampf(1.0 - 2.0 * f, 0.0, 1.0), clampf(2.0 * f - 1.0, 0.0, 1.0)]
			_draw_layer(layer, a, alphas[0], true)
			if b != a and alphas[1] > 0.0:
				_draw_layer(layer, b, alphas[1])
			fades_shown.append([layer[0], a, b, fade[2], alphas])
			if layer[0] == "road":   # v11 U73 도로 띠 (길 그림 동네 것, 마을이 바뀌면 길처럼 겹쳐 바꿈)
				_draw_marks(layer, a, 1.0 - fade[2] if b != a else 1.0)
				if b != a and fade[2] > 0.0:
					_draw_marks(layer, b, fade[2])
				_draw_tunnel("road", layer)   # v11 U89 터널 길 (도로 띠 위)
		elif layer[0] == "row":   # 낱개: 집 줄 뒤 것 (빨래) → 집 줄 → 나머지 (이웃 조각에 안 가려지게 조각을 다 그린 뒤) → 이음매
			var here := _row_props(layer)
			_draw_props(here.filter(func(p): return p[3]))
			_draw_layer(layer)
			_draw_tunnel("row", layer)   # v11 U89 입구·출구 둘레
			_draw_props(here.filter(func(p): return not p[3]))
			_draw_joins()
		else:
			_draw_layer(layer)
			if layer[0] == "front":
				_draw_tunnel("front", layer)   # v11 U89 기둥 앞면·걷는 길 (노선 앞 층은 입구~출구 사이를 잘라 냄)
				_draw_runners()   # v11 U90 인도 위 (물건 밑동보다 앞 줄이라 그 위에)
				if inside:
					_draw_inside(["front"])
		if layer[0] == "road":
			if inside:
				_draw_inside(["inside", "road"])   # 지나가는 차·트럭은 그 위에
			else:
				_draw_passer()   # U89 덧 4 터널 안 장면에서는 지나가는 차를 안 그림 (지시서: 들러리)
			var r := _truck_at()
			r.position.x += shift   # U89 덧 4 카메라가 터널 입구·출구에 멈춘 동안 트럭만 달림 (기둥 뒤로 사라지고 나옴)
			_truck_r = r
			_shadow(r, road["wheel_y_own"])   # v11 U78 땅에 붙게
			_draw_behind(r)
			var my_star: int = int(stars[view_i]) if view_i < stars.size() else 0
			_draw_stage("me", r, my_star, true, acts.has("exhaust"))   # v11 U110 밤 빛 → 불꽃 (트럭 뒤)
			_draw_truck(r)
			_draw_stage("me", r, my_star, false, false)   # 은색 휠 (트럭 위, 바큇살 아래)
			var body := tex(Feel.SIDE_TRUCK)
			if body != null and r.size == Vector2(body.get_size()):   # v11 U78 그림 트럭만 (도형 트럭은 바퀴 자리가 다름)
				_draw_spokes(Feel.SIDE_TRUCK, r, spin, false)
			_draw_over(r)
			_draw_part_pops(r)   # v11 U114
	if acts.has("speed_lines"):   # 단계 2+: 화면을 가로지르는 줄 (왼쪽으로)
		var cycle := Feel.FX_CYCLE / maxf(Road.flow(mult, look, delivery), 0.001)
		for k in Feel.SPEED_LINES * 2:
			var f := fmod(_t / cycle * 1.5 + float(k) / (Feel.SPEED_LINES * 2), 1.0)
			var y := 20.0 + (Feel.BIG_CANVAS.y - 40.0) * (k + 0.5) / (Feel.SPEED_LINES * 2)
			_rect(Rect2(view_w * (1.0 - f), y, 40.0, 1.0), Feel.COLOR_SPEED_LINE)
		fx_shown.append(["speed_lines"])
	var dim := dim_alpha()
	if dim > 0.0:   # v11 U89 터널 입구·출구에서 옆 화면만 잠깐 어둡게 (HUD·알림은 바깥 층이라 그대로)
		_rect(Rect2(Vector2.ZERO, Vector2(view_w, Feel.BIG_CANVAS.y)), Color(Feel.COLOR_TUNNEL_DIM, dim))
		fx_shown.append(["tunnel_dim", dim])


## 마을 v의 하늘·먼 산·먼 마을·길 그림 (마을 칸. U16: 하늘·길도 마을마다)
func _fade_img(layer: String, v: int) -> String:
	var img: String = Feel.SIDE_VILLAGES[v][{ "mountain": 2, "far": 3, "sky": 6, "road": 7 }[layer]]
	if layer == "road" and thin_road and Feel.SIDE_THIN_ROUTES.has(route_of(v)):   # v11 U79 얇은 길 그림 (무늬 없음)
		return Feel.SIDE_THIN_ROADS.get(img, img)
	return img


## 마을 v가 도는 노선 (Feel.SIDE_ROUTE_VILLAGES, 없으면 "town")
static func route_of(v: int) -> String:
	for r: String in Feel.SIDE_ROUTE_VILLAGES:
		if Feel.SIDE_ROUTE_VILLAGES[r]["villages"].has(v):
			return r
	return "town"


## 층 하나: 흐른 칸 = 땅 거리 × 빠르기 (정수로 내림 → 그림이 칸에 맞음). 조각 폭마다 한 장 (layer_piece: 섞기·마을·사이 구간).
## 집 줄이면 조각마다 문 자리(doors_shown)를 모음.
## only = 이 그림 하나로 (먼 층 겹쳐 바꾸기), alpha < 1이면 위에 겹치는 것 (확인용 기록은 안 함)
func _draw_layer(layer: Array, only := "", alpha := 1.0, base := false) -> void:   # base = 바탕 그림 (투명해도 기록, v11 U74)
	var name: String = layer[0]
	var shape: Array = layer[3]
	var off := floorf(travel * layer[1])
	var w := _piece_w(layer)
	var over := alpha < 1.0 and not base
	var drops := name in ["mid", "row"]   # v11 U79 얇은 길이면 그 조각만 내림
	var cut := _tunnel_spans() if name == "front" else []   # v11 U89 앞 층 노선 그림은 터널 입구~출구 사이를 빼고 (풀끝이 터널 길 위로 안 넘어오게)
	if not over:
		layers_shown.append([name, layer[1], off, _top(layer[2][0] if only == "" else only, shape) + (_drop(floori(off / w)) if drops else 0.0)])
	for k in _span(off, w):
		var pc := layer_piece(layer, k) if only == "" else [only, 0]
		var img: String = pc[0]
		var at := Vector2(k * w - off, _top(img, shape) + (_drop(k) if drops else 0.0))
		var t := tex(img)
		var r: Rect2
		if name == "row" and img == Feel.SIDE_TUNNEL["inside"]:   # v11 U89 덧 터널 가운데 조각 집 줄은 바깥에서 안 그림 (A14c 언덕 위 투명 칸으로 원래 배경이 보이게. 안 그림은 _draw_inside)
			pieces_shown.append([name, k, img, Rect2(at, Vector2(w, 0.0))])
			continue
		if t != null:
			r = Rect2(at, t.get_size())
			if cut.is_empty():
				_texture(t, r, tint_of(img) * Color(1, 1, 1, alpha))   # U26 빌린 그림이면 지역 색
			else:
				_texture_cut(t, r, tint_of(img) * Color(1, 1, 1, alpha), cut)
			drawn[dir + img + ".png"] = true
			if Feel.SIDE_SEA_BOATS.has(img):
				_draw_boats(img, at, alpha)
		else:
			r = Rect2(at.x, shape[0] + (_drop(k) if drops else 0.0), w, shape[1] - shape[0])
			_shape(name, r, shape[2], pc[1], img, alpha)
			drawn["shape:" + name] = true
		if over:
			continue
		pieces_shown.append([name, k, img, r])
		if name == "row":
			for d: Vector2 in doors(img, pc[1], shape):
				doors_shown.append(at + d)


## v11 U76 바다 조각(왼쪽 위 at) 위 배: 조각과 같이 흐르고 같은 투명도, SIDE_BOAT_BOB_SECONDS마다 1칸 오르내림 (움직임 줄이기면 멈춤)
func _draw_boats(img: String, at: Vector2, alpha: float) -> void:
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var bob := 0.0 if still or sin(_t * TAU / Feel.SIDE_BOAT_BOB_SECONDS) <= 0.0 else Feel.SIDE_BOAT_BOB_PX
	for b: Array in Feel.SIDE_SEA_BOATS[img]:
		var t := tex(b[0])
		if t == null:
			continue
		var r := Rect2(Vector2(at.x + b[1], b[2] + bob), t.get_size())
		_texture(t, r, Color(1, 1, 1, alpha))
		drawn[dir + b[0] + ".png"] = true
		boats_shown.append([b[0], r, at.x, alpha])


## v11 U73 도로 띠: 길 그림 road_img 동네의 무늬 조각을 Feel.SIDE_ROAD_MARKS 차례로 (조각 k), 길과 같은 빠르기. 그림이 없으면 안 그림
func _draw_marks(layer: Array, road_img: String, alpha: float) -> void:
	var names: Array = Feel.SIDE_ROAD_MARKS.get(road_img, [])
	if names.is_empty() or alpha <= 0.0:
		return
	var off := floorf(travel * layer[1])
	var w := float(Feel.BIG_CANVAS.x)
	for k in _span(off, w):
		var name: String = names[posmod(k, names.size())]
		if not _marks.has(name):
			var p: String = Feel.SIDE_MARKS_DIR + name + ".png"
			_marks[name] = Truck.load_art(p) if ResourceLoader.exists(p) else null
		var t: Texture2D = _marks[name]
		if t == null:
			continue
		var r := Rect2(Vector2(k * w - off, Feel.SIDE_MARKS_Y), t.get_size())
		_texture(t, r, Color(1, 1, 1, alpha))
		marks_shown.append([name, r, alpha])


## 화면에 걸친 조각 번호들 (흐른 칸 off, 조각 폭 w)
func _span(off: float, w: float) -> Array:
	return range(floori(off / w), floori((off + view_w - 1.0) / w) + 1)


## 화면에 걸친 집 줄 조각의 낱개·게시판 [이름 (게시판은 "board"), 캔버스 발 자리 (게시판은 Rect2), 조각 번호, 집 줄 뒤에 그리나]
func _row_props(layer: Array) -> Array:
	var off := floorf(travel * layer[1])
	var w := _piece_w(layer)
	var out := []
	for k in _span(off, w):
		var img: String = layer_piece(layer, k)[0]
		var at := Vector2(k * w - off, _top(img, layer[3]) + _drop(k))
		for p: Array in props(img, layer[3]):
			out.append([p[0], at + p[1], k, p[2]])
		var board := _board(img, at, _drop(k))
		if board.has_area():
			out.append(["board", board, k, false])
	return out


## 그림 위 y: manifest가 먼저, 없으면 도형 위 y (v11 U79 얇은 길 그림은 SIDE_THIN_ROAD_Y)
func _top(img: String, shape: Array) -> float:
	if Feel.SIDE_THIN_ROADS.values().has(img):
		return Feel.SIDE_THIN_ROAD_Y
	return float(man["files"].get(img, {}).get("y", shape[0]))


## v11 U79 집 줄 조각 k가 얇은 길인가 (인자가 있고 그 조각 노선이 SIDE_THIN_ROUTES)
func thin_at(k: int) -> bool:
	return thin_road and not segs.is_empty() and Feel.SIDE_THIN_ROUTES.has(section(k)[5])


## 집 줄 조각 k (바탕·담 끝·표지판·낱개 포함)를 내리는 칸 (얇은 길이 아니면 0)
func _drop(k: int) -> float:
	return Feel.SIDE_THIN_DROP if thin_at(k) else 0.0


## 트럭 옆(문이 오는 자리)의 집 줄 조각 번호
func _truck_k() -> int:
	var row := _layer("row")
	return floori((floorf(travel * row[1]) + door_x()) / _piece_w(row))


## 그림이 없을 때 층 도형 (조각 r 안. 흐르는 게 보이게 산·집·점선·울타리. 간격은 480을 나눠 떨어져서 조각 이음매에서 안 튐).
## img = 그 조각 그림 이름 (마을·바다마다 색이 달라서 바뀌는 게 보임), alpha = 겹쳐 바꿀 때
func _shape(name: String, r: Rect2, color: Color, pick: int, img := "", alpha := 1.0) -> void:
	color = Feel.SIDE_SHAPE_COLORS.get(img, color)
	color.a *= alpha
	var village := img.get_slice("_", 0)
	if name == "mountain" and img == "v3_sea":   # 바다 = 수평선까지 파란 띠
		_rect(Rect2(r.position.x, r.position.y + 20.0, r.size.x, r.size.y - 20.0), color)
		return
	match name:
		"mountain":   # 산 셋 (양옆 조각과 겹쳐도 조각마다 같아서 이어짐)
			for i in 3:
				var x := r.position.x + r.size.x * (i + 0.5) / 3.0
				_poly(PackedVector2Array([Vector2(x - 110.0, r.end.y), Vector2(x, r.position.y + 14.0 * (i % 2)), Vector2(x + 110.0, r.end.y)]), color)
		"row":   # 돌담 + 집 (조각 번호대로 색·자리가 달라서 섞이는 게 보임). 문 = doors()와 같은 자리
			if img == Feel.SIDE_DEPOT:   # U8 도형 물류센터: 긴 창고 + 지붕 띠 + 셔터 (dock_x 가운데)
				var body := Rect2(r.position.x + 40.0, r.end.y - 6.0 - 70.0, r.size.x - 80.0, 70.0)
				_rect(Rect2(r.position.x, r.end.y - 12.0, r.size.x, 12.0), color)
				_rect(body, Feel.COLOR_SIDE_DEPOT)
				_rect(Rect2(body.position.x - 6.0, body.position.y - 8.0, body.size.x + 12.0, 8.0), Feel.COLOR_SIDE_ROOF)
				_rect(Rect2(r.position.x + dock_x() - 24.0, body.end.y - 34.0, 48.0, 34.0), Feel.COLOR_SIDE_FENCE)
				return
			if img == Feel.SIDE_GAS:   # U11 도형 주유소: 바닥 띠 + 기둥 둘 위 지붕 + 주유기 (pump_x 가운데)
				var px := r.position.x + pump_x()
				_rect(Rect2(r.position.x, r.end.y - 12.0, r.size.x, 12.0), color)
				for dx: float in [-80.0, 74.0]:
					_rect(Rect2(px + dx, r.end.y - 76.0, 6.0, 70.0), Feel.COLOR_SIDE_FENCE)
				_rect(Rect2(px - 90.0, r.end.y - 86.0, 180.0, 10.0), Feel.COLOR_SIDE_GAS)
				_rect(Rect2(px - 8.0, r.end.y - 36.0, 16.0, 30.0), Feel.COLOR_SIDE_GAS)
				return
			var kind := piece_kind(img)
			if kind == "gap":   # 사이 구간: 집 없이 풀숲·나무 (조각 번호대로 자리가 다름)
				_rect(Rect2(r.position.x, r.end.y - 8.0, r.size.x, 8.0), Feel.COLOR_SIDE_TREE.lightened(0.3))
				for i in 2:
					_circle(Vector2(r.position.x + 90.0 + 220.0 * i + 30.0 * pick, r.end.y - 30.0), 18.0, Feel.COLOR_SIDE_TREE)
				return
			if kind == "open" or kind == "stop":   # U15 고속도로: 들판 띠 + 가드레일 (기둥 SIDE_FENCE_EVERY마다 + 레일 두 줄)
				_rect(Rect2(r.position.x, r.end.y - 12.0, r.size.x, 12.0), Feel.SIDE_SHAPE_COLORS.get("h1_mid", color))
				if kind == "stop":   # 서는 곳: 휴게소·물류 창고 건물 + 문 (doors()와 같은 자리)
					var dx := r.position.x + Feel.SIDE_STOP_DOOR_X
					var hall := Rect2(dx - 80.0, r.end.y - 6.0 - 56.0, 160.0, 56.0)
					_rect(hall, Feel.COLOR_SIDE_STOP)
					_rect(Rect2(hall.position.x - 8.0, hall.position.y - 10.0, hall.size.x + 16.0, 10.0), Feel.COLOR_SIDE_GAS)
					_rect(Rect2(dx - 6.0, hall.end.y - 18.0, 12.0, 18.0), Feel.COLOR_SIDE_FENCE)
					return
				for x in range(0, int(r.size.x), int(Feel.SIDE_FENCE_EVERY)):
					_rect(Rect2(r.position.x + x, r.end.y - 20.0, 3.0, 14.0), Feel.COLOR_SIDE_RAIL.darkened(0.3))
				for y: float in [r.end.y - 19.0, r.end.y - 13.0]:
					_rect(Rect2(r.position.x, y, r.size.x, 3.0), Feel.COLOR_SIDE_RAIL)
				return
			_rect(Rect2(r.position.x, r.end.y - 12.0, r.size.x, 12.0), color)
			var s := Feel.SIDE_HOUSE_SIZE
			if Feel.COLOR_SIDE_TOWER_V.has(village):   # U16 도시: 집 자리마다 높은 건물 (높이·색은 자리 + 섞기 번호) + 창 + 문 (doors()와 같은 자리)
				var towers: Array = Feel.COLOR_SIDE_TOWER_V[village]
				for i in Feel.SIDE_HOUSES:
					var x := r.position.x + _house_x(i, pick)
					var h: float = Feel.SIDE_TOWER_HEIGHTS[(i + pick) % Feel.SIDE_TOWER_HEIGHTS.size()]
					var tower := Rect2(x, r.end.y - 6.0 - h, s.x, h)
					_rect(tower, towers[(i + pick) % towers.size()])
					for wy in range(int(tower.position.y) + 6, int(tower.end.y) - 22, 12):
						for wx: float in [8.0, 26.0, 44.0]:
							_rect(Rect2(x + wx, wy, 10.0, 6.0), Feel.COLOR_SIDE_WINDOW)
					_rect(Rect2(x + s.x / 2.0 - 6.0, tower.end.y - 18.0, 12.0, 18.0), Feel.COLOR_SIDE_FENCE)
				return
			var walls: Array = Feel.COLOR_SIDE_HOUSE_V.get(village, Feel.COLOR_SIDE_HOUSE)
			for i in Feel.SIDE_HOUSES:
				var x := r.position.x + _house_x(i, pick)
				var wall := Rect2(x, r.end.y - 6.0 - s.y, s.x, s.y)
				_rect(wall, walls[pick % walls.size()])
				_poly(PackedVector2Array([Vector2(x - 6.0, wall.position.y), Vector2(x + s.x / 2.0, wall.position.y - 24.0), Vector2(x + s.x + 6.0, wall.position.y)]), Feel.COLOR_SIDE_ROOF_V.get(village, Feel.COLOR_SIDE_ROOF))
				_rect(Rect2(x + s.x / 2.0 - 6.0, wall.end.y - 18.0, 12.0, 18.0), Feel.COLOR_SIDE_FENCE)
		"road":   # 연석 → 아스팔트 → 가운데 점선 (길 숫자대로)
			_rect(Rect2(r.position.x, road["road_y"], r.size.x, road["road_bottom"] - road["road_y"]), Feel.COLOR_SIDE_CURB)
			_rect(Rect2(r.position.x, road["asphalt_top"], r.size.x, road["asphalt_bottom"] - road["asphalt_top"]), color)
			for x in range(0, int(r.size.x), int(Feel.SIDE_DASH_EVERY)):
				_rect(Rect2(r.position.x + x, road["dash_y"] - Feel.SIDE_DASH.y / 2.0, Feel.SIDE_DASH.x, Feel.SIDE_DASH.y), Feel.COLOR_SIDE_DASH)
		"front":   # 풀 + 나무 울타리
			_rect(r, color)
			_rect(Rect2(r.position.x, r.position.y + 14.0, r.size.x, 3.0), Feel.COLOR_SIDE_FENCE)
			for x in range(0, int(r.size.x), int(Feel.SIDE_FENCE_EVERY)):
				_rect(Rect2(r.position.x + x, r.position.y + 8.0, 4.0, 22.0), Feel.COLOR_SIDE_FENCE)
		_:   # 하늘·먼 마을·바탕 들판 = 색 띠
			_rect(r, color)


## 낱개 (_row_props 줄): 그림 (없으면 도형), 발 = 자리. 한 번 초의 반 동안 1칸 들썩 (조각마다 박자 다르게)
func _draw_props(list: Array) -> void:
	var still: bool = Prefs.get_value("ui/reduce_motion")
	for p: Array in list:
		var name: String = p[0]
		if name == "board":   # 2번 마을 게시판 포스터 (p[1] = 게시판 Rect2)
			_draw_posters(p[1])
			continue
		var motion: Array = Feel.SIDE_PROP_MOTION.get(name, [Vector2.ZERO, 1.0])
		var moved: Vector2 = Vector2.ZERO if still or fmod(_t + 0.37 * p[2], motion[1]) < motion[1] / 2.0 else motion[0]
		var t := tex(name)
		var size := prop_size(name)
		var r := Rect2(p[1] - Vector2(floorf(size.x / 2.0), size.y) + moved, size)
		if t != null:
			_texture(t, r)
			drawn[dir + name + ".png"] = true
		else:
			_rect(r, Feel.SIDE_PROP_SHAPES[name][1])
			drawn["shape:" + name] = true
		props_shown.append([name, r, moved])


## U7 상자를 뿌리는 곳: 트럭 옆(door_x)에서 SIDE_TOSS_REACH 안의 화면 속 문, 가까운 것부터 (v11 U72: 문만. 전엔 손 닿는 문이 없으면
## 보도 = 풀숲에 던졌음 → 빈 목록이면 뿌리는 쪽이 문이 올 때까지 기다림)
func toss_doors() -> Array:
	var at := door_x()
	var near := doors_shown.filter(func(d): return absf(d.x - at) <= Feel.SIDE_TOSS_REACH)
	near.sort_custom(func(a, c): return absf(a.x - at) < absf(c.x - at))
	return near


## v11 U40 강화 성공: 트럭이 한 번 앞으로 치고 나갔다 돌아옴 (잔상과 같이). 움직임 줄이기면 town이 안 부름
## v11 U48 강화 성공 글이 뜸 → HOOK_SECONDS초 동안 길 라이벌과 거리가 좁혀짐 (벽시계)
func surge() -> void:
	surge_until = Time.get_ticks_msec() + int(Feel.HOOK_SECONDS * 1000.0)


func surging() -> bool:
	return Time.get_ticks_msec() < surge_until


## v11 U46 구간을 처음 넘음: 트럭 둘레로 빛 테가 한 번 퍼짐 (town이 움직임 줄이기면 안 부름)
func tier_flash(c: Color) -> void:
	_flash_at = Time.get_ticks_msec()
	_flash_color = c


func kick(glint := false) -> void:
	kick_left = Feel.SIDE_KICK_SECONDS
	if glint:   # v11 U67 강화 성공이면 반짝임도 (길 라이벌을 지날 때는 치고 나가기만)
		glint_left = Feel.SIDE_GLINT_SECONDS


## v11 U73 트럭 앞뒤 칸: 출발 = 앞으로 나갔다 돌아옴, 섬 = 살짝 밀렸다 멈춤, 달림 = 흐름 빠르기만큼 천천히 앞뒤 (출발이 끝나며 커짐).
## 서 있으면 늘 0으로 돌아옴 (문·셔터 맞춤은 truck_rect 기준 그대로). 움직임 줄이기면 0
func _sway() -> float:
	var moving := look == "drive" and _ours > 0.0
	if moving != _moving:
		_moving = moving
		_move_at = _t
	if Prefs.get_value("ui/reduce_motion"):
		return 0.0
	var k := _t - _move_at
	if not moving:
		return Feel.SIDE_STOP_PX * sin(PI * k / Feel.SIDE_STOP_SECONDS) if k < Feel.SIDE_STOP_SECONDS else 0.0
	var x := Feel.SIDE_START_PX * sin(PI * k / Feel.SIDE_START_SECONDS) if k < Feel.SIDE_START_SECONDS else 0.0
	var amp := Feel.SIDE_DRIFT_PX * minf(Road.flow_mult(mult) / Feel.ROAD_FLOW_CAP, 1.0) * minf(k / Feel.SIDE_START_SECONDS, 1.0)
	return x + amp * sin(TAU * k / Feel.SIDE_DRIFT_SECONDS)


## 이번에 그릴 트럭 자리 = truck_rect + 달리는 동안 1칸 통통 (움직임 줄이기면 안 함) + U40 치고 나감 + v11 U73 앞뒤 (sway_x)
func _truck_at() -> Rect2:
	var r := truck_rect()
	sway_x = roundf(_sway())
	r.position.x += sway_x
	if kick_left > 0.0:
		r.position.x += roundf(Feel.SIDE_KICK_PX * sin(PI * (1.0 - kick_left / Feel.SIDE_KICK_SECONDS)))
		fx_shown.append(["kick", r.position.x - truck_rect().position.x])
	if acts.has("exhaust") and not Prefs.get_value("ui/reduce_motion") and fmod(_t, Feel.SIDE_BOUNCE_SECONDS) >= Feel.SIDE_BOUNCE_SECONDS / 2.0:
		r.position.y -= 1.0
		fx_shown.append(["bounce"])
	return r


## 트럭 그림 사각형 (캔버스 좌표): 왼쪽 끝 SIDE_TRUCK_X, 바퀴 맨 아래 줄(그림 아래 투명 줄 뺌) = 길 숫자 wheel_y_own 줄 (아래쪽 차선)
func truck_rect() -> Rect2:
	var t := tex(Feel.SIDE_TRUCK)
	if t == null:
		var size := Vector2(Feel.TRUCK_SIZE.x, Truck.body_height()) * Feel.SIDE_TRUCK_SHAPE_SCALE
		return Rect2(Vector2(Feel.SIDE_TRUCK_X, roundf(road["wheel_y_own"] + 1.0 - size.y)), size)
	return Rect2(Vector2(Feel.SIDE_TRUCK_X, road["wheel_y_own"] + 1.0 - t.get_height() + _lift_of(t)), t.get_size())


## 그림 아래 투명 줄 수 (바퀴 바닥 맞추기)
func _lift_of(t: Texture2D) -> float:
	if not _lift.has(t):
		_lift[t] = t.get_height() - t.get_image().get_used_rect().end.y
	return _lift[t]


## 트럭: 그림이 없으면 옆모습 도형 (Truck.body_shapes + 바퀴 둘, 짐칸 색·랩핑은 보이는 트럭 것)
func _draw_truck(r: Rect2, tint := Color.WHITE) -> void:
	var t := tex(Feel.SIDE_TRUCK)
	if t != null:
		_texture(t, r, tint)
		drawn[dir + Feel.SIDE_TRUCK + ".png"] = true
	elif tint != Color.WHITE:   # 잔상: 도형은 네모 하나
		_rect(r, Color(Feel.COLOR_AFTERIMAGE, tint.a))
		drawn["shape:truck"] = true
	else:
		_truck_shape(r, box_color, wrap, false)
		drawn["shape:truck"] = true
	if tint == Color.WHITE:   # 화물칸 옆면에 우리 회사 로고
		truck_drawn = r
		if hover_truck:   # v11 U66 누를 수 있다는 옅은 테두리
			draw_rect(r.grow(1.0), Feel.COLOR_SPEC_HOVER, false, 1.0)
		var spot := _logo_spot(Feel.SIDE_TRUCK, r, false)
		_draw_logo(-1, spot)
		_draw_stickers(spot, logos_shown[-1][1])


## U23 졸업 스티커: 로고 자리 양 옆 빈 칸에 네모, 얻은 차례로 오른쪽 세로 줄 → 왼쪽 세로 줄. 그림은 나중 (아트 때)
## 종류마다 색, junk3 = 장난 스티커 (분홍 + 눈 두 점), perfect = 금 테두리 + 반짝이 점 (움직임 줄이기면 안 깜빡임)
## U24 2배 크기: 한 줄에 들어가는 칸 수 = 로고 자리 높이에 맞춰 (그림 트럭 21칸 → 2칸씩, 4장). 줄은 그린 로고(logo) 바로 바깥 (로고 자리 끝과 둘 중 바깥쪽)
## shortcut: 칸보다 많으면 가장 최근 것만 (부품·종류마다 한 장이라 드묾), 그림이 들어올 때 자리 다시
func _draw_stickers(spot: Rect2, logo: Rect2) -> void:
	var sz := Feel.SIDE_STICKER_SIZE
	var rows := maxi(1, floori((spot.size.y + Feel.SIDE_STICKER_GAP) / (sz + Feel.SIDE_STICKER_GAP)))
	var shown := stickers.slice(maxi(0, stickers.size() - rows * 2))
	for slot in shown.size():
		var s: Array = shown[slot]
		var x := maxf(spot.end.x - sz, logo.end.x) if slot < rows else minf(spot.position.x, logo.position.x - sz)
		var r := Rect2(x, spot.position.y + (slot % rows) * (sz + Feel.SIDE_STICKER_GAP), sz, sz)
		_rect(r, Feel.COLOR_STICKER_GOLD if s[1] else Feel.COLOR_STICKER_EDGE)
		_rect(r.grow(-1.0), Feel.STICKER_COLORS.get(s[0], Feel.COLOR_STICKER_EDGE))
		var dot := Vector2.ONE * maxf(1.0, floorf(sz / 5.0))   # 눈·반짝이 점 (5칸 스티커 = 1칸, 10칸 = 2칸)
		if s[0] == "junk3":   # 장난 스티커: 웃는 눈
			_rect(Rect2(r.position + dot, dot), Feel.COLOR_STICKER_EDGE)
			_rect(Rect2(r.position + Vector2(sz - dot.x * 2.0, dot.y), dot), Feel.COLOR_STICKER_EDGE)
		if s[1] and (Prefs.get_value("ui/reduce_motion") or fmod(_t, Feel.STICKER_TWINKLE_SECONDS) < Feel.STICKER_TWINKLE_SECONDS / 2.0):
			_rect(Rect2(Vector2(r.end.x - dot.x, r.position.y), dot), Feel.COLOR_SETTING_SPARKLE)   # 오른쪽 위 반짝이 점
		stickers_shown.append([s[0], s[1], r])


## v11 U110 가게 안 트럭 그림 (튜닝숍 컷)에도 +15 은색 휠: r = k배로 그린 트럭 그림 자리. 그렸으면 true
static func paint_wheel(ci: CanvasItem, r: Rect2, k: float, star: int, tint := Color.WHITE) -> bool:
	var p: String = Feel.SIDE_DIR + Feel.TRUCK_FX_DIR + Feel.TRUCK_FX_WHEEL[0] + ".png"
	if star < Feel.TRUCK_FX_WHEEL[1] or not ResourceLoader.exists(p):
		return false
	ci.draw_texture_rect_region(load(p), Rect2(r.position + Feel.TRUCK_FX_OFFSET * k, Feel.TRUCK_FX_SIZE * k), Rect2(Vector2.ZERO, Feel.TRUCK_FX_SIZE), tint)
	return true


## v11 U110 지나가는 우리 보조 트럭의 강화 단계 (town._place_helper_tag와 같은 차례: 보는 트럭 말고 다른 트럭을 passer.turn으로 돌아가며). 없으면 0
func helper_star() -> int:
	var others := range(stars.size()).filter(func(i): return i != view_i)
	if others.is_empty():
		return 0
	return int(stars[others[int(passer.get("turn", 0)) % others.size()]])


## v11 U110 트럭 단계 겉모습 (A17c). behind = 트럭 그리기 전 (밤 빛 → 배기 불꽃, 트럭 이펙트를 끄면 없음), 아니면 트럭 그린 뒤 (은색 휠, 늘).
## moving = 달리는 중 (서 있으면 불꽃 끔). flip = 왼쪽을 봄 (조각 자리도 트럭 오른쪽 끝 기준으로 뒤집음). 움직임 줄이기면 첫 장만
func _draw_stage(who: String, r: Rect2, star: int, behind: bool, moving: bool, flip := false) -> void:
	var at := Rect2(Vector2(r.end.x - Feel.TRUCK_FX_OFFSET.x - Feel.TRUCK_FX_SIZE.x if flip else r.position.x + Feel.TRUCK_FX_OFFSET.x,
			r.position.y + Feel.TRUCK_FX_OFFSET.y), Feel.TRUCK_FX_SIZE)
	if not behind:
		if star >= Feel.TRUCK_FX_WHEEL[1]:
			_fx_frame(who, "wheel", Feel.TRUCK_FX_WHEEL[0], 0, at, Color.WHITE, flip)
		return
	if not Prefs.get_value("ui/truck_fx"):
		return
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var tick := 0 if still else floori(_t * Feel.TRUCK_FX_FPS)
	if night > 0.0 and star >= Feel.TRUCK_FX_GLOW[1]:
		var gc := Color.WHITE if star < 21 else Feel.TRUCK_FX_GLOW_BLUE if star < 24 else Color.from_hsv(0.0 if still else fmod(_t / Feel.TRUCK_FX_GLOW_CYCLE, 1.0), Feel.TRUCK_FX_GLOW_SAT, 1.0)
		gc.a = clampf(night, 0.0, 1.0)
		_fx_frame(who, "glow", Feel.TRUCK_FX_GLOW[0], tick % int(Feel.TRUCK_FX_GLOW[2]), at, gc, flip)
	if moving:
		for f: Array in Feel.TRUCK_FX_FLAMES:
			if star >= f[1]:
				_fx_frame(who, "flame", f[0], tick % int(f[2]), at, Color.WHITE, flip)
				break


## 조각 그림 name의 k번째 장을 at에 (그림이 없으면 안 그림)
func _fx_frame(who: String, kind: String, name: String, k: int, at: Rect2, tint: Color, flip: bool) -> void:
	if not _fx_art.has(name):
		var p: String = Feel.SIDE_DIR + Feel.TRUCK_FX_DIR + name + ".png"
		_fx_art[name] = load(p) if ResourceLoader.exists(p) else null
	var t: Texture2D = _fx_art[name]
	if t == null:
		return
	var src := Rect2(Vector2(Feel.TRUCK_FX_SIZE.x * k, 0.0), Feel.TRUCK_FX_SIZE)
	if flip:
		draw_set_transform(Vector2(at.end.x, at.position.y), 0.0, Vector2(-1, 1))
		draw_texture_rect_region(t, Rect2(Vector2.ZERO, at.size), src, tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(t, at, src, tint)
	if log != null:
		log.append(["tex_part", t, at, src, tint])
	truck_fx_shown.append([who, kind, name, k, at, tint, flip])


## 옆모습 도형 트럭 (Truck.body_shapes + 바퀴 둘, r 안. flip = 왼쪽을 봄)
func _truck_shape(r: Rect2, color: Color, wrap_id: String, flip: bool) -> void:
	var k := Feel.SIDE_TRUCK_SHAPE_SCALE
	var to := Transform2D(0.0, Vector2(-k if flip else k, k), 0.0, Vector2(r.end.x if flip else r.position.x, r.position.y))
	for s: Array in Truck.body_shapes(1, color, wrap_id):
		_poly(to * (s[0] as PackedVector2Array), s[1])
	for x: float in [0.22, 0.78]:
		_circle(to * Vector2(Feel.TRUCK_SIZE.x * x, Feel.TRUCK_SIZE.y + Feel.WHEEL_RADIUS * 0.6), Feel.WHEEL_RADIUS * k, Feel.COLOR_WHEEL)


## 트럭보다 먼저 (= 뒤에): 잔상·배기 연기·빛줄기, 펑크 타이어 (U7: 기사 없음. 졸음은 트럭만 서고 말풍선은 town)
func _draw_behind(r: Rect2) -> void:
	var ground: float = road["wheel_y_own"] + 1.0   # 바퀴 맨 아래 줄 바로 아래
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var aura_c := Power.tier_color(aura_tier, -1.0 if still else _t)
	var aura: Array[String] = []   # U46 이번에 그린 겹 (확인용 fx_shown "aura")
	var sizes := {}   # 조율자 rec46 뒤: 겹 크기 (확인용 fx_shown "aura" 5번째)
	var sil: Texture2D = Power.silhouette(tex(Feel.SIDE_TRUCK)) if aura_tier > 0 and tex(Feel.SIDE_TRUCK) != null else null
	# v11 U110: U46 차 밑 네온 빛 (+10부터)은 A17c 밤 차체 아래 빛 (_draw_stage)으로 바꿔 끼움
	if acts.has("light_streak"):   # 단계 3: 미등에서 화면 왼쪽 끝으로
		var y := ground + Feel.SIDE_TAIL_LIGHT.y
		_rect(Rect2(0.0, y - Feel.LIGHT_STREAK_WIDTH / 2.0, r.position.x + Feel.SIDE_TAIL_LIGHT.x, Feel.LIGHT_STREAK_WIDTH), Feel.COLOR_LIGHT_STREAK)
		fx_shown.append(["light_streak"])
	var tinted := aura_tier >= 4 and not proto_trail   # U46 +18부터 늘 구간 색 잔상 (U37 금빛 꼬리가 있으면 그 자리라 안 그림)
	if tinted and sil != null:   # 구간 색 트럭 실루엣 3겹 (먼 것부터. +25는 겹마다 무지개 색이 어긋남)
		for k in range(Feel.AURA_ECHO.size() - 1, -1, -1):
			var ec := Power.tier_color(aura_tier, -1.0 if still else _t + k * 0.5)
			ec.a = Feel.AURA_ECHO[k][1]
			_texture(sil, Rect2(r.position - Vector2(Feel.AURA_ECHO[k][0], 0.0), r.size), ec)
		fx_shown.append(["afterimage"])
		aura.append("afterimage")
		sizes["echo"] = Feel.AURA_ECHO.size()
	elif acts.has("afterimage") or kick_left > 0.0 or tinted:   # 단계 2+: 뒤(왼쪽)로 흐린 잔상 (U40 치고 나가는 동안에도)
		var ac := aura_c if tinted else Color.WHITE
		for k in range(Feel.AFTERIMAGES, 0, -1):
			_draw_truck(Rect2(r.position - Vector2(Feel.AFTERIMAGE_GAP * 2.0 * k, 0.0), r.size), Color(ac.r, ac.g, ac.b, Feel.AFTERIMAGE_ALPHA / k))
		fx_shown.append(["afterimage"])
		if tinted:
			aura.append("afterimage")
	if aura_tier >= 1 and acts.has("exhaust"):   # U46 달리는 동안 배기구: 흰 김 (+5), 구간 색 불꽃 (+15)
		var at := Vector2(r.position.x + Feel.SIDE_EXHAUST.x, ground + Feel.SIDE_EXHAUST.y)
		var steam := aura_c.lerp(Color.WHITE, 0.5)
		for k in Feel.AURA_STEAM_PUFFS:
			var f := float(k) / Feel.AURA_STEAM_PUFFS if still else fmod(_t / Feel.AURA_STEAM_SECONDS + float(k) / Feel.AURA_STEAM_PUFFS, 1.0)
			var sc := steam
			sc.a = 0.8 * (1.0 - f)
			_circle(at + Feel.AURA_STEAM_DRIFT * f, lerpf(Feel.AURA_STEAM_SIZE.x, Feel.AURA_STEAM_SIZE.y, f), sc)
		aura.append("steam")   # v11 U110: U46 구간 색 배기 불꽃 (+15부터)은 A17c 배기 불꽃 (_draw_stage)으로 바꿔 끼움
	if aura_tier >= 5 and not proto_trail:   # U46 불티: 트럭 뒤로 흘러 사라지는 네모 (트럭 높이 전체에서, 겹마다 흰빛 섞음)
		var n := Feel.AURA_SPARKS
		for k in n:
			var f := float(k) / n if still else fmod(_t / Feel.AURA_SPARK_SECONDS + float(k) / n, 1.0)
			var spc := Power.tier_color(aura_tier, -1.0 if still else _t + k * 0.3).lerp(Color.WHITE, 0.35 if k % 2 == 0 else 0.0)
			spc.a = 1.0 - f
			var at := Vector2(r.position.x - 4.0 - Feel.AURA_SPARK_TRAVEL * f, r.position.y + r.size.y * (0.08 + 0.84 * k / (n - 1.0)) - 8.0 * f * (1.0 if k % 2 == 0 else -0.5))
			_rect(Rect2(at, Vector2.ONE * Feel.AURA_SPARK_SIZE), spc)
		aura.append("sparks")
		sizes["sparks"] = Vector2(n, Feel.AURA_SPARK_SIZE)
	if aura_tier >= 6:
		aura.append("rainbow")
	if sil != null:   # 윤곽 테두리 빛: 구간 색 실루엣을 둘레 8방향으로 (트럭 바로 뒤 = 다른 겹보다 나중. 구간이 오르면 두꺼워짐)
		var art := _aura_art(still)
		if art != null:   # 그림 오라 (그림 담당 A1 aura_tier: 윤곽 빛선 + 지붕에서 오르는 불꽃 + 불티, 밝은 톤에 구간 색을 곱함). 1칸 테는 그림에 있어 두꺼운 테만 더함
			var at := Gauge._v2(Gauge.man().get("aura_tier", {}).get("truck_at"), Vector2(2, 22))
			_texture(art, Rect2(r.position - at, art.get_size()), Color(aura_c, 1.0))
			aura.append("aura_art")
		for o: Array in Power.outline_rings(aura_tier):
			if art != null and o[0] <= 1.0:
				continue
			var oc := aura_c
			oc.a = o[1]
			for d: Vector2 in Power.ring_offsets(o[0]):
				_texture(sil, Rect2(r.position + d, r.size), oc)
		aura.append("outline")
		sizes["outline"] = Power.outline_rings(aura_tier)[0][0]
	if aura_tier > 0:
		fx_shown.append(["aura", aura_tier, aura, aura_c, sizes])
	if acts.has("exhaust") and not Prefs.get_value("ui/reduce_motion"):   # 배기구에서 뒤·위로 퍼지는 연기
		for k in Feel.EXHAUST_PUFFS:
			var f := fmod(_t / Feel.EXHAUST_SECONDS + float(k) / Feel.EXHAUST_PUFFS, 1.0)
			var c := Feel.COLOR_SMOKE
			c.a *= 0.6 * (1.0 - f)
			var at := Vector2(r.position.x + Feel.SIDE_EXHAUST.x - 14.0 * f, ground + Feel.SIDE_EXHAUST.y - 6.0 * f)
			_circle(at, 1.5 + 3.0 * f, c)
			fx_shown.append(["smoke", at])
	if proto_trail and acts.has("exhaust"):   # U37 달리는 동안 트럭 뒤 금빛 꼬리 (세 줄, 뒤로 갈수록 흐림·일렁임. 움직임 줄이기면 안 일렁임 = 위 still)
		var w := Feel.PROTO_TRAIL_LENGTH / Feel.PROTO_TRAIL_STEPS
		for row in Feel.PROTO_TRAIL_ROWS.size():
			var y := r.position.y + roundf(r.size.y * Feel.PROTO_TRAIL_ROWS[row][0])
			for k in Feel.PROTO_TRAIL_STEPS:
				var c := Feel.COLOR_PROTO_TRAIL
				c.a *= 1.0 - float(k) / Feel.PROTO_TRAIL_STEPS
				var wob := 0.0 if still else roundf(sin(_t * TAU * Feel.PROTO_TRAIL_HZ + k * 0.9 + row * 1.7) * 0.6)
				_rect(Rect2(r.position.x - w * (k + 1), y + wob, w, Feel.PROTO_TRAIL_ROWS[row][1]), c)
		fx_shown.append(["proto_trail"])
	if acts.has("flat"):   # 펑크: 뒷바퀴 뒤에 타이어
		_circle(Vector2(r.position.x - 8.0, ground - Feel.SPARE_TIRE_RADIUS), Feel.SPARE_TIRE_RADIUS, Feel.COLOR_WHEEL)
		fx_shown.append(["flat"])


## U46 그림 오라 이번 프레임 (art/style/fx aura_tier, 옆 화면 시계로 돎. 움직임 줄이기면 첫 장). 그림이 없으면 null = 도형 테만
func _aura_art(still: bool) -> Texture2D:
	var m: Dictionary = Gauge.man().get("aura_tier", {})
	if m.is_empty():
		return null
	var i := 0 if still else int(_t * float(m.get("fps", 12))) % int(m["frames"])
	return Gauge.fx(str(m["pattern"]) % (i + 1))


## 트럭 위에: 뿌리는 상자 (U7 빠른 배달), 바람선 (단계 1+), 터보 불꽃 (단계 2+), U46 구간 번쩍임 (트럭 둘레로 퍼지는 빛 테)
func _draw_over(r: Rect2) -> void:
	if glint_left > 0.0:   # v11 U67 강화 성공 반짝임: 흰 윤곽이 번쩍였다 흐려짐 + 지붕 위 금빛 별 셋이 차례로 반짝
		var g := 1.0 - glint_left / Feel.SIDE_GLINT_SECONDS   # 0 → 1
		var body := tex(Feel.SIDE_TRUCK)
		if body != null:
			_texture(Power.silhouette(body), r, Color(1, 1, 1, Feel.SIDE_GLINT_ALPHA * (1.0 - g)))
		for s: Array in Feel.SIDE_GLINT_STARS:
			var q: float = clampf((g - s[1]) / 0.45, 0.0, 1.0)
			if q <= 0.0 or q >= 1.0:
				continue
			var arm := roundf(Feel.SIDE_GLINT_STAR_PX * sin(PI * q))
			var at := Vector2(roundf(r.position.x + r.size.x * s[0]), roundf(r.position.y) + 1.0)
			var sc := Feel.COLOR_STAR.lerp(Color.WHITE, 0.5)
			_rect(Rect2(at.x - arm, at.y, arm * 2.0 + 1.0, 1.0), sc)
			_rect(Rect2(at.x, at.y - arm, 1.0, arm * 2.0 + 1.0), sc)
		fx_shown.append(["glint", g])
	var fk := (Time.get_ticks_msec() - _flash_at) / 1000.0 / Feel.TIER_FLASH_SECONDS if _flash_at >= 0 else 1.0   # 0 → 1
	if fk < 1.0:   # 트럭 가운데서 구간 색 빛 점이 사방으로 퍼지며 흐려짐 (안쪽 점은 흰빛)
		var mid := r.get_center()
		for k in Feel.TIER_BURST:
			var dir := Vector2.from_angle(TAU * k / Feel.TIER_BURST)
			for ring: float in [0.55, 1.0]:
				var fc := _flash_color.lerp(Color.WHITE, 0.6 if ring < 1.0 else 0.0)
				fc.a = 1.0 - fk
				var at := mid + dir * Vector2(1.0, 0.6) * Feel.TIER_BURST_PX * ring * (0.3 + 0.7 * fk)
				_rect(Rect2(at - Vector2(1.5, 1.5), Vector2(3, 3)), fc)
		fx_shown.append(["tier_flash"])
	var cycle := Feel.FX_CYCLE / maxf(Road.flow(mult, look, delivery), 0.001)
	var from := Vector2(r.end.x - r.size.x * 0.3, r.position.y + 6.0)
	var row_off := floorf(travel * _layer("row")[1])   # 집 줄 흐른 칸 (목표 문이 집과 같이 흐르게)
	if _toss_pending:   # U10 안 서는 정차로 선 곳을 지나는 순간 (사이 구간은 안 뿌림)
		_toss_pending = false
		_toss_since = _t if not in_gap() else -1.0
	if _toss_since >= 0.0:   # v11 U72 손 닿는 문이 오면 그 문으로 (배달 모습 3 = 날림이면 다음 문에 하나 더). 물류센터 앞뒤처럼 문이 없으면 기다리고,
		var near := toss_doors()   # 사이 구간에 들거나 SIDE_TOSS_WAIT초가 지나면 안 뿌림 (풀숲·빈 땅에 안 떨어짐)
		if in_gap() or _t - _toss_since > Feel.SIDE_TOSS_WAIT:
			_toss_since = -1.0
		elif not near.is_empty():
			_toss_since = -1.0
			var fly: bool = Feel.STOP_FLOW[delivery] >= 1.0
			var calm: bool = Prefs.get_value("ui/reduce_motion")   # v11 U107 움직임 줄이기면 날지 않고 상자만 문 앞에 놓임
			for to: Vector2 in near.slice(0, 2 if fly else 1):
				_tosses.append([_t, to.x + row_off, to.y, 0.0 if calm else (Feel.FLY_SECONDS if fly else Feel.THROW_SECONDS)])
				tossed_to.append(to)
	for k: Array in _tosses:
		_parcel(from, Vector2(k[1] - row_off, k[2]), clampf((_t - k[0]) / maxf(k[3], 0.0001), 0.0, 1.0), _t - k[0] >= k[3])   # U107 나는 초 0 = 바로 놓임
	if acts.has("wind"):   # 트럭 위·아래로 뒤로 흐르는 하얀 줄
		for k in Feel.WIND_LINES:
			var f := fmod(_t / cycle + float(k) / Feel.WIND_LINES, 1.0)
			var x := r.end.x - f * (r.size.x + 30.0)
			for y: float in [r.position.y - 3.0 - k * 3.0, road["wheel_y_own"] + 3.0 + k * 2.0]:
				_rect(Rect2(x, y, Feel.WIND_LINE_LENGTH, 1.0), Feel.COLOR_WIND)
		fx_shown.append(["wind"])
	if acts.has("turbo"):   # 배기구 불꽃
		var at := Vector2(r.position.x + Feel.SIDE_EXHAUST.x, road["wheel_y_own"] + 1.0 + Feel.SIDE_EXHAUST.y)
		_poly(PackedVector2Array([at + Vector2(0, -2), at + Vector2(-7 - 2.0 * sin(_t * 30.0), 0), at + Vector2(0, 2)]), Feel.COLOR_TURBO_FLAME)
		fx_shown.append(["turbo"])


## 트럭 옆(문이 오는 자리)이 사이 구간인가 (U4 사용자 답 (다): 사이 구간에서는 상자를 안 뿌림)
func in_gap() -> bool:
	var row := _layer("row")
	return section(floori((floorf(travel * row[1]) + door_x()) / _piece_w(row)))[1]


## v11 U89 트럭 옆 (door_x)이 터널 조각 위인가 (입구·출구 조각의 바깥 풀밭 포함: 돌발로 서지 않는 곳)
func in_tunnel_slot() -> bool:
	return not tunnel_at(_truck_k()).is_empty()


## U89 트럭 앞 (코)이 터널 입구 기둥 왼쪽 ~ 출구 조각 처음 (= 출구 기둥 왼쪽) 사이인가 (입구 기둥에 닿으면 들어감, 출구 기둥에 닿으면 나옴)
func in_tunnel() -> bool:
	var row := _layer("row")
	var w := _piece_w(row)
	var nose := floorf(travel * row[1]) + truck_rect().end.x
	var tn := tunnel_at(floori(nose / w))
	return not tn.is_empty() and tn[0] != _tc_out and nose >= tn[6] and nose < (tn[0] + tn[1] - 1) * w


## U89 덧 지금 화면이 터널 안 그림인가: in_tunnel이 바뀌면 어두워짐이 가장 진할 때 (반쯤) 바꿔 보임. 움직임 줄이기면 어두워짐이 없어 바로
func inside_look() -> bool:
	var u := (_t - _dim_at) / Feel.SIDE_TUNNEL_DIM_SECONDS
	return _in_tunnel != (u >= 0.0 and u < 0.5)


## U89 들어가거나 나오는 순간 어두워짐 시작 (움직임 줄이기면 없음. 처음 프레임·cut 뒤 첫 프레임은 그 자리 그대로)
## U89 덧 4: 들어간 뒤 안 장면이 SIDE_TUNNEL_INSIDE_SECONDS를 채우면 땅이 아직 안이어도 나오는 어두워짐을 시작하고, 가장 진할 때 땅을 출구로 건너뜀 (_skip_to_exit)
func _watch_tunnel() -> void:
	var reduce: bool = Prefs.get_value("ui/reduce_motion")
	var half := 0.0 if reduce else Feel.SIDE_TUNNEL_DIM_SECONDS / 2.0
	if _in_tunnel and _tc_k0 >= 0 and _t >= _tc_in + Feel.SIDE_TUNNEL_INSIDE_SECONDS - half:
		_tc_out = _tc_k0
		_tc_skip = true
	if _tc_out >= 0 and not _tc_skip:   # 나온 터널 조각들을 다 지나면 (또는 땅이 입구 기둥 앞으로 옮겨지면) 다시 들어갈 수 있게
		var row0 := _layer("row")
		var nose0 := floorf(travel * row0[1]) + truck_rect().end.x
		var tn0 := tunnel_at(floori(nose0 / _piece_w(row0)))
		if tn0.is_empty() or tn0[0] != _tc_out or nose0 < tn0[6]:
			_tc_out = -1
	var inside := in_tunnel()
	if _tunnel_known and inside != _in_tunnel and not reduce:
		var u := (_t - _dim_at) / Feel.SIDE_TUNNEL_DIM_SECONDS
		_dim_at = -100.0 if u >= 0.0 and u < 0.5 else _t   # 다듬기 26 앞 어두워짐이 반도 안 됐으면 (60배속에 터널을 그 사이 지남) 둘 다 없던 것으로: 안 그림이 한 프레임 튐
		dims_shown.append([inside, _t])
	if inside and not _in_tunnel:   # 들어감 (처음 프레임·cut 뒤 안이면 그때부터 셈)
		_hold_debt = 0.0
		var row := _layer("row")
		_tc_k0 = tunnel_at(floori((floorf(travel * row[1]) + truck_rect().end.x) / _piece_w(row)))[0]
		_tc_in = _t + (half if _tunnel_known else 0.0)
	elif not inside:
		_tc_k0 = -1
	if _tc_skip and _t >= _dim_at + half:
		_tc_skip = false
		_skip_to_exit()
	_in_tunnel = inside
	_tunnel_known = true


## U89 덧 4 안 장면 동안 (들어간 뒤 ~ 나오는 어두워짐 전) 트럭 앞을 출구 조각 처음 1칸 앞에 붙잡아 둠 → 빠를 때도 안 장면이 SIDE_TUNNEL_INSIDE_SECONDS를 채움.
## 붙잡은 땅 (_hold_debt)이 SIDE_TUNNEL_HOLD_MAX를 넘거나, 한 프레임에 진짜 초보다 훨씬 많이 가면 (확인 도우미가 진행을 크게 옮김·게임 시간이 멈춘 확인) 놓음.
## 못 간 땅은 붙잡는 동안 지금 자리에서 다시 계획 (_coasted)해 물류센터 맞춤 (aim·_refit)이 메움
func _hold_tunnel(real: float) -> void:
	if _tc_k0 < 0 or not _in_tunnel or _tc_skip or _hold_debt > Feel.SIDE_TUNNEL_HOLD_MAX:
		return
	var row := _layer("row")
	var v: float = row[1]
	var tn := tunnel_at(_tc_k0)
	if tn.is_empty():
		return
	var lim: float = ((tn[0] + tn[1] - 1) * _piece_w(row) - 1.0 - truck_rect().end.x) / v
	if travel > lim:
		var over := (travel - lim) * v
		if over > Feel.ROAD_FLOW_CAP * Feel.SIDE_PASS_PX * 2.0 * real + 1.0:   # 달려서는 못 갈 만큼 = 옮긴 땅 → 이 터널은 안 붙잡음
			_hold_debt = Feel.SIDE_TUNNEL_HOLD_MAX + 1.0
			return
		_hold_debt += over
		travel = lim
		_coasted = true


## U89 덧 4 땅을 나온 터널 (_tc_out) 출구 조각의 구멍 왼쪽에 트럭 앞이 오게 앞으로 건너뜀 (화면은 가장 어두울 때라 안 보임). 정차·물류센터는
## 지금 자리에서 다시 계획 (_coasted → _plan_from, 물류센터까지 못 맞추면 _refit → 화면 밖 앞 물류센터를 다시 놓음). 이미 지났으면 그대로
func _skip_to_exit() -> void:
	if _tc_out < 0:
		return
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var tn := tunnel_at(_tc_out)
	if tn.is_empty():
		return
	var want: float = (tn[0] + tn[1] - 1) * w + float(portal("out")["hole"][0]) - truck_rect().end.x   # 출구 조각에서 트럭 앞 = 구멍 왼쪽 (기둥 뒤)
	var d := want - floorf(travel * v)
	if d <= 0.0:
		return
	travel += d / v
	_last_travel += d / v
	_coasted = true
	skips_shown.append([_t, d])


## U89 덧 4 그릴 때 땅 자리 (카메라): 터널 입구 조각이 화면에 다 들어오면 (조각 왼쪽 = 화면 왼쪽) 멈추고 트럭만 구멍으로 달려 들어감,
## 출구에서는 출구 조각이 다 보이는 자리에 서 있다가 구멍에서 나온 트럭이 평소 자리에 오면 다시 따라감. 둘 다 SIDE_TUNNEL_STOP_EASE칸에 걸쳐 부드럽게.
## 터널 안 그림이면·터널이 없으면 travel 그대로 (땅 계산·정차·물류센터는 늘 travel)
func view_travel() -> float:
	if inside_look():
		return travel
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var x := travel * v
	var e := Feel.SIDE_TUNNEL_STOP_EASE
	var tn := _tunnel_near(x, w)
	if tn.is_empty():
		return travel
	var x0 := _stop_at(tn, w)   # v11 U112 입구 조각 오른쪽 끝 = 화면 오른쪽 끝 (480이면 입구 조각 왼쪽 = 화면 왼쪽). 다듬기 26 정해 둔 자리
	var x1: float = (tn[0] + tn[1] - 1) * w
	var c := x
	if x < (tn[0] * w + x1) / 2.0:   # 입구 쪽: x0 − e까지 그대로 → x0 + e에서 x0에 멈춤
		c = x if x <= x0 - e else (x0 if x >= x0 + e else x - (x - x0 + e) * (x - x0 + e) / (4.0 * e))
	else:   # 출구 쪽: x1 − e까지 x1에 서 있음 → x1 + e부터 그대로
		c = x1 if x <= x1 - e else (x if x >= x1 + e else x1 + (x - x1 + e) * (x - x1 + e) / (4.0 * e))
	return c / v


## v11 U112 화면 왼쪽이 땅 x (집 줄 칸)일 때 화면 (view_w)에 걸친 첫 터널 (tunnel_at 모양, 없으면 []).
## 다듬기 26 출구를 지나 카메라가 다시 땅대로인 터널은 건너뜀 (바로 뒤 터널의 멈출 자리를 그 앞에서 정하게: 전엔 앞 터널을 놓을 때 뒤 터널 멈춤 자리로 화면이 뒤로 튐)
func _tunnel_near(x: float, w: float) -> Array:
	var k := floori(x / w)
	for kk in range(k, k + ceili(view_w / w) + 1):
		var tn := tunnel_at(kk)
		if not tn.is_empty() and x < (tn[0] + tn[1] - 1) * w + Feel.SIDE_TUNNEL_STOP_EASE:
			return tn
	return []


## 다듬기 26 터널 tn 입구에서 카메라가 멈출 땅 (INF = 안 멈춤): 정해 둔 것 (_pin_stop), 없으면 입구 조각 오른쪽 끝 = 화면 오른쪽 끝
func _stop_at(tn: Array, w: float) -> float:
	return _stop_x0 if tn[0] == _stop_k0 else tn[0] * w + w - view_w


## 다듬기 26 카메라가 멈출 자리를 터널을 처음 볼 때 정하고, 화면 폭이 바뀌면 다시 정함. 그 자리를 이미 지났으면 (멈추기 전에 창을 넓힘·바로 앞 터널)
## 안 멈추고 땅대로 (INF: 트럭도 달려 들어가지 않고 땅 빠르기로 구멍에). 이미 멈췄거나 멈추는 중이면 그 자리 그대로 (폭이 바뀌어도 화면이 안 튐)
func _pin_stop() -> void:
	var row := _layer("row")
	var w := _piece_w(row)
	var x: float = travel * row[1]
	var tn := _tunnel_near(x, w) if not (_in_tunnel if _tunnel_known else in_tunnel()) else []   # cut·자리 옮김 뒤 첫 프레임은 _in_tunnel이 옛 값 → 지금 자리로 (안 정하면 다음 프레임에 "지난 자리"로 읽어 안 멈춤)
	if tn.is_empty():
		return
	var e := Feel.SIDE_TUNNEL_STOP_EASE
	var x0: float = tn[0] * w + w - view_w
	if tn[0] != _stop_k0 or not _tunnel_known:   # 처음 프레임·cut·자리 옮김 뒤 (이전 프레임 없음)는 다시 정하고 예전대로 멈춤
		_stop_k0 = tn[0]
		_stop_x0 = x0 if x <= x0 - e + 0.5 or not _tunnel_known else INF
	elif view_w != _stop_w and x <= _stop_x0 - e:   # 아직 멈추기 전에 폭이 바뀜
		_stop_x0 = x0 if x <= x0 - e else INF
	_stop_w = view_w
	if x <= _stop_x0 - e and _depot_g > _g + 0.000001 and _depot_t * row[1] > x and _depot_t * row[1] < tn[6] - truck_rect().end.x:
		_stop_x0 = INF   # 바퀴 끝 물류센터가 입구 앞: 멈춰 달려 들어가면 땅을 건너뛰며 물류센터를 지나쳐 터널 안에서 뒤로 옮겨 댐 → 땅대로


## U89 덧 4 트럭을 그리는 x 밀림 (캔버스 칸) = 땅 − 그림 땅 (카메라가 멈춘 동안 트럭이 앞으로 감). v11 U112 넓은 화면 터널 입구는 달리기 (_run_in)와 큰 쪽
func truck_shift() -> float:
	var g := roundf((travel - view_travel()) * _layer("row")[1])
	return maxf(g, _run_now) if _run_k0 >= 0 else g


## v11 U112 넓은 화면 (view_w > 조각 폭): 입구 조각 오른쪽 끝이 화면 오른쪽 끝에 닿아 카메라가 멈추면 (view_travel), 트럭만 SIDE_TUNNEL_RUN_SECONDS 만에
## 구멍 (입구 기둥)까지 점점 빠르게 (땅이 더 빨리 닿으면 땅대로) → 다 가면 땅을 그 자리로 건너뜀 (화면은 멈춰 있어 안 보임) → in_tunnel → 어두워짐 → 안 장면.
## 건너뛴 땅 사이의 정차·물류센터는 지금 자리에서 다시 계획 (_coasted, 바퀴 끝 둘레 터널은 _drop_tunnels가 화면 폭만큼 더 봄). 480 폭은 안 함 (지금 그대로)
func _run_in() -> void:
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var x := travel * v
	var tn := _tunnel_near(x, w) if view_w > w + 0.5 and not _in_tunnel else []
	var x0: float = _stop_at(tn, w) if not tn.is_empty() else 0.0
	if tn.is_empty() or x < x0 + Feel.SIDE_TUNNEL_STOP_EASE or x >= tn[0] * w + w:   # 카메라가 아직 안 멈춤 / 입구 조각을 지남
		_run_k0 = -1
		return
	var goal: float = tn[6] - truck_rect().end.x   # 트럭 앞이 입구 기둥에 닿는 땅
	if _run_k0 != tn[0]:
		_run_k0 = tn[0]
		_run_t0 = _t
		_run_from = roundf(x - x0)
		runs_shown.append([tn[0], _t, -1.0, 0.0])
	var u := clampf((_t - _run_t0) / Feel.SIDE_TUNNEL_RUN_SECONDS, 0.0, 1.0)
	_run_now = roundf(lerpf(_run_from, goal - x0, u * u * (3.0 - 2.0 * u)))
	if u < 1.0 or x >= goal:
		return
	var d := goal - floorf(x)
	travel += d / v
	_last_travel += d / v
	_coasted = true
	runs_shown[-1][2] = _t
	runs_shown[-1][3] = d



## U89 지금 옆 화면을 덮는 어두운 정도 (0 = 없음): SIDE_TUNNEL_DIM_SECONDS 동안 0 → SIDE_TUNNEL_DIM → 0
func dim_alpha() -> float:
	var u := (_t - _dim_at) / Feel.SIDE_TUNNEL_DIM_SECONDS
	return Feel.SIDE_TUNNEL_DIM * (1.0 - absf(2.0 * u - 1.0)) if u >= 0.0 and u < 1.0 else 0.0


## U89 화면에 걸친 터널마다 앞 층 노선 그림을 잘라 낼 캔버스 x [입구 머리벽 시작, 출구 머리벽 끝) (집 줄 흐른 칸 기준: 기둥과 같이 흐름).
## U89 덧 pillars = 트럭·러닝하는 사람이 가려지는 [입구 기둥 왼쪽, 출구 기둥 오른쪽)
func _tunnel_spans(pillars := false) -> Array:
	var row := _layer("row")
	var w := _piece_w(row)
	var off := floorf(travel * row[1])
	var out := []
	var seen := {}
	for k in _span(off, w):
		var tn := tunnel_at(k)
		if tn.is_empty() or seen.has(tn[0]):
			continue
		seen[tn[0]] = true
		out.append(Vector2(tn[6] - off, tn[7] - off) if pillars else Vector2(tn[2] - off, tn[3] - off))
	return out


## U89 터널 조각 위 덧그림 (집 줄 흐른 칸 자리: 기둥 앞면이 머리벽과 같이 흐름). part "row" = 입구·출구 둘레 (노선마다 Feel.SIDE_TUNNEL_RIM),
## "road" = 터널 길 (입구·안·출구), "front" = 기둥 앞면·U89 덧 산 앞면 (가운데 조각, 꽉 참). 터널 안 그림이면 안 그림 (_draw_inside가 덮음)
## v11 U108 곱하기 겹: 화면 전체 색조 (옆 화면 그림 위. 글자·HUD는 바깥 층이라 그대로)
func _draw_shade() -> void:
	_shade.draw_rect(Rect2(Vector2.ZERO, Vector2(maxf(view_w, get_viewport_rect().size.x), Feel.BIG_CANVAS.y)), day_tint)


## v11 U108 더하기 겹 (밤 정도만큼): 집 줄 창문 (조각 불빛 그림, 앞에 선 차 자리는 뺌) · 가로등 · 전조등 · U110 차체 아래 빛이 땅에 번진 몫
func _draw_glow() -> void:
	lights_shown.clear()
	var a := clampf(night, 0.0, 1.0)
	if a <= 0.0:
		return
	var covers: Array = [_truck_r]
	for p: Array in passers_shown:
		covers.append(p[1])
	if not inside_look():   # 터널 안 장면엔 집이 없음
		for pc: Array in pieces_shown:
			if pc[0] != "row" or (pc[3] as Rect2).size.y <= 0.0:
				continue
			var img: String = pc[2]
			var r: Rect2 = pc[3]
			var t := _night_tex(img)
			if t != null:
				for part: Rect2 in uncovered(r, covers):
					_glow.draw_texture_rect_region(t, part, Rect2(part.position - r.position, part.size), Feel.NIGHT_WINDOW * Color(1, 1, 1, a))
				lights_shown.append(["window", img, r])
			for p: Array in _lamps_of(img):
				var at := r.position + Vector2(p[0], p[1])
				for ring: Array in Feel.NIGHT_LAMP_RINGS:
					_glow.draw_circle(at, ring[0], Color(Feel.NIGHT_LAMP, ring[1] * a))
				lights_shown.append(["lamp", img, at])
	if _truck_r.size.x > 0.0:
		_head(Feel.SIDE_TRUCK, _truck_r, false, a)
	for p: Array in passers_shown:
		if Feel.NIGHT_HEAD_SPOT.has(p[0]):
			_head(p[0], p[1], p[3], a)
	for f: Array in truck_fx_shown:   # U110 밤 빛은 트럭 뒤 (색조 아래)라 트럭 바닥 밑 줄만 한 번 더
		if f[1] != "glow" or f.size() < 7:
			continue
		var at: Rect2 = f[4]
		var src := Rect2(Feel.TRUCK_FX_SIZE.x * f[3], Feel.NIGHT_GLOW_SPILL_Y, Feel.TRUCK_FX_SIZE.x, Feel.TRUCK_FX_SIZE.y - Feel.NIGHT_GLOW_SPILL_Y)
		var dst := Rect2(at.position + Vector2(0.0, Feel.NIGHT_GLOW_SPILL_Y), src.size)
		if f[6]:
			_glow.draw_set_transform(Vector2(dst.end.x, dst.position.y), 0.0, Vector2(-1, 1))
			_glow.draw_texture_rect_region(_fx_art[f[2]], Rect2(Vector2.ZERO, dst.size), src, f[5])
			_glow.draw_set_transform(Vector2.ZERO)
		else:
			_glow.draw_texture_rect_region(_fx_art[f[2]], dst, src, f[5])
		lights_shown.append(["spill", f[0], dst])


## U108 전조등: 앞 범퍼 자리에서 앞으로 퍼지며 사라지는 빛줄기 + 등 (flip = 왼쪽을 봄)
func _head(kind: String, r: Rect2, flip: bool, a: float) -> void:
	var spot: Vector2 = Feel.NIGHT_HEAD_SPOT.get(kind, Vector2(-2.0, r.size.y * 0.65))
	var at := Vector2(r.position.x - spot.x if flip else r.end.x + spot.x, r.position.y + spot.y)
	var far := at + Vector2(-Feel.NIGHT_HEAD_BEAM.x if flip else Feel.NIGHT_HEAD_BEAM.x, 0.0)
	var c := Color(Feel.NIGHT_HEAD, Feel.NIGHT_HEAD_ALPHA * a)
	var c0 := Color(Feel.NIGHT_HEAD, 0.0)
	_glow.draw_polygon(PackedVector2Array([at + Vector2(0, -1.5), far + Vector2(0, -Feel.NIGHT_HEAD_BEAM.y * 0.4), far + Vector2(0, Feel.NIGHT_HEAD_BEAM.y), at + Vector2(0, 1.5)]),
			PackedColorArray([c, c0, c0, c]))
	_glow.draw_circle(at, 2.0, Color(Feel.NIGHT_HEAD, 0.7 * a))
	lights_shown.append(["head", kind, at])


## U108 r에서 covers (Rect2 목록)를 뺀 네모들 (겹치는 곳마다 위·아래·왼쪽·오른쪽 남은 띠로 나눔)
static func uncovered(r: Rect2, covers: Array) -> Array:
	var parts: Array = [r]
	for c: Rect2 in covers:
		var next: Array = []
		for p: Rect2 in parts:
			var i := p.intersection(c)
			if i.size.x <= 0.0 or i.size.y <= 0.0:
				next.append(p)
				continue
			if i.position.y > p.position.y:
				next.append(Rect2(p.position.x, p.position.y, p.size.x, i.position.y - p.position.y))
			if i.end.y < p.end.y:
				next.append(Rect2(p.position.x, i.end.y, p.size.x, p.end.y - i.end.y))
			if i.position.x > p.position.x:
				next.append(Rect2(p.position.x, i.position.y, i.position.x - p.position.x, i.size.y))
			if i.end.x < p.end.x:
				next.append(Rect2(i.end.x, i.position.y, p.end.x - i.end.x, i.size.y))
		parts = next
	return parts


## U108 조각 img의 창문 불빛 그림 (tools/night_lights.py가 만든 것, 없으면 null)
func _night_tex(img: String) -> Texture2D:
	if not _night_art.has(img):
		var p := dir + Feel.NIGHT_DIR + img + ".png"
		_night_art[img] = load(p) if ResourceLoader.exists(p) else null
	return _night_art[img]


## U108 조각 img의 가로등 머리 자리 [[x, y], …] (조각 그림 안의 칸)
func _lamps_of(img: String) -> Array:
	if _lamps == null:
		_lamps = {}
		var p := dir + Feel.NIGHT_DIR + "lamps.json"
		if FileAccess.file_exists(p):
			var j = JSON.parse_string(FileAccess.get_file_as_string(p))
			if j is Dictionary:
				_lamps = j
	return _lamps.get(img, [])


func _draw_tunnel(part: String, layer: Array) -> void:
	if inside_look():
		return
	var row := _layer("row")
	var w := _piece_w(row)
	var off := floorf(travel * row[1])
	for k in _span(off, w):
		var s := section(k)
		if not s[1] or not s[7]:
			continue
		var end := "in" if s[2] == 0 else ("out" if s[2] == s[6] - 1 else "")
		if end == "" and not (k - s[2] == _stop_k0 and _stop_x0 == INF):   # 가운데 조각은 카메라가 안 멈추는 터널만 (멈추면 화면 밖, 다듬기 26)
			continue
		var img := ""
		if part == "row":
			var rim: String = Feel.SIDE_TUNNEL_RIM.get(tunnel_route(s, end), "")
			img = Feel.SIDE_TUNNEL["rim_" + end] % rim if end != "" and rim != "" else ""
		else:
			img = tunnel_img("face" if part == "front" and end == "" else part + ("_" + end if end != "" else ""), tunnel_route(s, "out" if end == "out" else "in"))
		var t := tex(img) if img != "" else null
		if t == null:
			continue
		var r := Rect2(Vector2(k * w - off, _top(img, layer[3]) + (_drop(k) if part == "row" else 0.0)), t.get_size())
		_texture(t, r)
		drawn[dir + img + ".png"] = true
		tunnels_shown.append([part, k, img, r])


## U89 덧 터널 안 그림: 화면 전체에 parts ("inside" = 집 줄 자리 tunnel_inside, "road" = tunnel_road, "front" = 걷는 길 tunnel_front)를
## 집 줄 흐른 칸으로 되풀이해 바깥 그림 위에 덮음 (빈칸 없는 그림이라 바깥이 안 비침)
func _draw_inside(parts: Array) -> void:
	var row := _layer("row")
	var w := _piece_w(row)
	var off := floorf(travel * row[1] + _hold_debt)   # U89 덧 4 땅을 출구 앞에 붙잡아도 안 그림 (등·비상구 표지)은 달리던 만큼 흐름
	for part: String in parts:
		var img: String = Feel.SIDE_TUNNEL[part]
		var t := tex(img)
		if t == null:
			continue
		for k in _span(off, w):
			var r := Rect2(Vector2(k * w - off, _top(img, row[3])), t.get_size())
			_texture(t, r)
			drawn[dir + img + ".png"] = true
			tunnels_shown.append(["inside", k, img, r])


## U89 그림 t를 r에 그리되 cut ([x0, x1) 캔버스 칸들) 안은 빼고. U90 region = 그림 안 칸 (띠의 한 칸, 크기 = r), 없으면 그림 전체
func _texture_cut(t: Texture2D, r: Rect2, tint: Color, cut: Array, region := Rect2()) -> void:
	var base: Vector2 = region.position if region.has_area() else Vector2.ZERO
	var parts := [Vector2(r.position.x, r.end.x)]
	for c: Vector2 in cut:
		var keep := []
		for q: Vector2 in parts:
			if c.y <= q.x or c.x >= q.y:
				keep.append(q)
				continue
			if c.x > q.x:
				keep.append(Vector2(q.x, c.x))
			if c.y < q.y:
				keep.append(Vector2(c.y, q.y))
		parts = keep
	for q: Vector2 in parts:
		var src := Rect2(base.x + q.x - r.position.x, base.y, q.y - q.x, r.size.y)
		draw_texture_rect_region(t, Rect2(q.x, r.position.y, q.y - q.x, r.size.y), src, tint)
		if log != null:
			log.append(["tex_part", t, Rect2(q.x, r.position.y, q.y - q.x, r.size.y), src, tint])


## 상자가 from → to로 포물선 (p = 0~1). U59 그림이 있으면 칸 가운데 = at, 4장을 돌려 씀 (오른쪽으로 던지면 0 → 1 → 2 → 3, 왼쪽이면 0 → 3 → 2 → 1:
## 뒤집지 않음 = 빛은 늘 왼쪽 위). landed = 닿은 뒤: 놓인 그림 (맨 아래 줄 = to.y, 가로 가운데 = to.x). 그림이 없으면 네모
func _parcel(from: Vector2, to: Vector2, p: float, landed := false) -> void:
	var art := _parcels()
	if landed:
		if art.is_empty():
			return
		var rt: Texture2D = art[4]
		var rr := Rect2((to - Vector2(rt.get_width() / 2.0, rt.get_height() - 1.0)).floor(), rt.get_size())
		_texture(rt, rr)
		fx_shown.append(["parcel_rest", rr, to])
		return
	var at := from.lerp(to, p) - Vector2(0, Feel.THROW_ARC * 4.0 * p * (1.0 - p))
	if art.is_empty():
		_rect(Rect2(at - Feel.SIDE_PARCEL_SIZE / 2.0, Feel.SIDE_PARCEL_SIZE), Feel.COLOR_PARCEL)
		fx_shown.append(["parcel", at, to, -1])
		return
	var i := 0 if Prefs.get_value("ui/reduce_motion") else floori(p * 4.0 * Feel.SIDE_PARCEL_SPIN) % 4
	if to.x < from.x:
		i = (4 - i) % 4
	var t: Texture2D = art[i]
	_texture(t, Rect2((at - t.get_size() / 2.0).floor(), t.get_size()))
	fx_shown.append(["parcel", at, to, i])


## U59 상자 그림 다섯 장 [parcel_0~3, parcel_rest], 하나라도 없으면 []
func _parcels() -> Array:
	if parcel_art == null:
		parcel_art = ["parcel_0", "parcel_1", "parcel_2", "parcel_3", "parcel_rest"].map(func(n): return Truck.load_art(Feel.SIDE_PARCEL_DIR + n + ".png"))
		if parcel_art.has(null):
			parcel_art = []
	return parcel_art


# ---- U3: 마을 ↔ 사이 구간 이음매, 표지판, 게시판 포스터, 로고 ----

## 화면 속 조각 이음매마다 끝 종류 (manifest "ends", 없으면 마을 wall·사이 구간 grass)가 담 ↔ 담 아님이면 담 끝 조각: 왼쪽이 담이면 그 마을 것,
## 오른쪽이 담이면 그 마을 것을 뒤집어 (마을 담이 시작). 사이 구간 가운데 = 초록 표지판. 표지판 초록 판 자리는 sign_board로 (마을 이름 글자는 town이)
func _draw_joins() -> void:
	sign_board = Rect2()
	sign_village = -1
	var row := _layer("row")
	var w := _piece_w(row)
	var off := floorf(travel * row[1])
	for k in range(floori(off / w), floori((off + view_w) / w) + 2):
		var x := k * w - off
		var s := section(k)
		var left: String = _ends(layer_piece(row, k - 1)[0])[1]
		var right: String = _ends(layer_piece(row, k)[0])[0]
		if left == "wall" and right != "wall":
			_draw_cap(Feel.SIDE_VILLAGES[section(k - 1)[0]][1] + "_cap", x, false, _drop(k - 1))
		elif right == "wall" and left != "wall":
			_draw_cap(Feel.SIDE_VILLAGES[s[0]][1] + "_cap", x, true, _drop(k))
		if s[1] and s[2] == 0 and not s[7]:   # U89 터널에는 표지판 없음 (마을 이름은 출구에서 sign_passed)
			_draw_sign(x + w * s[6] / 2.0, s[4], _drop(k))


## 조각 그림의 [왼쪽 끝, 오른쪽 끝] 종류: manifest "ends", 없으면 사이 구간 ["grass", "grass"]·마을 ["wall", "wall"]
func _ends(img: String) -> Array:
	var e = man["files"].get(img, {}).get("ends")
	if e is Array and e.size() == 2:
		return e
	return ["wall", "wall"] if piece_kind(img) in ["house", "depot"] else ["grass", "grass"]   # U15 고속도로 집 줄·서는 곳도 담 없음


## 담 끝 조각: 가운데 x, 아래 끝 = cap_bottom (보도 윗줄 바로 위. 그림이 없으면 돌 기둥 도형). 화면 밖이면 안 그림
func _draw_cap(img: String, x: float, flip: bool, drop := 0.0) -> void:   # drop = v11 U79 얇은 길
	var t := tex(img)
	var size: Vector2 = t.get_size() if t != null else Feel.SIDE_CAP_SHAPE
	var r := Rect2(Vector2(floorf(x - size.x / 2.0), road["cap_bottom"] + drop - size.y), size)
	if r.end.x < 0.0 or r.position.x > view_w:
		return
	if t != null:
		_texture(t, r, tint_of(img), flip)
		drawn[dir + img + ".png"] = true
	else:
		_rect(r, Feel.COLOR_SIDE_CAP)
		_rect(Rect2(r.position - Vector2(2, 0), Vector2(r.size.x + 4, 4)), Feel.COLOR_SIDE_CAP.darkened(0.2))
		drawn["shape:" + img] = true
	caps_shown.append([img, r, flip])


## 사이 구간 가운데 초록 표지판 (가운데 x, 기둥 아래 끝 = cap_bottom + SIDE_SIGN_DROP, 보도 위). 판 자리 = SIDE_SIGN_BOARD 비율 → sign_board (화면 안에 다 들어올 때만 글자)
func _draw_sign(x: float, to: int, drop := 0.0) -> void:   # drop = v11 U79 얇은 길
	var t := tex(Feel.SIDE_SIGN)
	var size: Vector2 = t.get_size() if t != null else Feel.SIDE_SIGN_SHAPE
	var r := Rect2(Vector2(floorf(x - size.x / 2.0), road["cap_bottom"] + Feel.SIDE_SIGN_DROP + drop - size.y), size)
	if r.end.x < 0.0 or r.position.x > view_w:
		return
	var b := Feel.SIDE_SIGN_BOARD
	var board := Rect2((r.position + b.position * size).round(), (b.size * size).round())
	if t != null:
		_texture(t, r)
		drawn[dir + Feel.SIDE_SIGN + ".png"] = true
	else:
		_rect(Rect2(r.get_center().x - 2.0, board.end.y, 4.0, r.end.y - board.end.y), Feel.COLOR_SIDE_CURB)
		_rect(board, Feel.COLOR_SIDE_SIGN)
		drawn["shape:" + Feel.SIDE_SIGN] = true
	if Rect2(0.0, 0.0, view_w, Feel.BIG_CANVAS.y).encloses(board):
		sign_board = board
		sign_village = to


## 조각 img (왼쪽 위 at)의 게시판 (캔버스): manifest "board" [x, y, w, h] (그림 안)가 먼저, 없으면 Feel.SIDE_BOARD (도형 조각, 조각 안 x·캔버스 y). 없으면 크기 0
func _board(img: String, at: Vector2, drop := 0.0) -> Rect2:   # drop = v11 U79 얇은 길 (도형 조각 캔버스 y에 더함)
	var b = man["files"].get(img, {}).get("board")
	if b is Array and b.size() >= 4:
		return Rect2(at + Vector2(b[0], b[1]), Vector2(b[2], b[3]))
	if Feel.SIDE_BOARD.has(img):
		var r: Rect2 = Feel.SIDE_BOARD[img]
		return Rect2(at.x + r.position.x, r.position.y + drop, r.size.x, r.size.y)
	return Rect2()


## 게시판 포스터 두 장 = 우리 회사 + 시골 라이벌. 우리 순위가 1~SIDE_POSTER_TOP_RANK면 우리 것이 큰 종이, 아니면 (창업 전 포함) 라이벌 것이.
## 큰 종이는 판 왼쪽 위 끝, 작은 종이는 오른쪽 아래 끝에 큰 종이 위로 (판이 26x18이라 겹침. U4: 큰 종이를 위에 두면 작은 종이 로고가 가려져서,
## 끝에 붙여 두 로고 다 보이게). 종이 안 로고 자리 = manifest poster_*.logo (없으면 종이 안쪽 2칸 여백)
func _draw_posters(board: Rect2) -> void:
	var ours_big := rank > 0 and rank <= Feel.SIDE_POSTER_TOP_RANK
	var order := [[-1, "poster_big"], [Feel.SIDE_RIVAL, "poster_small"]] if ours_big else [[Feel.SIDE_RIVAL, "poster_big"], [-1, "poster_small"]]
	var first := posters_shown.size()   # 이 게시판 종이부터 (한 화면에 게시판이 둘일 수 있음)
	for o: Array in order:   # 종이 두 장 먼저, 로고는 그 위에 (v11 U55: 새 로고가 넓어 큰 종이 로고가 작은 종이 끝에 1칸 걸림 → 가려지지 않게)
		var img: String = o[1]
		var t := tex(img)
		var size: Vector2 = t.get_size() if t != null else Feel.SIDE_POSTER_SHAPES[img]
		var at: Vector2 = board.position if img == "poster_big" else board.end - size
		var r := Rect2(at.floor(), size)
		if t != null:
			_texture(t, r)
			drawn[dir + img + ".png"] = true
		else:
			_rect(r, Feel.COLOR_POSTER)
			drawn["shape:" + img] = true
		posters_shown.append([o[0], img, r])
	for ps: Array in posters_shown.slice(first):   # U60 작은 종이는 정수배만 (SIDE_POSTER_LOGO_MIN), 안 들어가면 로고 없음
		_draw_logo(ps[0], _logo_spot(ps[1], ps[2], false), false, -2, Feel.SIDE_POSTER_LOGO_MIN.get(ps[1], 0.0))


## 그림 img를 r(캔버스)에 그렸을 때 로고 자리 (캔버스): 트럭 그림이 있으면 짐칸 옆면 판 SIDE_TRUCK_PANEL (v11 U57 정가운데), 그 밖엔
## manifest <img>.logo [x, y, w, h] (singles, 그림 안)가 먼저, 없으면 트럭은 도형 짐칸 SIDE_SHAPE_TRUCK_LOGO, 포스터는 종이 안쪽 2칸 여백.
## flip = 그림을 뒤집어 그렸으면 자리도 좌우로
func _logo_spot(img: String, r: Rect2, flip: bool) -> Rect2:
	var l = man["files"].get(img, {}).get("logo")
	var spot: Rect2
	if Feel.SIDE_TRUCK_PANEL.has(img) and tex(img) != null:
		spot = Feel.SIDE_TRUCK_PANEL[img]
	elif l is Array and l.size() >= 4:
		spot = Rect2(l[0], l[1], l[2], l[3])
	elif img.begins_with("poster"):
		spot = Rect2(Vector2(2, 2), r.size - Vector2(4, 4))
	else:
		spot = Feel.SIDE_SHAPE_TRUCK_LOGO
	if flip:
		spot.position.x = r.size.x - spot.end.x
	return Rect2(r.position + spot.position, spot.size)


## v11 U55 회사 로고 번호: n ≥ 0이면 그대로 (U48 장 라이벌, main이 Logos.rival로 정함), 아니면 company −1 = 우리 (my_logo), 0~9 = 시골 라이벌 (Logos.rival rural)
func logo_n(company: int, n := -2) -> int:
	if n >= 0:
		return n
	return my_logo if company == -1 else Logos.rival("rural", company, my_logo)


## 회사 로고 그림 (logo_n의 24칸 그림). 번호가 0~14 밖이거나 파일이 없으면 null (회사 색 네모)
func logo_tex(company: int, n := -2) -> Texture2D:
	var p := Logos.path(logo_n(company, n))
	if p == "":
		return null
	if not _tex.has(p):
		_tex[p] = Truck.load_art(p)
	return _tex[p]


## 그림 size를 room 안에 넣는 배수: 들어가면 가장 큰 정수배, 1배도 안 들어가면 1/2, 1/3… (늘 nearest)
static func logo_scale(size: Vector2, room: Vector2) -> float:
	var fit := minf(room.x / size.x, room.y / size.y)
	return floorf(fit) if fit >= 1.0 else 1.0 / ceilf(1.0 / fit)


## 회사 로고를 spot 가운데에 (logo_scale배, 정수 칸). 배수·가운데는 그림의 보이는 칸(투명 테두리 뺌)으로 (U4: 24x24 판은 트럭 옆면 21칸에 안 들어가
## 1/2로 뭉개졌는데, 보이는 칸은 16장 다 21x19 이하라 1배로 들어감). 로고 기록(logos_shown)도 보이는 칸. 그림이 없으면 회사 색 네모 (24칸을 같은 배수로).
## min_k: 배수가 이보다 작으면 안 그림 (U60 게시판 작은 종이)
func _draw_logo(company: int, spot: Rect2, flip := false, n := -2, min_k := 0.0) -> void:
	var t := logo_tex(company, n)
	var full := Vector2(t.get_size()) if t != null else Vector2(24, 24)
	if t != null and not _used.has(t):
		_used[t] = Rect2(t.get_image().get_used_rect())
	var used: Rect2 = _used[t] if t != null else Rect2(Vector2.ZERO, full)
	if flip:
		used.position.x = full.x - used.end.x
	var k := logo_scale(used.size, spot.size)
	if k < min_k:
		return
	var r := Rect2((spot.get_center() - (used.position + used.size / 2.0) * k).floor(), (full * k).floor())
	var seen := Rect2(r.position + (used.position * k).floor(), (used.size * k).floor())
	if t != null:
		_texture(t, r, Color.WHITE, flip)
		logos_shown.append([company, seen, Logos.path(logo_n(company, n))])
	else:
		_rect(r, Feel.COMPANY_COLORS.get(company, Feel.COLOR_COMPANY_OTHER))
		logos_shown.append([company, seen, "color"])


# ---- U3: 지나가는 차 (연출, 화면 난수) ----

## 다음 차 고르기 [종류, 보조 트럭인가]: 보조 트럭을 샀으면 SIDE_HELPER_CHANCE만큼 보조 트럭 (반대 차선), 아니면 SIDE_PASSERS 무게대로
## v11 U81 그 노선에 안 맞는 종류 (Feel.SIDE_PASSER_ROUTES: 경운기는 시골만)는 뺌
func pick_passer() -> Array:
	if helpers > 0 and _rng.randf() < Feel.SIDE_HELPER_CHANCE:
		return [Feel.SIDE_TRUCK, true]
	var kinds: Array = Feel.SIDE_PASSERS.keys().filter(func(k): return route_now in Feel.SIDE_PASSER_ROUTES.get(k, [route_now]))
	var total := 0
	for k: String in kinds:
		total += Feel.SIDE_PASSERS[k][1]
	var roll := _rng.randi_range(1, total)
	for k: String in kinds:
		roll -= Feel.SIDE_PASSERS[k][1]
		if roll <= 0:
			return [k, false]
	return [kinds[0], false]


## 차 하나 내보냄: 우리보다 빠르면 (화면 빠르기 +) 왼쪽 밖에서, 느리면 오른쪽 밖에서. 보조 트럭은 오른쪽 밖에서 왼쪽으로 (뒤집은 그림)
## v11 U48 라이벌 트럭: 넘은 회사가 있으면 그 회사 (pass, 내가 휙 지나감), 아니면 길 라이벌 회사 (로고)
func spawn_passer(kind: String, helper := false) -> void:
	var p := { "kind": kind, "helper": helper }
	if helper:   # v11 U104 이름표 차례
		p["turn"] = _helper_turn
		_helper_turn += 1
	if kind == "rival_truck" and not overtake.is_empty():
		p["pass"] = overtake
		p["logo"] = overtake["logo"]
		overtake = {}
	elif kind == "rival_truck" and not road_rival.is_empty():
		p["logo"] = road_rival["logo"]
	var v := passer_speed(kind, helper, p.get("pass", {}))
	p["v"] = v
	p["x"] = -_passer_size(kind).x if v > 0.0 else view_w
	_pass_t = _road_px()
	passer = p


## 지나가는 차 화면 빠르기 (칸/초, + = 오른쪽 = 우리를 추월) = 자기 빠르기 (passer_own, 땅에 대해) − 지금 땅이 흐르는 칸/초 (ground_px).
## v11 U81: 전엔 라이벌·보조 트럭을 (그 차 배수 − 우리 진짜 배수) × SIDE_PASS_PX 화면 빠르기로 바로 정해서, 우리가 서고 가기를 되풀이하면 방향이 뒤집히고
## 넘은 회사는 땅보다 빨리 뒤로 갔음 (문워크). 이제 모든 차가 땅 위에서 자기 빠르기로 감 → 앞을 보는 차는 땅보다 빨리 뒤로 안 감
func passer_speed(kind: String, helper := false, beaten := {}) -> float:
	return passer_own(kind, helper, beaten) - ground_px()


## v11 U81 지나가는 차 자기 빠르기 (땅에 대해 칸/초, + = 앞 = 오른쪽). drive = 우리 트럭이 달릴 때 땅 빠르기 (Road.flow_mult × SIDE_PASS_PX, 서 있어도 같은 값)
##   자전거·경운기 = 배수 × SIDE_PASS_PX / 보조 트럭 (반대 차선, 왼쪽을 봄) = −SIDE_HELPER_MULT × SIDE_PASS_PX /
##   라이벌 (v11 U84) = drive × 그 회사 매출 비율 (넘은 회사 beaten["ratio"], 아니면 길 라이벌 road_rival["ratio"]. 둘 다 없으면 SIDE_PASSERS 배수 × SIDE_PASS_PX).
##   달릴 때 우리와 차이가 화면 너비 ÷ SIDE_PASS_STAY 칸/초보다 작으면 그만큼 (머무는 시간 상한), 길 라이벌은 강화 성공 뒤 surge 동안 SIDE_SURGE_PX 느리게.
##   라이벌은 0 아래로 안 감 (땅보다 빨리 뒤로 안 감). v11 U86: 지나가는 차는 들러리 = 우리가 서도 (정차·싣기·주유) 늘 이 빠르기로 감 (U84 "같이 섬" 없앰)
func passer_own(kind: String, helper := false, beaten := {}) -> float:
	if helper:
		return -Feel.SIDE_HELPER_MULT * Feel.SIDE_PASS_PX
	if kind in Feel.SIDE_SELF_PASSERS:
		return Feel.SIDE_PASSERS[kind][0] * Feel.SIDE_PASS_PX
	var drive := Road.flow_mult(mult) * Feel.SIDE_PASS_PX
	var co: Dictionary = beaten if not beaten.is_empty() else road_rival
	var own: float = drive * float(co["ratio"]) if kind == "rival_truck" and not co.is_empty() else Feel.SIDE_PASSERS[kind][0] * Feel.SIDE_PASS_PX
	var gap := Feel.BIG_CANVAS.x / Feel.SIDE_PASS_STAY
	if absf(own - drive) < gap:
		own = drive + (gap if own >= drive else -gap)
	if kind == "rival_truck" and beaten.is_empty() and surging():
		own -= Feel.SIDE_SURGE_PX
	return maxf(own, 0.0)


## v11 U90 러닝하는 사람 자기 빠르기 (인도에 대해 칸/초, + = 오른쪽) = 경운기와 같은 상수. 우리 트럭 상태와 상관없음 (들러리)
func runner_own() -> float:
	return Feel.SIDE_PASSERS[Feel.SIDE_RUNNER_PACE][0] * Feel.SIDE_PASS_PX


## U90 러닝하는 사람 화면 빠르기 (칸/초) = 자기 빠르기 − 지금 땅이 흐르는 칸/초 (지나가는 차와 같은 식)
func runner_speed() -> float:
	return runner_own() - ground_px()


## U90 러닝하는 사람 그림 [그림 (없으면 null), 칸 크기]
func _runner_art(name: String) -> Array:
	var t := tex(name)
	return [t, Vector2(floorf(t.get_width() / float(Feel.SIDE_RUNNER_FRAMES)), t.get_height()) if t != null else Feel.SIDE_RUNNER_SIZE]


## U90 진짜 초 real만큼: 도시 노선이면 러닝하는 사람을 자기 빠르기로 옮기고 인도가 실제로 흐른 만큼 같이 밀고, 화면 밖이면 지움.
## 다 지나가면 SIDE_PASS_EVERY 사이 무작위 초 뒤 한두 명 (넷 중 무작위, 같은 사람 둘은 없음). 다른 노선이면 지움
func _move_runners(real: float) -> void:
	var front := _layer("front")
	var px: float = travel * (front[1] if not front.is_empty() else 1.0)
	var flowed: float = px - _runner_px
	_runner_px = px
	if not Feel.SIDE_RUNNER_ROUTES.has(route_now):
		runners.clear()
		_runner_wait = -1.0
		return
	var d := runner_own() * real - flowed
	for r: Dictionary in runners:
		r["x"] += d
	var spread := Feel.SIDE_RUNNER_PAIR_GAP.y + 2.0 * Feel.SIDE_RUNNER_SIZE.x + 8.0   # 둘째는 화면 밖에서 들어오니 그만큼 바깥까지는 살려 둠
	# 화면 밖에서 멀어지는 사람은 바로 지움 (들어오던 사람이 우리가 서서 돌아 나가면 바깥에 남아 다음 사람을 막았음)
	var keep := func(r: Dictionary) -> bool:
		var x: float = r["x"]
		return x < view_w + spread and x > -spread and not (x >= view_w and d > 0.0) and not (x + _runner_art(r["name"])[1].x <= 0.0 and d < 0.0)
	runners = runners.filter(keep)
	if not runners.is_empty() or real <= 0.0:
		return
	if _runner_wait < 0.0:
		_runner_wait = _rng.randf_range(Feel.SIDE_PASS_EVERY.x, Feel.SIDE_PASS_EVERY.y)
	_runner_wait -= real
	if _runner_wait <= 0.0:
		_runner_wait = -1.0
		spawn_runners(2 if _rng.randf() < Feel.SIDE_RUNNER_PAIR else 1)


## U90 한두 명을 화면 끝에서 내보냄: 화면 빠르기가 왼쪽이면 오른쪽 끝 밖, 오른쪽이면 (우리가 섬) 왼쪽 끝 밖. 둘째는 뒤 (들어오는 쪽 바깥)에 PAIR_GAP
func spawn_runners(n: int) -> void:
	var pool: Array = Feel.SIDE_RUNNERS.duplicate()
	var right := runner_speed() <= 0.0
	var edge := view_w if right else 0.0
	runners = []
	for i in mini(n, pool.size()):
		var name: String = pool.pop_at(_rng.randi_range(0, pool.size() - 1))
		var w: float = _runner_art(name)[1].x
		var gap := 0.0 if i == 0 else _rng.randf_range(Feel.SIDE_RUNNER_PAIR_GAP.x, Feel.SIDE_RUNNER_PAIR_GAP.y)
		var x := edge + gap if right else edge - w - gap
		if not right:
			edge = x
		else:
			edge = x + w
		runners.append({ "name": name, "x": x, "t0": _t - _rng.randf() })   # 뛰는 칸이 둘이 같지 않게
	_runner_px = travel * _layer("front")[1]


## U90 러닝하는 사람: 발 = SIDE_RUNNER_FOOT_Y (칸 맨 아래 줄), 띠의 칸을 SIDE_RUNNER_FPS로 (움직임 줄이기면 0번), 터널 입구~출구 사이는 안 보임 (기둥 뒤로)
func _draw_runners() -> void:
	if runners.is_empty() or inside_look():
		return
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var cut := _tunnel_spans(true)   # U89 덧 입구 기둥 뒤로 들어가 출구 기둥 뒤에서 나옴
	for r: Dictionary in runners:
		var art := _runner_art(r["name"])
		var size: Vector2 = art[1]
		var dest := Rect2(Vector2(roundf(r["x"]), Feel.SIDE_RUNNER_FOOT_Y - size.y + 1.0), size)
		var frame := 0 if still else posmod(floori((_t - r["t0"]) * Feel.SIDE_RUNNER_FPS), Feel.SIDE_RUNNER_FRAMES)
		if art[0] != null:
			_texture_cut(art[0], dest, Color.WHITE, cut, Rect2(Vector2(frame * size.x, 0.0), size))
			drawn[dir + r["name"] + ".png"] = true
		elif cut.all(func(c): return c.y <= dest.position.x or c.x >= dest.end.x):
			_rect(Rect2(dest.position.x + size.x * 0.3, dest.position.y, size.x * 0.4, size.y), Feel.COLOR_SIDE_RUNNER)   # 도형 사람: 세로 막대
			drawn["shape:runner"] = true
		runners_shown.append([r["name"], frame, dest])


## v11 U78 지금 땅(길 층)이 화면에서 흐르는 칸/초 = 화면 흐름 배수 (3배 상한) × SIDE_PASS_PX, 섰으면 0.
## v11 U81: 옆 화면 땅은 서는 곳에서 늘 멈춤 (U10 뿌리기면 look = "drive") → Road.flow의 STOP_FLOW (뒤 화면 효과 몫)는 안 씀
func ground_px() -> float:
	return Road.flow_mult(mult) * Feel.SIDE_PASS_PX if look == "drive" and _ours > 0.0 else 0.0


## v11 U81 길 층이 흐른 칸 (그리는 자리와 같은 내림 전 값)
func _road_px() -> float:
	var l := _layer("road")
	return travel * (l[1] if not l.is_empty() else 1.0)


## 진짜 초 real만큼: 지나가는 차를 자기 빠르기로 옮기고 땅이 실제로 흐른 만큼 같이 밀고 (U81: 땅 계획이 늘이고 줄여도 차가 땅에서 미끄러지지 않음),
## 화면 밖으로 나가면 지움. 없으면 SIDE_PASS_EVERY 사이 무작위 초 뒤 다음 차
func _move_passer(real: float) -> void:
	var road_px := _road_px()
	var flowed := road_px - _pass_t
	_pass_t = road_px
	if not passer.is_empty():
		var own := passer_own(passer["kind"], passer["helper"], passer.get("pass", {}))
		passer["v"] = own - ground_px()
		passer["x"] += own * real - flowed
		if not Prefs.get_value("ui/reduce_motion") and Feel.SIDE_WHEEL_R.has(passer["kind"]):   # v11 U78 바퀴가 땅에 대한 자기 빠르기만큼 구름
			passer["spin"] = passer.get("spin", 0.0) + minf(absf(own) / Feel.SIDE_WHEEL_R[passer["kind"]], Feel.SIDE_SPIN_MAX) * real * signf(own if not passer["helper"] else -own)
		if passer["x"] > view_w + 1.0 or passer["x"] < -_passer_size(passer["kind"]).x - 1.0:
			passer = {}
		return
	if real <= 0.0:
		return
	if _pass_wait < 0.0:
		_pass_wait = _rng.randf_range(Feel.SIDE_PASS_EVERY.x, Feel.SIDE_PASS_EVERY.y)
	_pass_wait -= real
	if _pass_wait <= 0.0:
		_pass_wait = -1.0
		var pick := pick_passer() if overtake.is_empty() else ["rival_truck", false]   # U48 넘은 회사가 있으면 그 트럭부터
		spawn_passer(pick[0], pick[1])


## 지나가는 차 크기 (그림, 없으면 도형 크기. 보조 트럭 = 우리 트럭)
## 지나가는 차 바퀴 바닥 줄 = 길 숫자 위쪽 차선보다 SIDE_PASS_LIFT 위 (먼 차선, 우리 트럭과 겹쳐 뚫고 가 보이지 않게)
func pass_wheel_y() -> float:
	if thin_at(_truck_k()):   # v11 U79 얇은 길 = 한 차선: 우리 바퀴보다 SIDE_THIN_PASS_UP 위 (우리 트럭 뒤 겹)
		return road["wheel_y_own"] - Feel.SIDE_THIN_PASS_UP
	return road["wheel_y_pass"] - Feel.SIDE_PASS_LIFT


func _passer_size(kind: String) -> Vector2:
	if kind == Feel.SIDE_TRUCK:
		return truck_rect().size
	var t := tex(kind)
	return Vector2(t.get_size()) if t != null else Feel.SIDE_PASSERS[kind][2]


## 지나가는 차: 위쪽(먼) 차선 (바퀴 맨 아래 줄 = pass_wheel_y, 그림 아래 투명 줄 뺌), 우리 트럭보다 먼저 (= 뒤에). 라이벌 트럭 = 시골 라이벌 로고, 보조 트럭 = 우리 로고 (뒤집어)
func _draw_passer() -> void:
	if passer.is_empty():
		return
	var kind: String = passer["kind"]
	var flip: bool = passer["helper"]
	var t := tex(kind)
	var wheel := pass_wheel_y()
	var r := passer_rect()
	_shadow(r, wheel)   # v11 U78 땅에 붙게
	var ground_r := r   # 오르내림 전 자리 (passers_shown = 바퀴가 길에 닿는 자리)
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var hs: int = helper_star() if flip and kind == Feel.SIDE_TRUCK else -1   # v11 U110 지나가는 우리 보조 트럭 = 그 트럭 단계 겉모습
	if t != null:
		if hs >= 0:
			_draw_stage("helper", r, hs, true, true, true)
		_texture(t, r, Color.WHITE, flip)
		drawn[dir + kind + ".png"] = true
		if hs >= 0:
			_draw_stage("helper", r, hs, false, true, true)
		if Feel.SIDE_WHEELS.has(kind):
			_draw_spokes(kind, r, passer.get("spin", 0.0), flip)
		if kind == "cultivator" and not still:   # v11 U78 배기 연기 세 덩이 (뒤·위로 퍼지며 사라짐)
			var ex := Vector2(r.end.x - Feel.SIDE_TILLER_EXHAUST.x if flip else r.position.x + Feel.SIDE_TILLER_EXHAUST.x, r.position.y + Feel.SIDE_TILLER_EXHAUST.y)
			for k in 3:
				var f := fmod(_t / Feel.SIDE_TILLER_PUFF_SECONDS + k / 3.0, 1.0)
				var pc := Feel.COLOR_SMOKE
				pc.a *= 0.8 * (1.0 - f)
				_circle(ex + Vector2(-6.0 * f, -8.0 * f), 1.0 + 2.0 * f, pc)
			fx_shown.append(["puff", kind])
	else:
		drawn["shape:" + kind] = true
		match kind:
			"bicycle":   # 바퀴 둘 + 사람
				for x: float in [0.2, 0.8]:
					_circle(Vector2(r.position.x + r.size.x * x, r.end.y - 8.0), 8.0, Feel.COLOR_WHEEL)
				_rect(Rect2(r.position.x + r.size.x * 0.4, r.position.y + 6.0, 8.0, r.size.y - 22.0), Feel.SIDE_PASSERS[kind][3])
			"cultivator":   # 짐수레 + 큰 바퀴
				_rect(Rect2(r.position.x, r.end.y - 26.0, r.size.x * 0.55, 14.0), Feel.COLOR_PARCEL)
				_rect(Rect2(r.position.x + r.size.x * 0.55, r.end.y - 30.0, r.size.x * 0.45, 14.0), Feel.SIDE_PASSERS[kind][3])
				_circle(Vector2(r.position.x + r.size.x * 0.75, r.end.y - 10.0), 10.0, Feel.COLOR_WHEEL)
			_:   # 라이벌 트럭·보조 트럭 = 옆모습 도형 트럭 (색만)
				var color: Color = Truck.base_color(1) if flip else Feel.SIDE_PASSERS.get(kind, [0, 0, 0, box_color])[3]
				_truck_shape(r, color, "", flip)
	if kind == "rival_truck" and passer.has("logo"):   # U48 장 라이벌 = 그 회사 로고 (표에 없으면 로고 없이)
		if passer["logo"] >= 0:
			_draw_logo(-2, _logo_spot(kind, r, flip), flip, passer["logo"])
	elif kind == "rival_truck" or flip:
		_draw_logo(-1 if flip else Feel.SIDE_RIVAL, _logo_spot(kind, r, flip), flip)
	passers_shown.append([kind, ground_r, wheel, flip])


## 지나가는 차가 그려지는 사각형 (캔버스. 없으면 빈 것). v11 U104 town 보조 트럭 이름표 자리도 이것
func passer_rect() -> Rect2:
	if passer.is_empty():
		return Rect2()
	var t := tex(passer["kind"])
	var size := _passer_size(passer["kind"])
	var road_px := _road_px()   # v11 U81 길과 같은 칸에서 내림 (따로 내리면 길에 대해 1칸씩 떨림)
	return Rect2(Vector2(floorf(passer["x"] + road_px) - floorf(road_px), pass_wheel_y() + 1.0 - size.y + (_lift_of(t) if t != null else 0.0)), size)


## v11 U78 차 밑 그림자: 바퀴 바닥 줄(wheel_bottom)부터 2줄, 차 폭의 88% (가운데), 반투명 검정
func _shadow(r: Rect2, wheel_bottom: float) -> void:
	var w := roundf(r.size.x * 0.88)
	_rect(Rect2(roundf(r.get_center().x - w / 2.0), roundf(wheel_bottom), w, 2.0), Color(0, 0, 0, Feel.SIDE_SHADOW_ALPHA))
	fx_shown.append(["shadow", r.get_center().x, wheel_bottom])


## v11 U78 바큇살: Feel.SIDE_WHEELS[kind] 바퀴마다 가운데를 지나는 1칸 줄 둘 (십자)이 angle만큼 돎. flip = 그림 좌우 뒤집음
func _draw_spokes(kind: String, r: Rect2, angle: float, flip: bool) -> void:
	for w: Array in Feel.SIDE_WHEELS.get(kind, []):
		var c := Vector2(r.end.x - w[0] if flip else r.position.x + w[0], r.position.y + w[1])
		for k in 2:
			var d := Vector2.from_angle(angle + k * PI / 2.0) * float(w[2])
			draw_line(c - d, c + d, Feel.COLOR_SIDE_SPOKE[kind], 1.0)
	fx_shown.append(["spokes", kind, angle])


# ---- 그리기 도우미: 미리보기면 log에 적음 ----

func _texture(t: Texture2D, r: Rect2, tint := Color.WHITE, flip := false) -> void:
	if flip:   # 왼쪽을 보게 (r 오른쪽 끝을 기준으로 가로 −1배)
		draw_set_transform(Vector2(r.end.x, r.position.y), 0.0, Vector2(-1, 1))
		draw_texture_rect(t, Rect2(Vector2.ZERO, r.size), false, tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(t, r, false, tint)
	if log != null:
		log.append(["tex", t, r, tint, flip])


func _rect(r: Rect2, c: Color) -> void:
	draw_rect(r, c)
	if log != null:
		log.append(["rect", r, c])


func _poly(p: PackedVector2Array, c: Color) -> void:
	draw_colored_polygon(p, c)
	if log != null:
		log.append(["poly", p, c])


func _circle(at: Vector2, radius: float, c: Color) -> void:
	draw_circle(at, radius, c)
	if log != null:
		log.append(["circle", at, radius, c])


## v11 U114 부품 하나가 방금 배달한 집 (트럭 옆에 가장 가까운 문, 없으면 트럭 앞) 에서 톡 튀어 트럭 지붕으로 (Feel.GEAR_POP_SECONDS)
func pop_part(part: String, grade: int) -> void:
	var at := door_x()
	var d := Vector2(at, truck_rect().position.y)
	var best := Feel.SIDE_TOSS_REACH
	for q: Vector2 in doors_shown:
		if absf(q.x - at) <= best:
			best = absf(q.x - at)
			d = q
	part_pops.append([part, grade, _t, d.x + floorf(view_travel() * _layer("row")[1]), d.y])


func _draw_part_pops(r: Rect2) -> void:
	var off := floorf(travel * _layer("row")[1])
	var px := Feel.GEAR_POP_PX
	part_pops = part_pops.filter(func(q): return _t - q[2] < Feel.GEAR_POP_SECONDS)
	for q: Array in part_pops:
		var u := clampf((_t - q[2]) / Feel.GEAR_POP_SECONDS, 0.0, 1.0)
		var a := Vector2(q[3] - off, q[4] - px)
		var b := Vector2(r.get_center().x, r.position.y)
		var p := a.lerp(b, u) - Vector2(0.0, Feel.GEAR_POP_ARC * 4.0 * u * (1.0 - u))
		var size := roundf(px * (1.0 if u < 0.8 else lerpf(1.0, 0.5, (u - 0.8) / 0.2)))
		var box := Rect2((p - Vector2.ONE * size / 2.0).round(), Vector2.ONE * size)
		PartIcon.paint(self, box, q[0], q[1])
		pops_shown.append([q[0], q[1], box])
