## 연출용 숫자 모음 (크기, 시간, 색, 속도).
## 게임 숫자(확률, 가격, 수익)는 여기 두지 않는다 → data/balance.json
## 여기 숫자는 바꿔도 돈 계산에는 영향이 없다.
extends RefCounted

# --- 트럭 옆모습 (튜닝숍 [랩핑] 미리 보기 Truck.draw_body. 트럭 자기 좌표) ---
const TRUCK_SIZE := Vector2(44, 22)
const WHEEL_RADIUS := 4.5

# --- 트럭 불꽃 (강화 성공 순간, 오버부스트 걸린 바퀴 동안. 트럭 자기 좌표) ---
const FLAME_LENGTH := 16.0        ## 짐칸 뒤로 뻗는 불꽃 길이
const FLAME_WIDTH := 7.0
const FLAME_FLICKER_MIN := 0.8    ## 깜빡일 때 길이 배수 (가장 짧을 때)
const FLAME_FLICKER_MAX := 1.1    ## 깜빡일 때 길이 배수 (가장 길 때. 보이는 곳 여유도 이걸로)
const FLAME_Y := 0.7              ## 불꽃 높이 (짐칸 위에서부터 짐칸 높이의 몇 배)
const FLAME_CORE_LENGTH := 0.55   ## 안쪽 밝은 불꽃 길이 (바깥 불꽃의 몇 배)
const FLAME_CORE_WIDTH := 0.5     ## 안쪽 밝은 불꽃 굵기 (바깥 불꽃의 몇 배)
const COLOR_FLAME := Color(1.0, 0.55, 0.15, 0.9)
const COLOR_FLAME_CORE := Color(1.0, 0.92, 0.45, 0.95)

# --- "+금액" 떠오르기 (작은 화면 기준. 전체 화면에서는 동네 글자 배수만큼 커짐) ---
const PAYOUT_RISE := 24.0        ## 위로 올라가는 거리 (픽셀)
const PAYOUT_DURATION := 1.2     ## 사라지기까지 초
const PAYOUT_FONT_SIZE := 13

# --- 글자 테두리 (그림 위에서도 글자가 읽히게) ---
const TEXT_OUTLINE_SIZE := 4
const COLOR_TEXT_OUTLINE := Color(0.05, 0.06, 0.08, 0.9)

# --- v10a: 창 틀 (UI_PLAN 4장·9.1). 그림은 작은 캔버스에 그려 정수배로 키움, 글자는 원래 해상도 ---
const SIDE_SMALL_CANVAS := Vector2i(480, 270)  ## v11 옆 화면 작은 창 캔버스 (1배 = 창 크기) = 옆 화면 그림 그대로 (사용자 확정 2026-11-19: 가로 480x270, 2배 960x540)
const BACK_SMALL_CANVAS := Vector2i(180, 270)   ## 옛 뒤 화면(DRIVE_VIEW "back")의 작은 세로 창 캔버스 (v10a~v10d 그대로)
## 작은 창 캔버스 (스위치 DRIVE_VIEW대로. 확인 스크립트가 창 크기로 씀). 켤 때 화면을 바꾸는 main.drive_view는 main.small_canvas()
const SMALL_CANVAS := SIDE_SMALL_CANVAS if DRIVE_VIEW == "side" else BACK_SMALL_CANVAS
const BIG_CANVAS := Vector2i(480, 270)     ## 큰 가로 화면 캔버스
const SMALL_SCALES := [1, 2]               ## [초안] 작은 창 크기 단계 (1배 180x270 / 2배 360x540)
const BIG_MIN_SCALE := 2                   ## 큰 화면 가장 작게 2배 (960x540)
const DRAG_START_PX := 6.0                 ## [초안] 작은 창: 누른 채 이만큼(화면 픽셀) 움직이면 옮기기
const SMALL_RESIZE_EDGE := 6                 ## [초안] v11 U112 작은 창 왼쪽·오른쪽 끝 이 칸(화면 픽셀) 안을 누르고 끌면 가로를 늘림 (옆 화면만, 마우스 = 좌우 화살표)
const TAP_MAX_SECONDS := 0.5               ## [초안] 작은 창: 안 움직이고 이 시간 안에 떼면 누르기 (큰 화면). 더 길면 아무 일 없음
const WINDOW_RECHECK_SECONDS := 2.0        ## 작은 창이 화면 밖으로 나갔나(해상도·모니터 바뀜) 몇 초마다 보나
const COLOR_LETTERBOX := Color(0, 0, 0)    ## 큰 화면 정수배로 남는 곳 (무늬 없음)
const SMALL_FPS := 30                      ## [초안] v10d 작은 창 초당 프레임 제한 (기획서 7장 10~30fps). 큰 화면은 제한 없음 (수직 동기 그대로)
const HIDDEN_FPS := 10                     ## [초안] v10d 창이 최소화됐을 때 초당 프레임 (가려짐은 Godot 4.6.3이 안 알려 줘서 최소화만)
const HEADLESS_USABLE := Vector2i(1920, 1040)   ## 화면 없는 확인에서 모니터 쓸 수 있는 영역으로 치는 크기 (headless는 0이라. 1080p - 작업표시줄)
const TRAY_ICON_SIZE := 32                    ## 알림 영역 아이콘 그림 크기 (픽셀. Windows가 알아서 줄여 그림)
const TRAY_MENU_DELAY := 0.3                  ## 아이콘 오른쪽 클릭 뒤 메뉴를 띄우기까지 초 (버튼을 뗀 뒤에 뜨게)
## 큰 화면 글자 배수 = 정수배 × 이 값 (캔버스 높이가 270으로 같아도 큰 화면은 정보가 많아 글자를 작게). 작은 창은 정수배 그대로
const BIG_TEXT_PER_SCALE := 0.55
## v11 U113 게임 글꼴 (한 곳): 조합 = art/fonts 파일 이름 차례 (앞 글꼴에 없는 글자는 다음 글꼴로). [] = 지금 글꼴 (Godot 기본, 한글은 Windows 글꼴).
## 칸 크기 (그 배수 크기에서 또렷): PixeloidSans 9px (한글 없음) · Galmuri11 12px · Galmuri9 10px · Mulmaru 12px · neodgm (Neo둥근모) 16px. 라이선스는 art/fonts/*_LICENSE.txt (전부 SIL OFL 1.1)
const FONT_DIR := "res://art/fonts/"
const FONT_SETS := [[], ["PixeloidSans.ttf", "Galmuri11.ttf"], ["PixeloidSans.ttf", "Galmuri9.ttf"], ["PixeloidSans.ttf", "Mulmaru.ttf"], ["PixeloidSans.ttf", "neodgm.ttf"],
		["Galmuri11.ttf"], ["Mulmaru.ttf"], ["neodgm.ttf"]]   ## [초안] 후보 (사용자가 진짜 창에서 디버그 F10으로 넘겨 보고 고름)
const FONT_SET := 0                 ## 쓰는 조합 (FONT_SETS 번호). 0 = 지금 글꼴 그대로. 사용자가 고르면 이 한 줄
const FONT_NAME_SECONDS := 1.5      ## [초안] 디버그 F10으로 바꾸면 조합 이름이 화면 위 가운데 뜨는 진짜 초

# --- v10a: 운전 화면 도형 (캔버스 좌표. 작은 창 180 폭·큰 화면 480 폭 둘 다, 높이 270) ---
## v10b U4 [초안]: 목표 그림(art/style/target_rural.png)을 180x270으로 줄여 잰 값에 맞춤. 지평선만 바꾸면 길·하늘·길가가 다 따라감
const HORIZON_Y := 100.0                   ## [초안] 지평선 (하늘 아래 끝. 목표 그림 길이 사라지는 곳 약 106, 하늘 띠 높이 100)
const ROAD_TOP_WIDTH := 14.0               ## [초안] 지평선에서 길 폭 (목표 그림 약 14)
const ROAD_BOTTOM_WIDTH := 214.0           ## [초안] 화면 아래 끝에서 길 폭 (목표 그림: 트럭 근처 길 폭으로 맞춤. 작은 창은 트럭 줄 아래로 흰 줄이 캔버스 밖, 사용자 답 2026-11-17)
const TRUCK_REAR_SIZE := Vector2(48, 40)   ## 트럭 뒷모습 짐칸 (폭, 높이). 그림 파일(truck.gd ART_PATH)이 있으면 그 크기 그대로
const TRUCK_REAR_BOTTOM := 227.0           ## [초안] 트럭 바퀴 바닥 (캔버스 y. 목표 그림 약 227: 트럭 아래로 길이 43칸, 배기 연기는 그 아래로)
const PAYOUT_ABOVE_TRUCK := 6.0            ## "+돈"이 트럭 위 몇 칸에서 떠오르나
const COLOR_SKY := Color(0.42, 0.62, 0.86)
const COLOR_TRUCK_LIGHT := Color(0.95, 0.20, 0.18)   ## 뒷모습 브레이크등
const DRIVE_HUD_POS := Vector2(6, 4)       ## 왼쪽 위 글자 줄 (캔버스 좌표)
const DRIVE_ICON_RIGHT_TOP := Vector2(-4, 4)   ## 아이콘 줄 오른쪽 위 (캔버스 오른쪽 끝에서). 큰 화면은 위 버튼 줄 아래로

# --- v10b: 가짜 3D 길 (road.gd → town.gd Picture). 거리 1 = 캔버스 아래 끝. 지평선·길 폭·트럭 자리는 위 v10a 줄 ---
## U14b: 땅은 진짜 시간이 아니라 구간 진행도로 흐름 (Road.leg_length × Trip.lap_stop_progress, 맵 "lap"). 1배 시골 약 0.88 거리/초 (U14까지 0.3)
const ROAD_FLOW_CAP := 3.0          ## 진짜 배수가 이걸 넘으면 화면 흐름은 여기서 고정 (UI_PLAN 3.4 [확정])
const ROAD_SEGMENT := 0.4           ## 길 줄무늬 띠 하나 길이 (거리)
const ROAD_NEAR_CLIP := 0.5         ## 길가 물체를 이보다 가까우면 지움 (1보다 작아서 그 전에 캔버스 아래로 나감)
## U14 길가 물건 크기: 원래 크기 × Road.item_scale(z) (트럭 깊이 = 100%, 길 폭과 같은 비율로 매 프레임 부드럽게, 단계 없음)
const ROAD_ART_TIERS := [25, 50]           ## U10: 거리별 그림 art/style/props/<이름>_25·_50.png. 그리는 배율이 이 % 이하면 그 그림 (바로 위 단계, 작은 것부터), 넘으면 원본
const ROADSIDE_MIN_PX := 2.0               ## U14: 그린 높이가 이 칸보다 작으면 안 그림 (지평선 근처에서 아주 작게 나타남)
## v10b U8 레일(가드레일·울타리·돌담): 길 가장자리를 따라 구간마다 그림 한 장을 원근 사다리꼴로 붙임 (Road.rail·rail_quad). 정수로 나눈 크기 규칙의 예외
const EDGE_SECTION := 6.0           ## [초안] 레일이 한 종류로 이어지는 거리 (1배 시골 약 7초). 그다음 다른 종류로 번갈아
const EDGE_FULL_Z := 2.0            ## [초안] 레일 그림이 원래 높이로 그려지는 거리 (목표 그림 가드레일 높이 약 20칸인 곳). 높이 = 그림 높이 × 이것 / z
const EDGE_DEPTH := 0.17            ## [초안] 레일 그림 높이만큼의 거리. 구간 하나 길이 = 그림 폭/높이 × 이것 (그림 비율 그대로, 늘어지거나 눌리지 않게)
const EDGE_SLICE_PX := 2.0          ## 구간 하나를 앞뒤 높이 차 이 칸마다 잘게 나눠 그림 (사다리꼴 두 세모의 꺾임을 0.5칸 아래로)
const GROUP_REACH := 1.0            ## U12: 묶음(맵 groups)에서 기준 물체보다 가장 뒤에 있는 물체 거리 차 이상 (기준이 지나가도 뒤 물체는 남게)
## v10c U12 (사용자: "집들이랑 에셋이 붕 떠 있고 따로 논다"): 닿는 그림자·발밑 풀 자리·길 어깨·밭 조각·지평선 나무 줄 [초안]
const COLOR_SHADOW := Color(0.08, 0.12, 0.04, 0.42)        ## 길가 물건 밑 닿는 그림자 (납작한 타원)
const SHADOW_WIDTH := 0.85                                  ## 그림자 폭 = 물건 그림 폭 × 이것
const SHADOW_FLAT := 0.22                                   ## 그림자 높이 = 폭 × 이것
const COLOR_FOOT := Color(0.30, 0.44, 0.15)                 ## 물건 발밑 짙은 풀 자리 (그림자보다 조금 넓게, 그림자 아래)
const FOOT_WIDTH := 1.25                                    ## 발밑 풀 자리 폭 = 물건 폭 × 이것 (높이는 같은 납작함)
const COLOR_TRUCK_SHADOW := Color(0.10, 0.07, 0.12, 0.45)   ## 트럭 밑 그림자 (길 위)
const TRUCK_SHADOW_WIDTH := 1.1                             ## 트럭 그림자 폭 = 트럭 그림 보이는 폭 × 이것
const TRUCK_SHADOW_FLAT := 0.16
const TREE_LINE_STEP := 6.0                                 ## 지평선 나무 줄: 나무 사이 칸 (작은 _25 나무가 겹치게. 초록 나무만 — 벚꽃을 섞으면 분홍 줄무늬 울타리처럼 보임)
const TREE_LINE_JITTER := 2                                 ## 나무 자리를 0 ~ 이 칸 들쭉날쭉 (줄 맞춘 울타리처럼 안 보이게)
const COLOR_TREE_LINE_TINT := Color(0.78, 0.88, 0.84)       ## 먼 나무를 조금 흐리고 푸르게 (곱함)
const TREE_LINE_DROP := 3.0                                 ## 나무 바닥 = 지평선 + 0 ~ 이 칸 (들쭉날쭉)
const TREE_LINE_BAND := 3.0                                 ## 나무 줄 밑 짙은 띠 높이 (지평선부터. 하늘 띠와 땅 이음매를 가림)
const TREE_LINE_ROAD_GAP := 3.0                             ## 지평선 길 끝 양옆으로 이만큼은 나무를 안 세움 (길이 숲으로 들어가는 자리)
const COLOR_TREE_LINE := Color(0.20, 0.36, 0.20)            ## 나무 줄 밑 띠 (나무 그림이 없으면 이 띠만)
const ROAD_RUMBLE := 1.07           ## [초안] 길 가장자리 띠(시골은 흰 줄) 바깥 끝 (길 반폭의 몇 배. 목표 그림 흰 줄 약 6칸)
const ROAD_DASH_WIDTH := 8.0        ## [초안] 가운데 점선 폭 (캔버스 아래 끝에서. 멀수록 가늘게. 목표 그림 약 9)
## 길 커브 (UI_PLAN 3.3 [확정] 완만하게, 가끔. 직선이 대부분). Road.curve·curve_dx. 트럭 줄(TRUCK_REAR_BOTTOM)과 그 아래는 안 밀림
const ROAD_CURVE_PX := 36.0         ## [초안] 커브 세기: 가장 세게 굽을 때 지평선 쪽 길이 옆으로 밀리는 칸 (0 = 커브 없음)
const ROAD_CURVE_EVERY := 45.0      ## [초안] 커브 빈도: 이 거리마다 한 번 굽음 (1배 시골 약 51초, 3배 약 17초. U14b 땅이 빨라져 15 → 45)
const ROAD_CURVE_LENGTH := 12.0     ## [초안] 커브 하나가 이어지는 거리 (ROAD_CURVE_EVERY보다 작게. 나머지는 직선. 1배 시골 약 14초, U14b 4 → 12)
const SKY_CURVE_SHIFT := 20.0       ## [초안] 하늘·먼 산 띠 밀림 = 지금 커브 세기(−1~1) × 이것, 굽는 쪽 반대로 (쌓이지 않음)
const SKY_SHIFT_MAX := 20.0         ## 하늘 띠 밀림 최대 (UI_PLAN 3.3: 띠 520 = 큰 화면 480 + 양옆 20)
const ROAD_GUARDRAIL := 1.25        ## 고속도로 가드레일 자리 (길 반폭의 몇 배)
const ROAD_GUARDRAIL_HEIGHT := 6.0  ## 가드레일 높이 (캔버스 아래 끝에서)
const COLOR_ROAD_DARK := Color(0.45, 0.48, 0.53)   ## 줄무늬 어두운 띠 (밝은 띠는 COLOR_ROAD)
const COLOR_RUMBLE := [Color(0.80, 0.24, 0.22), Color(0.92, 0.92, 0.90)]   ## 가장자리 띠 (짝수 띠, 홀수 띠)
const COLOR_GUARDRAIL := Color(0.78, 0.80, 0.82)
const COLOR_SIGN := Color(0.16, 0.50, 0.30)        ## 고속도로 표지판
const COLOR_WAREHOUSE := Color(0.58, 0.56, 0.52)   ## 나들목 창고
const COLOR_TRUNK := Color(0.36, 0.24, 0.16)
## 길가 물체 크기 (트럭 깊이에서 = 100%. UI_PLAN 8.1 초안)
## 그림 파일(맵 "art")이 있으면 그림 크기를 쓰고 이건 도형일 때만. 가드레일·울타리·돌담·꽃덤불은 그림 크기와 같게
const ROAD_ITEM_SIZE := { "tree": Vector2(40, 64), "house": Vector2(64, 64), "sign": Vector2(32, 48), "warehouse": Vector2(64, 64), "rest": Vector2(64, 40),
	"guardrail": Vector2(42, 20), "fence": Vector2(34, 20), "wall": Vector2(45, 19), "bush": Vector2(30, 22) }
## 맵 3개 (Trip.route_id, UI_PLAN 3.7). 하늘·먼 곳·땅·길가만 다르고 길·트럭은 같음.
## far_shape "peaks" = 산 세모 / "blocks" = 먼 지붕 줄, far = [색, 높이, 캔버스 180칸에 몇 개].
## sides = 길가 묶음 [종류, 옆 자리 (길 반폭의 몇 배, − 왼쪽), 간격 (거리), 처음 자리]. house·tree 색은 번호대로 돌아가며.
## stop = 트럭이 서는 곳 그림 (고속도로는 길가 집에 안 서고 나들목 창고에만: UI_PLAN 3.7 [확정]).
## v10b U4 (시골만): road = 길 [밝은 띠, 어두운 띠], rumble = 가장자리 띠 색 (없으면 COLOR_ROAD·COLOR_RUMBLE),
## sky_art = 하늘·먼 산 띠 그림, art = 길가 종류 → 그림 경로들 (번호대로 돌아가며. 파일이 없으면 그 종류만 도형)
## v10c U2: 주택가·고속도로도 하늘 띠만 그림 (sky_city / sky_highway, 520x100. 없으면 도형). 길가는 아직 도형
const ROAD_MAPS := {
	"town": {   # 시골: 목표 그림 (왼쪽 큰 나무·벚꽃, 오른쪽 주황 지붕 집·돌담, 길 따라 가드레일·나무 울타리, 꽃덤불)
		"sky": Color(0.50, 0.72, 0.92), "far_shape": "peaks", "far": [Color(0.36, 0.56, 0.44), 26.0, 3],
		## U14b [초안] lap = 1배로 한 바퀴 달리는 동안 흐르는 땅 길이 (구간 길이 = lap ÷ (서는 곳 + 1), Road.leg_length). 시골 105 = 서는 곳 20곳이면 구간 5
		## (지평선까지 13.9라 다음·다다음 집이 미리 보임). 주택가·고속도로는 1배 땅 빠르기가 시골과 같게 (한 바퀴 달리는 초가 0.4배·5배)
		## v11 U92 C46 한 바퀴 3배 (길·서는 곳 × 3): 시골 105 → 315, 주택가·도시 42 → 126 (구간 길이·땅 빠르기는 그대로, 한 바퀴에 시골 세 마을이 다 지나감). 장거리는 그대로
		"lap": 315.0,
		"grass": [Color(0.47, 0.60, 0.25), Color(0.42, 0.555, 0.215)], "guardrail": false, "stop": "house",   # U14: 줄무늬 차이를 견본 영상 오른쪽만큼 (약 0.05)
		"road": [Color(0.44, 0.38, 0.45), Color(0.41, 0.35, 0.42)], "rumble": [Color(0.95, 0.93, 0.88), Color(0.95, 0.93, 0.88)],
		"house": [Color(0.90, 0.82, 0.66), Color(0.86, 0.64, 0.52)], "roof": Color(0.80, 0.38, 0.22),
		"tree": [Color(0.24, 0.50, 0.26), Color(0.96, 0.74, 0.82)], "wall": Color(0.48, 0.46, 0.44), "bush": Color(0.36, 0.58, 0.28),
		## U8: 레일(edges)이 있는 맵은 길가 물체의 안쪽 끝이 옆 자리 = 레일 바깥.
		## 같은 쪽 물체끼리·레일과 화면에서 안 겹치게 (check_v10b ㉒): 한쪽에 한 줄, 간격 6 (12마다 둘). 오른쪽 길 가까이는 서는 집 자리
		## U12: 다섯째 칸 = 묶음 (groups). 집은 혼자 안 세움
		"sides": [["tree", -1.8, 12.0, 0.0, "grove"], ["house", -1.8, 12.0, 6.0, "home"], ["tree", 1.8, 12.0, 3.0, "grove"], ["bush", 1.8, 12.0, 9.0]],
		## U12 묶음 [종류, 거리 차 (+ = 뒤), 바깥쪽 옆 자리 차, 번호 차]: 집 + 뒤에 나무 둘(지붕 위로 보임) + 앞에 덤불 / 나무 + 앞에 덤불.
		## 바깥으로 많이 뻗으면 커브 때 먼 묶음이 가까운 나무 밑으로 들어가 겹침 (check_v10b ㉒) → 집 폭 안쪽으로, 길 쪽(안쪽)으로도 안 뻗음 (먼 묶음이 그쪽에 보임)
		## 뒤 물체가 먼저 그려져서 겹침 = 깊이. 서는 집도 home
		"groups": { "home": [["tree", 0.3, 0.45, 0], ["tree", 0.5, 0.1, 1], ["bush", -0.3, 0.3, 0]], "grove": [["bush", -0.3, 0.2, 0]] },
		## U12 길 어깨 [안쪽, 바깥쪽 (길 반폭의 몇 배), 띠 색 [짝수, 홀수]]: 흰 줄 → 흙 → 짙은 풀 (레일 1.12는 흙 위)
		"shoulder": [[ROAD_RUMBLE, 1.24, [Color(0.62, 0.50, 0.32), Color(0.60, 0.48, 0.31)]], [1.24, 1.5, [Color(0.36, 0.50, 0.19), Color(0.35, 0.49, 0.18)]]],
		## U12 밭 조각 [안쪽, 바깥쪽 옆 자리, 처음 자리, 길이, 간격, 색]: 길과 같은 원근으로 흘러감 (물건 뒤 땅)
		## 색은 [짝수 띠, 홀수 띠] → 밭고랑처럼 줄짐
		"fields": [[-2.4, -12.0, 1.0, 3.4, 12.0, [Color(0.80, 0.72, 0.32), Color(0.74, 0.66, 0.28)]], [2.3, 12.0, 6.5, 2.6, 12.0, [Color(0.37, 0.51, 0.20), Color(0.34, 0.48, 0.18)]],
			[-2.2, -8.0, 7.6, 1.8, 12.0, [Color(0.53, 0.65, 0.27), Color(0.50, 0.62, 0.25)]], [2.5, 10.0, 10.5, 1.4, 12.0, [Color(0.76, 0.70, 0.36), Color(0.70, 0.64, 0.32)]]],
		"tree_line": true,   ## U12 지평선 바로 아래 먼 나무 줄 (tree 그림의 _25)
		## 레일 줄 [바닥 줄 자리 (길 반폭의 몇 배), 구간마다 번갈아 쓰는 종류] (목표 그림: 왼쪽 가드레일 → 울타리, 오른쪽 울타리 → 돌담)
		"edges": [[-1.12, ["guardrail", "fence"]], [1.12, ["fence", "wall"]]],
		"sky_art": "res://art/style/sky_rural.png",
		"art": { "tree": ["res://art/style/tree_green.png", "res://art/style/tree_cherry.png"], "house": ["res://art/style/house_orange.png"],
			"guardrail": ["res://art/style/guardrail.png"], "fence": ["res://art/style/fence_wood.png"],
			"wall": ["res://art/style/wall_stone.png"], "bush": ["res://art/style/bush_flower.png"] },
	},
	"city": {   # 주택가: 집이 촘촘
		"sky": Color(0.62, 0.74, 0.88), "far_shape": "blocks", "far": [Color(0.52, 0.56, 0.64), 14.0, 9], "lap": 126.0,   # v11 U92 × 3
		"grass": [Color(0.62, 0.62, 0.60), Color(0.57, 0.57, 0.55)], "guardrail": false, "stop": "house",
		"house": [Color(0.92, 0.86, 0.72), Color(0.70, 0.80, 0.88), Color(0.88, 0.70, 0.62), Color(0.80, 0.84, 0.70)],
		"roof": Color(0.40, 0.30, 0.34), "tree": [Color(0.26, 0.48, 0.28)],
		"sides": [["house", -1.7, 1.2, 0.0], ["house", 1.7, 1.2, 0.6], ["house", 3.4, 1.6, 0.3], ["tree", -3.2, 3.0, 1.5]],
		"sky_art": "res://art/style/sky_city.png",
	},
	"long": {   # 고속도로: 가드레일·표지판·먼 산, 집 없음 (창고는 설 때만)
		"sky": Color(0.56, 0.70, 0.90), "far_shape": "peaks", "far": [Color(0.40, 0.48, 0.62), 40.0, 2], "lap": 525.0,
		"grass": [Color(0.42, 0.56, 0.32), Color(0.38, 0.51, 0.29)], "guardrail": true, "stop": "warehouse",
		"house": [Color(0.86, 0.80, 0.70)], "roof": Color(0.40, 0.30, 0.34), "tree": [Color(0.26, 0.48, 0.28)],   # 길가 집은 없음. 앞 바퀴에 선 집이 지나가는 동안만
		"sides": [["sign", 1.6, 12.0, 3.0], ["sign", -1.6, 17.0, 9.0]],
		"sky_art": "res://art/style/sky_highway.png",
	},
}

# --- v10b U2: 배수 글자·속도 단계·배달 모습·돌발 (UI_PLAN 3.4·3.5·3.7). 기준은 [초안] ---
const SPEED_STAGE_AT := [2.0, 5.0, 12.0]       ## 속도 단계 1·2·3이 시작되는 진짜 배수 (그 아래 = 0 칠 단계: 배기 연기만)
const DELIVERY_STAGE_AT := [0.70, 0.40, 0.15]  ## 남는 정차 몫(Trip.unload_left)이 이 아래면 배달 모습 1·2·3 (서서 내림 → 잠깐 서서 던짐 → 속도만 줄이고 던짐 → 안 서고 날림)
const STOP_FLOW := [0.0, 0.0, 0.35, 1.0]       ## 집·창고 앞에서 효과(바람선·연기) 흐름 배수, 배달 모습 0~3별. U14b: 땅은 설 때 늘 멈춤 (진행도가 안 늘어서). v11 옆 화면은 땅에 안 씀 (U10: SIDE_SPRAY_MULT 배수 규칙. 3단계면 상자 둘)
const MULT_SPARKLE_HZ := 4.0                   ## 오버부스트 바퀴 배수 글자 반짝임 (초당 번)
const FX_CYCLE := 0.5                          ## 바람선·속도선이 한 번 지나가는 초 (1배 흐름. 빠를수록 짧게)
const WIND_LINES := 3                          ## 단계 1+: 양옆 바람선 (한쪽 개수)
const WIND_LINE_LENGTH := 12.0
const SPEED_LINES := 5                         ## 단계 2+: 화면 가장자리 속도선 (한쪽 개수)
const AFTERIMAGES := 2                         ## 단계 2+: 트럭 잔상 개수
const AFTERIMAGE_GAP := 4.0                    ## 잔상끼리 아래로 띄우는 칸
const AFTERIMAGE_ALPHA := 0.4
const LIGHT_STREAK_WIDTH := 3.0                ## 단계 3: 브레이크등에서 화면 아래로 뻗는 빛줄기 굵기
const EXHAUST_PUFFS := 3                       ## 배기 연기 덩이 (움직이는 동안 늘)
const EXHAUST_SECONDS := 0.9                   ## 연기 덩이 하나가 사라지기까지
## 서는 곳(집·창고·휴게소)이 놓이는 거리 = Road.truck_z() (U14: 트럭 바로 옆, 트럭 바닥 높이)
const STOP_SIDE := ROAD_RUMBLE                 ## U6: 서는 곳 안쪽(왼쪽) 끝 자리 = 흰 줄 바로 바깥, 오른쪽으로 뻗음 (주택가 도형 집은 작은 창 안, 시골 그림 집은 원래 크기라 오른쪽이 잘림)
const STOP_DOOR := 0.4                         ## [초안] U6: 기사가 가는 문 앞 = 서는 곳 그림 왼쪽 끝에서 폭의 이만큼 (집 그림 문 자리)
const WALK_SECONDS := 1.6                      ## 배달 모습 0: 기사가 문 앞까지 갔다 오는 한 번
const THROW_SECONDS := 0.7                     ## 배달 모습 1·2: 상자 던지기 한 번
const THROW_ARC := 16.0                        ## 던진 상자가 뜨는 높이
const FLY_SECONDS := 0.45                      ## 배달 모습 3: 양쪽으로 날아가는 상자 한 번
const DRIVER_SIZE := Vector2(5, 9)             ## 기사 (캔버스 칸)
const PARCEL_SIZE := Vector2(5, 4)             ## 상자
const SPARE_TIRE_RADIUS := 4.0                 ## 펑크: 갓길에 세워 둔 타이어
const INCIDENT_TRUCK_SHIFT := 24.0             ## 돌발: 트럭이 갓길·휴게소 쪽(오른쪽)으로 비키는 칸
const BUBBLE_FONT_SIZE := 11                   ## 휴게소 말풍선 "잠깐 쉬어갈게요" (원래 해상도 층)
const BUBBLE_PAD := 4                          ## 말풍선 안쪽 여백
const BUBBLE_ABOVE_TRUCK := 4.0                ## 말풍선이 트럭 위 몇 칸에
const HOLD_BAR_HEIGHT := 6.0                   ## v11 U8 말풍선 아래 진행 막대 굵기 (짐 싣기·돌발, 원래 해상도 층 × 글자 배수). U109 3 → 6 (rec109: 3이면 거의 안 보임) [초안]
const COLOR_HOLD_BAR := Color(0.36, 0.82, 0.42)
const COLOR_HOLD_BAR_BG := Color(0.10, 0.12, 0.16, 0.85)   ## v11 U109 막대 빈 칸 (전엔 말풍선 바탕 흰색이라 빈 칸이 말풍선에 묻힘) [초안]
const COLOR_DRIVER := Color(0.20, 0.36, 0.70)
const COLOR_PARCEL := Color(0.78, 0.58, 0.34)
const COLOR_WIND := Color(1, 1, 1, 0.7)
const COLOR_SPEED_LINE := Color(1, 1, 1, 0.55)
const COLOR_AFTERIMAGE := Color(1, 1, 1)       ## 잔상 (알파는 AFTERIMAGE_ALPHA)
const COLOR_LIGHT_STREAK := Color(1.0, 0.35, 0.30, 0.75)
const COLOR_REST_STOP := Color(0.86, 0.80, 0.60)   ## 휴게소 건물
const COLOR_BUBBLE_BG := Color(1, 1, 1, 0.92)
const COLOR_BUBBLE_TEXT := Color(0.10, 0.10, 0.12)

# --- v10a: 마을 화면 (캔버스 480x270 좌표) ---
## 건물 자리 = 누르는 자리: 정비소·튜닝숍·랩핑샵·물류센터 + 창업 뒤 사무실 (UI_PLAN 5.4). 마우스 올리면 빛남 + 이름표
## v10c U3 [초안]: 크기 = 지금 건물 그림(104x104)에서 투명 여백을 뺀 네모. 5채(폭 합 500)가 480에 안 들어가서 앞줄·뒷줄 지그재그
##   (뒷줄 튜닝숍·물류센터 바닥 122, 앞줄 정비소·랩핑샵·사무실 바닥 214). 옆 건물과 가로로 몇 칸 겹치는 대신 위아래로 떨어져 있음.
##   v10c U7: 배경 그림(village_bg.png) 풀밭 VILLAGE_GRASS 안에 바닥, 앞줄 간판까지 풀밭 안 (그 아래 인도·길은 비움) → 앞줄 바닥 220 → 214
##   그림은 투명 여백을 뺀 네모의 바닥 가운데를 이 자리 바닥 가운데에 (그림을 바꿔도 누르는 자리는 그 그림 네모). 그림이 없으면 이 네모 도형
const VILLAGE_SPOTS := {
	"car_center": Rect2(5, 133, 95, 81), "tuning": Rect2(95, 51, 100, 71), "wrap": Rect2(188, 137, 99, 77),
	"depot": Rect2(279, 44, 103, 78), "office": Rect2(372, 129, 103, 85),
}
const VILLAGE_GRASS := Vector2(96, 225)        ## [초안] U7 마을 배경 그림의 풀밭 위·아래 끝 (y. 그 위 산·하늘, 아래 226 연석·인도·길)
const SIGN_PAD := Vector2(3, 1)                ## U7 마을 간판 글자 바탕 안 여백 (좌우, 위아래. 캔버스 칸 × 글자 배수)
const COLOR_SIGN_BG := Color(0.05, 0.06, 0.08, 0.6)   ## U7 간판 글자 바탕 (배경 그림 풀밭 위에서도 읽히게)
const VILLAGE_ROAD := Rect2(0, 234, 480, 22)   ## 앞줄 간판 아래
const COLOR_WRAP_SHOP := Color(0.85, 0.42, 0.30)
## 처음 말풍선 "건물을 눌러보세요": 이 건물 그림 위쪽 가운데를 꼬리로 가리킴 (말풍선은 꼬리 길이만큼 위, 이름표 자리보다 위)
const HINT_BUILDING := "car_center"
const HINT_TAIL_LEN := 14.0
const HINT_TAIL_HALF := 5.0

# --- v10c: 가게 틀 (shop.gd. 왼쪽 240 = 배경 + NPC + 대화창, 오른쪽 240 = 메뉴 판). 캔버스 좌표 [초안] ---
const SHOP_PAD := 4.0                            ## 메뉴 판·대화창과 캔버스 가장자리 사이
const SHOP_DIALOG_H := 66.0                      ## 대화창 높이 (글이 길면 위로 커짐)
const SHOP_DIALOG_PAD := 0.6                     ## 대화창 안 여백 = 차고 여백의 몇 배
const COLOR_SHOP_DIALOG_BG := Color(0.08, 0.09, 0.12, 0.88)
const SHOP_OPEN_SECONDS := 0.25                 ## U9: 잡담을 넘기면 메뉴 판이 튀어나오고 그림·대화창이 왼쪽 절반으로 미끄러지는 시간 (진짜 초)
const SHOP_OPEN_SCALE := 0.9                     ## U9: 메뉴 판이 이 크기에서 1로 커지며 나타남 (판 가운데 기준)
const SHOP_BG_DARKEN := 0.55                     ## 그림이 없을 때 배경 = 건물 색을 이만큼 어둡게
const SHOP_NPC_SIZE := Vector2(140, 160)         ## 그림이 없을 때 NPC 네모 (바닥 가운데)
const SHOP_NPC_FACE := Rect2(50, 16, 40, 40)     ## 그림이 없을 때 얼굴 자리 (NPC 네모 안)
const SHOP_COUNTER := Rect2(0, 220, 240, 50)     ## 그림이 없을 때 카운터
const COLOR_SHOP_NPC := Color(0.20, 0.20, 0.24)
const COLOR_SHOP_COUNTER := Color(0.36, 0.26, 0.18)
const COLOR_SHOP_BOARD_BACK := Color(0.06, 0.07, 0.09)   ## 메뉴 판 뒤 캔버스 바탕
const SHOP_GUEST_X := 176.0                        ## 이벤트 NPC (명장·마술사) 그림 왼쪽 x: 가게 NPC 오른쪽 뒤 (v11 U9: 그림이 없으면 안 그림, 도형 지움)
# U10: NPC 놓는 자리·얼굴·반응 움직임 (UI_PLAN 6장)
const SHOP_NPC_FOOT_Y := 226.0                     ## NPC 그림의 몸 아래 끝(투명하지 않은 맨 아래 줄) = 카운터 윗선(SHOP_COUNTER 220) + 6칸
const SHOP_LAUGH_EVERY := 4                        ## 말풍선 기본 얼굴 3개 → 웃는 얼굴 1개 (이 번째마다 웃음)
const NPC_BREATH_SECONDS := 2.0                    ## [초안] 숨쉬기 한 번 (반은 제자리, 반은 NPC_BREATH_PX 위)
const NPC_BREATH_PX := 1.0
const NPC_BOUNCE_PX := 3.0                         ## [초안] 강화 성공·구매: 통 튀어 오르는 높이 (칸)
const NPC_BOUNCE_SECONDS := 0.3
const NPC_SHAKE_PX := 2.0                          ## [초안] 강화 실패: 좌우로 흔들리는 폭 (칸, 점점 줄어듦)
const NPC_SHAKE_SECONDS := 0.4
const NPC_SHAKE_TIMES := 3.0                       ## 흔들리는 동안 좌우 왕복 수
const BUILDING_ART_LIT := 1.3                      ## 마을 건물 그림에 마우스를 올리면 색을 이만큼 곱함 (밝게)

# --- 글자 크기 (작은 화면 기준) ---
const HUD_FONT_SIZE := 13        ## 구석 "+N"·돈
const LABEL_FONT_SIZE := 10      ## "물류센터"
const DEBUG_FONT_SIZE := 11      ## 디버그 줄 (전체 화면에서만, 높이 900 기준)

# --- 색 (임시 그림) ---
const COLOR_BG := Color(0.13, 0.15, 0.19)          ## 숫자 파일이 틀렸을 때 배경
const COLOR_TOWN_GROUND := Color(0.16, 0.20, 0.18) ## 땅 (운전·마을 화면)
const COLOR_ROAD := Color(0.50, 0.53, 0.58)
const COLOR_ROAD_EDGE := Color(0.22, 0.24, 0.27)   ## 길 테두리, 건물 문
const COLOR_DEPOT := Color(0.30, 0.45, 0.70)
const COLOR_TRUCK_BOX := Color(0.92, 0.92, 0.90)
const COLOR_TRUCK_CAB := Color(0.95, 0.75, 0.20)
const COLOR_WHEEL := Color(0.10, 0.10, 0.10)
const COLOR_TEXT := Color(0.95, 0.95, 0.95)
const COLOR_STAR := Color(1.0, 0.85, 0.30)
const COLOR_PAYOUT := Color(0.55, 0.95, 0.55)
const COLOR_DIM := Color(0.65, 0.68, 0.72)
const COLOR_DEBUG := Color(0.60, 0.80, 1.00)
const COLOR_ERROR := Color(1.0, 0.45, 0.45)

# --- 퍼짐 연기 (캔버스 좌표, 트럭 짐칸 위에서) ---
const SMOKE_LIFE := 1.6          ## 한 덩이가 사라지기까지 (초)
const SMOKE_RISE := 34.0         ## 사라질 때까지 올라가는 거리 (픽셀)
const SMOKE_SIZE := Vector2(5.0, 12.0)  ## 처음 반지름 → 마지막 반지름
const COLOR_SMOKE := Color(0.40, 0.40, 0.43, 0.85)  ## 작은 화면에서도 보이게 진하게

# --- 차고 (v0 패널 크기. 전체 화면에서는 GARAGE_SCALE × 화면 배수로 키움) ---
const PANEL_WIDTH := 360.0
const PANEL_PADDING := 14.0
const PANEL_GAP := 8.0           ## 차고 줄 사이 간격
const PANEL_GAP_SMALL := 6.0     ## 칸 안 줄 사이·[엔진 강화] [세팅] 칸 버튼 사이·부품 버튼 사이 간격
const PANEL_BORDER := 2
const PANEL_BORDER_DANGER := 4   ## 퍼질 수 있을 때 테두리 두께
const PANEL_RADIUS := 8
const PANEL_TITLE_SIZE := 20
const PANEL_TEXT_SIZE := 14
const PANEL_DANGER_SIZE := 22    ## "퍼질 확률 N%" 크게
const PANEL_SMALL_SIZE := 11     ## 맨 아래 통계
const PANEL_BUTTON_SIZE := 18
const COLOR_PANEL_BG := Color(0.10, 0.11, 0.14, 0.97)
const COLOR_PANEL_BORDER := Color(0.40, 0.44, 0.52)
const COLOR_DANGER := Color(1.0, 0.30, 0.25)
const COLOR_SUCCESS := Color(0.45, 0.95, 0.55)
const COLOR_FAIL := Color(0.62, 0.62, 0.62)

# --- 강화 연출 (시제품의 핵심. 숫자만 바꿔서 손맛 조절) ---
# 모든 연출은 진짜 시간 기준 (F2 배속을 켜도 같은 빠르기)
# 픽셀 숫자는 v0 패널 크기 기준. 전체 화면에서는 차고 배수(GARAGE_SCALE × 화면 배수)를 곱한다.
# 엔진 떨림은 트럭 자기 좌표라 트럭이 커지면 같이 커진다.
## (v11 U50: 강화 뜸은 계기판 조이기 + 긴장 = GAUGE_TIGHTEN + GAUGE_TENSION. 예전 SUSPENSE_SAFE 0.4·DANGER 1.0은 지움)
const ENGINE_SHAKE_PX := 2.5          ## 퍼짐 구간 뜸 동안 트럭(엔진) 떨림 세기 (픽셀)
const ENGINE_SHAKE_GROW := 2.0        ## 떨림이 뜸 끝으로 갈수록 몇 배까지 세지나

const FLASH_DURATION := 0.35          ## 성공 번쩍임이 사라지는 시간
const FLASH_ALPHA := 0.75             ## 번쩍임 처음 밝기 (0~1)
const STAR_POP_SCALE := 1.7           ## 성공 시 "+N" 숫자가 커지는 배수
## v11 U12 정비소 [강화] 엔진 힘 막대 (+0~+최고 단계 칸, 판 배수만큼 커짐)
const ENGINE_BAR_HEIGHT := 8.0        ## 칸 높이
const ENGINE_BAR_TICK_OVER := 2.0     ## 굵은 눈금이 칸 위아래로 더 나온 만큼
const ENGINE_BAR_BLINK := 0.8         ## 다음 칸 깜빡임 한 번 (초, 반은 켜짐)
const COLOR_ENGINE_BAR_FILL := Color(1.0, 0.85, 0.30)    ## 지금 단계까지 (COLOR_STAR와 같은 금색)
const COLOR_ENGINE_BAR_NEXT := Color(1.0, 0.95, 0.70)    ## 다음 칸 (깜빡일 때 켜진 쪽)
const COLOR_ENGINE_BAR_EMPTY := Color(0.25, 0.27, 0.30)  ## 아직
const COLOR_ENGINE_BAR_TICK := Color(0.92, 0.94, 0.96)   ## 힘이 크게 뛰는 구간 시작 (power_gain이 바뀌는 칸 앞)
const STAR_POP_DURATION := 0.45       ## 커졌다 돌아오는 시간
const POP_PIVOT_LEFT := Vector2(0.0, 0.5)  ## 차고 글자가 커질 때 기준점: 왼쪽 끝 (패널 밖으로 안 삐져나감)
const BOOST_DURATION := 0.9           ## 성공 시 트럭 뒤 불꽃이 나오는 시간

const FAIL_SHAKE_PX := 6.0            ## 실패 시 차고 흔들림
const FAIL_SHAKE_DURATION := 0.3

const DESTROY_SHAKE_PX := 12.0        ## 퍼짐 시 화면 흔들림
const DESTROY_SHAKE_DURATION := 0.7
const DESTROY_SMOKE_BURST := 14       ## 퍼짐 순간 한 번에 나오는 연기 덩이 수
const DESTROY_TEXT_SIZE := 30         ## 빨간 "엔진 퍼짐!" 글자 크기

# --- 복귀 팝업 (큰 화면 가운데) ---
const POPUP_WIDTH := 380.0
const POPUP_MAIN_SIZE := 18      ## "자리 비운 N시간 동안 +금액"
const POPUP_NOTE_SIZE := 12      ## 아래 설명 한 줄

# --- 치트 (디버그 실행일 때만) ---
const CHEAT_TIME_SCALE := 60.0   ## F2: 시간 몇 배속
const CHEAT_LOAD_STEP := 0.25     ## v11 U88 디버그 F8·F9: 새 바퀴 싣기를 이 초씩 넘김 (Trip.phase가 "load"가 아닐 때까지)
const CHEAT_LOAD_STEPS := 2000    ##   최대 횟수 (= 500초)

# --- 큰 화면 건물 화면·설정·대화 창 크기 ---
const FULL_REF_SIZE := Vector2(1600, 900)  ## 글자·간격은 캔버스가 이 크기일 때 기준. 크면 비례해서 키움 (높이·폭 중 덜 큰 쪽)
const FULL_UI_SCALE_MIN := 0.75
const FULL_UI_SCALE_MAX := 2.0
const FULL_MARGIN := 28.0         ## 창 가장자리·동네·차고 사이 간격 (높이 900 기준)
const GARAGE_SCALE := 1.5         ## 전체 화면 차고 = v0 패널의 몇 배 (높이 900 기준)
const SETTINGS_WIDTH := 300.0     ## [설정] 화면 폭 (v0 패널 크기 기준, 차고와 같은 배수로 키움)
# --- v11 U64 배경음 + 자동차 라디오 (다듬기 13·더함·더함 2). 라디오 그림 = A6 art/style/radio, 조각 자리는 radio_layout.json을 옮겨 적음 (check_bgm 대조) ---
const BGM_DIR := "res://art/style/bgm/"
const SFX_DIR := "res://art/style/sfx/"       ## radio_static (방송·곡을 손으로 바꿀 때 치직), radio_click (누름 단추·켜짐 딸깍). 크기 = 배경음 크기 × SFX_GAIN
const SFX_GAIN := { "radio_static": 0.06, "radio_click": 0.3, "enhance_up": 0.5, "enhance_tier": 0.6, "setting_gradeup": 0.6, "bundle": 0.35 }   ## v11 U67 enhance_up·enhance_tier = 강화 성공·구간 처음 넘음 [초안] (그림 담당이 소리 파일을 넣으면 남. 없으면 조용함)   ## U64b 효과음 크기 = 배경음 크기 × 이것 (치직 0.06 ≈ −24dB "들릴까 말까", 딸깍 0.3 ≈ −10dB. 사용자: 치직이 커서 놀람)
## 방송 = 맵 id (Company.truck_view_map) → 곡 목록 (차례대로, 끝나면 처음). 사용자가 빼라는 곡은 여기서만 뺌
const BGM_MAPS := { "rural": ["rural_1", "rural_2", "rural_3"], "suburb": ["suburb_1", "suburb_2", "suburb_3", "suburb_4", "suburb_5"],
	"downtown": ["downtown_1", "downtown_2", "downtown_3", "downtown_4"] }
const RADIO_STATIONS := ["auto", "rural", "suburb", "downtown"]   ## 누름 단추 1~4 (5번 = 다음 곡). "auto" = 보는 맵 방송. 이름 = RADIO_STATION_<ID>
const BGM_FADE := 1.5                 ## [초안] 곡이 바뀔 때 겹쳐 넘기는 진짜 초 (곡 끝나기 이만큼 전부터, 방송·맵·곡 넘기기 때도)
const RADIO_DIR := "res://art/style/radio/"
const RADIO_SIZE := Vector2(160, 64)  ## 몸통 (radio_body.png, 캔버스 배수로 키움)
const RADIO_MAX_SCALE := 2            ## 판 배수는 캔버스 배수를 따르되 이까지 (1440×810에서도 320×128: 운전 화면을 덜 가리게, A6 보고 권함)
const RADIO_DIAL := Rect2(34, 13, 92, 19)         ## 눈금 창 유리 (위 = 방송·곡 글, 아래 RADIO_TICK_H = 곡마다 눈금)
const RADIO_TICK_H := 3.0
const RADIO_NEEDLE := Rect2(36, 14, 2, 17)        ## 바늘 (x = 첫 곡 자리, 끝 곡은 RADIO_NEEDLE_END)
const RADIO_NEEDLE_END := 122.0
const RADIO_KNOBS := { "volume": Vector2(9, 12), "channel": Vector2(130, 12) }   ## 손잡이 그림 왼쪽 위 (21×21, 0 = 12시, 시계 방향 45°씩 8장)
const RADIO_KNOB_SIZE := 21.0
const RADIO_VOLUME_FRAMES := [5, 6, 7, 0, 1, 2, 3]   ## 소리 크기 0% → 100% 손잡이 그림 번호 (7시 반 → 4시 반)
const RADIO_BUTTONS := [Vector2(76, 39), Vector2(91, 39), Vector2(106, 39), Vector2(121, 39), Vector2(136, 39)]   ## 누름 단추 왼쪽 위
const RADIO_BUTTON_SIZE := Vector2(14, 12)
const RADIO_LAMP := Rect2(16, 41, 7, 7)           ## 켜짐 불
const RADIO_LAMP_CLICK := Rect2(14, 39, 11, 11)   ## 누르면 켜기/끄기 (크롬 고리 전체)
const RADIO_ICON := Vector2(12, 12)               ## icon_music(_off).png (위 단추 줄, 캔버스 2배 이상이면 2배)
const MUSIC_BUTTON_PAD := 2.0         ## 음표 단추 위아래 여백 (픽셀, 아이콘 24 + 4 = 글자 단추 높이 28)
const RADIO_FONT := 7.0               ## 눈금 창 글 (판 칸, 배수 곱함)
const RADIO_KNOB_HIT_PAD := 3.0       ## U64c 손잡이를 누를 수 있는 넓이 = 그림 네모 + 사방 이 칸 (판. 눈금 창·단추·불과 안 겹침)
const RADIO_HINT := Vector2(3, 5)     ## U64c 손잡이에 마우스를 올리면 양옆 ◀ ▶ (판 칸: 폭·높이, 누르는 넓이 바깥 끝에 뾰족한 끝)
const RADIO_VOLUME_STEP := 10         ## 소리 크기 손잡이 한 칸·설정 막대 눈금 (%)
const RADIO_NEEDLE_SECONDS := 0.3     ## 바늘이 눈금 끝에서 끝까지 가는 진짜 초 (움직임 줄이기면 바로)
const RADIO_BUTTON_DOWN_SECONDS := 0.15   ## 다음 곡 단추가 눌려 보이는 진짜 초
const SETTINGS_BGM_SLIDER := 90.0     ## [설정] 배경음 막대 폭 (패널 단위)
# --- v11 U63 탈것 고르기 (위쪽 가운데 드롭다운, vehicle_picker.gd). 글자 = 위 버튼 줄과 같은 PANEL_BUTTON_SIZE, 아래 칸은 ui 배수를 곱함 ---
const VEHICLE_ARROW := 0.3            ## 버튼 ▾ 높이 = 글자 크기 × 이것 (폭 = 2배 − 1)
const VEHICLE_ARROW_GAP := 4.0        ## 글자와 ▾ 사이
const VEHICLE_LIST_GAP := 3.0         ## 버튼 아래 끝과 목록 사이
const VEHICLE_PAD := 4.0              ## 목록 판 안 여백
const VEHICLE_ROW_GAP := 2.0          ## 줄 사이
const VEHICLE_COL_GAP := 10.0         ## 칸 사이 (이름 · +단계 · 시간당 · 강화 가능)
const VEHICLE_DOT := 5.0              ## U63 보고 6: 닫힌 버튼의 금색 점 지름 (다른 탈것을 강화할 수 있음)
const VEHICLE_DOT_INSET := 2.0        ##   버튼 오른쪽 위 모서리에서 안쪽으로
## 음표 아이콘 (그림 icon_music이 없을 때만, # = 칸)
const RADIO_NOTE := ["...#######", "...#######", "...#.....#", "...#.....#", "...#.....#", ".###...###", "####..####", "####..####", ".##....##.", ".........."]
const COLOR_RADIO_TEXT := Color("#312c18")              ## 눈금 창 글·눈금 (A6 권함)
const COLOR_RADIO_GLASS_OFF := Color(0.05, 0.04, 0.03, 0.62)   ## 꺼졌을 때 눈금 창 덮개
const COLOR_RADIO_BODY := Color(0.25, 0.27, 0.35)       ## 아래는 그림이 없을 때 도형 색
const COLOR_RADIO_NEEDLE := Color(0.95, 0.23, 0.20)
const COLOR_RADIO_KNOB := Color(0.70, 0.66, 0.68)
const COLOR_RADIO_LAMP_ON := Color(0.90, 0.65, 0.25)
const COLOR_RADIO_LAMP_OFF := Color(0.22, 0.11, 0.06)
const COLOR_RADIO_BUTTON := Color(0.80, 0.73, 0.71)
const COLOR_RADIO_BUTTON_DOWN := Color(0.55, 0.46, 0.48)
const COLOR_RADIO_HINT := Color(1.0, 0.86, 0.45)         ## U64c ◀ ▶ 마우스가 있는 쪽 (어두운 몸통 위)
const COLOR_RADIO_HINT_DIM := Color(1.0, 0.86, 0.45, 0.4) ##   반대쪽
const SETTINGS_PANEL_WIDTH := 440.0   ## v8b [설정] 세 묶음 화면 폭 (같은 기준. 요일 고르기·NPC 창은 SETTINGS_WIDTH 그대로)
const SETTINGS_ROW_GAP := 3.0          ## v8b [설정] 표 줄 사이 (1280x720에 세 묶음이 다 들어가게 촘촘히)


# --- v3: 스페어 엔진 ---
const SPARE_FONT_SIZE := 15       ## 배송 중 스페어 엔진을 받았을 때 "스페어 엔진 +1" 글자 (작은 화면 기준)
const SPARE_RISE := 34.0
const SPARE_DURATION := 2.2
const COLOR_SPARE := Color(1.0, 0.80, 0.15)
const BOOST_FONT_SIZE := 15       ## 오버부스트가 걸린 바퀴를 출발할 때 "오버부스트!" 글자
## v11 U95 묶음 배송 (C51 배송 알림 bundle n): 트럭 위 "+$N ×2" (Balance.bundle_mult, 금색, 어두운 판 위), 이어지면 (n ≥ 2) 뒤에 "N연속!" +
## 글자가 한 단계씩 커짐, 효과음 bundle 높이가 BUNDLE_SEMITONES 반음씩 올라감 (BUNDLE_SEMITONES_MAX까지). 보이는 트럭만 (소리도)
const COLOR_BUNDLE := Color("ffd24a")   ## [초안] 묶음 "+$N ×2" 글
const BUNDLE_FONT_STEP := 1           ## [초안] 이어질 때마다 글자 크기 + (PAYOUT_FONT_SIZE 기준)
const BUNDLE_FONT_STEPS_MAX := 5      ## [초안] 그 위로는 안 커짐 (6연속부터 같음)
const BUNDLE_SEMITONES := 2.0         ## [초안] 이어질 때마다 효과음 높이 + (반음, 2 = 온음: 도·레·미…)
const BUNDLE_SEMITONES_MAX := 12.0    ## [초안] 한 옥타브까지
## v11 U105 묶음이 이어지다 끊기면 트럭 위 "묶음 합계 +$N (M연속)" 한 번 (2연속 이상) [초안]
const BUNDLE_TOTAL_FONT_SIZE := 22    ##   글자 (가장 큰 "N연속!"보다 큼)
const BUNDLE_TOTAL_RISE := 30.0       ##   떠오르는 거리 (픽셀, 글자 배수 1)
const BUNDLE_TOTAL_SECONDS := 2.4     ##   사라지기까지 초 ("+$"의 2배)
const BUNDLE_TOTAL_HOLD := 1.2        ##   또렷이 있는 초
const BUNDLE_TOTAL_GAP := 2.0         ##   바로 앞 "+$" 글 위로 띄우는 칸 (화면, 글자 배수 1)
## v11 U101 오버부스트 터보 게이지 (U93 주사위 자리, C49 구간마다 굴림): 보이는 트럭의 구간이 바뀌면 (시골 = 한 바퀴 3구간, 주택가·도시 = 바퀴마다)
## 트럭 오른쪽 위 작은 반원 계기판 (정비소 계기판과 같은 색) 바늘이 DICE_ROLL_SECONDS 동안 빨간 칸 바로 앞까지 휙 올라가며 떨림 (벽시계 초).
## 걸림 = 빨간 칸까지 치고 (빨간 칸이 불꽃 색) 그때 지금 오버부스트 연출 (불꽃·"오버부스트!"·배수 반짝임) 시작, 안 걸림 = 조용히 내려가며 흐려짐.
## 오버부스트 줄이 없으면 (Trip.overboost_chance 0) 안 뜸. 움직임 줄이기면 바로 결과 (걸림 = 빨간 칸, 안 걸림 = 0). 이름 DICE_*는 시간 값이라 그대로 둠
const DICE_ROLL_SECONDS := 0.7       ## [초안] 바늘이 올라가는 초 (그동안 불꽃·배수 반짝임은 안 보임 = 결과를 먼저 안 알림)
const DICE_HOLD_SECONDS := 0.8       ## [초안] 결과를 또렷이 보이는 초 (안 걸림은 이 동안 바늘이 내려감)
const DICE_FADE_SECONDS := 0.4       ## [초안] 그 뒤 흐려지는 초
const TURBO_GAUGE_PX := 24           ## [초안] 게이지 폭 (캔버스 칸, 높이는 절반 + 2). 반원 = 바늘 0 (왼쪽) → 1 (오른쪽 끝)
const TURBO_RED_FROM := 0.8          ## [초안] 빨간 칸이 시작하는 바늘 값
const TURBO_SWEEP := 0.74            ## [초안] 올라가는 동안 바늘이 멈추는 값 (빨간 칸 바로 앞)
const TURBO_SHAKE := 0.04            ## [초안] 올라가며 떨리는 폭 (끝에 갈수록 커짐)
const TURBO_HIT_SECONDS := 0.12      ## [초안] 걸림: 빨간 칸 끝까지 치는 초
const TURBO_OFFSET := Vector2(3, -4) ## [초안] 트럭 몸 오른쪽 위 끝 → 게이지 왼쪽 아래 (캔버스 칸)
const COLOR_TURBO_HIT := Color("ff9a3a")   ## 걸림: 빨간 칸이 불꽃 색으로
const BOOST_RISE := 30.0
const BOOST_DURATION_TEXT := 1.6

# --- v4: 세팅 돌리기 (차고 [세팅] 칸. 크기는 v0 패널 기준) ---
## 등급 색: 순정 회색 / 스트리트 초록 / 스포츠 파랑 / 레이싱 보라 / 프로토타입 금색
const SETTING_GRADE_COLORS: Array[Color] = [
	Color(0.70, 0.72, 0.76), Color(0.45, 0.85, 0.45), Color(0.35, 0.62, 1.00), Color(0.74, 0.45, 1.00), Color(1.00, 0.78, 0.20),
]
const COLOR_SETTING_JUNK := Color(0.52, 0.54, 0.58)   ## 잡옵 줄 (효과 없음)
const COLOR_SETTING_NEW := Color(0.55, 0.95, 0.55)    ## "새로 나온 것" 칸 제목
const COLOR_SETTING_GAIN_BETTER := Color(1.0, 0.85, 0.30)   ## v11 U9 고르는 화면에서 시간당 수익 %가 더 높은 박스 쪽 글자 (같으면 보통 색)
const SETTING_TAB_SIZE := 16          ## [엔진 강화] [세팅] 칸 글자
const SETTING_LINE_SIZE := 14         ## 옵션 한 줄
const SETTING_SUSPENSE := 0.35        ## 돌리기 결과 나오기 전 뜸 (초, 진짜 시간)
const SETTING_FLASH_ALPHA := 0.45     ## 등급업 번쩍임 처음 밝기 (등급 색)
const SETTING_FLASH_DURATION := 0.5
const SETTING_COLUMN_GAP := 10        ## 고르는 화면 두 칸 사이
const SETTING_BOX_PAD := 6.0          ## U9 고르는 박스 안 여백
const SETTING_GRADE_LETTERS := ["D", "C", "B", "A", "S"]   ## v11 U22 등급 아이콘 글자 (순정 D → 프로토타입 S, SETTING_GRADE_COLORS와 같은 순서) [사용자 확정]
const SETTING_ICON_SIZE := 13.0        ## U22 등급 아이콘 네모 한 변 (v0 패널 기준)
const SETTING_ICON_GAP := 4.0          ## U22 아이콘과 글자 사이
const SETTING_ICON_FONT := 10          ## U22 아이콘 안 글자
const COLOR_SETTING_ICON_TEXT := Color(0.08, 0.08, 0.10)   ## U22 아이콘 글자 (밝은 등급 색 위)
const SETTING_SPARKLE_SIZE := 16.0     ## U22 세 줄 전부 부품 등급 반짝임 별 크기 (v0 패널 기준) [초안]
const SETTING_SPARKLE_SECONDS := 0.7   ## 반짝임 커졌다 사라지는 진짜 초 [초안]
const COLOR_SETTING_SPARKLE := Color(1.0, 0.97, 0.75)
const SETTING_ODDS_WIDTH := 380.0      ## U22 [?] 확률 창 폭 (v0 패널 기준. U24 글자를 키워서 320 → 380)
const COLOR_SETTING_BOX_BG := Color(1, 1, 1, 0.04)   ## U9 고르는 박스 바탕 (테두리는 패널 테두리 색, 마우스를 올리면 COLOR_STAR)
## v11 U23 → U68 줄 하나씩 뒤집어 깜 (돌린 직후 새 박스, 위에서부터. 움직임 줄이기면 바로 다). 초는 진짜 시간 × main.suspense_scale [초안]
const SETTING_FLIP_STEP := 0.2         ## 줄 하나 사이 (세 줄 합 약 0.6초, 빛 샘 포함)
const SETTING_FLIP_SECONDS := 0.12     ## 한 줄이 뒤집히는 초 (가로 0 → 1)
const SETTING_LEAK_GRADE := 3          ## U68 이 등급(레이싱) 이상 줄은 뒤집히기 직전 등급 색 빛이 먼저 샘 (낮은 등급은 없음)
const SETTING_LEAK_SECONDS := 0.12     ##   빛이 새는 초 (그 줄 사이 안)
const SETTING_LEAK_ALPHA := 0.55       ##   가장 밝을 때
## v11 U68 등급업 큰 연출 (건너뛸 수 없음, 합 2초 안): 잠깐 멈춤 → 등급 색 터짐 (번쩍·불티·소리 setting_gradeup) → 새 등급 글자·배지 → 트럭에 부품이 끼워지는 컷
const SETTING_UP_PAUSE := 0.3
const SETTING_UP_BURST := 0.5
const SETTING_UP_CUT := 0.8
const SETTING_UP_SPARKS := 16          ##   터질 때 퍼지는 불티 수
## v11 U68 천장 달아오름: 천장 카운터 ≥ 천장 × 이것 (80이면 70부터) → 천장 글이 떨리고 색이 진해짐 (움직임 줄이기면 색만), 천장으로 오른 순간 글이 튐
const SETTING_CEIL_HOT := 0.875
const COLOR_SETTING_CEIL_HOT := Color(1.0, 0.42, 0.18)
const SETTING_CEIL_SHAKE := 1.5        ##   떨림 각도 (도)
const COLOR_SETTING_LINE_TOP := Color(1.00, 0.84, 0.35)   ## U23 부품 등급과 같은 줄 (금색)
const COLOR_SETTING_LINE_LOW := Color(0.62, 0.64, 0.68)   ## U23 한 단계 아래 줄 (회색)
const COLOR_SETTING_SPECIAL_FLASH := Color(1, 1, 1, 0.7)  ## U23 특수 옵션이 뜬 순간 가게 화면 번쩍 (처음 밝기)
const COLOR_SETTING_SPECIAL := Color(0.86, 0.60, 1.00)   ## U23 [?] 확률 창 특수 옵션 행
const SETTING_SPECIAL_FLASH_SECONDS := 0.6
const COLOR_SETTING_GRAD_FLASH := Color(1.00, 0.82, 0.25, 0.6)   ## U23 졸업 축하 번쩍 (금색)
const COLOR_SETTING_GRAD_BORDER := Color(1.00, 0.82, 0.25)      ## U23 졸업한 부품 탭 버튼 테두리 (외형 업그레이드 자리, 그림은 나중)
const SETTING_GRAD_BORDER := 2.0                                ## 그 테두리 두께 (v0 패널 기준)
const COLOR_PROTO_FRAME := Color(1.00, 0.86, 0.35)              ## U37 프로토타입 등급 부품 탭 테두리 (금색, 졸업 테두리 바깥에 한 겹 더)
const PROTO_FRAME_BORDER := 1.5                                 ##   두께 (v0 패널 기준)
const PROTO_SPARKLE_SECONDS := 1.6                              ##   오른쪽 위 반짝임 한 번 (진짜 초, 움직임 줄이기면 없음)
const PROTO_SPARKLE_SIZE := 5.0                                 ##   반짝임 별 반지름 (v0 패널 기준)
const PROTO_TRAIL_PARTS := 3                                    ## U37 보이는 트럭의 프로토타입 부품이 이만큼 이상이면 운전 화면 트럭 뒤 빛 꼬리
const PROTO_TRAIL_LENGTH := 48.0                                ##   꼬리 길이 (캔버스 칸)
const PROTO_TRAIL_STEPS := 6                                    ##   뒤로 갈수록 흐려지는 토막 수
const PROTO_TRAIL_HZ := 1.5                                     ##   토막이 위아래로 1칸 일렁이는 빠르기 (움직임 줄이기면 안 일렁임)
const COLOR_PROTO_TRAIL := Color(1.00, 0.97, 0.72, 0.95)        ##   꼬리 색 (밝은 금빛, 맨 앞 토막 알파, 뒤로 갈수록 0으로)
const PROTO_TRAIL_ROWS := [[0.25, 2.0], [0.5, 3.0], [0.75, 2.0]]   ##   줄마다 [트럭 높이의 몇 배 자리, 굵기 (캔버스 칸)]
const SETTING_LINE_MIN_FIT := 0.65     ## U24 옵션 줄은 한 줄에: 칸보다 길면 글자를 이 배까지 줄임 (그래도 길면 끝이 …). U66 잡옵에 짝 효과 값이 붙어 0.7 → 0.65
## v11 U24 상하차 줄임 합계 줄 + 막대 (튜닝숍 사이드 스텝 탭·물류센터 [능력치] 상하차 줄, unload_bar.gd)
const UNLOAD_BAR_HEIGHT := 6.0
const COLOR_UNLOAD_BAR := Color(0.35, 0.62, 1.0)
const COLOR_UNLOAD_BAR_BG := Color(0.22, 0.24, 0.28)
const COLOR_UNLOAD_ZERO := Color(1.00, 0.82, 0.25)   ## 싣기·정차 0초 (글자·막대 금색)

# --- v5: 기사 레벨·다음 할 일·물류센터 ---
const QUEST_FONT_SIZE := 10              ## 큰 운전 화면 "다음 할 일" 줄 글자
const COLOR_LEVEL := Color(0.55, 0.80, 1.0)   ## "Lv.N"
const COLOR_QUEST := Color(0.85, 0.88, 0.92)  ## "다음 할 일" 줄
## 알림 (할 일 끝·레벨업·만렙·강화 첫 달성): 큰 화면 오른쪽 위 아이콘 왼쪽에 작게, 하나씩 차례로 (기획서: 방해되지 않게)
const NOTICE_FONT_SIZE := 14   ## v11 U44 11 → 14 (하늘 위에서도 읽히게)
const NOTICE_SECONDS := 2.5       ## 알림 하나가 떠 있는 시간 (진짜 시간)
const SPARE_BLINK_TIMES := 3      ## U33 정비소 [강화] 스페어 "필요/가진 수"가 줄면 깜빡이는 횟수
const SPARE_BLINK_SECONDS := 0.15 ##   한 번 흐려지는 (또는 돌아오는) 진짜 초
const NOTICE_FADE := 0.25         ## 나타나기·사라지기 시간
const NOTICE_BUSY_QUEUE := 3      ## 밀린 알림이 이만큼 넘으면 (예전 저장으로 켜서 할 일이 줄줄이 끝날 때) …
const NOTICE_SECONDS_BUSY := 0.8  ## … 하나당 이 시간만 띄움
const COLOR_NOTICE := Color(1.0, 0.85, 0.30)
const COLOR_NOTICE_BG := Color(0.05, 0.06, 0.08, 0.75)   ## U7 알림 줄 바탕 (가게 그림 위에서 읽히게). v11 U44 운전·마을도, 알파 0.65 → 0.75
const NOTICE_PAD := Vector2(4, 2)              ## U7 그 바탕 안 여백 (좌우, 위아래. 캔버스 칸 × 글자 배수)
## 차고 [기사·물류센터] 칸 (크기는 v0 패널 기준)
const XP_BAR_HEIGHT := 10.0
const COLOR_XP_BAR := Color(0.35, 0.62, 1.0)
const COLOR_XP_BAR_BG := Color(0.22, 0.24, 0.28)

# --- v6a: 건물 색·빛남·이름표 (v10a부터 마을 화면), 건물 화면 NPC ---
const COLOR_TUNING := Color(0.62, 0.30, 0.55)
const COLOR_CAR_CENTER := Color(0.28, 0.56, 0.42)
const BUILDING_DOOR_SIZE := Vector2(0.35, 0.45)   ## 문 크기 (건물 폭·높이의 몇 배)
const BUILDING_DOOR_RIGHT := 0.45                 ## 문 왼쪽 끝 = 건물 오른쪽 끝에서 폭의 몇 배 안쪽
const SIGN_GAP := 2.0                ## 간판 글자 = 건물 그림 바로 아래 (그림과 사이, 캔버스 좌표)
## 마우스를 올린 건물: 둘레 빛 + 밝게 + 위에 이름표
const BUILDING_GLOW_PX := 2.0        ## 둘레 빛 두께 (캔버스 좌표)
const COLOR_BUILDING_GLOW := Color(1.0, 0.92, 0.55)
const BUILDING_GLOW_LIGHTEN := 0.25  ## 건물 색을 이만큼 밝게
const NAME_TAG_FONT_SIZE := 12
const NAME_TAG_GAP := 2.0            ## 이름표와 건물 사이 (캔버스 좌표)
const COLOR_NAME_TAG := Color(1.0, 0.95, 0.75)
## 큰 화면 건물 화면 NPC (임시 사각형 얼굴. 크기는 v0 패널 기준)
const NPC_FACE_SIZE := 34.0
const NPC_FACE_COLORS := {
	"tuning": Color(0.85, 0.62, 0.45), "depot": Color(0.55, 0.70, 0.90), "car_center": Color(0.75, 0.80, 0.55),
	"office": Color(0.80, 0.70, 0.95), "wrap": Color(0.95, 0.70, 0.60),
	"master": Color(0.40, 0.90, 1.0), "insurer": Color(0.55, 0.85, 1.0), "magician": Color(0.74, 0.45, 1.0), "dealer": Color(0.80, 0.62, 0.35),
}

# --- v6-bal: 처음 말풍선 "건물을 눌러보세요" (v10a부터 마을 화면, 건물을 한 번 누를 때까지. 자리는 위 마을 칸) ---
const HINT_FONT_SIZE := 11
const HINT_PAD := Vector2(6, 2)            ## 말풍선 안 여백 (좌우, 위아래)
const HINT_RADIUS := 5
const COLOR_HINT_BG := Color(1.0, 0.96, 0.82)
const COLOR_HINT_TEXT := Color(0.15, 0.13, 0.10)

# --- v5b: 기사 능력치 (물류센터 화면 [능력치] 칸), 동네 팁, 구석 줄 포인트 점 ---
const ABILITY_RESET_ARM_SECONDS := 3.0     ## [초기화]를 한 번 누른 뒤 이 시간 안에 또 눌러야 초기화 (진짜 시간)
const ABILITY_ADD_SIZE := 16               ## [+] 버튼 글자 (v0 패널 기준)
const COLOR_TIP := Color(1.0, 0.62, 0.86)  ## 동네 "팁! +금액" ("+금액" 초록과 다르게)
const TIP_GAP := 4.0                       ## "+금액"과 "팁!" 사이 (설계 좌표)
const POINT_DOT_SIZE := 6.0                ## 구석 줄 레벨 옆 점 지름 (작은 화면 기준). 찍을 포인트가 남았다는 표시
const COLOR_POINT_DOT := Color(1.0, 0.45, 0.35)

# --- v6b: 대형·VIP·급송 "+금액", 급송 전화 말풍선, 구석 줄 "급송 N건 남음" ---
const COLOR_PAYOUT_LARGE := Color(0.45, 0.80, 1.0)   ## "대형 +금액"
const COLOR_PAYOUT_VIP := Color(0.85, 0.60, 1.0)     ## "VIP +금액"
const COLOR_PAYOUT_RUSH := Color(1.0, 0.55, 0.30)    ## "급송 +금액" (보통 배송일 때. 대형·VIP면 그 색)
## 급송 전화 아이콘 (v7-bal: 말풍선 대신. 자리·크기는 아래 v7-bal 칸 TOWN_ICON_*)
const COLOR_RUSH_BG := Color(1.0, 0.93, 0.80)        ## 남은 시간 막대 (남은 쪽)
const COLOR_RUSH_BUTTON := Color(0.90, 0.42, 0.20)   ## 전화 아이콘 바탕
const COLOR_RUSH_BAR_BG := Color(0.55, 0.25, 0.12)   ## 남은 시간 막대 (지나간 쪽)
const COLOR_RUSH_LEFT := Color(1.0, 0.65, 0.40)      ## 구석 줄 "급송 N건 남음"

# --- v6b: 명장·보험 (v9: 튜닝숍 [방문] 칸, 주간 전화 요일 창, 강화 칸 보험 줄, 마을의 튜닝숍 표시) ---
const COLOR_MASTER := Color(0.40, 0.90, 1.0)          ## 명장 글자·방문 중 튜닝숍 테두리
const COLOR_INSURED := Color(0.55, 0.85, 1.0)         ## v11 U97 보험사 수리: 켠 스위치·"수리비" 줄·"보험사가 고쳤어요"
const COLOR_SWITCH_OFF := Color(0.36, 0.38, 0.44)      ## v11 U97 꺼진 스위치 막대 [초안]
const HELPER_DIALOG_WIDTH := 260.0                     ## v11 U98 보조 트럭 기사 작은 창 폭 (판 배수 1) [초안]
const COLOR_SWITCH_KNOB := Color(0.96, 0.96, 0.96)     ## v11 U97 스위치 손잡이 [초안]
const REPAIR_SWITCH_HEIGHT := 14                       ## v11 U97 정비소 수리 스위치 그림 높이 (판 배수 1, 너비 2배) [초안]
const SETTING_AUTO_SECONDS := 0.15                     ## v11 U103 튜닝숍 [자동 돌리기] 한 번 사이 (진짜 초) [초안]
const PHONE_WIGGLE_HZ := 2.5                           ## v11 U107 ③ 벨이 처음 울리는 동안 전화 아이콘 흔들림 (초당) [초안]
const PHONE_WIGGLE_DEG := 12.0                         ##   좌우 각도 [초안]
const COLOR_SETTING_AUTO := Color(1.0, 0.78, 0.30)     ## U103 켠 스위치·도는 글·좋은 결과로 멈춘 한마디 [초안]
## 방문 중 마을 튜닝숍 테두리 두께 (캔버스 좌표). 건물 가장자리를 가운데로 그림
const MASTER_MARK_WIDTH := BUILDING_GLOW_PX * 2.0
const CALL_DAY_BUTTON_SIZE := 14                      ## 주간 전화 요일 창의 요일 버튼 글자 (v0 패널 크기 기준)

# --- v11 U17: 미니게임 창 (짐 싣기 퍼즐·지름길 찾기·중고 부품 복권, 크기는 v0 패널 기준) [초안] ---
const MINIGAME_LOAD_SECONDS := 45.0        ## 짐 싣기 제한 시간 (지시서 "45초(화면)")
const MINIGAME_CELL := 26.0                ## 짐칸·상자 한 칸
const MINIGAME_ROUTE_CELL := 34.0          ## 지름길 격자 한 칸
const MINIGAME_GAP := 8.0                  ## 짐칸과 상자 줄 사이, 상자끼리
const MINIGAME_CARD_SIZE := Vector2(80, 110)   ## 복권 카드
const COLOR_MINIGAME_SLOT := Color(0.22, 0.24, 0.28)      ## 빈 짐칸
const COLOR_MINIGAME_LINE := Color(0.40, 0.44, 0.52)      ## 칸 줄·격자
const COLOR_MINIGAME_PIECES := [Color(0.95, 0.70, 0.35), Color(0.55, 0.80, 0.95), Color(0.70, 0.90, 0.55), Color(0.95, 0.60, 0.65),
		Color(0.80, 0.70, 0.95), Color(0.95, 0.90, 0.50), Color(0.55, 0.90, 0.85), Color(0.85, 0.75, 0.60)]   ## 상자 조각 번호대로
const COLOR_MINIGAME_HOUSE := Color(0.95, 0.89, 0.76)     ## 들를 집
const COLOR_MINIGAME_DONE := Color(0.70, 0.90, 0.55)      ## 이미 들른 집
const COLOR_MINIGAME_ROUTE := Color(1.0, 0.55, 0.30)      ## 지금 길 (급송 색)
const COLOR_MINIGAME_CARD := Color(0.35, 0.30, 0.45)      ## 복권 뒷면

# --- v11 U19: 1장 엔딩 창, 처음 10분 안내 (크기는 v0 패널 기준·안내는 큰 화면 글자 배수) [초안] ---
const ENDING_TITLE_SIZE := 28
const ENDING_BAR_HEIGHT := 14.0
const ENDING_WIDTH := 420.0   ## 축하·엔딩 창 폭 (v0 패널 크기 기준, 설정 창 300보다 넓게: 긴 한국어 줄이 덜 접히게)
const PERSONA_LIST_HEIGHT := 420.0   ## U21 디버그 "페르소나로 시작" 창 날 버튼 목록 높이 (1배, 넘치면 굴림)
const GUIDE_FONT_SIZE := 14
const GUIDE_PAD := 6.0                     ## 안내 글 바탕 안쪽 여백
const GUIDE_LINE := 2.0                    ## 빛나는 테두리 두께
const GUIDE_ARROW := Vector2(14, 10)       ## 가리키는 세모 (폭, 높이)
const GUIDE_GAP := 3.0                     ## 테두리 ↔ 세모 ↔ 글 사이
const GUIDE_PULSE_SECONDS := 1.2           ## 빛 한 번 깜빡임 (움직임 줄이기면 안 깜빡임)
const COLOR_GUIDE := Color(1.0, 0.85, 0.30)

# --- v7a: 대리점 창업 줄, 보조 트럭 ---
const AGENCY_FOUND_ARM_SECONDS := 3.0      ## [창업]을 한 번 누른 뒤 이 시간 안에 또 눌러야 창업 (진짜 시간)
## 보조 트럭 짐칸 색 (2호차, 3호차 순. 내 트럭은 COLOR_TRUCK_BOX). 그림은 내 트럭과 같고 색만 다름
const HELPER_TRUCK_COLORS := [Color(0.45, 0.75, 0.95), Color(0.95, 0.55, 0.45), Color(0.62, 0.85, 0.45), Color(0.80, 0.60, 0.95)]   ## U20: 보조 트럭 4대까지

# --- v7a U2: 대리점 사무실 (마을 다섯 번째 건물, 창업 뒤에만), 구석 줄 "N위" ---
const COLOR_OFFICE := Color(0.72, 0.56, 0.22)
const COLOR_RANK := Color(1.0, 0.72, 0.45)            ## 구석 줄 "N위"
const COLOR_RANK_FIRST := Color(1.0, 0.55, 0.20)      ## 순위표 내 줄이 1위일 때 (보통 내 줄은 COLOR_STAR)
const COLOR_LOCKED := Color(0.45, 0.47, 0.50)         ## 잠긴 순위표 줄 (지역·전국·세계)
const OFFICE_ROW_SIZE := 12                           ## 순위표·세율표 한 줄 글자 (v0 패널 기준. 11줄이 1280x720에 들어가게)

# --- v7-bal: 오른쪽 위 아이콘 (편지봉투 = NPC가 온 날, 전화 = 급송 벨), NPC 대화 창 ---
## 오른쪽 끝부터 편지봉투 → 전화 순으로 붙여 놓음 (보이는 것만). 알림은 그 왼쪽에 오른쪽 맞춤
const TOWN_ICON_SIZE := Vector2(24, 18)        ## 아이콘 하나 (글자 배수 1일 때. 글자 배수만큼 키움)
const TOWN_ICON_GAP := 4.0                     ## 아이콘 사이·아이콘과 알림 사이
const TOWN_ICON_BAR := 0.14                    ## 전화 아이콘 아래 남은 시간 막대 높이 (아이콘 높이의 몇 배)
const COLOR_LETTER := Color(0.97, 0.93, 0.82)       ## 편지봉투 종이
const COLOR_LETTER_LINE := Color(0.45, 0.36, 0.25)  ## 봉투 테두리·덮개 선
const COLOR_ALERT := Color(0.92, 0.22, 0.20)        ## 느낌표 동그라미

# --- v7b U1: 장거리 노선. 큰 운전 화면 왼쪽 아래 "장거리 배송 중 · N분 N초" ---
const COLOR_LONG := Color(0.62, 0.85, 1.0)
## v9c: 세팅 노선 옵션 줄 색 (꼬리표 [장거리] / [주택가]). 노선 id → 색
const ROUTE_COLORS := { "long": COLOR_LONG, "city": Color(0.66, 0.92, 0.62) }

# --- v8a: 랩핑 (차체 색·무늬만. 코드로 그리는 임시 도형. 크기는 짐칸 폭·트럭 높이의 몇 배. Truck.draw_body) ---
## 랩핑 id → [짐칸 색, 운전석 색]. 없는 id(랩핑 없음, 반창고)는 트럭 원래 짐칸 색 + COLOR_TRUCK_CAB
const WRAP_BODY := {
	"stripe": [Color(0.16, 0.32, 0.78), Color(0.16, 0.32, 0.78)],
	"flame": [Color(0.13, 0.13, 0.15), Color(0.22, 0.22, 0.25)],
	"gold18": [Color(0.95, 0.76, 0.22), Color(0.84, 0.60, 0.12)],
	"wrap_prototype": [Color(0.16, 0.15, 0.20), Color(0.95, 0.80, 0.35)],   ## v11 U37 [임시] 그림 전: 짙은 회색 짐칸 + 금색 운전석
}
const WRAP_STRIPES := [0.30, 0.58]        ## 줄무늬 두 줄 위쪽 끝 (트럭 높이의 몇 배)
const WRAP_STRIPE_HEIGHT := 0.14
const COLOR_WRAP_STRIPE := Color(0.97, 0.97, 0.97)
const WRAP_FLAME_TOP := 0.3               ## 불꽃 혀가 시작하는 높이 (그 아래를 혀 수만큼 나눔)
const WRAP_FLAME_LENGTHS := [0.7, 0.95, 0.55]   ## 혀마다 길이 (짐칸 폭의 몇 배, 위에서부터)
const COLOR_WRAP_FLAME := Color(1.0, 0.42, 0.10)
const COLOR_WRAP_FLAME_CORE := Color(1.0, 0.85, 0.25)
const WRAP_SHINE_X := 0.15                ## 금색 반짝임 띠 아래쪽 왼쪽 끝 (짐칸 폭의 몇 배)
const WRAP_SHINE_WIDTH := 0.18
const WRAP_SHINE_LEAN := 0.2              ## 위쪽이 오른쪽으로 기우는 정도
const COLOR_WRAP_SHINE := Color(1.0, 0.95, 0.70, 0.85)
const WRAP_BANDAGE_INSET := 0.18          ## 반창고 X를 짐칸 가장자리에서 띄우는 거리 (트럭 높이의 몇 배)
const WRAP_BANDAGE_WIDTH := 0.24          ## 반창고 폭 (트럭 높이의 몇 배)
const COLOR_WRAP_BANDAGE := Color(0.93, 0.78, 0.60)
const COLOR_WRAP_BANDAGE_PAD := Color(0.99, 0.95, 0.88)
## v9 새내기: 짐칸 가운데 초보 마크 (V자 두 쪽, 노랑 + 초록). 크기는 트럭 높이의 몇 배
const WRAP_ROOKIE_TOP := 0.22             ## 마크 위쪽 끝
const WRAP_ROOKIE_BOTTOM := 0.82          ## 마크 아래쪽 끝 (가운데 뾰족한 곳)
const WRAP_ROOKIE_HALF := 0.26            ## 마크 반 폭
const WRAP_ROOKIE_DIP := 0.18             ## 바깥 끝이 가운데보다 높은 정도 (V자)
const COLOR_WRAP_ROOKIE_LEFT := Color(1.0, 0.85, 0.20)
const COLOR_WRAP_ROOKIE_RIGHT := Color(0.20, 0.70, 0.35)
## 튜닝숍 [랩핑] 칸 카드 미리 보기 크기 (v0 패널 기준)
const WRAP_PREVIEW_SIZE := Vector2(60, 36)
const COLOR_WRAP_WORN := Color(0.55, 0.95, 0.55)   ## "입는 중"

# --- v9: 사이드 스텝 (트럭 그림, 임시 도형. 트럭 자기 좌표 = TRUCK_SIZE 기준. Truck.step_shapes) ---
## 앞바퀴 바로 뒤 발판: 등급(0 순정 … 4 프로토타입)마다 길이(트럭 폭의 몇 배)·단 수가 다름. 윗면 띠는 세팅 등급 색
const STEP_LENGTHS := [0.13, 0.17, 0.20, 0.22, 0.24]
const STEP_TIERS := [1, 1, 2, 2, 3]       ## 계단 단 수 (아래 단일수록 짧음)
const STEP_TIER_SHRINK := 0.65            ## 한 단 내려갈 때 길이 배수
const STEP_BAR := 1.6                     ## 한 단 두께
const STEP_EDGE := 0.35                   ## 윗면 색 띠 두께 (단 두께의 몇 배)
const STEP_GAP := 0.6                     ## 앞바퀴와 발판 사이
const COLOR_STEP := Color(0.36, 0.37, 0.41)   ## 쇠 색 (발판·파워게이트 기둥)
## 레이싱(3) 이상: 짐칸 뒤(보는 쪽 반대) 파워게이트 = 기둥 + 내려온 리프트 판 (뒷바퀴 앞까지만, 몸통 사각형 안)
const POWERGATE_GRADE := 3
const POWERGATE_TOP := 0.35               ## 기둥 위쪽 끝 (트럭 높이의 몇 배)
const POWERGATE_RAIL := 1.0               ## 기둥 폭
const POWERGATE_DEPTH := 4.4              ## 리프트 판 길이 (뒷바퀴에 안 닿게)
const POWERGATE_LIFT := 1.6               ## 판 바닥이 땅(바퀴 바닥)보다 높은 정도

# --- v8a: 물류센터 [기록] 칸 (통계·잡옵 도감·업적. 크기는 v0 패널 기준) ---
## [창고·할 일]·[기록] 스크롤 칸 높이: 1280x720·2200x800에서도 물류센터 화면이 창 안, [작게]·[설정]과 안 겹치게
## (330이면 1280x720에서 [작게]와 4픽셀 겹침)
const RECORD_HEAD_SIZE := 15              ## 묶음 제목 ("통계", "잡옵 도감 · N / 25칸", "업적 · N / 20")
const BOOK_CELL_HEIGHT := 20.0            ## 도감 칸 높이
const BOOK_CELL_ALPHA := 0.35             ## 본 칸 바탕 = 등급 색을 이만큼 (글자가 읽히게 옅게)
const COLOR_BOOK_EMPTY := Color(0.20, 0.22, 0.26)   ## 안 본 칸 바탕
const BOOK_STAR_SIZE := 9.0               ## 같은 잡옵 3줄이 나온 칸의 별 그림 지름
const COLOR_ACH_DONE := Color(1.0, 0.85, 0.30)

# --- v11: 옆 화면 (횡스크롤, side_view.gd. docs/PROTOTYPE_V11.md, UI_PLAN 결정 로그 2026-11-19). 캔버스 = BIG_CANVAS 480x270 ---
## 운전 화면 스위치: "side" = 옆 화면 / "back" = 뒤에서 보는 v10 화면 그대로 (road.gd·town.gd Picture). main.drive_view가 켤 때 읽음 (옛 화면 확인은 "back")
const DRIVE_VIEW := "side"
const SIDE_DIR := "res://art/style/side/"   ## 그림 <이름>.png + manifest.json (그림 페인, art/inbox/side/BRIEF_pixel.md). 없는 그림은 아래 도형
## 층 [이름, 흐르는 빠르기 (길 = 1, 먼 것이 느림), 그림 이름들 (둘 이상이면 조각 섞기), 도형 [위 y, 아래 y, 색]]. 그리는 순서 = 먼 것부터.
## 그림 위 y는 manifest가 먼저, 없으면 도형 위 y. 트럭(지나가는 차 자리, U3)은 "road" 바로 뒤, "front" 앞. 빠르기는 [초안] 진짜 창에서 사용자와 맞춤
## 집 줄("row") 조각마다 문 자리 (U2 배달: manifest "doors" → SIDE_DOORS → 도형 집 문)
const SIDE_LAYERS := [
	["sky", 0.05, ["sky"], [0, 95, Color(0.40, 0.66, 0.96)]],
	["mountain", 0.15, ["v1_mountain"], [40, 105, Color(0.30, 0.52, 0.42)]],
	["far", 0.3, ["v1_far"], [95, 110, Color(0.42, 0.62, 0.36)]],
	["mid", 1.0, ["v1_mid"], [105, 185, Color(0.52, 0.74, 0.32)]],   # v11 U78 0.8 → 1.0: 집 줄·바탕이 길과 같이 (보도 이음매에서 길만 미끄러지는 런닝머신 느낌)
	["row", 1.0, ["v1_row_1", "v1_row_2", "v1_row_3", "v1_row_4", "v1_row_5"], [80, 182, Color(0.62, 0.62, 0.60)]],
	["road", 1.0, ["road"], [184, 221, Color(0.40, 0.38, 0.45)]],
	["front", 1.0, ["v1_front_1", "v1_front_2"], [219, 270, Color(0.44, 0.66, 0.26)]],   # 도형 위 = 길 아래 끝 (틈 없이). v11 U78 1.3 → 1.1 [초안] (길이 빨려 들어가 보임). U87 덧 1.1 → 1.0 [시험] (풀이 따로 노는 느낌, 길 위로 넘어온 풀이 미끄러짐. 되돌리려면 이 숫자만)
]
## 길 숫자 (캔버스 y, BRIEF_pixel.md 4번 [초안]. manifest "road"·맨 위가 있으면 그 값): 우리 트럭 바퀴 = 아래쪽 차선, 지나가는 차 = 위쪽 차선 (U3).
## wheel_y_* = 차 그림 맨 아래 줄(바퀴 바닥)이 오는 줄, cap_bottom = 담 끝 조각 바로 아래 줄 (= 보도 윗줄. manifest notes와 같은 뜻, U4)
const SIDE_ROAD := { "road_y": 185.0, "asphalt_top": 187.0, "asphalt_bottom": 216.0, "dash_y": 201.0, "wheel_y_own": 213.0, "wheel_y_pass": 199.0, "road_bottom": 219.0, "cap_bottom": 181.0 }
## v11 U79 얇은 길 시험판 (A10 나, 그림 art/inbox/road_side manifest "na"): 실행 인자 SIDE_THIN_ARG가 있을 때만. 없으면 지금 길 그대로 [초안]
const SIDE_THIN_ARG := "--thin-road"
const SIDE_THIN_ROUTES := ["town", "city"]   ## 시골·주택가만 (도시·장거리 지역은 인자가 있어도 지금 길). 집 줄 조각의 노선(section)으로 정함
const SIDE_THIN_ROADS := { "road": "road_thin", "s1_road": "s1_road_thin" }   ## 길 그림 → 얇은 길 그림 (480×14, 위 끝 SIDE_THIN_ROAD_Y). 도로 무늬(A7)는 이 이름에 없어 안 그림
const SIDE_THIN_ROAD_Y := 205.0
const SIDE_THIN_DROP := 20.0     ## 집 줄·바탕·담 끝·표지판·낱개를 이만큼 아래로 (길 띠 30칸 → 10칸). 우리 바퀴 211·앞 풀 층 219는 그대로
const SIDE_THIN_PASS_UP := 3.0   ## [초안] 지나가는 차 바퀴 줄 = 우리 바퀴보다 이만큼 위 (같은 줄이면 붙어 보임, A10 보고). 우리 트럭 뒤 겹은 그대로
## [초안] 뒤 화면 땅 거리 1 = 길 층 이만큼 칸. 한 바퀴 칸 = 맵 "lap" × 이것 (구간 길이 = 그 ÷ (서는 곳 + 1), Road.leg_length) → 시골 1배 약 30칸/초, 3배 상한 90칸/초
const SIDE_GROUND_PX := 34.0
const SIDE_TRUCK := "truck"             ## 트럭 옆모습 그림 이름 (후보 A, 사용자 확정)
const SIDE_TRUCK_X := 96.0              ## [초안] 트럭 왼쪽 끝 (화면 왼쪽 3분의 1쯤 제자리. 목표 그림 약 95~168)
const SIDE_TRUCK_SHAPE_SCALE := 1.6     ## 트럭 그림이 없으면 옆모습 도형(Truck.body_shapes 44x22 + 바퀴)을 이만큼 (목표 그림 트럭 약 73x43)
const SIDE_DASH := Vector2(14, 2)       ## 도형 길: 가운데 점선 (길이, 굵기)
const SIDE_DASH_EVERY := 32.0           ## 도형 길: 점선 간격 (480을 나눠 떨어지게: 조각 이음매에서 안 튐)
const SIDE_HOUSES := 3                  ## 도형 집 줄: 조각 하나에 집 수 (U2: 문 간격이 1배 구간 길이쯤 되게 2 → 3)
const SIDE_HOUSE_X0 := 24.0             ## 도형 집: 칸 (480 ÷ 집 수) 안 왼쪽 여백 + 조각 번호 × JITTER (섞이는 게 보이게)
const SIDE_HOUSE_JITTER := 16.0
const SIDE_HOUSE_SIZE := Vector2(64, 44)   ## 도형 집 벽 (문은 가운데 12x18, 벽 아래 = 조각 아래 끝 − 6)
# --- v11 U2: 배달 (서는 곳 = 집 줄 조각 그림 속 문) ---
## 다음 서는 곳까지 갈 땅 거리 = 이상 거리 (구간 진행 × Road.leg_length, U14b)에서 가장 가까운 "문이 트럭 옆에 오는 거리".
## U5: 이상의 1 ± SIDE_LEG_FIT배 안이고 앞 구간 배수의 ± SIDE_LEG_FIT 안, 화면 흐름 상한(3배, 움직임 줄이기 1배) 안에서만
## → 같은 배수면 땅 빠르기가 구간마다 거의 같음. 못 찾으면 이상 거리 (문 없는 자리에 섬. U7: 기사 없음, 빠른 배달 상자는 가장 가까운 문으로)
const SIDE_DOOR_AT := 1.2               ## [초안] 문이 오는 "트럭 옆" = 트럭 그림 왼쪽 끝에서 폭의 이만큼 (운전석 바로 앞, 길 건너. 0.5면 문이 짐칸에 가려 안 보임 — U2 미리보기)
const SIDE_LEG_FIT := 0.15              ## 구간 길이를 문에 맞춰 늘이고 줄이는 한도 (= 빠르기 차이). U5: U4의 0.4~3배는 진짜 창에서 땅 빠르기가 7배 흔들려 ±15%로
const SIDE_DEPOT := "depot_row"         ## U8 물류센터 조각 그림 이름 (집 줄, 바퀴 끝 짐 싣는 자리. 없으면 도형 창고)
const COLOR_SIDE_DEPOT := Color(0.78, 0.74, 0.66)   ## U8 도형 물류센터 벽
const SIDE_GAS := "gas_row"             ## U11 주유소 조각 그림 이름 (집 줄. 주유하는 바퀴 끝에 물류센터 바로 앞. 없으면 도형)
const SIDE_GAS_PUMP_X := 360.0          ## U11 그림이 없을 때(또는 manifest pump가 없을 때) 조각 안 주유기 x = 트럭 가운데가 설 자리
const SIDE_GAS_SECONDS := 3.0           ## [초안] U11 짐 싣기 처음 이만큼 주유기 옆 ("주유 중", 계산 시간은 안 늘림)
const SIDE_DOCK_MOVE := 1.0            ## v11 U72 바퀴 끝에 셔터를 지나치거나 못 미쳐 섰으면 짐 싣기 처음 이 초 동안 셔터 앞으로 옮겨 댐 (주유면 주유기 앞)
## v11 U81 옮겨 대기(도착 자리 → 셔터·주유기, 주유기 → 셔터) 땅 빠르기 상한 = 화면 흐름 상한 (ROAD_FLOW_CAP배 × SIDE_PASS_PX, 움직임 줄이기면 1배).
##   U74 SIDE_DOCK_SPEED 200칸/초(부드럽게 = 가운데 최고 300칸/초, 주유 뒤 셔터로 2.5초 = 최고 ~290칸/초)가 "들어갈 때·나갈 때 확 빨라짐"이었음.
##   짐 싣기가 그 전에 끝나면 그 자리에서 다음 바퀴 (툭 안 옮김)
const SIDE_MOVE_RAMP := 0.5            ## v11 U81 옮겨 대기 처음·끝에 고르게 빨라지고 느려지는 초 (가운데는 상한 이하 일정 빠르기)
const SIDE_GAS_MOVE := 2.5              ## [초안] U11 그다음 이만큼 동안 주유기 → 물류센터 셔터로 (그 뒤 "짐 싣는 중")
const COLOR_SIDE_GAS := Color(0.86, 0.28, 0.24)     ## U11 도형 주유소 지붕·주유기
const COLOR_FUEL_PAID := Color(1.0, 0.45, 0.40)     ## U11 주유 "-N원"·"외상 N원" (빨간 계열, "+돈" 초록과 구분)
const FUEL_TEXT_HOLD := 1.5             ## U14 주유 글자가 흐려지기 전 또렷이 있는 초 (그 뒤 SIDE_GAS_SECONDS까지 흐려짐. 진짜 창 녹화: 처음부터 흐려져 안 읽힘)
const FUEL_TEXT_GAP := 3.0              ## U14 주유 글자 아래 끝 ↔ "주유 중" 말풍선 위 끝 (칸 × 글자 배수. 테두리 반쯤이 글자 네모 밖으로 나가서)
const COLOR_FUEL_DUE := Color(0.95, 0.72, 0.62)     ## U11 큰 운전 화면 "기름값 N원 쌓임"
const SIDE_TOSS_WAIT := 1.5            ## v11 U72 뿌릴 상자가 손 닿는 문을 기다리는 옆 화면 초 (물류센터 앞뒤 등 문 없는 곳. 넘으면 안 뿌림 = 풀숲에 안 던짐)
const SIDE_TOSS_REACH := 120.0          ## [초안] 빠른 배달(U7)로 뿌리는 상자가 가는 문은 트럭 옆에서 이 칸 안 (가장 가까운 문이 더 멀면 그쪽 보도로 여기까지만)
## v11 U81 구간 하나 땅이 이 칸보다 짧으면 (주택가·도시 +0: 35칸 = 1.2초 달리고 0.5초 섬을 되풀이) 배수와 상관없이 뿌림 (안 섬) [초안]
const SIDE_SPRAY_LEG_PX := 90.0
const SIDE_SPRAY_MULT := 3.0            ## [초안] U10: 진짜 배수가 이 이상이면 옆 화면 트럭은 서는 곳에서도 안 서고 상자를 뿌림 (= 화면 흐름 상한에 닿는 배수). 옆 화면은 배달 모습 단계(DELIVERY_STAGE_AT)보다 이 규칙이 우선
## 그림이 없는 도형 조각의 낱개 자리 [종류 (sit 담 위 / stand 길가 / hang 빨래 → 마을마다 SIDE_PROP_KINDS), 조각 안 x (가운데), 발 캔버스 y].
## 그림이 있으면 manifest 항목의 자리 후보 (U4)
const SIDE_PROPS := [["sit", 168, 170], ["stand", 100, 181], ["hang", 328, 178]]
const SIDE_PROP_KINDS := { "v1": { "sit": "v1_cat", "stand": "v1_villager", "hang": "v1_laundry" },
	"v2": { "sit": "v2_bird", "stand": "v2_shopkeeper" }, "v3": { "sit": "v3_gull", "stand": "v3_fisher" } }
## 낱개 움직임 [방향 (1칸), 한 번 초]: 반 동안 0칸, 반 동안 1칸 (그림 한 장이라 1칸만 들썩). 움직임 줄이기면 안 움직임
const SIDE_PROP_MOTION := { "v1_cat": [Vector2(0, -1), 2.2], "v1_villager": [Vector2(0, -1), 0.9], "v1_laundry": [Vector2(1, 0), 1.4],
	"v2_shopkeeper": [Vector2(1, 0), 0.8], "v2_bird": [Vector2(0, -1), 0.6], "v3_gull": [Vector2(0, -1), 1.1], "v3_fisher": [Vector2(0, -1), 1.7] }
## 낱개 그림이 없을 때 도형 [크기, 색] (그림 크기 = 원본 × 0.2871쯤)
const SIDE_PROP_SHAPES := { "v1_cat": [Vector2(15, 13), Color(0.92, 0.62, 0.30)], "v1_villager": [Vector2(12, 26), Color(0.30, 0.45, 0.75)],
	"v1_laundry": [Vector2(50, 22), Color(0.95, 0.95, 0.98)], "v2_shopkeeper": [Vector2(12, 26), Color(0.55, 0.35, 0.25)], "v2_bird": [Vector2(11, 9), Color(0.55, 0.40, 0.28)],
	"v3_gull": [Vector2(14, 13), Color(0.96, 0.96, 0.96)], "v3_fisher": [Vector2(16, 20), Color(0.25, 0.40, 0.55)] }
const SIDE_PARCEL_SIZE := Vector2(7, 6)    ## 상자 그림이 없을 때 네모
## v11 U59 던지는 상자 그림 (그림 A5): parcel_0~3 = 날아가며 도는 4장 (같은 칸, 0 → 3 = 오른쪽으로 던질 때 앞으로 구름, 4장 = 반 바퀴),
## parcel_rest = 닿은 뒤 놓인 것. 다섯 장 중 하나라도 없으면 SIDE_PARCEL_SIZE 네모 (닿으면 사라짐)
const SIDE_PARCEL_DIR := "res://art/style/parcel/"
const SIDE_PARCEL_SPIN := 2.0           ## [초안] U59 한 번 던질 때 4장을 몇 번 돌려 쓰나 (2번 = 한 바퀴). 움직임 줄이기면 0번 그림만
const SIDE_PARCEL_REST := 0.4           ## [초안] U59 닿은 뒤 놓인 그림을 보이는 초
## v11 U60 한국어 글 칸 언어: ICU 줄 나누기 lw=phrase = 띄어쓰기에서만 줄바꿈 (빈 값 "ko"는 한글 글자 사이에서도 끊어 "그대 / 로니까"). main이 Label·Button마다
const KO_LINE_LANGUAGE := "ko-u-lw-phrase"
const SIDE_BOUNCE_SECONDS := 0.32       ## [아이디어] 달릴 때 트럭 1칸 통통 한 번 (반은 1칸 위). 움직임 줄이기면 끔
const SIDE_EXHAUST := Vector2(3, -6)    ## 배기구 = 트럭 그림 왼쪽 끝, 바퀴 바닥 줄에서 이만큼 (연기는 뒤·위로 퍼짐. 움직임 줄이기면 끔)
const SIDE_TAIL_LIGHT := Vector2(1, -16)   ## 빛줄기(속도 단계 3) 시작 = 트럭 왼쪽 끝, 바퀴 바닥 줄에서 이만큼
# --- v11 U3: 마을 3개 돌려쓰기 + 사이 구간, 지나가는 차, 회사 로고 ---
## 마을 [표지판 글자 번역 키, 그림 앞글자, 먼 층 (산/바다), 먼 마을, 바탕, 전환 바탕 이름 ("" = 사이 구간 들판과 같은 바탕이라 없음), U16 하늘, 길].
## 집 줄 = <앞글자>_row_1~SIDE_VILLAGE_ROWS, 앞쪽 = <앞글자>_front_1~2, 담 끝 = <앞글자>_cap, 전환 바탕 = <노선 사이 구간 앞글자>_mid_to_<전환>·…_mid_from_<전환> (파일이나 도형 색이 있을 때만)
## v11 U74 바다가 들어 있는 먼 층 그림 (어촌 v3_sea, 해안 c1_mountain): 이 그림으로 바뀌거나 이 그림에서 바뀔 땐 산·먼 마을 층을 겹쳐 녹이지 않고
## 앞 것이 진 뒤 뒤 것이 떠오름 (바다 위로 산이 비치지 않게)
const SIDE_SEA_ART := ["v3_sea", "c1_mountain"]
## v11 U76 바다 조각 위에 따로 그리는 배 (A9 가 배, art/style/side/sea_boat.png 43×25): 바다 그림 이름 → [[배 그림, 조각 안 x, 캔버스 y (위 끝)]].
## 바다 조각과 같이 흐르고 같이 녹음 (사이 구간 바꾸기). 그림에 이미 있는 수평선 배(x 60~85·405~425, y 40~55)와 섬보다 아래 = 가까운 바다, 먼 층 등대(x 255~275) 옆은 피함
const SIDE_SEA_BOATS := { "v3_sea": [["sea_boat", 190.0, 62.0]] }
const SIDE_BOAT_BOB_PX := 1.0        ## 배가 위아래로 흔들리는 칸 (움직임 줄이기면 0)
const SIDE_BOAT_BOB_SECONDS := 2.4   ## 한 번 오르내리는 초
const SIDE_VILLAGES := [
	["SIDE_VILLAGE_1", "v1", "v1_mountain", "v1_far", "v1_mid", "", "sky", "road"],      # 벚꽃 주택 골목 (바탕 = 들판)
	["SIDE_VILLAGE_2", "v2", "v1_mountain", "v2_far", "v2_mid", "v2", "sky", "road"],    # 읍내 상점가 (바탕 = 산울타리. 전환 바탕은 Codex가 그리는 중)
	["SIDE_VILLAGE_3", "v3", "v3_sea", "v3_far", "v3_mid", "sea", "sky", "road"],        # 바닷가 어촌 (먼 층 = 바다)
	["SIDE_VILLAGE_S1", "s1", "s1_mountain", "s1_far", "s1_mid", "", "s1_sky", "s1_road"],     # U15 주택가 (미국식 교외, 집이 빽빽함. 먼 층 = 먼 지붕·급수탑)
	["SIDE_VILLAGE_H1", "h1", "h1_mountain", "h1_far", "h1_mid", "", "h1_sky", "h1_road"],     # U15 고속도로 (바탕 = 논밭)
	["SIDE_VILLAGE_D1", "d1", "d1_mountain", "d1_far", "d1_mid", "d1", "d1_sky", "d1_road"],   # U16 도시 (시내 노선 두 번째 동네, 높은 건물. 전환 바탕 sgap_mid_to_d1·sgap_mid_from_d1)
	["SIDE_VILLAGE_C1", "c1", "c1_mountain", "c1_far", "c1_mid", "", "c1_sky", "c1_road"],     # U26 해안도로 (장거리 의뢰 coast, 그림 지시 11)
	["SIDE_VILLAGE_X1", "x1", "x1_mountain", "x1_far", "x1_mid", "", "x1_sky", "x1_road"],     # U26 사막 (desert)
	["SIDE_VILLAGE_N1", "n1", "n1_mountain", "n1_far", "n1_mid", "", "n1_sky", "n1_road"],     # U26 설산 고개 (snow)
	# v11 U91 새 마을 (A13·A13b, 집 줄 5장 + 이음 <앞글자>_join_row + 앞 층 2장). 하늘·먼 층·바탕·길은 그 노선 첫 마을 (s1·d1) 것을 같이 씀
	["SIDE_VILLAGE_S2", "s2", "s1_mountain", "s1_far", "s1_mid", "", "s1_sky", "s1_road"],     # 9 언덕 주택가
	["SIDE_VILLAGE_S3", "s3", "s1_mountain", "s1_far", "s1_mid", "", "s1_sky", "s1_road"],     # 10 학교 앞 골목 (큰 학교 A13c는 나중에 같은 이름으로)
	["SIDE_VILLAGE_S4", "s4", "s1_mountain", "s1_far", "s1_mid", "", "s1_sky", "s1_road"],     # 11 단풍길 주택가
	["SIDE_VILLAGE_D2", "d2", "d1_mountain", "d1_far", "d1_mid", "d1", "d1_sky", "d1_road"],   # 12 시장 거리 (전환 바탕은 d1과 같음: 주택가식 사이 구간 sgap 앞뒤에서만)
	["SIDE_VILLAGE_D3", "d3", "d1_mountain", "d1_far", "d1_mid", "d1", "d1_sky", "d1_road"],   # 13 역 앞 광장
	["SIDE_VILLAGE_D4", "d4", "d1_mountain", "d1_far", "d1_mid", "d1", "d1_sky", "d1_road"],   # 14 오피스 거리
	["SIDE_VILLAGE_D5", "d5", "d1_mountain", "d1_far", "d1_mid", "d1", "d1_sky", "d1_road"],   # 15 항구 창고 거리
]
## U16 동네마다 물류센터·주유소 조각 그림 (지금 지나는 동네 것. 그 그림 파일이 없거나 여기 없는 동네는 노선 것 → 시골 것)
const SIDE_VILLAGE_ART := { "d1": { "depot": "d_depot_row", "gas": "d_gas_row" } }
## U15 노선 (Trip.route_id) → 옆 화면 [지시서 v11 U15, 그림 약속]: villages = 차례로 되풀이하는 마을 (SIDE_VILLAGES 번호), rows = 마을 집 줄 조각 수,
## gap = 사이 구간 앞글자 (<gap>_row_1~gap_rows, 앞쪽 <gap>_front_1), gap_mid = 사이 구간 바탕, depot·gas = 물류센터·주유소 조각 (그림 파일이 없으면 시골 것 SIDE_DEPOT·SIDE_GAS),
## stop = 서는 곳 조각 수 (> 0이면 집 줄 <앞글자>_row_*는 문 없음, 서는 곳마다 <앞글자>_stop_1~stop 조각을 놓아 그 문에만 섬).
## v11 U91 다음 마을에 이음 그림 <앞글자>_join_row가 있으면 그 앞 사이 구간은 그 그림 (바탕 = 그 마을 바탕, 전환 바탕 없음). 없으면 gap 조각 (첫 마을로 돌아올 때)
const SIDE_ROUTE_VILLAGES := {
	"town": { "villages": [0, 1, 2], "rows": 5, "gap": "gap", "gap_rows": 3, "gap_mid": "v1_mid", "depot": "depot_row", "gas": "gas_row", "stop": 0 },
	"city": { "villages": [3, 9, 10, 11], "rows": 5, "gap": "sgap", "gap_rows": 2, "gap_mid": "s1_mid", "depot": "s_depot_row", "gas": "s_gas_row", "stop": 0 },   # U20: 2장 주택가만
	# U20: 3장 도시만 (사이 구간은 주택가 것을 빌림 → 바탕 sgap_mid_to_d1·from_d1). 도시 사이 구간 그림이 생기면 gap만 바꿈
	"downtown": { "villages": [5, 12, 13, 14, 15], "rows": 5, "gap": "sgap", "gap_rows": 2, "gap_mid": "d1_mid", "depot": "d_depot_row", "gas": "d_gas_row", "stop": 0 },
	"long": { "villages": [4], "rows": 4, "gap": "hgap", "gap_rows": 2, "gap_mid": "h1_mid", "depot": "h_depot_row", "gas": "h_gas_row", "stop": 2 },
	# U26 장거리 의뢰 지역 (LongJob.job_id → SIDE_LONG_JOBS). 길 숫자는 고속도로 것 (road), 사이 구간·물류센터·주유소도 고속도로 것을 빌림
	"coast": { "villages": [6], "rows": 4, "gap": "hgap", "gap_rows": 2, "gap_mid": "c1_mid", "depot": "h_depot_row", "gas": "h_gas_row", "stop": 2, "road": "long" },
	"desert": { "villages": [7], "rows": 4, "gap": "hgap", "gap_rows": 2, "gap_mid": "x1_mid", "depot": "h_depot_row", "gas": "h_gas_row", "stop": 2, "road": "long" },
	"snow": { "villages": [8], "rows": 4, "gap": "hgap", "gap_rows": 2, "gap_mid": "n1_mid", "depot": "h_depot_row", "gas": "h_gas_row", "stop": 2, "road": "long" },
}
## U26 장거리 의뢰 id (LongJob.offer·job_id) → 옆 화면 노선 키 (위 SIDE_ROUTE_VILLAGES). 모르는 id는 고속도로
const SIDE_LONG_JOBS := { "highway": "long", "coast": "coast", "desert": "desert", "snow": "snow" }
const LONG_THUMB_CROP := Rect2(0, 20, 480, 200)   ## U26 전화 창 작은 그림 = 옆 화면 캔버스의 이 칸 (하늘 위쪽은 잘라 냄)
const LONG_THUMB_WIDTH := 240.0                   ## 그 그림 폭 (1배, 창 배수만큼). 높이는 비율대로
## U26 [임시] 그림이 아직 없는 지역 앞글자 → [빌릴 앞글자, 색]: <앞글자>_* 파일이 없으면 고속도로(h1) 그림·manifest 자리를 이 색으로 곱해 그림.
## 그림 페인이 c1_* 등을 넣으면 (manifest 항목 포함) 그 그림을 그대로 씀 (코드 안 바꿈)
const SIDE_BORROW := {
	"c1": ["h1", Color(0.72, 0.88, 1.0)],    # 해안도로: 푸른 빛
	"x1": ["h1", Color(1.0, 0.78, 0.55)],    # 사막: 주황 빛
	"n1": ["h1", Color(0.80, 0.86, 0.98)],   # 설산 고개: 차가운 회청
}
const SIDE_STOP_DOOR_X := 240.0     ## U15 서는 곳 조각(휴게소·물류 창고) 그림이 없을 때 (manifest doors가 없을 때) 문 가운데 x
const COLOR_SIDE_STOP := Color(0.80, 0.80, 0.84)   ## U15 도형 휴게소·물류 창고 벽
const COLOR_SIDE_RAIL := Color(0.78, 0.80, 0.82)   ## U15 도형 고속도로 가드레일
const SIDE_VILLAGE_ROWS := 5
const SIDE_VILLAGE_FRONTS := 2
const SIDE_VILLAGE_PIECES := 6      ## [초안] 한 마을 집 줄 조각 수: 1배 약 2분 (6 × 480칸 ÷ 집 줄 약 24칸/초), 화면 흐름 3배면 40초
const SIDE_GAP_PIECES := 1          ## 사이 구간 조각 수 (gap_row_1~SIDE_GAP_ROWS 섞어서). 가운데에 표지판 [사용자 U3 답 (나): 2 → 1, 1배 약 20초]
## v11 U89 터널 (A14 조각 art/style/side/tunnel_*, U89 덧 A14b 둥근 아치 입구 → A14c 풀 언덕 + 아치로 바꿔 끼움: manifest y·h·"portal") [초안]:
## 터널 = 사이 구간을 SIDE_TUNNEL_PIECES조각 (입구 tunnel_in → 산 앞면 tunnel_face × (조각 수 − 2) → 출구 tunnel_out)으로 늘린 것. 사이 구간이라 문·물류센터·서는 곳이 안 놓임.
## 바깥에서는 입구 구멍 → 기둥 뒤로 사라짐, 트럭 앞이 기둥에 닿으면 어두워지고 가장 진할 때 화면 전체가 터널 안 그림 (tunnel_inside·tunnel_road·tunnel_front)으로 바뀜.
## 출구 조각에 닿으면 다시 어두워지며 바깥 그림 (출구 기둥 뒤에서 나옴).
## U89 덧 4 (A14f 나+): 입구 조각이 화면에 다 들어오면 그림 땅 (카메라)이 멈추고 트럭만 구멍으로, 안 장면은 SIDE_TUNNEL_INSIDE_SECONDS초 뒤 나옴 (어두울 때 땅을 출구로 건너뜀),
## 출구 조각이 서 있는 화면에서 트럭이 나와 평소 자리에 오면 카메라가 다시 따라감 (SideView.view_travel). 산 앞면 (가운데 조각)은 안 그림
## 놓는 곳 (U89 덧 3 사용자: 시골·장거리에만, 도시·주택가 0): SIDE_TUNNEL_ROUTES 노선 이음 중 사이 구간 그림이 없는 노선 (장거리 hgap = 도형이던 곳)은 이음마다,
## 시골은 SIDE_TUNNEL_EVERY번째 이음마다 (SIDE_TUNNEL_AT번째). 노선이 바뀌는 이음은 한쪽이 SIDE_TUNNEL_ROUTES면 늘 (그림은 그쪽 것: 시골 → 주택가 출구도 시골 언덕·둘레).
## 터널 그림 (tunnel_in·tunnel_out)이 없으면 터널 없음 (예전 사이 구간 그대로)
const SIDE_TUNNEL := { "in": "tunnel_in", "inside": "tunnel_inside", "out": "tunnel_out", "road_in": "tunnel_road_in", "road": "tunnel_road", "road_out": "tunnel_road_out",
	"front_in": "tunnel_in_front", "front": "tunnel_front", "front_out": "tunnel_out_front", "face": "tunnel_face",
	"rim_in": "tunnel_in_%s", "rim_out": "tunnel_out_%s" }   ## 조각 이름 (집 줄·길·앞 층, 둘레는 %s = SIDE_TUNNEL_RIM 값)
const SIDE_TUNNEL_THEME := { "desert": "desert", "snow": "snow" }   ## U89 덧 A14c 노선 → 언덕 그림 tunnel_<값>_in·_in_front·_face·_out·_out_front (모래·눈 언덕, 자리 숫자 같음. 없으면 풀 언덕)
const SIDE_TUNNEL_ROUTES := ["town", "long", "coast", "desert", "snow"]   ## U89 덧 3 터널을 놓는 노선 (주택가 city·도시 downtown은 안 놓음: "도시에는 터널이 거의 없으니까")
const SIDE_TUNNEL_RIM := { "town": "", "long": "", "coast": "", "desert": "", "snow": "" }   ## 노선 → 입구·출구 둘레 tunnel_in_<둘레>·tunnel_out_<둘레> ("" = 둘레 없음). U89 덧 4 A14f (나+): 산 자락이 입구·출구 조각 안에 다 있어 둘레 안 씀
## manifest "portal"이 없을 때 입구·출구 자리 (조각 안 x, A14b): wall = 머리벽이 시작 (입구)·끝나는 (출구) 칸 (앞 층 노선 그림은 그 안쪽을 잘라 냄),
## hole = 아치 구멍 [왼쪽, 오른쪽) → 입구 기둥 = hole 오른쪽 ~ 조각 끝, 출구 기둥 = 조각 처음 ~ hole 왼쪽 (트럭·러닝하는 사람이 그 뒤로 사라짐)
const SIDE_TUNNEL_PORTAL := { "in": { "wall": 296, "hole": [305, 425] }, "out": { "wall": 185, "hole": [55, 175] } }   # U89 덧 4 A14f 숫자
const SIDE_TUNNEL_PIECES := 3       ## [초안] 터널 사이 구간 조각 수 (입구 + 안 + 출구). U89 덧 4: 안 장면 길이는 땅이 아니라 SIDE_TUNNEL_INSIDE_SECONDS (빠르면 출구 앞에서 땅을 붙잡음)
const SIDE_TUNNEL_INSIDE_SECONDS := 20.0   ## [초안] v11 U112 12 → 20 (넓은 화면 터널, 사용자 2026-12-01). U89 덧 4 덧붙임: 터널 안 장면 진짜 초 (흐름 배수와 상관없이). 다 되면 땅이 출구 앞이 아니어도 나오고, 가장 어두울 때 땅을 출구로 건너뜀
const SIDE_TUNNEL_HOLD_MAX := 1600.0     ## [초안] U112 안 장면 20초에 맞춰 760 → 1600 (103 × 20.6 − 560 ≈ 1560). U89 덧 4: 안 장면 동안 트럭 앞을 출구 조각 앞에 붙잡아 둘 땅 칸 한도 (흐름 3배 + 구간 맞춤 땅 103칸/초 × 12.6초 − 안 그림 땅 560칸 ≈ 740). 넘으면 놓음 (확인 도우미가 진행을 크게 옮길 때 갇히지 않게)
const SIDE_TUNNEL_STOP_EASE := 48.0       ## [초안] U89 덧 4: 입구 조각이 화면에 다 들어오면 그림 땅 (카메라)이 이 칸 앞에서부터 부드럽게 멈추고 (트럭만 구멍으로), 출구에서는 트럭이 평소 자리 이 칸 앞에 오면 다시 따라감
const SIDE_TUNNEL_RUN_SECONDS := 3.0     ## [초안] v11 U112 넓은 화면: 입구 조각 오른쪽 끝이 화면 오른쪽 끝에 닿아 화면이 멈춘 뒤 트럭만 속도를 올려 구멍까지 가는 진짜 초 (폭과 상관없이. 땅이 더 빨리 닿으면 그대로)
const SIDE_TUNNEL_EVERY := 3        ## [초안] 그 밖 노선은 마을 이음 이 번에 한 번 (시골이면 한 바퀴에 한 번)
const SIDE_TUNNEL_AT := 1           ## [초안] 그 묶음에서 몇 번째 이음 (0부터. 시골 1 = 읍내 → 어촌, 바다로 넘어가는 빈 하늘 구간)
const SIDE_TUNNEL_DIM := 0.7        ## [초안] U89 덧 2: 0.45 → 0.7. 트럭 앞이 입구·출구 기둥에 닿을 때 옆 화면이 어두워지는 가장 진한 정도 (0~1, 완전 검정 아님)
const SIDE_TUNNEL_DIM_SECONDS := 1.2   ## [초안] 어두워졌다 밝아지는 진짜 초 (U89 덧 2: 0.3 → 1.2 천천히. 가장 어두운 반쯤에 바깥 ↔ 안 그림을 바꿈. 움직임 줄이기면 없음)
const COLOR_TUNNEL_DIM := Color(0.02, 0.02, 0.05)   ## 어두워지는 색
const SIDE_GAP_ROWS := 3
const SIDE_GAP_MID := "v1_mid"      ## 사이 구간 바탕 (들판). 다음 마을로 들어가는 마지막 조각 = gap_mid_to_<전환>, 앞 마을에서 나오는 첫 조각 = gap_mid_from_<전환>.
                                    ## 조각 하나에 둘 다 필요하면 (2번 → 바닷가) 들어가는 쪽이 사이 구간, 나오는 쪽은 그 마을 마지막 조각 바탕으로
const SIDE_GAP_FRONT := "gap_front_1"
const SIDE_SIGN := "sign_green"
const SIDE_SIGN_BOARD := Rect2(0.06, 0.125, 0.88, 0.23)   ## 표지판 그림 안 초록 판 안쪽 (그림 크기에 대한 비율, 게임 sign_green.png 35x56의 x 2~32·y 7~19). 마을 이름 글자(글자 층)가 여기
const SIDE_SIGN_DROP := 3.0         ## 표지판 기둥 아래 끝 = cap_bottom + 이만큼 (보도 위. 그림 페인 확인 그림과 같음)
const SIDE_SIGN_TEXT_ZOOM := 2      ## 표지판 판 위 글자는 큰 운전 화면 이 배수 이상에서만 (작은 창·1배는 너무 작음) [사용자 U3 답]
## 표지판이 트럭을 지나간 뒤 화면 위쪽 가운데에 다음 마을 이름 (글자 층, 작은 창에서도) [사용자 U3 답, 숫자는 초안]
const SIDE_BANNER_SECONDS := 2.0    ## 떠 있는 진짜 초
const SIDE_BANNER_FADE := 0.3       ## 처음·끝 페이드 초 (움직임 줄이기면 페이드 없이)
const SIDE_BANNER_FONT := 24        ## 글자 크기 (1배. 글자 배수만큼)
const SIDE_BANNER_Y := 54.0         ## 글자 가운데 캔버스 y (하늘. 왼쪽 위 돈·배수 줄과 위 트럭 탭 아래)
const SIDE_SIGN_SHAPE := Vector2(36, 57)   ## 표지판 그림이 없을 때 (원본 126x199 × 0.2871)
const SIDE_SIGN_FONT_MAX := 14      ## 표지판 글자 1배 크기 (판에 안 들어가면 줄임, 가장 작게 SIDE_SIGN_FONT_MIN)
const SIDE_SIGN_FONT_MIN := 6
const SIDE_CAP_SHAPE := Vector2(16, 26)    ## 담 끝 그림이 없을 때
const COLOR_SIDE_SIGN := Color(0.10, 0.45, 0.25)
const COLOR_SIDE_CAP := Color(0.62, 0.58, 0.62)
## 도형 색 (그림이 없을 때도 마을·바다가 바뀌는 게 보이게): 그림 이름 → 색
const SIDE_SHAPE_COLORS := { "v3_sea": Color(0.22, 0.50, 0.86), "v2_far": Color(0.62, 0.50, 0.46), "v3_far": Color(0.42, 0.60, 0.70),
	"v2_mid": Color(0.58, 0.72, 0.40), "v3_mid": Color(0.80, 0.76, 0.56), "gap_mid_to_sea": Color(0.66, 0.74, 0.46), "gap_mid_from_sea": Color(0.66, 0.74, 0.46),
	# U15 주택가 (잔디 바탕, 먼 지붕) · 고속도로 (논밭, 넓은 하늘, 진한 아스팔트)
	"s1_sky": Color(0.46, 0.68, 0.94), "s1_mountain": Color(0.58, 0.46, 0.46), "s1_far": Color(0.66, 0.60, 0.56), "s1_mid": Color(0.46, 0.70, 0.36),
	"s1_road": Color(0.36, 0.36, 0.40), "s1_front_1": Color(0.40, 0.66, 0.30), "s1_front_2": Color(0.40, 0.66, 0.30),
	"h1_sky": Color(0.54, 0.76, 0.98), "h1_mountain": Color(0.40, 0.50, 0.62), "h1_far": Color(0.56, 0.66, 0.40), "h1_mid": Color(0.70, 0.74, 0.36),
	"h1_road": Color(0.30, 0.30, 0.34), "h1_front_1": Color(0.56, 0.64, 0.30), "h1_front_2": Color(0.56, 0.64, 0.30),
	# U16 도시 (회색 하늘빛, 먼 빌딩, 보도블록 바탕) + 주택가 ↔ 도시 전환 바탕
	"d1_sky": Color(0.56, 0.66, 0.82), "d1_mountain": Color(0.46, 0.50, 0.60), "d1_far": Color(0.58, 0.60, 0.66), "d1_mid": Color(0.70, 0.68, 0.64),
	"d1_road": Color(0.28, 0.28, 0.32), "d1_front_1": Color(0.62, 0.60, 0.58), "d1_front_2": Color(0.62, 0.60, 0.58),
	"sgap_mid_to_d1": Color(0.58, 0.68, 0.50), "sgap_mid_from_d1": Color(0.58, 0.68, 0.50) }
const COLOR_SIDE_TOWER_V := { "d1": [Color(0.62, 0.66, 0.74), Color(0.78, 0.72, 0.64), Color(0.54, 0.58, 0.64), Color(0.84, 0.82, 0.78), Color(0.66, 0.60, 0.70)] }   ## U16 도형 높은 건물 벽 (이 동네 집 줄은 집 대신 건물)
const SIDE_TOWER_HEIGHTS := [92.0, 70.0, 84.0, 62.0, 88.0]   ## U16 도형 건물 높이 (집 자리 i + 조각 섞기 번호로 고름. 집 줄 도형 높이 102 − 바닥 6 안)
const COLOR_SIDE_WINDOW := Color(0.86, 0.92, 0.98, 0.85)   ## U16 도형 건물 창
const COLOR_SIDE_HOUSE_V := { "v2": [Color(0.74, 0.40, 0.30), Color(0.82, 0.52, 0.38)], "v3": [Color(0.96, 0.96, 0.94), Color(0.90, 0.92, 0.95)],   ## 2번 벽돌 가게, 3번 흰 벽
	"s1": [Color(0.96, 0.78, 0.80), Color(0.70, 0.84, 0.96), Color(0.98, 0.90, 0.60), Color(0.74, 0.90, 0.74), Color(0.86, 0.78, 0.96)] }   ## U15 주택가 색색 집
const COLOR_SIDE_ROOF_V := { "v2": Color(0.86, 0.42, 0.22), "v3": Color(0.20, 0.32, 0.62), "s1": Color(0.36, 0.34, 0.40) }
const COLOR_SIDE_TREE := Color(0.26, 0.50, 0.24)   ## 도형 사이 구간: 나무
## 지나가는 차 [초안]: 종류 (그림 이름) → [자기 배수, 뽑기 무게, 도형 크기, 도형 색]. 위쪽 차선 (바퀴 바닥 = 길 숫자 wheel_y_pass), 우리 트럭보다 먼저 그림 (우리 바퀴 안 가림)
const SIDE_PASSERS := {
	"bicycle": [0.35, 3, Vector2(45, 45), Color(0.30, 0.62, 0.45)],     # v11 U78 자기 빠르기 (땅에 대해, SIDE_SELF_PASSERS). U81 0.8 → 0.35 [초안]: ×1에서 −6칸/초로 거의 멈춰 떨려 보여서 → −19.5칸/초
	"cultivator": [0.2, 2, Vector2(92, 42), Color(0.78, 0.22, 0.18)],   # U81 0.5 → 0.2 [초안] (×1에서 −24칸/초). 시골만 (SIDE_PASSER_ROUTES)
	"rival_truck": [1.6, 2, Vector2(74, 42), Color(0.20, 0.62, 0.62)],
}
## v11 U78 스스로 가는 지나가는 차: 자기 빠르기 = 배수 × SIDE_PASS_PX 칸/초 (땅에 대해). 화면 빠르기 = 그것 − 지금 땅이 흐르는 칸/초 (Road.flow × SIDE_PASS_PX, 3배 상한 그대로)
##   → 땅보다 빨리 뒤로 빨려 가지 않음 (U3 식은 우리 진짜 배수를 상한 없이 빼서 ×3 넘으면 길보다 빨리 뒤로 감). 라이벌 트럭·보조 트럭은 U3·U48 식 그대로
const SIDE_SELF_PASSERS := ["bicycle", "cultivator"]
## v11 U81 지나가는 차가 나오는 노선 (Trip.route_id. 없는 종류는 어디서나): 경운기는 시골만 (주택가·도시는 자전거·라이벌·보조 트럭)
const SIDE_PASSER_ROUTES := { "cultivator": ["town"] }
## v11 U78 바퀴 [그림 칸 가운데 x, y, 바큇살 반지름] [초안] (그림에서 잼). 바큇살 = 굴러간 칸 ÷ SIDE_WHEEL_R만큼 돎 (움직임 줄이기면 멈춤). 그림 담당이 바퀴 프레임을 주면 바꿈
const SIDE_WHEELS := { "truck": [[18.4, 37.0, 2.5], [56.2, 37.0, 2.5]], "bicycle": [[8.75, 35.3, 5.5], [35.6, 35.3, 5.5]], "cultivator": [[18.0, 33.5, 3.5], [68.0, 33.0, 4.5]] }
const SIDE_WHEEL_R := { "truck": 5.8, "bicycle": 7.3, "cultivator": 6.0 }   ## 구르는 빠르기용 바퀴 반지름 (칸)
const COLOR_SIDE_SPOKE := { "truck": Color(0.22, 0.20, 0.24), "bicycle": Color(0.55, 0.55, 0.62), "cultivator": Color(0.24, 0.20, 0.22) }
const SIDE_SPIN_MAX := 9.0          ## 바큇살 도는 빠르기 상한 (라디안/초). 빠르면 프레임마다 건너뛰어 거꾸로 도는 것처럼 보여서
const SIDE_SHADOW_ALPHA := 0.28     ## v11 U78 차 밑 그림자 (바퀴 바닥 줄부터 2줄, 차 폭의 88%)
const SIDE_TILLER_EXHAUST := Vector2(79, 15)   ## 경운기 배기 연기가 나오는 칸 (그림 안)
const SIDE_TILLER_PUFF_SECONDS := 0.9          ##   연기 한 덩이가 오르며 사라지는 초 (세 덩이)
const SIDE_HELPER_MULT := 1.0       ## [초안] 보조 트럭 (반대 차선, 왼쪽으로) 자기 배수. 그림 = 우리 트럭 그림 뒤집어서 + 우리 로고
const SIDE_HELPER_CHANCE := 0.35    ## [초안] 보조 트럭을 샀으면 지나가는 차 중 이만큼이 보조 트럭
const SIDE_PASS_EVERY := Vector2(6, 16)   ## [초안] 차가 다 지나간 뒤 다음 차까지 진짜 초 (사이 무작위)
const SIDE_PASS_LIFT := 8.0          ## 다듬기 5 ㄴ: 지나가는 차(라이벌 트럭 등) 바퀴를 길 숫자 wheel_y_pass보다 이만큼 위 = 아스팔트 먼 가장자리 차선
                                     ##   (rec48: 199면 우리 바퀴 211과 12칸 차이라 같은 줄에서 뚫고 지나가 보임 → 191 = 아스팔트 윗줄 188 + 3)
const SIDE_PASS_PX := 30.0          ## 배수 1 = 이만큼 칸/초 (1배 땅 빠르기쯤). 화면 빠르기 = (그 차 배수 − 우리 진짜 배수) × 이것 (3배 상한 없음)
const SIDE_PASS_STAY := 30.0        ## v11 U84 [초안] 머무는 시간 상한: 라이벌 트럭은 우리가 달릴 때 화면 너비를 이 (달린) 초 안에 지나는 빠르기 이상 우리와 차이 남
##   (그 회사 매출이 우리와 아주 가까워도. 땅보다 빨리 뒤로는 안 감 → ×1쯤이면 느린 회사는 모두 서 있는 것처럼). U86: 우리가 서도 라이벌은 안 섬. U48 SIDE_PASS_MIN 0.2배 (6칸/초) 대신
## v11 U90 도시 인도 러닝하는 사람 (A15 그림 art/style/side/runner_*.png = 가로 띠 SIDE_RUNNER_FRAMES칸, 오른쪽으로 뜀, 칸 맨 아래 줄 = 발) [초안].
## 들러리 (U86): 우리 트럭이 서도 늘 자기 빠르기 = 시골 경운기와 같은 상수 (SIDE_PASSERS[SIDE_RUNNER_PACE][0] × SIDE_PASS_PX). 앞 층 (인도)과 같이 흐름
const SIDE_RUNNERS := ["runner_w1", "runner_w2", "runner_m1", "runner_m2"]   ## 넷 중 무작위 (여자 2·남자 2)
const SIDE_RUNNER_FRAMES := 8       ## 띠 한 장 칸 수 (A15 runners.json)
const SIDE_RUNNER_FPS := 12.0       ## [초안] 칸 넘김 (A15 fps_hint. 움직임 줄이기면 0번 칸 그대로)
const SIDE_RUNNER_PACE := "cultivator"   ## 자기 빠르기 = 이 지나가는 차와 같은 값 (사용자: "속도는 시골 경운기 정도")
const SIDE_RUNNER_ROUTES := ["downtown"]  ## 도시 노선에서만 (옆 화면 지금 노선 route_now)
const SIDE_RUNNER_FOOT_Y := 261.0   ## [초안] 발 닿는 줄 (캔버스). 도시 인도 219~262, 벤치·화분·가로등 밑동 257 → 그보다 앞을 뛰어 물건 위에 그려도 앞을 지나는 것으로 읽힘
const SIDE_RUNNER_PAIR := 0.4       ## [초안] 한 번에 두 명일 확률 (아니면 한 명)
const SIDE_RUNNER_PAIR_GAP := Vector2(24, 64)   ## [초안] 두 명이면 뒷사람과 칸 거리 (사이 무작위)
const SIDE_RUNNER_SIZE := Vector2(28, 42)   ## 그림이 없을 때 도형 크기
const COLOR_SIDE_RUNNER := Color(0.90, 0.45, 0.55)   ## 그림이 없을 때 도형 색
## 나오는 간격은 지나가는 차와 같은 규칙: 다 지나간 뒤 SIDE_PASS_EVERY 사이 무작위 진짜 초
## v11 U55·U57 회사 로고 15개 (그림 담당 A4, scripts/ui/logos.gd): art/style/logos/logo_NN.png 24칸 (NN = 번호 + 1). 48칸 그림은 안 씀 (사용자: 선이 너무 얇다),
## 큰 자리(고르는 화면·[설정]·순위표)는 24칸을 정수배로.
## 우리 회사 = GameState.logo (고르는 화면·[설정]). 옛 로고 64장은 art/inbox/logos_old
const LOGO_DIR := "res://art/style/logos/"
## 장마다 라이벌 ↔ 로고 번호 0~14 [초안: 그림 담당 보고의 어울리는 이름 짝 — 거북이특송 ↔ 거북이, 골목택배 ↔ 토끼 …]. rural = 시골 라이벌 RIVAL_0~9
## U57 A4에서 소재가 바뀐 6 우산·7 얼룩소·14 포도송이: 초록상자 ↔ 포도 (산지직송), 큰바위운송 ↔ 소, 바람길물류·푸른퀵 ↔ 우산 (비바람에도) 그대로,
## 도시 블루라인물류 고래 → 우산 (하늘색), 스카이택배 열기구 → 별똥별 (하늘)
## (길 라이벌 트럭 SIDE_RIVAL·게시판 포스터), suburb·downtown = json rival_names 순서 (U48 길 라이벌·순위표). 장 안에서 안 겹침.
## 내 로고와 같은 칸 하나는 Logos.of_chapter가 그 장에서 안 쓰는 번호 중 앞 것으로 바꿈 (= 내 것을 뺀 14개만 씀)
const RIVAL_LOGOS := {
	"rural": [0, 1, 14, 7, 13, 9, 4, 5, 6, 3],
	"suburb": [10, 6, 2, 8, 5],
	"downtown": [11, 2, 12, 6, 5, 3, 13, 9],
}
const LOGO_GRID_COLUMNS := 5        ## U55 고르는 창 격자 (15개 = 5 × 3)
const LOGO_CELL_SCALE := 0.75       ##   격자 칸 = 24칸 로고 × 2 × (창 배수 × 이것, 내림, 최소 1) (U55 48칸 그림 때와 같은 크기, U57 24칸 짝수배)
const LOGO_PREVIEW_SCALE := 3.0     ##   트럭 미리보기 정수배 = 창 배수 × 이것 (내림, 최소 1. rec55: 2.5면 960×540에서 1배라 로고가 안 보임)
const LOGO_ROW_PX := 24.0           ##   순위표·[설정] 줄의 로고 칸 (24칸 그림, 창 배수의 정수배)
## v11 U84 라이벌 트럭 (길 라이벌·넘은 회사 모두) 자기 빠르기 = 우리 달리는 땅 빠르기 × (그 회사 Company.rival_sales ÷ 내 Company.hourly_sales), 이 사이로 자름 (그림만).
## 아래 0 = 안 자름 (훌쩍 넘은 회사는 거의 서 있어 땅과 같이 휙 뒤로, 땅보다 빨리는 안 감). 위 3 [초안] = 훨씬 버는 회사가 한 번에 휙 사라지지 않게 (U48 0.6 ~ 1.6, 넘은 회사 고정 0.25 없앰)
const SIDE_RIVAL_RATIO := Vector2(0.0, 3.0)
const SIDE_SURGE_PX := 45.0         ## U48 강화 성공 뒤 첫 HOOK_SECONDS초: 길 라이벌 트럭과 거리가 이만큼 칸/초 더 좁혀짐
const SIDE_OVERTAKE_WAIT := 1.0     ## U48 넘은 회사가 생기면 다음 차를 이 초 안에 (길이 비었을 때)
const SIDE_RIVAL := 0               ## 시골 맵 라이벌 = 순위 제일 낮은 회사 (거북이특송): 라이벌 트럭·게시판 라이벌 포스터
## 로고 그림이 없을 때 회사 색 네모 [초안]
const COMPANY_COLORS := { -1: Color(0.95, 0.60, 0.20), 0: Color(0.40, 0.62, 0.36) }
const COLOR_COMPANY_OTHER := Color(0.55, 0.55, 0.60)
## 로고 자리 (도형 트럭·포스터 그림이 없을 때, 그림 안 [x, y, w, h]. 그림은 manifest <그림>.logo). 로고는 이 안 가운데에 정수배 (안 들어가면 1/2, 1/3…), 늘 nearest
const SIDE_SHAPE_TRUCK_LOGO := Rect2(9, 6, 30, 24)   ## 도형 트럭 짐칸 가운데 (U57: 짐칸 = Truck.body_shapes 44 × (1 − 0.32) × 22 를 1.6배 = 47.9 × 35.2, 가운데 24, 17.6)
## v11 U57 트럭 그림의 짐칸 옆면 (그림 안 [x, y, w, h] = 앞뒤 세로 갈빗대·위아래 테 안쪽 판, 픽셀로 잼). 사용자 "로고 트럭에 정가운데 배치 신경 써 줘":
## 그림이 있으면 로고 자리 = 이 판 (로고는 보이는 칸 기준 판 가운데, 보조 트럭은 뒤집어). manifest truck.logo·rival_truck.logo는 판 가운데에서
## 1.5칸 오른쪽(truck은 1칸 위로도) 비껴 있어 트럭엔 안 씀. 그림이 바뀌면 다시 잼 (check_logo ⑧이 판 둘레 색으로 맞는지 봄)
const SIDE_TRUCK_PANEL := { "truck": Rect2(3, 5, 39, 23), "rival_truck": Rect2(3, 4, 42, 20) }
## v11 U23 졸업 스티커 (트럭 짐칸 옆 로고 자리 양 옆, 캔버스 칸). 그림은 아트 때 [초안]
const SIDE_STICKER_SIZE := 10.0   ## U24 5 → 10 (2배: 녹화에서 너무 작음). 로고 양옆 한 줄에 2칸씩
const SIDE_STICKER_GAP := 1.0
const COLOR_STICKER_EDGE := Color(0.12, 0.12, 0.14)   ## 스티커 테두리 (perfect가 아니면)
const COLOR_STICKER_GOLD := Color(1.00, 0.82, 0.25)   ## perfect (세 줄 다 프로토) 테두리
const STICKER_TWINKLE_SECONDS := 0.8                   ## perfect 반짝이 점 깜빡임 한 번 (진짜 초)
const STICKER_COLORS := {   ## Setting.graduation 종류 → 스티커 안 색
	"speed3": Color(0.35, 0.75, 1.00), "own3": Color(0.45, 0.90, 0.50), "special_speed2": Color(0.80, 0.50, 1.00),
	"build": Color(1.00, 0.60, 0.25), "junk3": Color(1.00, 0.62, 0.80),
}
## 2번 마을 게시판 (manifest v2_row_4 "board"가 없을 때 = 그림 없는 도형 조각, 조각 안 x·캔버스 y [x, y, w, h])
const SIDE_BOARD := { "v2_row_4": Rect2(258, 128, 32, 32) }
const SIDE_POSTER_SHAPES := { "poster_small": Vector2(14, 12), "poster_big": Vector2(20, 18) }   ## 포스터 그림이 없을 때 (원본 × 0.2871)
## v11 U60 포스터 로고는 이 배 이상일 때만 (작은 종이 = 정수배만: 1/3배로 줄이면 뭉개짐. 로고가 1배로 안 들어가면 작은 종이는 로고 없음).
## 큰 종이는 1배가 안 들어가 (로고 보이는 칸 18~24, 자리 15×11) 1/2배 그대로
const SIDE_POSTER_LOGO_MIN := { "poster_small": 1.0 }
const SIDE_POSTER_TOP_RANK := 3     ## [초안] 우리 순위가 1~이 안이면 우리 포스터가 큰 종이·맨 위, 아니면 (창업 전 포함) 라이벌 것이 크게 위
const COLOR_POSTER := Color(0.96, 0.94, 0.86)
const COLOR_SIDE_DASH := Color(0.95, 0.93, 0.88)
const COLOR_SIDE_CURB := Color(0.72, 0.70, 0.66)    ## 도형 길: 아스팔트 위아래 연석
const COLOR_SIDE_HOUSE := [Color(0.95, 0.89, 0.76), Color(0.93, 0.82, 0.66), Color(0.88, 0.86, 0.80), Color(0.96, 0.84, 0.80), Color(0.86, 0.80, 0.70)]   ## 조각 번호대로
const COLOR_SIDE_ROOF := Color(0.86, 0.42, 0.22)
const COLOR_SIDE_FENCE := Color(0.52, 0.34, 0.20)
const SIDE_FENCE_EVERY := 40.0          ## 도형 앞쪽: 울타리 기둥 간격 (480을 나눠 떨어지게)

# --- v11 U27 택배 보관함 (도형 먼저. 숫자는 [초안]) ---
const BOX_KINDS := ["brown", "blue", "gold"]   ## 보관함 상자 줄 차례 (Box.count 키). 분실물은 따로 (lost)
const BOX_ROW_SIZE := Vector2(52, 40)          ## 상자 줄 그림 하나 (1배, 창 배수만큼)
const BOX_STAGE_SIZE := Vector2(96, 76)        ## 여는 상자 그림 (가운데 큰 것)
const BOX_SHAKE_SECONDS := 0.45                ## 여는 연출 ①: 흔들림 (움직임 줄이기면 0)
const BOX_SHAKE_PX := 3.0                      ##   흔들림 폭 (그림 칸)
const BOX_SHAKE_HZ := 14.0                     ##   흔들림 빠르기
const BOX_LID_SECONDS := 0.3                   ## ②: 뚜껑이 열림
const BOX_ITEM_SECONDS := 0.15                 ## ③: 내용 줄이 하나씩 나오는 간격
const BOX_GRID := Vector2i(10, 10)             ## U30 보관함 인벤토리 칸 (가로 × 세로 = 상자 100칸)
const BOX_CELL := 14.0                         ## U30 칸 한 변 (캔버스 칸, 캔버스 정수배만큼 키움 → 2배 화면에서도 창이 캔버스 안). 상자 그림 16×16의 그린 곳 12칸 + 위아래 1칸
const BOX_CELL_GAP := 1.0                      ##   칸 사이
const BOX_CELL_PAD := 1.5                      ##   칸 안 여백 (상자·묶음 그림)
const BOX_STACK_GAP := 4.0                     ##   위 "가진 것" 묶음 줄과 상자 칸 사이
const BOX_STACKS := ["ticket", "spare", "call"]   ## U30 묶음 칸 차례: 돌리기 무료권·스페어 엔진·명장 호출권
const BOX_COUNT_SIZE := 6                      ##   묶음 칸 오른쪽 아래 수 글자 (캔버스 칸)
const BOX_FLY_WAIT := 0.5                      ## U30 내용 줄이 다 나온 뒤 묶음 칸으로 날아가기까지 (진짜 초)
const BOX_TIP_SECONDS := 2.5                   ## U35 첫 상자 안내 줄이 있으면 칸 위 결과를 이만큼 더 띄움 (읽을 시간)
const BOX_TIP_WIDTH := 170.0                   ##   안내 줄 폭 (패널 단위, 넘치면 줄바꿈)
const BOX_FLY_SECONDS := 0.45                  ##   날아가는 시간
const BOX_SHOW_LINES := 4                      ## U30 칸 위 내용 줄·안내 줄에 보이는 줄 수 (다 열기로 많으면 마지막 줄 "…외 N개")
const COLOR_BOX_CELL := Color(0.16, 0.16, 0.20)   ## U30 칸 바탕
const COLOR_BOX_STACK := { "ticket": Color(0.98, 0.84, 0.36), "spare": Color(0.62, 0.66, 0.72), "call": Color(0.88, 0.30, 0.28) }   ## 묶음 그림
const BOOK_GRID := Vector2i(5, 4)              ## U31 택배 도감 칸 (물건 20종)
const BOOK_CELL := Vector2(26, 29)             ## U31 도감 칸 한 개 (캔버스 칸, 캔버스 정수배만큼)
const BOOK_PIC := Vector2(16, 16)              ##   물건 그림 (art/style/book/<id>.png 16×16 1:1)
const BOOK_PIC_AT := Vector2(5, 1)             ##   칸 안 그림 자리
const BOOK_STAR := 4.0                         ##   단계 별 한 개
const BOOK_STAR_Y := 19.0                      ##   별 줄 (칸 위에서)
const BOOK_BAR_Y := 25.5                       ##   다음 단계까지 막대 (칸 위에서)
const BOOK_ART_DIR := "res://art/style/book/"  ## U31 물건 그림 폴더 (없으면 도형). 인벤토리 상자 칸도 여기 box_<종류>.png (없으면 BoxPicture 도형)
const BOX_ART := Vector2(16, 16)                ## 상자 칸 그림 1:1 (칸보다 커서 가운데 맞춤, 넘치는 곳은 그림 가장자리 투명)
const BOX_ART_LID := 7                          ## 여는 상자 (가운데 큰 것)도 같은 그림을 정수배로: 위 7줄 = 뚜껑 (들리며 기울어짐), 나머지 = 몸
const BOOK_BUMP_SECONDS := 0.9                 ## U31 "도감 +1"이 보였다 흐려지며 사라지는 진짜 초 (v11 U60 머리 글 자리, 안 떠오름)
const COLOR_BOOK_SHADOW := Color(0.05, 0.05, 0.07, 0.75)   ## U31 안 모은 물건 그림자
const COLOR_BOOK_BAR := Color(0.45, 0.78, 0.98)            ## U31 다음 단계까지 막대
const COLOR_BOX := { "brown": Color(0.72, 0.52, 0.32), "blue": Color(0.78, 0.62, 0.42), "gold": Color(0.95, 0.76, 0.22), "lost": Color(0.70, 0.66, 0.78) }   ## 상자 몸
const COLOR_BOX_TAPE := { "brown": Color(0.86, 0.74, 0.52), "blue": Color(0.25, 0.52, 0.95), "gold": Color(1.0, 0.95, 0.70), "lost": Color(0.92, 0.92, 0.95) }   ## 테이프 띠
const COLOR_BOX_EMPTY := Color(0.36, 0.36, 0.40)   ## 그 종류가 0개면 상자 그림을 이 색으로 (흐리게)

# --- v11 U28 지도 (도형 먼저. 자리·크기는 [초안], 그림 페인 지도가 오면 맞춤) ---
const MAP_CANVAS := Vector2(480, 270)          ## 지도 그림 크기 (art/style/world_map.png. 창 배수만큼 키움)
const MAP_ART := "res://art/style/world_map.png"
const MAP_SEAL_DIR := "res://art/style/"       ## seal_rural·seal_suburb·seal_downtown·seal_locked·seal_unknown·seal_here.png (없으면 도형)
const MAP_SEALS := { "rural": Vector2(132, 180), "suburb": Vector2(216, 125), "downtown": Vector2(300, 71), "unknown": Vector2(417, 38) }   ## 씰 가운데 (지도 칸, 그림 지시 12 _reports/pixel12_map.png·build_map.lua SPOT과 같음)
const MAP_SEAL_RADIUS := 16.0                  ## 씰 반지름 (지도 칸, 씰 그림 32×32를 1:1로). 누르기·올리기 판정도 이 원
const MAP_HERE_SIZE := Vector2(16, 16)         ## 보는 동네 트럭 (seal_here.png 16×16)
const MAP_HERE_LIFT := 2.0                     ## 트럭 아래 끝이 씰 위 끝에 겹치는 칸 (build_map.lua와 같음)
const MAP_HERE_DIM := 0.55                     ## U36 트럭이 여럿이면 지금 안 보는 트럭 표시 알파
const MAP_HERE_NUM_SIZE := 7                   ##   트럭 번호 글자 (지도 칸 × 캔버스 배수, 글자 층 Label을 어두운 배지 위에, 트럭 표시 오른쪽 위)
const MAP_VIEW_ROUTES := { "rural": "town", "suburb": "city", "downtown": "downtown" }   ## 보는 동네 → 운전 장면 노선 키 (Trip.route_id와 같은 이름)
const COLOR_MAP_SEAL := { "rural": Color(0.45, 0.72, 0.32), "suburb": Color(0.95, 0.55, 0.25), "downtown": Color(0.35, 0.55, 0.92), "locked": Color(0.55, 0.55, 0.58), "unknown": Color(0.28, 0.28, 0.34) }
const COLOR_MAP_LAND := [Color(0.55, 0.74, 0.38), Color(0.86, 0.80, 0.62), Color(0.62, 0.66, 0.72)]   ## 도형 지도: 시골·주택가·도시 땅
const COLOR_MAP_SEA := Color(0.36, 0.62, 0.86)
const COLOR_MAP_CLOUD := Color(0.95, 0.96, 0.98, 0.9)
const COLOR_MAP_ROAD := Color(0.82, 0.74, 0.58)
const COLOR_MAP_BAND := Color(0.08, 0.08, 0.11, 0.82)   ## U30 지도 창 위·아래 띠 바탕 (그림이 비치게)
const MAP_BAND_MARGIN := 4.0                   ## U30 띠와 캔버스 끝 사이 (캔버스 칸, 정수배만큼)
const MAP_TOP_BAND_WIDTH := 0.62               ## U30 왼쪽 위 띠 (제목·처음 말풍선) 폭 = 캔버스 폭의 이 비율 (오른쪽 위 구름 씰을 안 가리게)
const COLOR_MAP_BUBBLE := Color(0.08, 0.08, 0.11, 0.94)   ## U32 씰 옆 말풍선 바탕·꼬리
const MAP_BUBBLE_GAP := 6.0                    ## U32 씰 끝과 말풍선 사이 (지도 칸, 꼬리 길이)
const MAP_BUBBLE_TAIL := 4.0                   ##   꼬리 밑변 반 (지도 칸)

# ---------------- v11 다듬기 2 (U39 다음 강화 줄, U40 강화 성공 표시) ----------------
const NEXT_FONT_SIZE := 12                    ## U39 "다음 강화" 줄 글자 (녹화: 10이면 시간당 줄처럼 묻힘. U53 판 줄이기: 14 → 한 단계 작게)
const NEXT_MIN_WIDTH := 120.0                  ## U39 큰 운전 화면 "다음 강화" 줄 가장 좁은 폭 (글자 배수 1 기준 픽셀, 막대 길이. U53 170 → 120)
const NEXT_PAD := 2.0                          ##   줄 바탕 안쪽 여백 (U53 3 → 2)
const NEXT_BAR_HEIGHT := 5.0                   ##   막대 굵기 (U53 8 → 5)
const NEXT_BAR_GAP := 1.0                      ##   글자와 막대 사이 (U53 2 → 1)
const NEXT_GAP := 1.0                          ##   배수 글자와 줄 사이, 줄과 그 아래 기름값 줄 사이 (U53 2 → 1)
const COLOR_NEXT_BG := Color(0.05, 0.06, 0.08, 0.75)       ##   바탕 (누를 수 있는 줄이라 바탕을 깔아 둠. 조율자 확인: 0.55는 그림에 묻힘)
const COLOR_NEXT_BG_HOVER := Color(0.14, 0.15, 0.20, 0.85) ##   마우스를 올렸을 때
const COLOR_NEXT_BAR_BG := Color(1, 1, 1, 0.15)            ##   막대 빈 칸
const COLOR_NEXT_BAR := Color(0.55, 0.95, 0.55)            ##   모으는 중 (시간당 글자와 같은 초록)
const COLOR_NEXT_READY := Color(1.0, 0.80, 0.25)           ##   돈이 차면 막대·글자 금색
const COLOR_NEXT_READY_HI := Color(1.0, 0.95, 0.65)        ##   은은한 깜빡: 금색 ↔ 밝은 금색
const NEXT_BLINK_SECONDS := 1.4                ##   깜빡 한 번 (움직임 줄이기면 색만)
const HOOK_SECONDS := 3.0                      ## U40 강화 뒤 운전 화면으로 돌아온 첫 몇 초 트럭 위 글자
const HOOK_FONT_SIZE := 33                     ##   "+3 → +4" 글자 (글자 배수 1 기준. 녹화: 16은 배경 그림에 묻힘, 조율자 확인: 22의 1.5배)
const HOOK_PAD := Vector2(6.0, 2.0)            ##   글자 바탕 안쪽 여백
const COLOR_HOOK_BG := Color(0.05, 0.06, 0.08, 0.75)       ##   글자 바탕 (조율자 확인: 벚꽃·집 그림 위에서 읽히게 진하게)
const HOOK_LIFT := 26.0                        ##   트럭 위로 띄우는 칸 (캔버스, "+금액"이 떠오르는 자리보다 위)
const COLOR_HOOK_KEEP := Color(0.80, 0.80, 0.84)           ##   실패(유지) "그대로 +3" (조용히)
const HUD_STAR_FONT_SIZE := 22                ## U42 큰 화면 왼쪽 위 강화 단계 "+N" (게임의 주인공 숫자, 판에서 가장 크게. U53 판 줄이기 26 → 22)
const HUD_MONEY_FONT_SIZE := 15               ## U42 그 옆 돈 ("×N배" 다음 크기. U53 15 → 13, v11 U60 달러 글이 짧아 레벨·순위 글과 같아 보여 → 15). 레벨·시간당·접힌 알약 "×N배"는 HUD_FONT_SIZE
const MULT_TWO_DIGITS_BELOW := 2.0            ## v11 U49 처음보다 배수가 이것 미만이면 소수 두 자리 "×1.04배" (그 위 한 자리, 100배부터 정수)
const SETTING_CEIL_BAR_H := 6.0               ## v11 U82 튜닝숍 천장 막대 높이 (배수 전)
const COLOR_SETTING_CEIL_BAR := Color(0.85, 0.72, 0.30)   ## U82 천장 막대 채움 (달아오르면 COLOR_SETTING_CEIL_HOT 쪽으로)
const HUD_HOURLY_FONT_SIZE := 16              ## v11 U83 그 아래 회사 전체 시간당 (모든 트럭 합, "×N배"와 같은 크기. 전엔 보는 트럭 시간당이 QUEST_FONT_SIZE)
const HUD_MULT_FONT_SIZE := 16                ## v11 U49 그 아래 "×7.7배" = 처음보다 몇 배 (금색 COLOR_STAR, "+N" 다음으로 큼. 게임의 주인공 숫자. U53 18 → 16)
const COLOR_HUD_PLATE := Color(0.05, 0.06, 0.08, 0.45)   ## U42 왼쪽 위 글 뒤 어두운 반투명 판 (구름 위에서도 읽히게)
const HUD_PLATE_PAD := 3.0                    ##   판 여백·둥근 정도 (U53 4 → 3)
const HUD_SPEED_FONT_SIZE := 10               ## v11 U53 큰 화면 "속도 ×N" (덜 중요한 줄이라 한 단계 작게 = 시간당 글자 크기, 시간당 줄 오른쪽에 붙여 판 높이를 줄임)
const HUD_SPEED_GAP := 8.0                    ##   시간당 글과 "속도 ×N" 사이
const HUD_LINE_PULL := 3.5                    ## v11 U53 왼쪽 위 첫 줄 → "×N배" → 시간당 줄을 이만큼 끌어 올림 (글꼴 위아래 빈 여백만 겹침, 판 높이를 줄임)
const HUD_SEP := 8.0                          ##   첫 줄 글 사이 ("+N" 돈 레벨 …)
const HUD_PILL_SEP := 4.0                     ##   접힌 알약일 때 (· 가 사이를 나눔, 한 줄을 짧게)
const HUD_FOLD_SECONDS := 0.15                ## v11 U53 판 접기·펼치기 움직임 (진짜 초, 움직임 줄이기면 바로)
const HUD_FOLD_FONT_SIZE := 10                ##   판 오른쪽 위 [▲]/[▼] 글자
const HUD_FOLD_PAD := Vector2(4.0, 0.0)       ##   그 버튼 안쪽 여백
const HUD_FOLD_GAP := 6.0                     ##   첫 줄 글과 버튼 사이
const COLOR_HUD_FOLD := Color(1, 1, 1, 0.14)          ##   버튼 바탕 (판 위에서 누를 수 있는 것이 보이게)
const COLOR_HUD_FOLD_HOVER := Color(1, 1, 1, 0.30)    ##   마우스를 올렸을 때
const POWER_SECONDS := 2.5                     ## v11 U45 ×배 팝업 떠 있는 진짜 초
const POWER_ROLL_SECONDS := 0.6                ##   오를 때 숫자가 드르륵 올라가는 초 (움직임 줄이기면 바로)
const MULT_POP_FONT_SIZE := 24                 ##   U49 큰 줄 "×7.7배 → ×8.1배" (U45 팝업 20보다 작아지지 않게)
const HOURLY_POP_FONT_SIZE := 20               ##   U49 그 아래 "시간당 115만원 ▲ +4만원" (〃)
const POWER_SHOP_Y := 0.2                      ##   가게에서는 왼쪽 그림의 이 높이부터 (rec45: 위쪽은 [뒤로] 안내 말풍선이 가림)
const COLOR_POWER_DOWN := Color(0.70, 0.72, 0.76)          ##   내려갈 때 두 줄 다 회색 (오를 때 큰 줄은 COLOR_STAR 금색, 아래 줄은 COLOR_TEXT)
## v11 U46 강화 단계 구간마다 트럭 겉모습 [이 단계부터, 색]. 구간 n(1~6)이면 겹 n개: 흰 김 → 둘레 빛 → 배기 불꽃 → 잔상 → 불티 → 무지개빛 일렁임.
## 겹 색은 모두 지금 구간 색 (+25는 무지개로 돎, 움직임 줄이기면 표의 색 그대로)
const STAR_TIERS := [[5, Color(0.92, 0.95, 1.00)], [10, Color(0.35, 0.65, 1.00)], [15, Color(0.72, 0.42, 1.00)],
		[18, Color(1.00, 0.32, 0.26)], [20, Color(1.00, 0.82, 0.25)], [25, Color(1.00, 0.55, 0.90)]]
const AURA_LAYERS := ["steam", "glow", "flame", "afterimage", "sparks", "rainbow"]   ##   구간 n이면 앞에서 n개 ("glow" = 차 밑 네온 빛). 윤곽 테두리 빛은 구간 1부터 늘
## 조율자 rec46: 겹이 트럭 밑 몇 칸이라 거의 안 보임 → 한눈에 구간이 다르게 (아래 숫자는 캔버스 칸, 옆모습 트럭 그림 73×43)
const AURA_OUTLINE := [[1.0, 1.0, 1], [2.0, 0.50, 3], [3.0, 0.25, 5]]   ##   트럭 윤곽 테두리 빛 [바깥으로 칸, 알파, 이 구간부터] (구간이 오를수록 두꺼워짐)
const AURA_GLOW := [[0.0, 2.0, 1.0], [3.0, 3.0, 0.85], [8.0, 3.0, 0.50], [14.0, 3.0, 0.22]]   ##   차 밑 네온 빛 줄 [트럭 길이에서 양옆으로 더 뻗는 칸, 두께, 알파] (위 → 아래로 쌓음)
const AURA_ECHO := [[14.0, 0.50], [28.0, 0.32], [42.0, 0.16]]   ##   잔상 = 구간 색 트럭 실루엣 3겹 [뒤로 비키는 칸, 알파] (작은 창 뒷모습은 양옆으로 반만. rec46 다시: 10칸 간격은 한 덩어리로 보임)
const AURA_FLAME := Vector2(0.9, 1.0 / 3.0)    ##   배기 불꽃 [길이, 두께] × 트럭 높이 (안쪽은 흰빛 섞은 반 크기 심)
const TIER_BURST := 12                          ##   구간 번쩍: 트럭 가운데서 퍼지는 빛 점 수 (rec46: 흰 네모는 고르는 칸처럼 보여서 바꿈)
const TIER_BURST_PX := 70.0                     ##     가장 멀리 퍼지는 칸
const AURA_STEAM_PUFFS := 4                     ##   흰 김 덩이 수
const AURA_STEAM_SIZE := Vector2(3.0, 9.0)      ##     김 덩이 반지름 (나올 때 → 사라질 때)
const AURA_STEAM_DRIFT := Vector2(-24.0, -16.0) ##     김이 뒤·위로 퍼지는 칸
const AURA_STEAM_SECONDS := 1.2                 ##   김 한 덩이가 올라가 사라지는 진짜 초
const AURA_SPARKS := 8                          ##   불티 수 (트럭 뒤로 흐름)
const AURA_SPARK_SIZE := 4.0                    ##     불티 한 변 (칸)
const AURA_SPARK_TRAVEL := 56.0                 ##     뒤로 흘러가는 칸
const AURA_SPARK_SECONDS := 0.9                 ##   불티 하나가 흘러 사라지는 진짜 초
const AURA_RAINBOW_HZ := 0.35                   ##   +25 무지개 한 바퀴 빠르기
const TIER_SECONDS := 2.5                       ##   구간을 처음 넘은 뒤 운전 화면 "+10 달성" 글 진짜 초
const TIER_FONT_SIZE := 28                      ##   그 글자
const RANK_SUB_FONT_SIZE := 20                  ## v11 U62 그 아래 순위 보너스 줄 "보너스 +$…"
const TIER_TEXT_Y := 0.34                       ##   그 글 가운데 높이 (운전 장면 높이의 비율. rec46: 0.22는 ×배 팝업 아래 줄과 겹침)
const TIER_FLASH_SECONDS := 0.7                 ##   그때 트럭이 한 번 번쩍 (둘레로 퍼지는 빛 테. 움직임 줄이기면 글만)
## v11 U50 강화 연출 계기판 (정비소 [강화], 왼쪽 그림 위. 초는 진짜 시간 × main.suspense_scale, 설정 "강화 연출 짧게"면 단계마다 GAUGE_SHORT)
## 굴리기는 조이기 + 긴장이 끝날 때 (예전 뜸 자리). 결과는 계산이 정한 것을 늦게 보여 줄 뿐
const GAUGE_TIGHTEN := 0.5                      ##   1 조이기: 화면 살짝 어두워짐, 계기판이 올라오고 바늘이 오르기 시작
const GAUGE_TENSION := [[0, 0.3], [10, 0.8], [18, 1.8]]   ##   2 긴장 [이 단계부터, 초]: 바늘이 빨간 구역 앞에서 떨림. 마지막 줄부터 둘레가 빨갛게 깜빡 (지시서 표)
const GAUGE_HOLD := { "success": 0.9, "fail": 0.6, "destroy": 1.1, "insured": 1.3, "premium": 1.1 }   # v11 U70 insured = 보험이 막음, premium = 고급 스페어 퍼짐   ##   3 결과를 보여 주는 초 (퍼짐은 이 뒤에 예전 퍼짐 연출)
const GAUGE_FIRST_TIER_SLOW := 0.3              ##     구간을 처음 넘은 성공은 이만큼 더 (불꽃 2배 + 느린 화면)
const GAUGE_SWING := 0.2                        ##     결과 때 바늘이 끝까지 가는 초 (유지는 1.5배 걸려 떨어짐)
const GAUGE_FADE := 0.25                        ##     다 보여 준 뒤 사라지는 초
const GAUGE_SHORT := 0.3                        ##   "강화 연출 짧게": 조이기·긴장·결과 각각 이 초
const GAUGE_RADIUS := 0.24                      ##   계기판 반지름 = 큰 화면 왼쪽 그림(캔버스 왼쪽 절반) 짧은 변 × 이것
## v11 U67 그림 계기판 둥근 테 (gauge_base 칸 좌표 [가운데 x, 가운데 y, 반지름]: 그림 가장자리 188점에 맞춘 원. 그림 틀 96칸 밖으로 위 4.75칸 잘림 → gauge.rim_cells가 채움)
const GAUGE_ART_RIM := [48.5, 46.25, 51.0]
const COLOR_GAUGE_ART_EDGE := Color("0f1526")    ##   테 바깥 어두운 선 (그림 왼쪽 끝 칸 색)
const COLOR_GAUGE_ART_SHINE := Color("dfeaec")   ##   밝은 테 (그림 위쪽 테 색. 맨 윗줄 가운데 505a6e는 볼트 홈이라 안 씀 — rec67 1차에서 회색 줄로 보임)
const GAUGE_CENTER_Y := 0.40                    ##     가운데 높이 (왼쪽 그림 높이의 비율, 아래 사장 대화창을 안 가리게)
const GAUGE_HOLD_AT := 0.83                     ##   긴장 때 바늘이 머무는 값 (빨간 구역 바로 앞)
const GAUGE_RED_FROM := 0.875                   ##   빨간 구역 시작 (바늘 0~1 = 그림 눈금 0~8, 빨간 구역 7~8)
const GAUGE_OVER := 1.08                        ##   퍼짐: 바늘이 끝을 넘어가는 값 (그림 담당: +150~+165도에서 금 → 1.08 = +157도)
const GAUGE_CRACK_STEP := 0.12                  ##   퍼짐: 유리 금 1 → 2 → 3 사이 초
const GAUGE_FIRST_TIER_PLAY := 1.6              ##   구간을 처음 넘은 성공: 불꽃 그림을 이 배로 느리게 (느린 화면)
const GAUGE_TREMBLE := 0.025                    ##   긴장 바늘 떨림 크기 (움직임 줄이기면 안 떪)
const GAUGE_DIM := 0.35                         ##   화면 어두워지는 알파
const GAUGE_BURST := 20                         ##   성공 불꽃 점 수 (구간을 처음 넘으면 2배). rec50: 14개·작은 점은 거의 안 보임
const GAUGE_BURST_SECONDS := 0.5                ##     불꽃이 다 퍼지는 초 (구간을 처음 넘으면 1.6배 느리게 = 느린 화면)
const GAUGE_SPARK_K := 0.11                     ##     불꽃 한 점 크기 = 반지름 × 이것
const GAUGE_TEXT_K := 0.32                      ##   유리 위 큰 글 크기 = 반지름 × 이것 (rec50: 0.36은 아래 눈금까지 덮음)
const GAUGE_NOTE_K := 0.15                      ##   그 아래 작은 글 (퍼짐: 스페어 쓴 글)
const COLOR_GAUGE_FACE := Color(0.10, 0.11, 0.13)
const COLOR_GAUGE_RIM := Color(0.62, 0.64, 0.68)
const COLOR_GAUGE_TICK := Color(0.85, 0.87, 0.90)
const COLOR_GAUGE_NEEDLE := Color(1.0, 0.45, 0.20)
const COLOR_GAUGE_RED := Color(0.92, 0.18, 0.15)
const COLOR_GAUGE_TEXT := { "success": Color(1.0, 0.85, 0.30), "fail": Color(0.85, 0.86, 0.90), "destroy": Color(1.0, 0.35, 0.30),
		"insured": Color(0.55, 0.85, 1.0), "premium": Color(1.0, 0.80, 0.35) }
## v11 U70 보험이 막음 (터질 뻔): 바늘이 끝을 넘어감 + 빨간 번쩍 → SWING × GAUGE_SAVE_AT초에 파란 방패가 튀어나오며 파란 번쩍, 바늘이 제자리로 밀려 돌아옴
const GAUGE_SAVE_AT := 2.0          ##   방패가 뜨는 때 (GAUGE_SWING의 몇 배)
const GAUGE_SHIELD_K := 0.5         ##   방패 크기 (계기판 반지름 × 이것)
const GAUGE_SHIELD_POP := 0.3       ##   방패가 커지며 튀어나오는 초
const COLOR_GAUGE_SHIELD := Color(0.30, 0.60, 1.0)
## v11 U51 작은 창 트럭 옆 "+N" (스크린샷·방송에 단계가 보이게. 색 = 구간 색 Power.tier_color, +0~+4는 흰색)
const COLOR_SMALL_STAR_OUTLINE := Color(0.04, 0.05, 0.07, 0.95)   ## (U51 작은 창 "+N"은 v11 U107 ④에서 지움. U104 이름표 외곽선이 씀)
## v11 U104 지나가는 우리 보조 트럭 위 이름표 "2호차 +12" (큰 운전 화면은 구간 색, 작은 창은 흰 "2호차") [초안]
const HELPER_TAG_FONT_SIZE := 11                ##   큰 운전 화면 글자 (글자 배수 1 기준)
const HELPER_TAG_SMALL_FONT_SIZE := 12          ##   작은 창 글자
const HELPER_TAG_OUTLINE := 3                   ##   어두운 외곽선 두께
const HELPER_TAG_LIFT := 3.0                    ##   트럭 지붕 위로 띄우는 칸 (캔버스)
## v11 U104 순위 팝업 (왼쪽 위 판 "N위" 누르면 그 아래) [초안]
const RANK_POPUP_WIDTH := 300.0                 ##   폭 (판 배수 1)
const RANK_POPUP_GAP := 4.0                     ##   판 아래로 띄우는 칸 (화면)
const RANK_POPUP_ABOVE := 2                     ##   내 위로 보여 주는 줄 수 (1위 줄은 늘 맨 위)
const RANK_POPUP_BELOW := 1                     ##   내 아래로 보여 주는 줄 수
## v11 U73 런닝머신 느낌 줄이기 (사용자 2026-11-28 "도로가 런닝머신처럼"): 옆 화면 트럭이 한 점에 못 박히지 않게 (움직임 줄이기면 끔).
## 문·셔터 맞춤 (U72)은 truck_rect (기준 자리) 그대로 = 서 있을 땐 늘 0으로 돌아옴
const SIDE_START_PX := 6.0             ##   출발할 때 앞으로 나갔다 돌아오는 칸
const SIDE_START_SECONDS := 0.7        ##     그 초
const SIDE_STOP_PX := 3.0              ##   설 때 앞으로 살짝 밀렸다 멈추는 칸
const SIDE_STOP_SECONDS := 0.45        ##     그 초
const SIDE_DRIFT_PX := 3.0             ##   달리는 동안 앞뒤로 천천히 오가는 칸 (흐름 빠르기 비율만큼: ×1이면 1/3, 흐름 상한이면 다)
const SIDE_DRIFT_SECONDS := 3.2        ##     한 번 오가는 초
## v11 U73 아스팔트 무늬 띠 (그림 담당 A7, art/style/road): 길 그림 이름 → 섞는 차례 (같은 장이 바로 안 이어지게 a, b, a, c, b, c). 길 층 바로 뒤·트럭 앞, 길과 같은 빠르기
const SIDE_MARKS_DIR := "res://art/style/road/"
const SIDE_MARKS_Y := 187.0
const SIDE_ROAD_MARKS := {
	"road": ["marks_rural_a", "marks_rural_b", "marks_rural_a", "marks_rural_c", "marks_rural_b", "marks_rural_c"],
	"s1_road": ["marks_suburb_a", "marks_suburb_b", "marks_suburb_a", "marks_suburb_c", "marks_suburb_b", "marks_suburb_c"],
	"d1_road": ["marks_city_a", "marks_city_b", "marks_city_a", "marks_city_c", "marks_city_b", "marks_city_c"],
}
## v11 U66 트럭 스펙 판 (spec_panel.gd, 글자는 차고 배수를 곱함)
## v11 U69 복귀 팝업 금액 차오름·동전 (return_popup.gd) [초안]
const RETURN_COUNT_SECONDS := 1.4   ## 0 → 번 돈 (끝으로 갈수록 느리게)
const RETURN_COINS := 6             ## 동시에 튀는 동전 수
const RETURN_COIN_SECONDS := 0.8    ## 동전 하나가 오르며 사라지는 초
const RETURN_COIN_SIZE := 5.0       ## 동전 반지름 (창 칸)
const RETURN_COIN_RISE := 24.0      ## 오르는 높이 (창 칸, 큰 글자 한 줄쯤: 판 위로 안 나가게)
## v11 U71 작은 축하 [초안]: 강화가 이만큼 이어서 성공하면 계기판 아래 글 "N연속 성공!" (표시만, 저장 안 함 = 켤 때 0부터)
const CHEER_STREAK_FROM := 2
## 누적 수익(Stats money_earned)이 이 달러 이상에서 10배 자리를 처음 넘을 때마다 작은 알림 "누적 수익 $1M 돌파!" (켠 첫 프레임은 재기만)
const CHEER_MONEY_FROM_DOLLARS := 1000
const SPEC_WIDTH := 300.0
const SPEC_ROW_GAP := 2.0
const SPEC_TITLE_SIZE := 16
const SPEC_TEXT_SIZE := 13
const SPEC_NOTE_SIZE := 11
const SPEC_BAR_H := 5.0
const SPEC_TIP_OFFSET := 12.0   ## v11 U80 줄 말풍선 = 마우스 오른쪽 아래 이만큼 (창 칸, 글자 배수만큼)
const COLOR_SPEC_HOVER := Color(1.0, 1.0, 1.0, 0.55)   ## 옆 화면 트럭에 마우스를 올렸을 때 테두리
const SIDE_KICK_SECONDS := 0.9                 ## U40 강화 성공 뒤 트럭이 한 번 치고 나감 (앞으로 갔다 돌아옴, 잔상). 움직임 줄이기면 안 함
const SIDE_GLINT_SECONDS := 0.6               ## v11 U67 강화 성공으로 치고 나갈 때 트럭 반짝임 (흰 윤곽 번쩍 + 지붕 위 별 셋 차례로). 치고 나감(0.9초) 안에 끝남
const SIDE_GLINT_ALPHA := 0.7                  ##   흰 윤곽 처음 진하기 (→ 0)
const SIDE_GLINT_STARS := [[0.22, 0.0], [0.55, 0.18], [0.85, 0.08]]   ##   별 [트럭 폭 비율 x, 나오는 때 (반짝임 비율)]
const SIDE_GLINT_STAR_PX := 4.0                ##   별 팔 길이 (캔버스 칸, 가장 클 때)
const SIDE_KICK_PX := 14.0                     ##   가장 멀리 나가는 칸 (캔버스)

# --- v11 U114 부품 합성 (튜닝숍 부품 등급 칸·드랍 연출) [초안] ---
const GEAR_ICON_SIZE := 13.0                   ## 부품 아이콘 한 변 (v0 패널 기준. 등급 아이콘 SETTING_ICON_SIZE와 같음)
const GEAR_PANEL_PAD := 4.0                    ## 부품 등급 칸 안 여백
const COLOR_GEAR_PANEL_BG := Color(0.10, 0.11, 0.14, 0.6)   ## 부품 등급 칸 바탕 (옵션 칸과 나눔)
const COLOR_GEAR_PANEL_LINE := Color(0.45, 0.48, 0.55)     ##   테두리
const COLOR_PART_ICON_INK := Color(0.10, 0.11, 0.14)       ## 부품 아이콘 모양·테두리 (바탕 = 부품 등급 색: 바쁜 그림 위에서도 보이게)
const GEAR_TEXT_GAP := 2.0                     ## 드랍 글과 그 아래 "+$" 글 사이 (v0 글 기준)
const GEAR_FUSE_MS := [350.0, 550.0, 750.0]    ## 합성 연출 [셋이 모임 끝, 나온 것 커짐 끝, 고리 끝] (ms, 진짜 시간)
const GEAR_POP_SECONDS := 0.7                  ## 드랍: 문 → 트럭 지붕 (옆 화면 시계)
const GEAR_POP_ARC := 24.0                     ##   가운데에서 위로 솟는 칸 (캔버스)
const GEAR_POP_PX := 13.0                      ##   아이콘 한 변 (캔버스. 9칸 격자라 작으면 모양이 뭉개짐)

## v11 U110 트럭 단계 겉모습 (그림 담당 A17c 채택, art/style/side/truck_fx/ = manifest_a17c.json). 조각마다 104×64 한 장, 가로로 장을 이어 붙임
const TRUCK_FX_DIR := "truck_fx/"                  ## SIDE_DIR 아래
const TRUCK_FX_OFFSET := Vector2(-24, -14)         ## 조각 왼쪽 위 = 트럭 그림 왼쪽 위 + 이만큼 (뒤집으면 오른쪽 끝 기준)
const TRUCK_FX_SIZE := Vector2(104, 64)
const TRUCK_FX_FPS := 12.0
const TRUCK_FX_WHEEL := ["parts_15", 15]           ## 은색 스포크 휠: 이 단계부터 (트럭 위, 바큇살 아래)
const TRUCK_FX_FLAMES := [["flame_24", 24, 24], ["flame_21", 21, 8], ["flame_18", 18, 16]]   ## [그림, 이 단계부터, 장 수] 배기 불꽃 (트럭 뒤, 달릴 때만)
const TRUCK_FX_GLOW := ["underglow", 18, 8]        ## 밤 차체 아래 빛 [그림, 이 단계부터, 장 수] (흰 그림 × 단계 색)
const TRUCK_FX_GLOW_BLUE := Color(0.45, 0.70, 1.0) ## +21~+23
const TRUCK_FX_GLOW_CYCLE := 4.0                   ## +24부터 색이 한 바퀴 도는 초
const TRUCK_FX_GLOW_SAT := 0.55
const COLOR_TURBO_FLAME := Color(0.30, 0.95, 0.75, 0.9)   ## 옆 화면 속도 단계 2+ 배기구 분사: 강화 불꽃 (주황 → 파랑)과 헷갈리지 않게 청록 (A17c 안)

## v11 U108 낮과 밤 (컴퓨터 실제 시각). [초안] 색은 사용자가 녹화를 본 뒤 고침
## [시, 화면 색조 (옆 화면·마을 그림에 곱함), 밤 정도 0~1 (불빛 세기·U110 차체 아래 빛), 이름 키]. 사이는 선형으로 이음, 0시 = 24시
const DAY_KEYS := [
	[0.0, Color(0.30, 0.34, 0.60), 1.0, "DAY_NIGHT"],
	[4.5, Color(0.30, 0.34, 0.60), 1.0, "DAY_NIGHT"],
	[6.0, Color(0.92, 0.70, 0.78), 0.35, "DAY_MORNING"],   # 새벽 분홍
	[7.5, Color(1.0, 1.0, 1.0), 0.0, "DAY_NOON"],
	[17.0, Color(1.0, 1.0, 1.0), 0.0, "DAY_NOON"],
	[18.5, Color(1.0, 0.74, 0.55), 0.25, "DAY_SUNSET"],   # 노을 주황
	[19.5, Color(0.58, 0.46, 0.70), 0.7, "DAY_SUNSET"],    # 저녁 보라
	[20.5, Color(0.30, 0.34, 0.60), 1.0, "DAY_NIGHT"],
	[24.0, Color(0.30, 0.34, 0.60), 1.0, "DAY_NIGHT"],
]
const DAY_DEBUG_STEP := 3.0   ## 디버그 F11 한 번에 앞당기는 시 (출시 때 뺌)
const NIGHT_DIR := "night/"   ## SIDE_DIR 아래: 집 줄 조각과 같은 이름의 창문 불빛 그림 + lamps.json (tools/night_lights.py가 만듦)
const NIGHT_WINDOW := Color(1.0, 0.82, 0.55, 0.85)   ## 창문 불빛 (더하기, × 밤 정도)
const NIGHT_LAMP := Color(1.0, 0.85, 0.55)           ## 가로등 빛
const NIGHT_LAMP_RINGS := [[11.0, 0.10], [7.0, 0.16], [3.5, 0.35]]   ## [반지름 칸, 세기] 바깥부터 (계단 진 둥근 빛 = 도트 느낌)
const NIGHT_HEAD := Color(1.0, 0.93, 0.70)           ## 전조등
const NIGHT_HEAD_SPOT := { "truck": Vector2(-2, 28), "rival_truck": Vector2(-2, 24) }   ## 트럭 그림 오른쪽 위 기준 전조등 자리 (뒤집으면 왼쪽)
const NIGHT_HEAD_BEAM := Vector2(64, 9)              ## 빛줄기 길이·끝 반높이 (칸)
const NIGHT_HEAD_ALPHA := 0.32                       ## 빛줄기 시작 세기 (끝은 0)
const NIGHT_GLOW_SPILL_Y := 54.0   ## U110 차체 아래 빛 조각 (64칸 높이)에서 이 줄 아래 = 트럭 바닥 밑 땅 → 밤 색조 위에 한 번 더 더함

## v11 U111 정비소·튜닝숍 판 그림 (A18c, art/style/panel/<묶음>/, tools/panel_a18c.py). 지금 장 id (Company.chapter_id) → 그림 묶음
const PANEL_REGIONS := { "rural": "rural", "suburb": "suburb", "downtown": "city" }
const PANEL_SKIN_SHOPS := ["car_center", "tuning"]   ## 판 그림을 쓰는 가게 (다른 가게는 지금 평평한 판)
## 조각 → [9칸 늘림 테두리 왼·위·오·아래, 안쪽 여백 왼·위·오·아래] (그림 칸, 캔버스 배수만큼 키움). 가운데만 늘어나 리벳·모서리는 그대로
const PANEL_PIECES := {
	"frame_9": [[8, 8, 8, 8], [8, 4, 8, 4]],   # 글 여백 = A18c layout.json (판 [4,22] → 탭 [12,26])
	"tab_on": [[6, 7, 6, 4], [3, 7, 3, 1]],    # 탭 윗띠가 두꺼움 (6칸) → 글은 그 아래 (A18c 탭 글 = 자리 위 +6). 좌우 글 여백 3 = 모서리 깎인 칸 (튜닝숍 부품 탭 5개가 960에서 한 줄)
	"tab_off": [[6, 7, 6, 4], [3, 7, 3, 1]],
	"info": [[6, 6, 6, 6], [7, 4, 7, 3]],   # 글 여백 = 세 장 중 가장 안쪽 테두리 선 + 1 (주택가·도시는 선이 2~3칸 안쪽)
	"caption": [[6, 4, 6, 4], [6, 3, 6, 4]],
	"prob_success": [[5, 5, 5, 5], [3, 4, 3, 4]],
	"prob_keep": [[5, 5, 5, 5], [3, 4, 3, 4]],
	"prob_destroy": [[5, 5, 5, 5], [3, 4, 3, 4]],
	"gain": [[6, 5, 6, 5], [6, 4, 6, 5]],
	"button_normal": [[12, 8, 12, 10], [12, 3, 12, 5]],
	"button_pressed": [[12, 8, 12, 10], [12, 4, 12, 4]],
	"button_disabled": [[12, 8, 12, 10], [12, 3, 12, 5]],
	"switch_row": [[6, 5, 6, 6], [7, 4, 10, 6]],
	"small": [[6, 5, 6, 5], [7, 3, 9, 4]],
}
const COLOR_PANEL_TAB_ON := Color("#f5d34a")    ## 켜진 탭 글자 (A18c layout.json)
const COLOR_PANEL_TAB_OFF := Color("#c8c8c8")
const COLOR_PROB := { "success": Color("#8fe38a"), "keep": Color("#e2d6b8"), "destroy": Color("#ff6a5a") }   ## 확률 칸 글자 (A18c)
const COLOR_PANEL_GAIN := Color("#ffd76a")       ## "성공하면 시간당 +$N"
const COLOR_PANEL_BUTTON_COST := Color("#ffe9c0")   ## [강화] 버튼 안 비용
const PANEL_DECOR_INSET := 2                     ## 아래 장식: 판 테두리 바깥 끝에서 안으로 (그림 칸. A18c decor 그림 31칸이 자리 27칸 + 위아래 2칸씩)
const PANEL_DECOR_GAP := 0                       ##   장식 위 내용과 띄움 (장식 그림 위 2칸이 이미 빈 판)
const PANEL_ROW_GAP := 2                         ## 그림 판 [강화] 줄 사이 (그림 칸. A18c 자리 사이 2~5칸)
const PANEL_CELL_GAP := 2                        ## 그림 판 확률 3칸 사이 (그림 칸. A18c 보이는 틈)
const PANEL_CELL_TIGHT := 3                      ## 확률 칸 이름·숫자 두 줄을 겹쳐 붙임 (그림 칸. 글 줄 높이의 빈 위아래 몫)
const PANEL_PROB_SIZE := 24                      ## 확률 칸 큰 숫자 (PANEL_DANGER_SIZE와 비슷하게)
