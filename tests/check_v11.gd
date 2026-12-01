## v11 완료 기준 자동 확인 (옆 화면 = 횡스크롤, docs/PROTOTYPE_V11.md "화면 없는 확인"). 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣어서 본다.
## U1·U2·U3:
## ① 층 6개 + 바탕: 그리는 순서 하늘 → 먼 산 → 먼 마을 → 바탕 → 집 줄 → 길 → 앞쪽, 달릴 때 흐른 칸 = 땅 거리 × 빠르기 (±1칸)이고 먼 것일수록 적음.
##    바퀴 규칙: 트럭 바퀴 맨 아래 줄 = 아래쪽 차선 (wheel_y_own 줄 ±1, 점선 아래·아스팔트 안), 앞쪽 층 위 끝 > 바퀴 (트럭 뒤에 그리는 것은 앞쪽뿐, v11 U85 A11 시골 앞 풀은
##    길 아래 끝 7줄을 덮으므로 길 아래 끝 기준은 뺌), 트럭은 왼쪽 3분의 1
## ② 작은 창 = 가로 480x270 창 (사용자 확정 2026-11-19, 지시서 "작은 창 = 가로 480×270 창"): 1배 480x270·2배 960x540 정수배만 (줄이기 없음),
##    큰 화면과 같은 옆 화면 캔버스 그대로 (작은 창 누르기 → 큰 화면 → 마을 → 운전 → [작게]), 층마다 캔버스 0~480을 다 그림.
##    글자는 그림 위 왼쪽 위에 돈 → 배수 (시간당 없음), 알림 아이콘은 오른쪽 위. 창 자리 계산(DesktopWindow.small_rect)도 480x270·960x540
## ③ (일부) 조각 섞기: 씨앗 20개 × 조각 1000개에서 연속 같은 조각 없음·묶음마다 5개 다·씨앗마다 순서 다름 (조각 2개는 번갈아),
##    화면에서 집 줄·앞쪽 조각 끝 = 다음 조각 시작 (정수 칸, 여러 땅 거리)
## ④ (U2) 서는 순간 문이 트럭 옆 (±2칸): +0 두 바퀴 서는 곳마다, 연속 배송으로 건너뛰는 곳은 안 서고 다음 곳 문에, +20(흐름 3배)은 상한 안에서 맞는 만큼.
##    U4 진짜 그림: 문 없는 자리에 서는 것은 그 구간의 찾을 땅 범위 안에 문이 하나도 없을 때만, 사이 구간에서는 기사·상자 없이 트럭만.
##    U5 (진짜 창에서 구간마다 땅 빠르기가 7배 흔들림): 구간 땅 빠르기 = 이상의 1 ± SIDE_LEG_FIT배, 앞 구간에서 ± SIDE_LEG_FIT 안 (구간이 바뀔 때 안 튐),
##    설 때 전 층 멈춤 ("0.2초마다 집 줄 칸" 표는 U10에서 진짜 게임 프레임으로). U6: 조각 섞기 씨앗 20개 고정
##    U7 [사용자 2026-11-20]: 기사 없음. 배달 모습 0·1 = 트럭만 멈췄다 감, 2·3 = 선 곳에서도 땅이 흐르고 상자를 가장 가까운 문 쪽으로 뿌림
##    U8 [사용자 플레이 2026-11-20]: 바퀴 끝 짐 싣기 = 물류센터 조각 앞 + "짐 싣는 중" 막대, 돌발 펑크·졸음 말풍선 + 막대, 사이 구간에서는 선 곳이어도 땅이 흐름,
##    정차 초 표 (노선·단계별)
##    U10 [진짜 창 녹화 2026-11-20]: 진짜 게임처럼 프레임마다 달려 0.2초마다 집 줄 칸 — ×SIDE_SPRAY_MULT 이상은 10초 동안 0이 없음 (안 서고 뿌림),
##    ×1은 마을 서는 곳마다 멈춤, 사이 구간·뿌리기는 정차 앞·동안·뒤 땅 빠르기가 같은 값 ±10%, 뿌리기로 달려도 바퀴 끝 짐 싣기는 물류센터 앞
##    U11 주유소: 주유하는 바퀴 끝 (Trip.laps_to_fuel == 1)에 물류센터 바로 앞 주유소 조각 주유기가 트럭 옆 + "주유 중" + "-N원" = 이벤트 paid,
##    외상 줄, 그다음 물류센터 셔터로 가서 "짐 싣는 중", 큰 운전 화면 "기름값 N원 쌓임" = state.fuel_due (작은 창은 없음), 그림이 없으면 도형.
##    [QA] 엔진 단계가 바뀌는 순간 땅이 안 뜀, 언어를 바꾸면 떠 있는·줄 선 알림도 새 언어로
## ⑫ U9 [사용자 2026-11-20]: 가게 손님 NPC (명장·마술사)는 그림이 없으면 안 그림 (도형 없음), 튜닝숍 큐브 "시간당 수익 +N.N%" (Setting.income_gain 값,
##    지금 줄 아래·고르는 화면 두 박스 아래, 높은 쪽 강조, 같으면 강조 없음, 박스를 고르면 갱신)
##    배달 모습 4단계 (걷기·던지기 둘·날리기)·돌발 (펑크·졸음)·연속 배송 그림이 문·트럭 옆에, "+돈"은 옆 트럭 위,
##    조각 위 낱개 (집 줄 조각 위, 1칸 들썩, 움직임 줄이기면 그대로), 트럭 1칸 통통·배기 연기 (달릴 때만, 움직임 줄이기면 없음)
## ⑤ 땅 거리 연속 (구간 안·섬·떠남·바퀴가 바뀔 때 진행만큼만 × 문 맞추기 배수 이하, 안 튐), 설 때 전 층 멈춤,
##    화면 흐름 3배 상한 (+20·+30 이상 빠르기 = +0의 3배까지, 문에 맞춘 구간도 상한 안), 움직임 줄이기 1배
## ⑥ (U3) 마을 바꾸기: 조각 순서 마을 → 사이 구간 → 다음 마을 (되풀이), 이웃 조각 다름, 마을 끝 담 끝 → 사이 구간 가운데 표지판 + 다음 마을 이름 (글자 층) → 뒤집은 다음 마을 담 끝,
##    먼 마을·산/바다가 사이 구간 동안 겹쳐 바뀜 (0 → 0.5 → 1), 바닷가 들고 날 때 전환 바탕, 사이 구간 앞쪽, 터널·다리 없음.
##    U4: 사이 구간 1조각, 담 끝 아래 끝 = cap_bottom, 표지판 글자는 큰 화면 2배 이상만, 2번 마을 전환 바탕 (파일이 있을 때만),
##    표지판이 트럭을 지나면 위쪽 가운데에 마을 이름 약 2초 (작은 창에서도, 움직임 줄이기면 페이드 없이)
## ⑦ (U3) 지나가는 차: 화면 빠르기 = (그 차 배수 − 우리 진짜 배수) × SIDE_PASS_PX (3배 상한 없음) → 배수 낮으면 라이벌 트럭이 추월, 높으면 우리가 추월.
##    v11 U78 자전거·경운기(SIDE_SELF_PASSERS)는 자기 빠르기 × SIDE_PASS_PX − 땅이 흐르는 칸/초 (Road.flow × SIDE_PASS_PX, 3배 상한),
##    섰으면 다 앞으로, 보조 트럭은 샀을 때만 반대로, 위쪽 차선 바퀴 (우리 바퀴 안 가림), 라이벌·보조 트럭 로고. 회사 로고: 우리 트럭 옆면, 2번 마을 게시판 포스터 (순위대로 위아래)
## ⑧ 그림 파일이 있는 층은 그림·없는 층은 도형 (지금 폴더), 없는 폴더면 전부 도형 + 기본 길 숫자, manifest 두 모양(목록·이름 묶음)·길 숫자·깨진 파일
## ⑨ 그림 층 글자 0 (옆 화면 캔버스에 Control 없음, side_view.gd에 글자 그리기 없음, 보이는 글자는 캔버스 밖 원래 해상도 층)
## ⑩ DRIVE_VIEW 기본 "side" (옛 뒤 그림은 숨김), drive_view "back"이면 옛 화면 그대로 (옆 화면 노드 없음, 옛 그림이 보임, 작은 창 글자 자리 그대로)
## ⑪ 기존 확인은 run_tests + check_*.gd 따로 (뒤 화면을 보는 check_v10b·check_v10c는 drive_view "back")
## U15·U16·U18 ①: 노선별 조각 (함수 _routes·_downtown·_gap_fronts 위 설명)
## U19 안내 ①~④: 처음 10분 안내 (함수 _guide 위 설명)
## 진짜 저장·설정 파일은 건드리지 않는다. 게임 시간은 멈추고 lap_clock만 놓는다 (⑤)
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v11.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Road = preload("res://scripts/ui/road.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const Walk = preload("res://tests/ui_walk.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Shop = preload("res://scripts/ui/shop.gd")
const TEST_SAVE := "user://test_v11.json"
const TEST_SETTINGS := "user://test_v11_settings.cfg"
const TEST_DIR := "user://test_v11_side/"
const ORDER := ["sky", "mountain", "far", "mid", "row", "road", "front"]   ## 그리는 순서 (mid = 바탕, row와 같은 빠르기)
const BIG_SIZE := Vector2i(1440, 810)   ## 큰 화면 3배
const DOOR_SEEDS := 20   ## ④ 조각 섞기 씨앗 0~19 (켤 때 씨앗과 상관없이 늘 같은 문 자리들, U6)

var fails := PackedStringArray()
var checks := 0
var now := 0
var m: Node


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	now = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 19, "hour": 12, "minute": 0, "second": 0 })
	_clean()

	_shuffle()
	_manifest()
	m = await _launch("side")
	await _layers()
	await _small_whole()
	await _seams()
	await _ground()
	await _doors()
	await _delivery_looks()
	await _parcel_art()
	await _holds()
	await _props_motion()
	await _villages()
	await _banner()
	await _passers()
	await _logos()
	await _art()
	await _spray()   # 마을 이름·지나가는 차 확인 뒤 (프레임을 오래 돌려 표지판을 지나감)
	await _fuel_stop()
	await _star_jump()
	await _notice_lang()
	_no_text()
	await _guest_npc()
	await _cube_gain()
	await _routes()
	await _downtown()
	await _gap_fronts()
	await _close(m)
	await _guide()
	await _back()

	Engine.time_scale = 1.0
	_clean()
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


# ---------------- ① 층 자리·빠르기, 바퀴 규칙 ----------------

func _layers() -> void:
	var side = m.town.side
	var tk = m.state.truck(0)
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	var start := _first("drive")
	var arrive := _first("stop", start)
	tk.lap_clock = lerpf(start, arrive, 0.1)
	await _frames(2)
	var names: Array = side.layers_shown.map(func(l): return l[0])
	var before: Array = side.layers_shown.map(func(l): return l[2])
	var t0: float = side.travel
	tk.lap_clock = lerpf(start, arrive, 0.9)
	await _frames(2)
	var ground: float = side.travel - t0
	var moved := []
	var bad := []
	for i in side.layers_shown.size():
		var l: Array = side.layers_shown[i]
		moved.append(l[2] - before[i])
		if absf(moved[i] - ground * l[1]) > 1.0:
			bad.append("%s %s칸 (땅 %.1f × %s)" % [l[0], moved[i], ground, l[1]])
	for i in range(1, moved.size()):
		if moved[i] < moved[i - 1] or (moved[i] == moved[i - 1] and ORDER[i] not in ["row", "road", "front"]):   # v11 U78 바탕·집 줄·길은 같은 빠르기, U87 덧 앞 풀도 [시험]
			bad.append("%s가 %s보다 안 빠름" % [ORDER[i], ORDER[i - 1]])
	_report(names == ORDER and bad.is_empty() and ground > 50.0,
			"① 층 6개 + 바탕: 그리는 순서 %s, 달릴 때 흐른 칸 %s (땅 %.1f칸 × 빠르기 %s, 먼 것일수록 적음, U78 바탕·집 줄·길은 같음, U87 덧 앞 풀도) %s" % [names, moved, ground,
			Feel.SIDE_LAYERS.map(func(l): return l[1]), bad])
	var r: Rect2 = side.truck_rect()
	var t: Texture2D = side.tex(Feel.SIDE_TRUCK)
	var wheel: float = r.end.y - 1.0 - (t.get_height() - t.get_image().get_used_rect().end.y if t != null else 0.0)   # 바퀴 맨 아래 줄
	var road: Dictionary = side.road
	var fronts: Array = side.pieces_shown.filter(func(p): return p[0] == "front").map(func(p): return p[3].position.y)
	var front_top: float = fronts.min()
	_report(absf(wheel - road["wheel_y_own"]) <= 1.0 and wheel > road["dash_y"] and wheel >= road["asphalt_top"] and wheel <= road["asphalt_bottom"]
			and wheel < front_top and r.get_center().x < Feel.BIG_CANVAS.x / 3.0 and ORDER.find("road") == ORDER.size() - 2,
			"① 바퀴 규칙: 트럭 바퀴 바닥 %.1f = 아래쪽 차선 (wheel_y_own %s, 점선 %s 아래, 아스팔트 %s~%s), 트럭 다음엔 앞쪽 층만 그리고 그 위 끝 %s > 바퀴 (길 아래 끝 %s), 트럭 가운데 x %.0f < 160 (%s)" % [
			wheel, road["wheel_y_own"], road["dash_y"], road["asphalt_top"], road["asphalt_bottom"], front_top, road["road_bottom"], r.get_center().x,
			"그림" if t != null else "도형"])


# ---------------- ② 작은 창 = 큰 화면 통째 ----------------

func _small_whole() -> void:
	var t = m.town
	var bad := []
	_whole_check(bad, "켤 때 작은 창 1배", true, 1)
	_small_text(bad, "1배")
	m.set_process(false)   # main이 매 프레임 편지봉투를 게임 상태대로 되돌리지 않게 잠깐
	t.set_letter(true, true)   # 편지봉투 아이콘 (작은 창에도 뜸) → 오른쪽 위
	await _frames(2)
	var icon: Rect2 = t.letter_button.get_global_rect()
	var canvas: Rect2 = m.canvas_rect
	if not t.letter_button.is_visible_in_tree() or icon.get_center().x < canvas.get_center().x or icon.get_center().y > canvas.get_center().y \
			or not canvas.encloses(icon):
		bad.append("작은 창 아이콘이 오른쪽 위가 아님 %s (캔버스 %s)" % [icon, canvas])
	t.set_letter(false, false)
	m.set_process(true)
	m.screen.set_small_scale(2)   # 설정 창·오른쪽 클릭 메뉴가 부르는 것과 같은 함수
	await _frames(3)
	_whole_check(bad, "작은 창 2배", true, 2)
	_small_text(bad, "2배")
	await _speed_fit(bad, 2)
	m.screen.set_small_scale(1)
	await _frames(3)
	await _speed_fit(bad, 1)
	var rects := [1, 2].map(func(k): return DesktopWindow.small_rect([Rect2i(0, 0, 1920, 1040)], 0, null, k).size)
	if rects != [Vector2i(480, 270), Vector2i(960, 540)] or m.screen.small_canvas != Feel.SIDE_SMALL_CANVAS:
		bad.append("창 자리 계산 크기 %s, screen.small_canvas %s" % [rects, m.screen.small_canvas])
	Walk.tap_small(self, m)
	await _frames(3)
	_whole_check(bad, "누르기 → 큰 운전 화면", false, 0)
	await Walk.to_village(self, m)
	if t.side_show.visible or t.side_stage.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		bad.append("마을 화면인데 옆 화면이 보이거나 그려짐")
	Walk.click(self, m.back_button.get_global_rect().get_center())   # [뒤로] → 운전
	await _frames(2)
	_whole_check(bad, "마을 → [뒤로] 운전", false, 0)
	Walk.click(self, m.small_button.get_global_rect().get_center())   # [작게]
	await _frames(3)
	_whole_check(bad, "[작게]", true, 1)
	_report(bad.is_empty(), "② 작은 창 = 가로 %s 창: 1배 480x270·2배 960x540 정수배 (줄이기 없음), 큰 화면과 같은 옆 화면 캔버스 그대로, 층마다 0~480 다 그림, 글자는 그림 위 왼쪽 위 돈 → 배수 (시간당 없음, U12 소수 둘째 자리 가장 긴 '×9.99'·'×15'도 1·2배 창 안), 아이콘 오른쪽 위, 창 자리 계산 480x270·960x540 %s" % [
			Feel.SIDE_SMALL_CANVAS, bad])


## v11 U12 [사용자 결정]: 배수 글자 소수 둘째 자리 → 작은 창 k배에서 가장 긴 글자 ("×9.99", 오버부스트 "×15")도 창 안 왼쪽 위 4분의 1, 돈 아래 (안 넘침)
func _speed_fit(bad: Array, k: int) -> void:
	var t = m.town
	m.set_process(false)
	for mm: float in [9.997, 15.5]:
		t.set_drive("town", mm, "drive", 1.0, false, "")
		await _frames(1)
		var canvas: Rect2 = m.canvas_rect
		var speed: Rect2 = t._speed_label.get_global_rect()
		var money: Rect2 = t._money_label.get_global_rect()
		if t._speed_label.text != tr("DRIVE_SPEED_HUD") % Road.mult_text(mm) or not Rect2(canvas.position, canvas.size / 2.0).encloses(speed) or speed.intersects(money):
			bad.append("작은 창 %d배 배수 '%s' %s가 왼쪽 위 밖이거나 돈 %s과 겹침 (캔버스 %s)" % [k, t._speed_label.text, speed, money, canvas])
	m.set_process(true)
	await _frames(2)


## 지금 화면이 작은 창(k배)/큰 운전 화면일 때 옆 화면이 그대로 붙었나 (작은 창은 창 = 캔버스 × k, 정수배)
func _whole_check(bad: Array, step: String, small: bool, k: int) -> void:
	var t = m.town
	var s = t.side_show
	var side = t.side
	var ok: bool = m.is_full() != small and s.visible and not t.picture.visible and s.stage == t.side_stage and s.material == null \
			and t.side_stage.size == Feel.BIG_CANVAS and side.get_parent() == t.side_stage and t.side_stage.get_parent() == m.stage \
			and s.rect() == Rect2(Vector2.ZERO, Feel.BIG_CANVAS) and m.stage.size == Feel.BIG_CANVAS \
			and t.side_stage.render_target_update_mode == SubViewport.UPDATE_ALWAYS
	if small:
		ok = ok and Vector2i(root.size) == Feel.SIDE_SMALL_CANVAS * k and m.canvas_scale == k and Rect2i(m.canvas_rect) == Rect2i(Vector2i.ZERO, Feel.SIDE_SMALL_CANVAS * k)
	if not ok:
		bad.append("%s: 창 %s, 캔버스 %s ×%d, 붙인 곳 %s, 셰이더 %s, 옛 그림 보임 %s" % [step, root.size, m.canvas_rect, m.canvas_scale, s.rect(), s.material != null, t.picture.visible])
	for name: String in ORDER:
		var xs: Array = side.pieces_shown.filter(func(p): return p[0] == name).map(func(p): return [p[3].position.x, p[3].end.x])
		if xs.is_empty() or xs.map(func(x): return x[0]).min() > 0.0 or xs.map(func(x): return x[1]).max() < Feel.BIG_CANVAS.x:
			bad.append("%s: %s 층이 0~480을 다 안 덮음 %s" % [step, name, xs])


## 작은 창 글자: 돈 → 그 아래 배수, 그림 위 왼쪽 위 (캔버스 왼쪽 위 4분의 1 안), 시간당·다음 할 일·별은 안 보임
func _small_text(bad: Array, step: String) -> void:
	var t = m.town
	var canvas: Rect2 = m.canvas_rect
	var corner := Rect2(canvas.position, canvas.size / 2.0)
	var money: Rect2 = t._money_label.get_global_rect()
	var speed: Rect2 = t._speed_label.get_global_rect()
	if not (t._money_label.is_visible_in_tree() and t._speed_label.is_visible_in_tree() and corner.encloses(money) and corner.encloses(speed)
			and speed.position.y >= money.position.y + money.size.y * 0.5 and not t._hourly_label.is_visible_in_tree()
			and not t._quest_label.is_visible_in_tree() and not t._star_label.is_visible_in_tree()):
		bad.append("%s 작은 창 글자: 돈 %s, 배수 %s (왼쪽 위 %s), 시간당 보임 %s" % [step, money, speed, corner, t._hourly_label.is_visible_in_tree()])


# ---------------- ③ 조각 섞기 ----------------

func _shuffle() -> void:
	var bad := []
	var firsts := {}
	for seed in 20:
		var seq := []
		for k in 1000:
			var p := SideView.piece(seed, k, 5)
			if not seq.is_empty() and seq[-1] == p:
				bad.append("씨앗 %d 조각 %d·%d 같음" % [seed, k - 1, k])
			if SideView.piece(seed, k, 5) != p:
				bad.append("씨앗 %d 조각 %d 다시 부르면 다름" % [seed, k])
			seq.append(p)
		for b in 200:
			var bag: Array = seq.slice(b * 5, b * 5 + 5)
			bag.sort()
			if bag != [0, 1, 2, 3, 4]:
				bad.append("씨앗 %d 묶음 %d = %s" % [seed, b, bag])
		firsts[str(seq.slice(0, 10))] = true
	var two := range(12).map(func(k): return SideView.piece(7, k, 2))
	var alt := range(1, 12).all(func(k): return two[k] != two[k - 1])
	var one := range(5).all(func(k): return SideView.piece(7, k, 1) == 0)
	_report(bad.is_empty() and firsts.size() >= 15 and alt and one,
			"③ 조각 섞기 (계산): 씨앗 20개 × 조각 1000개, 바로 이어 같은 조각 없음·5개씩 묶음마다 다 나옴·다시 불러도 같음, 씨앗마다 순서 다름 (처음 10개 %d가지), 조각 2개는 번갈아 %s %s" % [
			firsts.size(), two, bad.slice(0, 5)])


## 화면에서: 집 줄·앞쪽 조각이 이어 붙음 (조각 끝 = 다음 조각 시작, 정수 칸, 이웃 조각 그림이 다름). 땅 거리를 직접 놓음 (게임 시간은 멈춰 진행이 안 변함)
func _seams() -> void:
	var side = m.town.side
	var bad := []
	var seams := 0
	for travel: float in [0.0, 123.4, 479.6, 480.0, 1234.5, 5000.7, 98765.3]:
		_put(side, travel)
		await _frames(2)
		for name: String in ["row", "front", "road", "sky"]:
			var ps: Array = side.pieces_shown.filter(func(p): return p[0] == name)
			for i in range(1, ps.size()):
				seams += 1
				var a: Rect2 = ps[i - 1][3]
				var b: Rect2 = ps[i][3]
				if ps[i][1] != ps[i - 1][1] + 1 or a.end.x != b.position.x or b.position.x != floorf(b.position.x):
					bad.append("땅 %s %s: 조각 %s 끝 %s → %s 시작 %s" % [travel, name, ps[i - 1][1], a.end.x, ps[i][1], b.position.x])
				if name != "road" and name != "sky" and ps[i][2] == ps[i - 1][2] and ps[i][2] != Feel.SIDE_GAP_FRONT:   # U3 사이 구간 앞쪽은 그림 하나
					bad.append("땅 %s %s: 이웃 조각이 같은 그림 %s" % [travel, name, ps[i][2]])
	_report(bad.is_empty() and seams >= 20, "③ 조각 이음매 (화면): 땅 거리 7곳에서 집 줄·앞쪽·길·하늘 이음매 %d곳, 조각 끝 = 다음 조각 시작 (정수 칸), 이웃 조각 그림 다름 %s" % [seams, bad.slice(0, 5)])


# ---------------- ⑤ 땅 거리 ----------------

func _ground() -> void:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	tk.star = 0
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	var start := _first("drive")
	var arrive := _first("stop", start)
	var leave := _first("drive", arrive)
	var leg_s := arrive - start
	var bad := []
	var last := []
	var stops_seen := 0
	for c: float in [lerpf(start, arrive, 0.2), lerpf(start, arrive, 0.6), arrive - 0.01, arrive, lerpf(arrive, leave, 0.3), lerpf(arrive, leave, 0.7),
			leave - 0.01, leave, leave + 0.01, lerpf(leave, leave + leg_s, 0.5)]:
		tk.lap_clock = c
		await _frames(2)
		var phase := Trip.phase(b, s, 0)
		var offs: Array = side.layers_shown.map(func(l): return l[2])
		if not last.is_empty():
			var step: float = side.travel - last[0]
			var allow: float = maxf(0.0, c - last[1]) / leg_s * side.leg_len * (1.0 + Feel.SIDE_LEG_FIT) + 0.001   # U5: 문 맞추기로 구간을 최대 이만큼
			if step < 0.0 or step > allow:
				bad.append("lap_clock %.2f → %.2f: 땅 %.3f 뜀 (허용 %.3f)" % [last[1], c, step, allow])
			if phase == "stop" and last[3] == "stop":
				stops_seen += 1
				if side.travel != last[0] or offs != last[2]:
					bad.append("섰는데 움직임: 땅 %s → %s, 층 %s → %s" % [last[0], side.travel, last[2], offs])
		last = [side.travel, c, offs, phase]
	# 바퀴가 바뀌는 앞뒤: 복귀 길 끝 → 다음 바퀴 싣기 (진행 n + 1 → 0)
	var lap: float = Trip.lap_seconds(b, s, 0)
	tk.lap_clock = lap - 0.01
	await _frames(2)
	var t0: float = side.travel
	tk.lap_clock = 0.0
	await _frames(2)
	var wrap: float = side.travel - t0
	if Trip.phase(b, s, 0) != "load" or wrap < 0.0 or wrap > 0.01 / leg_s * side.leg_len * 1.5 + 0.001:
		bad.append("바퀴가 바뀔 때 땅 %.3f 뜀" % wrap)
	_report(bad.is_empty() and stops_seen >= 1, "⑤ 땅 거리 = 진행 × 구간 길이 (U2: 서는 곳 문에 맞춘 계획 위, 이상의 %s배 이하): 달림·섬·떠남·바퀴 바뀜에서 진행만큼만 (뜀 없음, 바퀴 바뀔 때 %.3f칸), 서 있는 동안 땅·층 7개 그대로 (%d번) %s" % [1.0 + Feel.SIDE_LEG_FIT,
			wrap, stops_seen, bad.slice(0, 5)])
	# 화면 흐름: +0 / +20 / +30 빠르기 (땅 칸 ÷ 게임 초), 움직임 줄이기
	var v0: Array = await _speed(0)
	var v20: Array = await _speed(20)
	var v30: Array = await _speed(30)
	Prefs.set_value("ui/reduce_motion", true)
	var rm: Array = await _speed(30)
	Prefs.set_value("ui/reduce_motion", false)
	var k0 := minf(v0[1], 3.0)
	var base: float = v0[0] / k0   # 1배 이상 땅 칸/초
	var ok: bool = v30[1] > 3.0 and absf(v20[0] / v0[0] - minf(v20[1], 3.0) / k0) < 0.02 and absf(v30[0] / v0[0] - 3.0 / k0) < 0.02 \
			and absf(rm[0] / v0[0] - 1.0 / k0) < 0.02
	# 화면에 보이는 땅 (문에 맞춘 계획): 구간마다 상한(3배, 움직임 줄이기 1배) 안
	var cap_ok: bool = [v0, v20, v30].all(func(v): return v[2] <= base * 3.0 * 1.02) and rm[2] <= base * 1.02
	_report(ok and cap_ok, "⑤ 화면 흐름 3배 상한·움직임 줄이기 1배: 이상 땅 칸/초 +0 %.1f (×%.2f), +20 %.1f (×%.2f), +30 %.1f (×%.2f, 3배에서 멈춤), 움직임 줄이기 +30 %.1f (= 1배). 문에 맞춘 화면 땅 칸/초 +0 %.1f, +20 %.1f, +30 %.1f, 움직임 줄이기 %.1f (상한 %.1f / %.1f)" % [
			v0[0], v0[1], v20[0], v20[1], v30[0], v30[1], rm[0], v0[2], v20[2], v30[2], rm[2], base * 3.0, base])
	tk.star = 0


## 강화 단계 star일 때 1번 집 가는 구간 20% → 80%에서 [이상 땅 칸 ÷ 게임 초, 진짜 배수, 화면 땅(문에 맞춘 계획) 칸 ÷ 게임 초]
func _speed(star: int) -> Array:
	var tk = m.state.truck(0)
	tk.star = star
	var st := _first("drive")
	var ar := _first("stop", st)
	tk.lap_clock = lerpf(st, ar, 0.2)
	await _frames(2)
	var i0: float = m.town.side.ideal
	var t0: float = m.town.side.travel
	tk.lap_clock = lerpf(st, ar, 0.8)
	await _frames(2)
	return [(m.town.side.ideal - i0) / (0.6 * (ar - st)), Trip.speed_mult(m.balance, m.state, 0), (m.town.side.travel - t0) / (0.6 * (ar - st))]


# ---------------- ④ 배달 문 (U2) ----------------

## 두 바퀴 동안 서는 곳마다 (진짜 시간 순서대로 lap_clock을 놓음). +0은 3·4번을 연속 배송(2번 옆집)으로 → 안 섬.
## U5: 구간 땅 빠르기 = 이상의 1 ± SIDE_LEG_FIT배 (같은 배수면 구간마다 거의 같음), 앞 구간에서 ± SIDE_LEG_FIT 안 (구간이 바뀔 때 안 튐), 흐름 3배 상한 안.
## 문 앞에 서는 것은 그 구간의 찾을 범위 안에 문이 있을 때 (없으면 범위 안에 문이 하나도 없어야 함), U7: 선 곳은 트럭만 (기사·상자 0),
## 설 때 전 층 멈춤 (선 순간과 0.1초 뒤)
func _doors() -> void:
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var bad := []
	var quiet_bad := []    # 배달 모습 0으로 선 곳에 기사·상자가 보임 (U7)
	var quiet_n := 0
	var depot_bad := []    # U8 바퀴 끝 짐 싣기가 물류센터 앞이 아님
	var depot_hits := [[0, 0], [0, 0]]   # 바퀴마다 [물류센터 문이 트럭 옆, 짐 싣기 본 수]
	var still_bad := []
	var spray_bad := []    # U10 ×3 이상: 선 곳에 닿는 순간 상자를 안 뿌림 (사이 구간 빼고)
	var sprays := 0
	var res := {}
	var gap_stops := {}
	var no_door := {}
	var ratios := {}       # 별 → 구간 빠르기 배수들 (서는 곳 순서)
	var jumps := {}        # 별 → 앞 구간 대비 가장 큰 바뀜
	var stills := 0
	for star: int in [0, 20]:
		res[star] = [0, 0]
		ratios[star] = []
		jumps[star] = 0.0
	var keep_seed: int = side.shuffle_seed
	for seed in DOOR_SEEDS:   # U6: 조각 섞기 씨앗마다 문 자리가 달라 결과가 갈렸음 → 고정 씨앗 여러 개
		side.shuffle_seed = seed
		_put(side, side.travel_at(0))   # 1번 마을 처음부터 (두 바퀴면 사이 구간도 지남)
		for star: int in [0, 20]:
			tk.star = star
			tk.lap_delay = 0.0
			var n: int = Trip.stops(m.balance, s, 0)
			var chain := PackedByteArray()
			chain.resize(n)
			if star == 0 and n >= 6:
				chain[2] = 1
				chain[3] = 1
			tk.lap_chain = chain
			tk.lap_clock = 0.0   # 싣는 중부터. U6: 별을 바꾸면 앞 별에서 계획한 구간 한가운데 → 배수가 올라 흐름 상한을 넘으면 그 자리에서 다시 계획
			await _frames(2)
			side._tosses.clear()   # 게임 시간이 멈춰 연출 시계도 멈춤 → 뿌린 상자가 안 사라짐
			var spray: bool = side.spray   # U10: +20 = ×3 → 안 서고 뿌림 (문 맞춤·멈춤 없음)
			var stops := _stop_starts()
			var at_door := 0
			var seen := 0
			var fit: float = Feel.SIDE_LEG_FIT + 0.0001
			var prev := -1.0   # 별을 바꾼 뒤 첫 곳은 구간 길이가 바뀌어 앞 구간과 안 견줌
			for lap in 2:
				for c: float in stops:
					var tossed: int = side._tosses.size()
					tk.lap_clock = c
					await _frames(2)
					if Trip.phase(m.balance, s, 0) != "stop":
						continue
					seen += 1
					var p: float = Trip.lap_stop_progress(m.balance, s, 0)
					if p >= 1.0 and p <= chain.size() and chain[int(p) - 1] == 1:
						bad.append("+%d: 연속 배송 곳 %s에 섬" % [star, p])
					var near := _nearest_door(side)
					var r: Array = side.last_stop   # 여기까지 온 구간 계획 [시작 진행, 시작 땅, 설 진행, 설 땅, 구간 길이, 문에 서나, 찾은 범위 아래 배수, 위 배수]
					var ratio: float = SideView.leg_ratio(r)
					ratios[star].append(ratio)
					if absf(ratio - 1.0) > fit or ratio < r[6] - 0.0001 or ratio > r[7] + 0.0001 or ratio * minf(side.mult, Feel.ROAD_FLOW_CAP) > Feel.ROAD_FLOW_CAP + 0.001:
						bad.append("씨앗 %d +%d 곳 %s: 구간 빠르기 이상의 %.3f배 × 배수 %.2f (찾은 범위 %.3f~%.3f, 흐름 상한 %s배)" % [seed, star, p, ratio, side.mult, r[6], r[7], Feel.ROAD_FLOW_CAP])
					if prev > 0.0:
						jumps[star] = maxf(jumps[star], absf(ratio / prev - 1.0))
						if absf(ratio / prev - 1.0) > fit:
							bad.append("+%d 곳 %s: 앞 구간 %.3f배 → %.3f배로 튐" % [star, p, prev, ratio])
					prev = ratio
					var shown: Array = side.fx_shown.filter(func(f): return f[0] == "driver" or f[0] == "parcel" or f[0] == "chain")
					var gap: bool = side.section(floori((floorf(side.travel * _row()) + side.door_x()) / 480.0))[1]
					if spray:   # U10: 닿는 순간 상자 하나 (사이 구간은 안 뿌림)
						sprays += 1
						var now_tossed: bool = side._tosses.size() > tossed   # v11 U72 손 닿는 문이 없으면 그 문이 올 때까지 기다림 (_toss_since)
						if (now_tossed and gap) or (not gap and not now_tossed and side._toss_since < 0.0):
							spray_bad.append("씨앗 %d +%d 곳 %s: 상자 %d → %d (사이 구간 %s, 기다림 %s)" % [seed, star, p, tossed, side._tosses.size(), gap, side._toss_since])
					else:
						quiet_n += 1   # U7: 배달 모습 0 (이 확인의 트럭은 상하차 그대로) = 트럭만 멈춤
						if not shown.is_empty():
							quiet_bad.append("씨앗 %d +%d 곳 %s: 기사·상자 %s" % [seed, star, p, shown.slice(0, 2)])
					if gap:
						gap_stops[star] = gap_stops.get(star, 0) + 1   # U3 사이 구간: 집이 없어 길가에 섬
					elif not spray:
						if absf(near - side.door_x()) <= 2.0 and r[5]:
							at_door += 1
						else:
							# 문 없는 자리에 서는 것은 그 구간에서 찾은 땅 범위 (이상의 r[6]~r[7]배) 안에 트럭 옆으로 올 문이 화면에 하나도 없을 때만
							# (문 x → 그 문이 트럭 옆에 오는 땅 = 지금 땅 + (문 x − 트럭 옆) ÷ 집 줄 빠르기)
							var want: float = (r[2] - r[0]) * r[4]
							var a: float = r[1] + want * r[6]
							var b: float = r[1] + want * r[7]
							var fits: Array = side.doors_shown.filter(func(d): var g: float = side.travel + (d.x - side.door_x()) / _row(); return g > a + 2.5 and g < b - 2.5)
							no_door[star] = no_door.get(star, 0) + 1
							if r[5] or not fits.is_empty():
								bad.append("+%d %d바퀴 곳 %s: 트럭 옆 %.1f, 가장 가까운 문 %.1f (문에 맞춘 계획 %s, 찾을 땅 %.0f~%.0f 안의 문 %s)" % [star, lap + 1, p, side.door_x(), near, r[5], a, b, fits])
					# 설 때 전 층 멈춤: 선 순간 → 0.1초 뒤
					var offs: Array = side.layers_shown.map(func(l): return l[2])
					var t0: float = side.travel
					tk.lap_clock = c + 0.1
					await _frames(2)
					if not spray and Trip.phase(m.balance, s, 0) == "stop":
						stills += 1
						if side.travel != t0 or side.layers_shown.map(func(l): return l[2]) != offs:
							still_bad.append("+%d 곳 %s: 땅 %.2f → %.2f, 층 %s → %s" % [star, p, t0, side.travel, offs, side.layers_shown.map(func(l): return l[2])])
					# 다음 바퀴로: 복귀 길 끝 (진행이 이어짐). U8: 바퀴 끝 = 물류센터에서 짐 싣기 (바퀴 시계를 처음으로 → 진행이 이어짐).
				# 첫 바퀴 = 땅을 옮긴 뒤 (켤 때처럼 트럭 옆 조각에 물류센터를 두고 다음 것을 정함), 둘째 바퀴 = 이어 달린 바퀴
				tk.lap_clock = Trip.lap_seconds(m.balance, s, 0) - 0.01
				await _frames(2)
				tk.lap_clock = 0.0
				await _frames(2)
				if not side._gas_now.is_empty():   # v11 U72 도착한 땅이 셔터와 다르면 (U92 한 바퀴 3배: +0에서 정한 물류센터를 +20 흐름 상한이 못 늘려 닿음) 싣기 처음 _gas_now[4]초에 셔터로 옮겨 댐 → 그 뒤에 봄
					tk.lap_clock = side._gas_now[4] + 0.01
					await _frames(2)
				_at_depot(side, "씨앗 %d +%d %d바퀴" % [seed, star, lap + 1], depot_bad, depot_hits[lap])
			res[star] = [res[star][0] + at_door, res[star][1] + seen]
	side.shuffle_seed = keep_seed
	tk.star = 0
	tk.lap_chain = PackedByteArray()
	var village0: int = res[0][1] - gap_stops.get(0, 0)
	var village20: int = res[20][1] - gap_stops.get(20, 0)
	var spread := func(a: Array) -> String: return "%.3f~%.3f" % [a.min(), a.max()] if not a.is_empty() else "없음"
	_report(bad.is_empty() and spray_bad.is_empty() and res[0][0] >= 1 and village0 > 0 and res[0][1] >= 10 and res[20][1] >= 10 and sprays == res[20][1],
			"④ 구간 땅 빠르기 (같은 배수, 서는 곳 사이 구간마다 문에 맞춘 계획, 조각 섞기 씨앗 %d개 × 두 바퀴): +0 %d곳 이상의 %s배, 앞 구간 대비 가장 큰 바뀜 %.1f%%, +20 %d곳 %s배, 바뀜 %.1f%% (한도 ±%d%%, 흐름 3배 상한 안). 문 앞에 섬 +0 마을 %d곳 중 %d곳 (%.0f%%), 나머지는 찾을 범위 안에 문이 없음. +20 (×%s 이상 = 안 서고 뿌림, U10)은 문 맞춤 없이 닿는 순간 상자 (마을 %d곳 모두, 사이 구간 %d곳은 안 뿌림). 사이 구간 +0 %d곳은 트럭만, 3·4번 = 2번 옆집은 안 섬 %s %s" % [
			DOOR_SEEDS, res[0][1], spread.call(ratios[0]), jumps[0] * 100.0, res[20][1], spread.call(ratios[20]), jumps[20] * 100.0, roundi(Feel.SIDE_LEG_FIT * 100.0),
			village0, res[0][0], 100.0 * res[0][0] / maxi(village0, 1), Feel.SIDE_SPRAY_MULT, village20, gap_stops.get(20, 0),
			gap_stops.get(0, 0), bad.slice(0, 5), spray_bad.slice(0, 5)])
	_report(quiet_bad.is_empty() and quiet_n >= 100 and not FileAccess.get_file_as_string("res://scripts/ui/side_view.gd").contains("_driver("),
			"④ 배달 = 트럭만 멈췄다 감 (U7, 배달 모습 0, 씨앗 %d개 × +0 서는 곳 %d곳): 기사·상자 그림 0, side_view.gd에 기사 그리기 없음 %s" % [DOOR_SEEDS, quiet_n, quiet_bad.slice(0, 5)])
	_report(depot_bad.is_empty() and depot_hits[0][1] + depot_hits[1][1] == DOOR_SEEDS * 4,
			"④ 짐 싣기 = 물류센터 앞 (U8): 씨앗 %d개 × +0·+20 × 두 바퀴 끝 %d번 모두 트럭 옆 조각이 물류센터 (%s, 바퀴를 떠날 때 화면 밖 앞에 정하고 구간들이 ±%d%% 안에서 맞춰 감), \"%s\" 말풍선 + 막대. 물류센터 셔터 가운데(dock)가 딱 트럭 가운데 (±2칸): 땅을 옮긴 뒤 첫 바퀴 %d / %d번, 이어 달린 바퀴 %d / %d번 (못 맞추면 그 조각 안 다른 자리) %s" % [
			DOOR_SEEDS, depot_hits[0][1] + depot_hits[1][1], Feel.SIDE_DEPOT, roundi(Feel.SIDE_LEG_FIT * 100.0), tr("DRIVE_LOAD_BUBBLE"),
			depot_hits[0][0], depot_hits[0][1], depot_hits[1][0], depot_hits[1][1], depot_bad.slice(0, 5)])
	_report(still_bad.is_empty() and stills >= 10, "④ 설 때 전 층 멈춤 (+0 서는 곳 %d곳, 선 순간과 0.1초 뒤 땅·층 7개 그대로) %s" % [stills, still_bad.slice(0, 5)])


## U8 짐 싣는 중: 트럭 옆(door_x) 집 줄 조각이 물류센터, 셔터 가운데(dock)가 트럭 가운데면 hits[0], "짐 싣는 중" 말풍선 + 막대
func _at_depot(side, what: String, bad: Array, hits: Array) -> void:
	var at: float = side.door_x()
	var under: Array = side.pieces_shown.filter(func(pc): return pc[0] == "row" and pc[3].position.x <= at and pc[3].end.x > at)
	var piece_ok: bool = under.size() == 1 and under[0][2] == Feel.SIDE_DEPOT
	var t = m.town
	hits[1] += 1
	if piece_ok and absf(under[0][3].position.x + side.dock_x() - side.truck_rect().get_center().x) <= 2.0:   # 셔터 가운데 = 트럭 가운데
		hits[0] += 1
	if Trip.phase(m.balance, m.state, 0) != "load" or not piece_ok or not t._bubble.visible or t._bubble.text != tr("DRIVE_LOAD_BUBBLE") or not t.hold_bar.visible:
		bad.append("%s 짐 싣기: 트럭 옆 조각 %s, 말풍선 %s '%s', 막대 %s (주유까지 %d바퀴, 주유소 %s, 물류센터 땅 %.0f / 지금 %.0f)" % [what, under.map(func(pc): return pc[2]), t._bubble.visible, t._bubble.text, t.hold_bar.visible,
				Trip.laps_to_fuel(m.balance, m.state), side._gas, side._depot_t, side.travel])


## U8 오래 서는 까닭 (글자 층): 짐 싣기 막대 = 바퀴 시계 ÷ 지난번 싣기 초 (켜고 첫 싣기는 흐르는 막대), 돌발 펑크·졸음 말풍선 + 막대 = 선 뒤 ÷ lap_delay,
## 막대는 말풍선과 트럭 사이. 사이 구간에서는 선 곳이어도 땅이 달리던 빠르기 그대로 흐름. 정차 초 표 (노선·강화 단계별, Trip.phase를 훑어 잼)
func _holds() -> void:
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var t = m.town
	var bad := []
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	tk.star = 0
	# 짐 싣기 막대
	t._load_total = 0.0
	var load_end := _first("drive")
	tk.lap_clock = load_end * 0.5
	await _frames(2)
	if not t.hold_bar.visible or not t.hold_bar.indeterminate or t._bubble.text != tr("DRIVE_LOAD_BUBBLE"):
		bad.append("켜고 첫 싣기: 말풍선 '%s', 막대 %s (흐르는 막대 %s)" % [t._bubble.text, t.hold_bar.visible, t.hold_bar.indeterminate])
	tk.lap_clock = load_end   # 다 실음 → 싣기 초를 잼
	await _frames(2)
	var fills := []
	for f: float in [0.25, 0.5, 0.9]:
		tk.lap_clock = load_end * f
		await _frames(2)
		fills.append(snappedf(t.hold_bar.value, 0.001))
		var top: Vector2 = t.to_view(t._truck_rect().position)
		var bar: Rect2 = Rect2(t.hold_bar.position, t.hold_bar.size)
		if not t.hold_bar.visible or t.hold_bar.indeterminate or absf(t.hold_bar.value - f) > 0.01 \
				or bar.position.y < t._bubble.position.y + t._bubble.size.y or bar.end.y > top.y + 0.5:
			bad.append("짐 싣기 %.0f%%: 막대 %s %.3f %s (말풍선 아래 %.1f, 트럭 위 %.1f)" % [f * 100.0, t.hold_bar.visible, t.hold_bar.value, bar,
					t._bubble.position.y + t._bubble.size.y, top.y])
	# 돌발 (보이는 트럭이 이번 바퀴에 걸렸을 때): 펑크·졸음
	tk.lap_delay = 120.0
	var inc := _first("incident")
	var incs := []
	for kind: String in ["flat", "drowsy"]:
		m.incident_kinds[0] = kind
		tk.lap_clock = inc - 0.5
		await _frames(2)
		tk.lap_clock = inc + 0.01
		await _frames(2)
		tk.lap_clock = inc + 60.01
		await _frames(2)
		var key := "DRIVE_FLAT_BUBBLE" if kind == "flat" else "DRIVE_REST_BUBBLE"
		incs.append("%s '%s' %.2f" % [kind, t._bubble.text, t.hold_bar.value])
		if not t._bubble.visible or t._bubble.text != tr(key) or not t.hold_bar.visible or absf(t.hold_bar.value - 0.5) > 0.01:
			bad.append("돌발 %s: 말풍선 %s '%s', 막대 %s %.3f" % [kind, t._bubble.visible, t._bubble.text, t.hold_bar.visible, t.hold_bar.value])
	m.incident_kinds.erase(0)
	tk.lap_delay = 0.0
	_report(bad.is_empty(), "④ 오래 서는 까닭 (U8, 글자 층): 짐 싣기 \"%s\" + 막대 25·50·90%% → %s (켜고 첫 싣기는 흐르는 막대), 돌발 120초 중 60초 %s, 막대는 말풍선과 트럭 사이 %s" % [
			tr("DRIVE_LOAD_BUBBLE"), fills, incs, bad])
	# 사이 구간: 선 곳이어도 땅이 흐름 (main을 잠깐 멈추고 옆 화면에 직접)
	var row := ORDER.find("row")
	tk.lap_clock = _stop_starts()[0]
	await _frames(2)
	_put(side, side.travel_at(0, true) - 100.0 / _row())   # 사이 구간 시작이 캔버스 x 100 → 트럭 옆이 사이 구간
	await _frames(2)
	m.set_process(false)
	var p: float = Trip.lap_stop_progress(m.balance, s, 0)
	var n: int = Trip.stops(m.balance, s, 0)
	side._v = 40.0   # 달리던 빠르기 (잰 값 대신)
	var t0: float = side.travel
	var off0: int = side.layers_shown[row][2]
	for i in 6:
		side.set_state("town", 1.0, p, n, "stop", 0)
		side._process(0.05)
	await _frames(1)
	var gap_ok: bool = side.in_gap() and absf(side.travel - t0 - 40.0 * 0.3) < 0.01 and side.layers_shown[row][2] > off0
	var gap_text := "사이 구간 %s: 선 0.3초 동안 땅 %.1f칸 (달리던 40칸/초 그대로), 집 줄 %d → %d칸" % [side.in_gap(), side.travel - t0, off0, side.layers_shown[row][2]]
	m.set_process(true)
	# 정차 초 표: 노선·강화 단계마다 한 바퀴를 Trip.phase로 훑어 하는 일마다 이어진 초
	var keep_stage: int = s.company_stage
	var table := []
	for c: Array in [["town", 0], ["town", 20], ["city", 0], ["city", 20], ["long", 10], ["long", 20]]:
		s.company_stage = keep_stage if c[0] == "town" else GameState.AGENCY
		tk.lap_route = "long" if c[0] == "long" else ""
		tk.lap_cargo = 0   # 그 노선 평균 건수로 (서는 곳 수)
		tk.star = c[1]
		var lap: float = Trip.lap_seconds(m.balance, s, 0)
		var step := 0.01 if lap < 600.0 else 0.05
		var runs := {}
		var was := ""
		var since := 0.0
		var clock := 0.0
		while clock < lap:
			tk.lap_clock = clock
			var ph := Trip.phase(m.balance, s, 0)
			if ph != was:
				if was != "":
					runs[was] = runs.get(was, []) + [clock - since]
				was = ph
				since = clock
			clock += step
		runs[was] = runs.get(was, []) + [lap - since]
		var stops: Array = runs.get("stop", [])
		var drives: Array = runs.get("drive", [])
		var inc_text := ", ".join(m.balance.routes[c[0]].get("incidents", {}).keys().map(func(k): var i: Dictionary = m.balance.routes[c[0]]["incidents"][k]; return "%s %d초 (%d%%)" % [k, i["seconds"], roundi(i["chance"] * 100.0)]))
		var line := "%s +%d (×%.2f, 한 바퀴 %.0f초): 짐 싣기 %.2f초, 배달 정차 %d곳 × %.2f초, 서는 곳 사이 달리기 %.2f초, 돌발 %s" % [c[0], c[1],
				Trip.speed_mult(m.balance, s, 0), lap, runs.get("load", [0.0])[0], stops.size(), stops.max() if not stops.is_empty() else 0.0,
				drives.min() if not drives.is_empty() else 0.0, inc_text if inc_text != "" else "없음"]
		table.append(line)
		print("  [표] 정차 초 " + line)
	s.company_stage = keep_stage
	tk.lap_route = ""
	tk.lap_cargo = 0
	tk.star = 0
	tk.lap_clock = _first("drive") + 0.5   # 달리는 중으로 (싣는 중에 땅을 옮기면 물류센터로 옮겨져서 다음 확인 조각이 바뀜)
	await _frames(2)
	_report(gap_ok and table.size() == 6, "④ 사이 구간에서는 안 섬 (U8): %s. 정차 초 표 %d줄 ([표] 줄)" % [gap_text, table.size()])


# ---------------- ④ U10 진짜 창 녹화에서 찾은 것 ----------------

## 진짜 게임처럼 프레임마다 secs초 (main을 멈추고 main.set_drive와 같은 값을 옆 화면에 직접, 게임 초 dt씩. 바퀴가 끝나면 바퀴 시계를 처음으로) →
## 프레임마다 [하는 일, 땅, 트럭 옆이 사이 구간인가, 트럭 옆 집 줄 조각이 물류센터인가]
func _frames_real(secs: float, dt := 1.0 / 60.0) -> Array:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var row: Array = side._layer("row")
	var w: float = side._piece_w(row)
	var out := []
	for i in roundi(secs / dt):
		tk.lap_clock += dt
		if tk.lap_clock >= Trip.lap_seconds(b, s, 0):
			tk.lap_clock -= Trip.lap_seconds(b, s, 0)
		var ph := Trip.phase(b, s, 0)
		side.set_state(Trip.route_id(s, 0), Trip.speed_mult(b, s, 0), Trip.lap_stop_progress(b, s, 0), Trip.stops(b, s, 0), ph,
				Road.delivery_stage(Trip.unload_left(b, s, 0)), "", tk.lap_chain, tk.lap_clock)   # v11 U81 바퀴 시계도 (main과 같이: 짐 싣기 옮겨 대기)
		side._process(dt)
		out.append([ph, side.travel, side.in_gap(), side.depots.has(floori((floorf(side.travel * row[1]) + side.door_x()) / w))])
	return out


## 정차마다 [앞 땅 빠르기, 선 동안, 뒤] (칸/게임 초). 닿는 프레임·떠나는 프레임은 반 프레임만 움직여 빼고, 앞뒤는 6프레임씩. 앞뒤 6프레임이 모자라면 뺌
static func _stop_speeds(fr: Array, dt: float) -> Array:
	var out := []
	var v := func(i: int) -> float: return (fr[i][1] - fr[i - 1][1]) / dt
	var mean := func(a: int, e: int) -> float: return range(a, e + 1).map(v).reduce(func(x, y): return x + y, 0.0) / (e - a + 1)
	var i := 1
	while i < fr.size():
		if fr[i][0] == "stop" and fr[i - 1][0] != "stop":
			var e := i
			while e + 1 < fr.size() and fr[e + 1][0] == "stop":
				e += 1
			if i >= 7 and e + 7 < fr.size():
				out.append([mean.call(i - 6, i - 1), mean.call(i + 1, e), mean.call(e + 2, e + 7)])
			i = e
		i += 1
	return out


## U10: +0 (×1)·+20 (×3)·+28을 녹화 도우미와 같은 자리 (1번 마을, 1번 집까지 한가운데)에서 10초 → 0.2초마다 집 줄 칸.
## ×SIDE_SPRAY_MULT 이상은 0이 한 번도 없음, ×1은 마을 서는 곳에서 선 동안 땅 그대로. 뿌리기 정차·사이 구간 정차 (×1, 트럭 옆이 사이 구간) 앞·동안·뒤 빠르기 ±10%.
## 뿌리기로 두 바퀴 → 바퀴 끝 짐 싣기 때 트럭 옆 조각 = 물류센터 (둘째 바퀴. 첫 바퀴는 정차 초·빠르기를 아직 안 재서 지나칠 수 있음 — 보고만).
## v11 C44 뒤: 정차 초가 단계마다 달라 (+20 → +28을 한 번에 바꾼 뒤) 첫 뿌리기 정차에서 잰 정차 초로 남은 구간을 다시 맞춤 → 첫 정차는 보고만 (±10%는 둘째 정차부터)
func _spray() -> void:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var row: Array = side._layer("row")
	var dt := 1.0 / 60.0
	var bad := []
	var lines := []
	var worst := 0.0   # 정차 앞 대비 가장 큰 빠르기 차이
	var keep_seed: int = side.shuffle_seed
	side.shuffle_seed = 0
	m.set_process(false)
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	for star: int in [0, 20, 28]:
		tk.star = star
		var mm: float = Trip.speed_mult(b, s, 0)
		var st := _first("drive")
		tk.lap_clock = (st + _first("stop", st)) / 2.0
		_put(side, side.travel_at(0))
		var last := floori(side.travel * row[1])
		var fr := _frames_real(10.0, dt)
		var cells := []
		for k in range(11, fr.size(), 12):
			var off := floori(fr[k][1] * row[1])
			cells.append(off - last)
			last = off
		var phases := {}
		var still := 0
		for i in range(1, fr.size()):
			phases[fr[i][0]] = true
			if fr[i][0] == "stop" and fr[i - 1][0] == "stop" and not fr[i][2]:
				still += 1
				if fr[i][1] != fr[i - 1][1] and not side.spray:
					bad.append("×%.2f 마을 서는 곳에서 땅 %.2f → %.2f" % [mm, fr[i - 1][1], fr[i][1]])
		print("  [표] U10 진짜 게임 프레임 +%d (×%.2f) 0.2초마다 집 줄 칸 (10초): %s" % [star, mm, " ".join(cells.map(func(x): return str(x)))])
		if side.spray:
			var sp := _stop_speeds(fr, dt)
			if not sp.is_empty():
				lines.append("×%.2f 첫 뿌리기 정차 앞·동안·뒤 %.0f / %.0f / %.0f칸/초 (보고만)" % [mm, sp[0][0], sp[0][1], sp[0][2]])
			for x: Array in sp.slice(1):
				worst = maxf(worst, maxf(absf(x[1] / x[0] - 1.0), absf(x[2] / x[0] - 1.0)))
				if absf(x[1] / x[0] - 1.0) > 0.1 or absf(x[2] / x[0] - 1.0) > 0.1:
					bad.append("×%.2f 뿌리기 정차 앞·동안·뒤 %.0f / %.0f / %.0f칸/초" % [mm, x[0], x[1], x[2]])
			if cells.has(0) or cells.any(func(x): return x < 0) or phases.has("load") or phases.has("incident") or sp.size() < 3:
				bad.append("×%.2f: 0.2초 칸 %s, 하는 일 %s, 정차 %d번" % [mm, cells, phases.keys(), sp.size()])
			lines.append("×%.2f 0이 없음 (가장 적은 %d칸, 정차 %d번 지남)" % [mm, cells.min(), sp.size()])
		else:
			if still < 10 or not cells.has(0):
				bad.append("×%.2f: 선 프레임 %d, 0.2초 칸 %s (구간 %.1f칸, 돈 버는 노선 '%s', 뿌림 %s)" % [mm, still, cells, side.leg_len, side.lap_route, side.spray])
			lines.append("×%.2f 서는 곳마다 멈춤 (선 프레임 %d, 0인 0.2초 %d번)" % [mm, still, cells.count(0)])
	# 사이 구간 정차 (×1): 1번 집 1초 앞에서 트럭 옆이 사이 구간 조각 30칸 안쪽
	tk.star = 0
	tk.lap_clock = _first("stop", _first("drive")) - 1.0
	_put(side, side.travel_at(0, true) - (side.door_x() - 30.0) / row[1])
	var gf := _frames_real(2.0, dt)
	var gs := _stop_speeds(gf, dt)
	var in_gap: bool = gf.filter(func(f): return f[0] == "stop").all(func(f): return f[2])
	if gs.size() != 1 or not in_gap or absf(gs[0][1] / gs[0][0] - 1.0) > 0.1 or absf(gs[0][2] / gs[0][0] - 1.0) > 0.1:
		bad.append("사이 구간 정차 %s (선 동안 사이 구간 %s)" % [gs, in_gap])
	else:
		worst = maxf(worst, maxf(absf(gs[0][1] / gs[0][0] - 1.0), absf(gs[0][2] / gs[0][0] - 1.0)))
		lines.append("사이 구간 정차 ×1 앞·동안·뒤 %.1f / %.1f / %.1f칸/초" % gs[0])
	# 뿌리기로 두 바퀴: 바퀴 끝 짐 싣기 때 트럭 옆 = 물류센터
	for star: int in [20, 28]:
		tk.star = star
		tk.lap_clock = _first("drive") - 0.5   # 싣는 중 → 가장 가까운 조각이 물류센터, 떠날 때 다음 바퀴 끝 것을 정함
		_put(side, side.travel_at(0))
		var lf := _frames_real(Trip.lap_seconds(b, s, 0) * 2.0 + 0.5, dt)
		var arrive := []
		for i in range(1, lf.size()):
			if lf[i][0] == "load" and lf[i - 1][0] != "load":
				arrive.append(lf[i][3])
		if arrive.size() != 2 or not arrive[1]:
			bad.append("×%.2f 바퀴 끝 짐 싣기 때 트럭 옆 물류센터 %s" % [Trip.speed_mult(b, s, 0), arrive])
		lines.append("×%.2f 두 바퀴 끝 트럭 옆 물류센터 %s" % [Trip.speed_mult(b, s, 0), arrive])
	side.shuffle_seed = keep_seed
	tk.star = 0
	m.set_process(true)
	tk.lap_clock = _first("drive") + 0.5
	_put(side, side.travel_at(0))
	await _frames(2)
	_report(bad.is_empty(), "④ U10 진짜 게임 프레임 ([표] 줄): ×%s 이상은 안 섬 (10초 동안 0.2초마다 집 줄 칸 0 없음), ×1은 서는 곳마다 멈춤, 사이 구간·뿌리기 정차 앞·동안·뒤 땅 빠르기 = 앞의 ±10%% (가장 큰 차이 %.1f%%), 뿌리기 바퀴 끝 짐 싣기 = 물류센터 앞: %s %s" % [
			Feel.SIDE_SPRAY_MULT, worst * 100.0, lines, bad.slice(0, 6)])


# ---------------- ④ U11 주유소 ----------------

## 화면 속 집 줄 조각 중 x(캔버스)를 덮는 것 [층, k, 그림, Rect2] (없으면 빈 것)
func _piece_at(side, x: float) -> Array:
	var under: Array = side.pieces_shown.filter(func(pc): return pc[0] == "row" and pc[3].position.x <= x and pc[3].end.x > x)
	return under[0] if under.size() == 1 else []


## U11: 주유하는 바퀴 (fuel_laps = fuel_every_laps − 1 → Trip.laps_to_fuel 1)를 싣는 중부터 서는 곳마다 놓아 가고 (main이 매 프레임 옆 화면에),
## 바퀴 끝은 진짜 Trip.advance로 넘김 (다 배송한 것으로 → 배송 이벤트 없이 주유 이벤트만). 돈 넉넉 / 모자람 (외상) 두 번.
## 바퀴 끝: 트럭 가운데 = 주유소 조각 주유기 (±2칸), "주유 중" 말풍선·막대, "-N원" (외상이면 "외상 N원" 줄) = 이벤트 paid·left, 빨간 계열.
## 그다음 물류센터로 가는 동안 말풍선 없음 (땅이 주유기와 셔터 사이) → 셔터 가운데 = 트럭 가운데 + "짐 싣는 중" → 떠날 때 안 튐.
## 큰 운전 화면 "기름값 N원 쌓임" = fuel_due (0이면 숨김), 작은 창은 없음. 그림이 없으면 도형
## U14 [진짜 창 녹화: 글자가 말풍선에 겹치고 처음부터 흐려짐]: 작은 창 1배 (넉넉·외상), 2배·큰 화면 (외상)에서 바퀴 끝 "-N원"(외상 줄 포함) 글자 아래 끝 ≤
##   "주유 중" 말풍선 위 끝, FUEL_TEXT_HOLD초 감아도 불투명·말풍선 위·캔버스 안
func _fuel_stop() -> void:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var t = m.town
	var bad := []
	var seen := []
	var apart_bad := []   # U14
	var apart_seen := []
	tk.star = 0
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	for c: Array in [[100000, 30000, 1, false], [10000, 30000, 1, false], [10000, 30000, 2, false], [10000, 30000, 1, true]]:   # [돈, 쌓인 기름값, 작은 창 배수, 큰 화면]
		m.screen.set_small_scale(c[2])
		if c[3] != (m.screen.mode == ScreenMode.Mode.FULL):
			if c[3]:
				Walk.tap_small(self, m)
			else:
				await Walk.to_small(self, m)
			await _frames(3)
		var where := "큰 화면" if c[3] else "작은 창 %d배" % c[2]
		s.money = c[0]
		s.fuel_due = c[1]
		s.fuel_debt = 0
		s.fuel_laps = b.fuel_every_laps - 1
		tk.lap_clock = 0.0
		_put(side, side.travel_at(0))
		await _frames(2)
		for st: float in _stop_starts():
			tk.lap_clock = st
			await _frames(2)
		if side.gases.is_empty() or not side.gases.keys().all(func(k): return side.depots.has(k + 1)):
			bad.append("돈 %d: 주유소 %s 바로 뒤 물류센터 %s" % [c[0], side.gases.keys(), side.depots.keys()])
		tk.lap_clock = Trip.lap_seconds(b, s, 0) - 0.01
		await _frames(2)
		tk.lap_cargo = Trip.lap_cargo(b, s, 0)
		tk.lap_delivered = tk.lap_cargo   # 다 배송함 → 바퀴 끝 (주유)만
		var shown0: int = t.fuel_shown.size()
		m._advance_truck(0, 0.02)
		await _frames(2)
		# v11 U72 도착 자리 → 주유기 앞으로 옮겨 댄 뒤 (전엔 순간 이동). U74부터 옮겨 대는 초 = 거리 ÷ SIDE_DOCK_SPEED (_gas_now[4], 1초 ~ 주유 시간 − 0.2초)
		var gn: Array = side._gas_now.duplicate()   # v11 U81 [도착, 주유기, 셔터, 주유, 주유기까지 초, 셔터까지 초] (초 = 거리 ÷ 흐름 상한 + 처음·끝 고르게)
		var go_at: float = side.gas_arrive_at() + Feel.SIDE_GAS_SECONDS   # v11 U84 덧 2 주유는 주유기 앞에 선 뒤부터
		var go_s: float = gn[5] if gn.size() > 5 else Feel.SIDE_GAS_MOVE
		tk.lap_clock = (gn[4] if gn.size() > 4 else Feel.SIDE_DOCK_MOVE) + 0.1
		await _frames(2)
		var paid := mini(c[1], c[0])
		var want := tr("DRIVE_FUEL_PAID") % Fmt.money(paid) + ("\n" + tr("DRIVE_FUEL_DEBT") % Fmt.money(c[1] - paid) if c[1] > paid else "")
		var center: float = side.truck_rect().get_center().x
		var pc := _piece_at(side, center)
		var floats: Array = t.payouts().filter(func(l): return l.text == want)
		var gas_art: bool = side.tex(Feel.SIDE_GAS) != null
		var drawn_ok: bool = side.drawn.has(side.dir + Feel.SIDE_GAS + ".png") if gas_art else side.drawn.has("shape:row")
		seen.append("돈 %s·기름값 %s → '%s'" % [Fmt.money(c[0]), Fmt.money(c[1]), want.replace("\n", " / ")])
		if t.fuel_shown.size() != shown0 + 1 or t.fuel_shown[-1] != want or floats.size() != 1 or floats[0].get_theme_color("font_color") != Feel.COLOR_FUEL_PAID \
				or s.fuel_due != c[1] - paid or pc.is_empty() or pc[2] != Feel.SIDE_GAS or absf(pc[3].position.x + side.pump_x() - center) > 2.0 or not drawn_ok \
				or not t._bubble.visible or t._bubble.text != tr("DRIVE_FUEL_BUBBLE") or not t.hold_bar.visible:
			bad.append("돈 %d 바퀴 끝: 글자 %s, 떠오름 %d, 쌓인 기름값 %d, 트럭 옆 %s (주유기 %.1f, 트럭 가운데 %.1f, 그림 %s 그림 기록 %s), 말풍선 %s '%s' 막대 %s" % [
					c[0], t.fuel_shown.slice(shown0), floats.size(), s.fuel_due, pc.slice(1, 3), (pc[3].position.x + side.pump_x()) if not pc.is_empty() else -1.0,
					center, gas_art, drawn_ok, t._bubble.visible, t._bubble.text, t.hold_bar.visible])
		# U14: 글자 아래 끝 ≤ 말풍선 위 끝 → hold초 뒤에도 불투명·말풍선 위·캔버스 안 → 끝까지 감아 지움 (다음 경우가 글자 하나만 보게)
		if floats.size() == 1:
			var lab: Label = floats[0]
			var r0: Rect2 = lab.get_global_rect()
			var bub: Rect2 = t._bubble.get_global_rect()
			var tw: Tween = lab.get_meta(&"tween")
			tw.custom_step(Feel.FUEL_TEXT_HOLD - 0.05)
			var r1: Rect2 = lab.get_global_rect()
			var a1: float = lab.modulate.a
			apart_seen.append("%s %s: 글자 아래 %.0f / 말풍선 위 %.0f" % [where, Fmt.money(c[0]), r0.end.y, bub.position.y])
			if r0.end.y > bub.position.y or r1.end.y > bub.position.y or a1 < 0.99 or not t.area().encloses(lab.get_rect()):
				apart_bad.append("%s 돈 %d: 글자 %s → %.2f초 뒤 %s 불투명 %.2f, 말풍선 %s, 캔버스 %s" % [where, c[0], r0, Feel.FUEL_TEXT_HOLD - 0.05, r1, a1, bub, t.area()])
			tw.custom_step(Feel.SIDE_GAS_SECONDS)
		else:
			apart_bad.append("%s 돈 %d: 주유 글자 %d개" % [where, c[0], floats.size()])
		var pump_t: float = side.travel
		tk.lap_clock = go_at + go_s / 2.0   # 물류센터로 가는 중
		await _frames(2)
		var mid_t: float = side.travel
		if t._bubble.visible or mid_t <= pump_t + 1.0:
			bad.append("돈 %d 가는 중: 말풍선 %s '%s', 땅 %.1f → %.1f" % [c[0], t._bubble.visible, t._bubble.text, pump_t, mid_t])
		tk.lap_clock = go_at + go_s + 0.3
		await _frames(2)
		pc = _piece_at(side, center)
		if pc.is_empty() or pc[2] != Feel.SIDE_DEPOT or absf(pc[3].position.x + side.dock_x() - center) > 2.0 or side.travel <= mid_t \
				or not t._bubble.visible or t._bubble.text != tr("DRIVE_LOAD_BUBBLE"):
			bad.append("돈 %d 물류센터: 트럭 옆 %s, 말풍선 %s '%s'" % [c[0], pc.slice(1, 3), t._bubble.visible, t._bubble.text])
		var dock_t: float = side.travel
		tk.lap_clock = _first("drive") + 0.05   # 떠남: 셔터 자리에서 이어서
		await _frames(2)
		if side.travel < dock_t or side.travel - dock_t > 0.1 * side.leg_len:
			bad.append("돈 %d 떠날 때 땅 %.1f → %.1f" % [c[0], dock_t, side.travel])
	await Walk.to_small(self, m)   # 아래 쌓인 기름값 글자는 작은 창 1배에서 시작
	m.screen.set_small_scale(1)
	await _frames(2)
	_report(apart_bad.is_empty(), "④ U14 기름값 글자와 말풍선 네모가 안 겹침 (작은 창 1배·2배·큰 화면, 외상 줄 포함): 글자 아래 끝 ≤ \"%s\" 말풍선 위 끝, %.1f초 뒤에도 또렷(불투명)·말풍선 위·캔버스 안 %s %s" % [
			tr("DRIVE_FUEL_BUBBLE"), Feel.FUEL_TEXT_HOLD, apart_seen, apart_bad])
	# 쌓인 기름값 글자: 큰 운전 화면만 (0이면 숨김)
	var label: Label = t._fuel_label
	var small_hidden: bool = not label.visible
	await Walk.tap_small(self, m)
	await _frames(2)
	var big_text := label.text
	var big_shown := label.is_visible_in_tree()
	s.fuel_due = 0
	await _frames(2)
	var zero_hidden := not label.visible
	s.fuel_due = 12345
	await _frames(2)
	await Walk.to_small(self, m)
	await _frames(2)
	if not small_hidden or not big_shown or big_text != tr("DRIVE_FUEL_DUE") % Fmt.money(20000) or not zero_hidden or label.visible:
		bad.append("쌓인 기름값 글자: 작은 창 숨김 %s, 큰 화면 %s '%s', 0이면 숨김 %s, 다시 작은 창 %s" % [small_hidden, big_shown, big_text, zero_hidden, label.visible])
	s.fuel_due = 0
	s.fuel_laps = 0
	_report(bad.is_empty(), "④ U11 주유소 (%s 그림 %s): 주유하는 바퀴 끝 = 물류센터 바로 앞 주유소 조각 주유기 옆 + \"%s\" 말풍선·막대 + 이벤트 paid·left 글자 %s (빨간 계열), %s초 뒤 물류센터 셔터로 (가는 동안 말풍선 없음) → \"%s\", 떠날 때 안 튐. 큰 운전 화면 \"%s\" (0이면 숨김, 작은 창 없음) %s" % [
			Feel.SIDE_GAS, "있음" if side.tex(Feel.SIDE_GAS) != null else "없음 = 도형", tr("DRIVE_FUEL_BUBBLE"), seen, Feel.SIDE_GAS_SECONDS, tr("DRIVE_LOAD_BUBBLE"),
			tr("DRIVE_FUEL_DUE") % Fmt.money(20000), bad])


## [QA] 운전 화면에서 엔진 단계가 바뀌는 순간 (진짜 게임처럼 프레임마다): 바뀐 프레임 땅 움직임이 앞뒤 1초 프레임 중 가장 큰 것 이하 (+0.5칸).
## 예전에는 +5 → +0에서 진행도가 줄어 바퀴가 바뀐 것으로 읽어 한 프레임에 3,000칸 넘게 뜀
func _star_jump() -> void:
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var dt := 1.0 / 60.0
	var bad := []
	var lines := []
	m.set_process(false)
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	for c: Array in [[5, 0], [0, 5], [0, 20], [20, 0], [20, 30]]:
		tk.star = c[0]
		tk.lap_clock = _first("drive") + 20.0
		_put(side, side.travel_at(0))
		var a := _frames_real(1.0, dt)
		tk.star = c[1]
		var z := _frames_real(1.0, dt)
		var steps := func(fr: Array, from: int) -> Array: return range(from, fr.size()).map(func(i): return fr[i][1] - fr[i - 1][1])
		var normal: float = (steps.call(a, 2) + steps.call(z, 1)).max()
		var jump: float = z[0][1] - a[-1][1]
		lines.append("+%d → +%d 바뀐 프레임 %.2f칸 (앞뒤 가장 큰 %.2f)" % [c[0], c[1], jump, normal])
		if jump < -0.01 or jump > normal + 0.5:
			bad.append(lines[-1])
	tk.star = 0
	m.set_process(true)
	tk.lap_clock = _first("drive") + 0.5
	_put(side, side.travel_at(0))
	await _frames(2)
	_report(bad.is_empty(), "④ [QA] 엔진 단계가 바뀌어도 땅이 이어짐 (진행도가 새 빠르기로 다시 계산돼도 마을을 건너뛰지 않음): %s %s" % [lines, bad])


## [QA] 언어를 바꿀 때 떠 있던 알림·줄 선 알림: 계산 쪽 알림 (main._notify) 둘을 띄우고 English로 → 둘 다 영어, 다시 한국어
func _notice_lang() -> void:
	var t = m.town
	if t._notice.has_meta(&"tween"):
		(t._notice.get_meta(&"tween") as Tween).kill()
	t._notice_queue.clear()
	t._next_notice()
	m._notify({ "head": func(): return tr("NOTICE_RANK_FIRST") })
	m._notify({ "head": func(): return tr("NOTICE_AGENCY") })
	await _frames(1)
	var ko := [t._notice.text, t._notice_queue[0] if not t._notice_queue.is_empty() else ""]
	TranslationServer.set_locale("en")
	await _frames(2)
	var en := [t._notice.text, t._notice_queue[0] if not t._notice_queue.is_empty() else ""]
	var want := [tr("NOTICE_RANK_FIRST"), tr("NOTICE_AGENCY")]
	TranslationServer.set_locale("ko")
	await _frames(2)
	var back := [t._notice.text, t._notice_queue[0] if not t._notice_queue.is_empty() else ""]
	_report(en == want and ko != en and back == ko and t._busy(), "④ [QA] 언어를 바꾸면 떠 있는 알림·줄 선 알림도 새 언어로: 한국어 %s → English %s → 한국어 %s" % [ko, en, back])


## 트럭 0의 이번 바퀴 "stop"이 시작하는 lap_clock들 (0.01초씩 훑음, lap_clock은 그대로 둠)
func _stop_starts() -> Array:
	var t = m.state.truck(0)
	var keep: float = t.lap_clock
	var out := []
	var was := ""
	var c := 0.0
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		var ph := Trip.phase(m.balance, m.state, 0)
		if ph == "stop" and was != "stop":
			out.append(c + 0.001)
		was = ph
		c += 0.01
	t.lap_clock = keep
	return out


## 화면 속 문 중 트럭 옆(door_x)에 가장 가까운 x (없으면 −1000)
func _nearest_door(side) -> float:
	var best := -1000.0
	for d: Vector2 in side.doors_shown:
		if absf(d.x - side.door_x()) < absf(best - side.door_x()):
			best = d.x
	return best


## U7 배달 모습 (main을 잠깐 멈추고 옆 화면에 진행·시간을 직접 넣음): 서는 곳 여섯을 차례로 지나며 [진짜 배수, 배달 모습].
## U10: 옆 화면은 배수 규칙이 우선 — ×1이면 모습 0~3 모두 트럭만 멈춤 (선 0.3초 동안 땅·층 그대로, 기사·상자 없음). ×SIDE_SPRAY_MULT 이상이면 (모습 0이어도)
## 선 동안에도 땅이 달리던 빠르기 그대로 흐르고, 닿는 순간 가장 가까운 문 쪽으로 상자 (모습 3은 둘), 상자 목표가 집 줄과 같이 흐름, 연출도 달리는 모습.
## 다시 달릴 때 땅이 안 튐. 펑크 타이어·졸음 = 기사 없음, "+돈"은 트럭 위
func _delivery_looks() -> void:
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var t = m.town
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	tk.lap_clock = lerpf(_first("drive"), _stop_starts()[0], 0.5)
	await _frames(2)
	_put(side, side.door_travels(side.travel_at(0), side.travel_at(0) + 600.0)[0])   # 1번 마을 (사이 구간이면 상자를 안 뿌림)
	await _frames(2)
	var p: float = Trip.lap_stop_progress(m.balance, s, 0)
	var n: int = Trip.stops(m.balance, s, 0)
	var row := ORDER.find("row")
	var dt := 0.05
	var bad := []
	var looks := []
	m.set_process(false)
	side._tosses.clear()   # ④ +20 (뿌리기)에서 뿌린 상자 (게임 시간이 멈춰 안 사라짐)
	for c: Array in [[1.0, 0], [1.0, 1], [1.0, 2], [1.0, 3], [Feel.SIDE_SPRAY_MULT, 0], [6.5, 3]]:
		var mm: float = c[0]
		var d: int = c[1]
		var flow := mm >= Feel.SIDE_SPRAY_MULT   # U10: 안 섬
		var h := floorf(p) + 1.0   # 다음 서는 곳
		while p < h - 0.1:   # 달림 (빠르기를 잼)
			p = minf(p + 0.05, h - 0.1)
			side.set_state("town", mm, p, n, "drive", d)
			side._process(dt)
		var v: float = side._v
		var acts_drive: Array = side.acts.duplicate()
		side.set_state("town", mm, h, n, "stop", d)   # 닿음
		await _frames(1)
		var t0: float = side.travel
		var off0: int = side.layers_shown[row][2]
		var sent: Array = side.fx_shown.filter(func(f): return f[0] == "parcel").map(func(f): return f[2])
		var near: Array = side.toss_doors()   # v11 U72 손 닿는 문 (가까운 것부터. 없으면 문이 올 때까지 안 뿌림)
		var acts_stop: Array = side.acts.duplicate()
		for i in 6:   # 선 채로 0.3초
			side.set_state("town", mm, h, n, "stop", d)
			side._process(dt)
		await _frames(1)
		var moved: float = side.travel - t0
		var off1: int = side.layers_shown[row][2]
		var flying: Array = side.fx_shown.filter(func(f): return f[0] == "parcel").map(func(f): return f[2])
		var drivers: Array = side.fx_shown.filter(func(f): return f[0] == "driver")
		var t1: float = side.travel
		p = h + 0.02   # 다시 달림
		side.set_state("town", mm, p, n, "drive", d)
		side._process(dt)
		var back: float = side.travel - t1
		var want: float = v * (1.0 if flow else 0.0) * dt * 6.0
		looks.append("×%s 모습 %d: 섬 땅 %.1f칸 (달리던 %.0f칸/초), 상자 %d" % [mm, d, moved, v, sent.size()])
		if not drivers.is_empty() or v <= 0.0 or absf(moved - want) > want * 0.02 + 0.01 or back < 0.0 or back > maxf(0.02 * side.leg_len * (1.0 + Feel.SIDE_LEG_FIT), v * dt if flow else 0.0) + 0.5:   # v11 U81 안 서는 정차에서 나오는 프레임 = 달리던 빠르기 한 프레임 몫
			bad.append("×%s 모습 %d: 기사 %s, 섬 땅 %.2f (기대 %.2f), 다시 달릴 때 %.2f" % [mm, d, drivers, moved, want, back])
		if not flow:
			if not sent.is_empty() or not flying.is_empty() or off1 != off0:
				bad.append("×%s 모습 %d: 트럭만 멈춰야 하는데 상자 %s·%s, 집 줄 %d → %d" % [mm, d, sent, flying, off0, off1])
		else:
			var count := mini(2 if Feel.STOP_FLOW[d] >= 1.0 else 1, near.size())
			var follow := near.is_empty() or (flying.size() == sent.size() and range(sent.size()).all(func(i): return absf(flying[i].x - (sent[i].x - (off1 - off0))) < 0.01))
			if sent.size() != count or (count > 0 and sent[0] != near[0]) or off1 <= off0 or not follow or acts_stop != acts_drive or side.look != "drive":
				bad.append("×%s 모습 %d: 상자 %s (가장 가까운 문 %s, %d개), 0.3초 뒤 %s, 집 줄 %d → %d, 연출 달릴 때 %s / 선 곳 %s" % [mm, d, sent, near, count, flying, off0, off1, acts_drive, acts_stop])
	side._tosses.clear()
	side.set_state("town", 1.0, p, n, "incident", 0, "flat")
	await _frames(2)
	var flat: Array = side.fx_shown.map(func(f): return f[0])
	side.set_state("town", 1.0, p, n, "incident", 0, "drowsy")
	await _frames(2)
	var rest: Array = side.fx_shown.map(func(f): return f[0])
	if not flat.has("flat") or flat.has("driver") or rest.has("driver"):
		bad.append("돌발: 펑크 %s, 졸음 %s" % [flat, rest])
	m.set_process(true)
	# "+돈": 옆 트럭 위
	t.show_payout(1234)
	await _frames(1)
	var label: Label = t.payouts()[-1]
	var body: Rect2 = t._truck_rect()
	var top: Vector2 = t.to_view(body.position)
	var end: Vector2 = t.to_view(body.end)
	var lr := Rect2(label.position, label.size)
	if lr.end.y > top.y + 0.5 or lr.get_center().x < top.x - 1.0 or lr.get_center().x > end.x + 1.0:
		bad.append("\"+돈\" 자리 %s, 트럭 %s~%s" % [lr, top, end])
	_report(bad.is_empty(), "④ 배달 모습 (U7 기사 없음, U10 배수 규칙): ×1은 모습 0~3 모두 트럭만 멈춤 (선 동안 땅·집 줄 그대로, 상자 없음), ×%s 이상은 안 서고 상자 하나 (모습 3은 둘)를 가장 가까운 문 쪽으로 (선 동안에도 땅이 달리던 빠르기 그대로, 상자 목표가 집 줄과 같이 흐름, 연출도 달릴 때와 같음), 다시 달릴 때 안 튐, 펑크 타이어·졸음 트럭만, \"+돈\"은 트럭 위 %s %s" % [Feel.SIDE_SPRAY_MULT, looks, bad])


## U59 던지는 상자 그림 (A5): art/style/parcel 다섯 장 = art/inbox/parcel 그대로, 날아가는 4장은 같은 칸·11×10 이하.
## 연출 시계를 직접 놓고 한 번 던짐: 오른쪽이면 0 → 1 → 2 → 3을 SIDE_PARCEL_SPIN번, 왼쪽이면 0 → 3 → 2 → 1 (뒤집기 없음), 칸 가운데 = 포물선 자리 (±1칸),
## 닿은 뒤 SIDE_PARCEL_REST초 놓인 그림 (맨 아래 줄 = 문 아래 줄, 가로 가운데 = 문 x ±1) 뒤 사라짐. 움직임 줄이기면 0번만, 그림이 없으면 네모 7×6 (닿으면 사라짐)
func _parcel_art() -> void:
	var side = m.town.side
	var bad := []
	var art: Array = side._parcels()
	for i in 5:
		var n: String = "parcel_rest" if i == 4 else "parcel_%d" % i
		var got := FileAccess.get_file_as_bytes(Feel.SIDE_PARCEL_DIR + n + ".png")
		if got.is_empty() or got != FileAccess.get_file_as_bytes("res://art/inbox/parcel/%s.png" % n):
			bad.append("%s 없음·A5 그림과 다름" % n)
	var sizes: Array = art.map(func(t): return Vector2i(t.get_size()))
	if art.size() != 5 or sizes.slice(0, 4).any(func(s): return s != sizes[0]) or sizes.any(func(s): return s.x > 11 or s.y > 10):
		bad.append("그림 %d장, 칸 %s (날아가는 4장 같은 칸, 11×10 이하)" % [art.size(), sizes])
	var still0: bool = Prefs.get_value("ui/reduce_motion")
	m.set_process(false)
	side.set_process(false)
	var row_off: float = floorf(side.travel * side._layer("row")[1])
	var lines := []
	var turns := roundi(4.0 * Feel.SIDE_PARCEL_SPIN)
	for c: Array in [["오른쪽", 60.0, false, art], ["왼쪽", -60.0, false, art], ["움직임 줄이기", 60.0, true, art], ["그림 없음", 60.0, false, []]]:
		Prefs.set_value("ui/reduce_motion", c[2])
		side.parcel_art = c[3]
		var to := Vector2(side.door_x() + c[1], 150.0)
		var t0: float = side._t
		side._tosses = [[t0, to.x + row_off, to.y, Feel.FLY_SECONDS]]
		var seq := []
		var rest_from := -1.0
		var gone := -1.0
		var steps := 60
		var total: float = Feel.FLY_SECONDS + Feel.SIDE_PARCEL_REST + 0.15
		for k in steps + 1:
			var age: float = total * k / steps
			side._t = t0 + age
			side._process(0.0)   # 지난 상자 지우기 + 다시 그리기 (게임 시간·땅은 그대로)
			side.log = []
			await process_frame
			var tex: Array = side.log.filter(func(l): return l[0] == "tex" and (art.has(l[1])))
			var boxes: Array = side.log.filter(func(l): return l[0] == "rect" and l[2] == Feel.COLOR_PARCEL and l[1].size == Feel.SIDE_PARCEL_SIZE)
			side.log = null
			var fly: Array = side.fx_shown.filter(func(f): return f[0] == "parcel")
			var rest: Array = side.fx_shown.filter(func(f): return f[0] == "parcel_rest")
			if fly.is_empty() and rest.is_empty():
				if gone < 0.0:
					gone = age
				continue
			if gone >= 0.0:
				bad.append("%s: %.2f초에 사라졌다가 %.2f초에 다시" % [c[0], gone, age])
			if not fly.is_empty():
				var f: Array = fly[0]
				if age >= Feel.FLY_SECONDS + 0.0001 or f[2] != to:
					bad.append("%s: %.2f초 날아감 (나는 초 %s), 목표 %s" % [c[0], age, Feel.FLY_SECONDS, f[2]])
				if c[3].is_empty():
					if f[3] != -1 or boxes.size() != 1 or not tex.is_empty():
						bad.append("%s %.2f초: 네모 %d개·그림 %d장 (%s)" % [c[0], age, boxes.size(), tex.size(), f[3]])
				elif tex.size() != 1 or tex[0][1] != art[f[3]] or tex[0][4] or tex[0][2].size != Vector2(sizes[0]) or (tex[0][2].get_center() - f[1]).abs().x > 1.0 or (tex[0][2].get_center() - f[1]).abs().y > 1.0:
					bad.append("%s %.2f초: %d번 그림 %s, 자리 %s (포물선 %s)" % [c[0], age, f[3], tex.size(), tex[0][2] if not tex.is_empty() else null, f[1]])
				if seq.is_empty() or seq[-1] != f[3]:
					seq.append(f[3])
			else:
				var r: Rect2 = rest[0][1]
				if rest_from < 0.0:
					rest_from = age
				if c[3].is_empty() or tex.size() != 1 or tex[0][1] != art[4] or roundi(r.end.y) - 1 != floori(to.y) or absf(r.get_center().x - to.x) > 1.0:
					bad.append("%s %.2f초: 놓인 그림 %s (문 %s)" % [c[0], age, r, to])
		var want: Array = [-1] if c[3].is_empty() else ([0] if c[2] else range(turns).map(func(i): return (i % 4 if c[1] > 0.0 else (4 - i % 4) % 4)))
		var lasted: float = (gone if gone >= 0.0 else total) - rest_from
		var rest_ok: bool = rest_from < 0.0 if c[3].is_empty() else (absf(rest_from - Feel.FLY_SECONDS) <= total / steps + 0.0001 and absf(lasted - Feel.SIDE_PARCEL_REST) <= total / steps + 0.0001)
		if seq != want or not rest_ok or gone < 0.0:
			bad.append("%s: 그림 차례 %s (기대 %s), 놓인 그림 %.2f초부터 %.2f초 (기대 %s초부터 %s초), 사라짐 %.2f초" % [c[0], seq, want, rest_from, lasted, Feel.FLY_SECONDS, Feel.SIDE_PARCEL_REST, gone])
		lines.append("%s %s%s" % [c[0], seq, "" if rest_from < 0.0 else " → 놓임 %.2f초" % lasted])
	Prefs.set_value("ui/reduce_motion", still0)
	side.parcel_art = null
	side._tosses.clear()
	side.set_process(true)
	m.set_process(true)
	await _frames(2)
	_report(bad.is_empty(), "④ U59 던지는 상자 그림 (A5 %s, 날아가는 4장 %s): %s %s" % [Feel.SIDE_PARCEL_DIR, sizes.slice(0, 1), " / ".join(lines), bad.slice(0, 5)])


## 조각 위 낱개·트럭 통통·배기 연기 (연출 시계를 직접 놓음. 게임은 멈춰 있음)
func _props_motion() -> void:
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var bad := []
	var seen := {}
	var moved := 0
	for travel: float in [0.0, 600.0, 1200.0, 1800.0, 2400.0, 3000.0]:
		_put(side, travel)
		for clock: float in [0.0, 0.3, 0.7, 1.1]:
			side._t = clock
			await _frames(2)
			var rows: Array = side.pieces_shown.filter(func(p): return p[0] == "row")
			for pr: Array in side.props_shown:
				seen[pr[0]] = true
				var foot: Vector2 = Vector2(pr[1].get_center().x, pr[1].end.y) - pr[2]
				if pr[2] != Vector2.ZERO:
					moved += 1
				if pr[2].length() > 1.0 or not rows.any(func(r): return foot.x >= r[3].position.x - 1.0 and foot.x <= r[3].end.x + 1.0) \
						or foot.y > side.road["road_y"]:
					bad.append("낱개 %s %s 움직임 %s" % [pr[0], pr[1], pr[2]])
	Prefs.set_value("ui/reduce_motion", true)
	side._t = 0.3
	await _frames(2)
	var still: bool = side.props_shown.all(func(pr): return pr[2] == Vector2.ZERO)
	var calm: bool = not side.fx_shown.any(func(f): return f[0] == "bounce" or f[0] == "smoke")
	Prefs.set_value("ui/reduce_motion", false)
	_report(bad.is_empty() and seen.size() >= 3 and moved > 0 and still,
			"④ 조각 위 낱개: %s가 집 줄 조각 위 (길 위 끝보다 위)에, 1칸씩 들썩 (%d번), 움직임 줄이기면 그대로 %s %s" % [seen.keys(), moved, still, bad.slice(0, 3)])
	# 트럭 통통·연기: 달릴 때만
	var start := _first("drive")
	tk.lap_clock = lerpf(start, _first("stop", start), 0.5)
	var ys := {}
	var smoke := false
	for clock: float in [0.0, 0.1, 0.2, 0.25]:
		side._t = clock
		await _frames(2)
		ys[side.truck_drawn.position.y] = true
		smoke = smoke or side.fx_shown.any(func(f): return f[0] == "smoke")
	tk.lap_clock = _stop_starts()[0]
	var stop_ys := {}
	for clock: float in [0.0, 0.2]:
		side._t = clock
		await _frames(2)
		stop_ys[side.truck_drawn.position.y] = true
	var r0: float = side.truck_rect().position.y
	_report(ys.size() == 2 and ys.has(r0) and ys.has(r0 - 1.0) and smoke and stop_ys.keys() == [r0] and calm,
			"④ 트럭 1칸 통통 + 배기 연기: 달릴 때 트럭 y %s (바퀴 자리 %s와 1칸 위), 연기 %s, 섰을 때 %s, 움직임 줄이기면 둘 다 없음 %s" % [ys.keys(), r0, smoke, stop_ys.keys(), calm])


# ---------------- ⑥ 마을 바꾸기 (U3) ----------------

func _villages() -> void:
	var side = m.town.side
	var t = m.town
	var bad := []
	var n: int = Feel.SIDE_ROUTE_VILLAGES["town"]["villages"].size()   # U15: 시골 노선 마을 (SIDE_VILLAGES에는 주택가·고속도로도 있음)
	var vp := Feel.SIDE_VILLAGE_PIECES
	var gp := Feel.SIDE_GAP_PIECES
	# v11 U89 터널: 이음 every개마다 SIDE_TUNNEL_AT번째는 SIDE_TUNNEL_PIECES조각 터널 (시골 마을 3개 = 한 바퀴에 한 번이라 바퀴마다 같은 자리)
	var every: int = side.tunnel_every("town")
	var tun := func(v: int): return every > 0 and posmod(v, every) == posmod(Feel.SIDE_TUNNEL_AT, every)
	var glen := func(v: int): return Feel.SIDE_TUNNEL_PIECES if tun.call(v) else gp
	var per := 0   # 한 바퀴 (마을 n개 + 그 뒤 사이 구간)
	for v in n:
		per += vp + glen.call(v)
	# 전환 바탕 (그림이 있거나 도형 색이 있을 때만): 사이 구간 마지막 조각 = 다음 마을로 들어감 → 첫 조각 = 앞 마을에서 나옴 → 들판.
	# 사이 구간이 1조각이라 둘 다면 들어가는 쪽, 나오는 쪽은 그 마을 마지막 조각 바탕으로 (터널 2조각이면 첫 조각이 나오는 쪽)
	var has := func(nm: String): return ResourceLoader.exists(Feel.SIDE_DIR + nm + ".png") or Feel.SIDE_SHAPE_COLORS.has(nm)
	var trans := func(way: String, v: int):
		var nm := "gap_mid_%s_%s" % [way, Feel.SIDE_VILLAGES[v][5]]
		return nm if Feel.SIDE_VILLAGES[v][5] != "" and has.call(nm) else ""
	var gap_mid := func(a: int, j: int):
		if j == glen.call(a) - 1 and trans.call("to", (a + 1) % n) != "":
			return trans.call("to", (a + 1) % n)
		return trans.call("from", a) if j == 0 and trans.call("from", a) != "" else Feel.SIDE_GAP_MID
	# 계산: 조각 순서 = 마을 vp개 → 사이 구간 gp개 → 다음 마을 …, 이웃 조각 그림 다름, 바탕 (바닷가 들고 날 때 전환 바탕).
	# U8 바퀴 끝 물류센터 조각은 ④에서 따로 → 여기서는 뺌. U89 덧 ④가 물류센터 자리 때문에 뺀 터널도 (놓는 규칙만 봄)
	side.depots.clear()
	side._no_tunnel.clear()
	var order := []
	for k in range(-per, per * 3):
		var s: Array = side.section(k)
		var row: String = side._row_piece(k, false)[0]
		var mid: String = side._row_piece(k, true)[0]
		var village: Array = Feel.SIDE_VILLAGES[s[0]]
		if k >= 0 and k < per:
			order.append(("터널%d" if s[1] and s[7] else "사이%d" if s[1] else "마을%d") % (s[0] + 1))
		var tunnel_row: String = Feel.SIDE_TUNNEL["in" if s[2] == 0 else ("out" if s[2] == s[6] - 1 else "inside")] if s[1] and s[7] else ""
		if (s[1] and s[7] != tun.call(s[0])) or (tunnel_row != "" and row != tunnel_row) or (tunnel_row == "" and not row.begins_with("gap_row_" if s[1] else village[1] + "_row_")):
			bad.append("조각 %d %s인데 %s" % [k, s, row])
		if row == side._row_piece(k - 1, false)[0]:
			bad.append("조각 %d·%d 같은 그림 %s" % [k - 1, k, row])
		var leave: String = trans.call("from", s[0])
		var want_mid: String = gap_mid.call(s[0], s[2]) if s[1] else leave if s[2] == vp - 1 and leave != "" and gap_mid.call(s[0], 0) != leave else village[4]
		if mid != want_mid:
			bad.append("조각 %d 바탕 %s (기대 %s)" % [k, mid, want_mid])
	var want_order := []
	for v in n:
		for i in vp:
			want_order.append("마을%d" % (v + 1))
		for i in glen.call(v):
			want_order.append(("터널%d" if tun.call(v) else "사이%d") % (v + 1))
	if order != want_order:
		bad.append("순서 %s" % [order])
	# 화면: 1번 → 2번 마을 사이 구간 시작·가운데·끝, 2번 → 3번(바닷가) 들어감, 3번 → 1번 나옴
	var g0: float = side.travel_at(0, true)
	var w := 480.0
	_put(side, g0 - 100.0 / _row())   # 사이 구간 시작이 캔버스 x 100
	await _frames(2)
	var cap1: Array = side.caps_shown.filter(func(c): return c[0] == "v1_cap")
	if cap1.is_empty() or cap1[0][2] or absf(cap1[0][1].get_center().x - 100.0) > 1.0 or absf(cap1[0][1].end.y - side.road["cap_bottom"]) > 0.5:
		bad.append("1번 마을 끝 담 끝 %s" % [side.caps_shown])
	var f_start: Array = side.fades_shown.duplicate(true)
	_put(side, g0 + (w * Feel.SIDE_GAP_PIECES / 2.0 - 240.0) / _row())   # 사이 구간 가운데가 화면 가운데
	await _frames(2)
	var f_mid: Array = side.fades_shown.duplicate(true)
	var label: Label = t._sign_label
	var small_sign: bool = label.is_visible_in_tree()   # U4: 작은 창 (1배)에서는 판 위 글자 없음
	Walk.tap_small(self, m)   # 큰 운전 화면 (3배)
	await _frames(3)
	_put(side, g0 + (w * Feel.SIDE_GAP_PIECES / 2.0 - 240.0) / _row())
	await _frames(2)
	if small_sign or m.screen.mode == ScreenMode.Mode.SMALL or t.zoom < Feel.SIDE_SIGN_TEXT_ZOOM:
		bad.append("표지판 글자: 작은 창에서 보임 %s, 큰 화면 %d배" % [small_sign, t.zoom])
	var board: Rect2 = side.sign_board
	var view_board := Rect2(t.to_view(board.position), board.size * t.zoom)
	var fronts: Array = side.pieces_shown.filter(func(p): return p[0] == "front").map(func(p): return p[2])
	if side.sign_village != 1 or absf(board.get_center().x - 240.0) > 2.0 or not label.is_visible_in_tree() or label.text != tr("SIDE_VILLAGE_2") \
			or absf(label.get_global_rect().get_center().x - view_board.get_center().x) > 1.5 or absf(label.get_global_rect().get_center().y - view_board.get_center().y) > 1.5 \
			or m.stage.is_ancestor_of(label) or not fronts.has(Feel.SIDE_GAP_FRONT):
		bad.append("가운데 표지판: 다음 마을 %d, 판 %s, 글자 %s \"%s\" %s (판 %s), 앞쪽 %s" % [side.sign_village, board, label.is_visible_in_tree(), label.text,
				label.get_global_rect(), view_board, fronts])
	_put(side, g0 + (w * Feel.SIDE_GAP_PIECES - 380.0) / _row())   # 사이 구간 끝이 캔버스 x 380
	await _frames(2)
	var cap2: Array = side.caps_shown.filter(func(c): return c[0] == "v2_cap")
	if cap2.is_empty() or not cap2[0][2] or absf(cap2[0][1].get_center().x - 380.0) > 1.0:
		bad.append("2번 마을 시작 담 끝 (뒤집음) %s" % [side.caps_shown])
	var f_end: Array = side.fades_shown.duplicate(true)
	# 먼 층: 먼 마을 v1_far → v2_far가 화면 가운데(240)가 사이 구간을 지나는 만큼 (시작 뒤 140칸 → 가운데 → 끝 앞 140칸), 산은 1·2번이 같은 그림이라 그대로
	var far := func(fs: Array): return fs.filter(func(f): return f[0] == "far")[0]
	var gap_w := w * Feel.SIDE_GAP_PIECES
	if far.call(f_start).slice(1, 3) != ["v1_far", "v2_far"] or absf(far.call(f_start)[3] - 140.0 / gap_w) > 0.01 or absf(far.call(f_mid)[3] - 0.5) > 0.01 \
			or absf(far.call(f_end)[3] - (gap_w - 140.0) / gap_w) > 0.01 or f_mid.filter(func(f): return f[0] == "mountain")[0].slice(1, 3) != ["v1_mountain", "v1_mountain"]:
		bad.append("먼 층 겹쳐 바꾸기 시작 %s 가운데 %s 끝 %s" % [f_start, f_mid, f_end])
	# 바닷가로 들어감 (2번 → 3번): 마지막 사이 조각 바탕 = gap_mid_to_sea, 산 → 바다 겹침 (U89 터널이면 터널 가운데, 표지판 없음)
	_put(side, side.travel_at(1, true) + (w * glen.call(1) / 2.0 - 240.0) / _row())
	await _frames(2)
	var mids: Array = side.pieces_shown.filter(func(p): return p[0] == "mid").map(func(p): return p[2])
	var mt: Array = side.fades_shown.filter(func(f): return f[0] == "mountain")[0]
	var last_k: int = floori(side.travel_at(1, true) * _row() / w) + glen.call(1) - 1   # U89 덧 3조각 터널 가운데는 산 앞면 → 마지막 조각 바탕을 직접 봄
	# U89 덧 4: 터널이면 카메라 (view_travel)가 입구·출구 그림에 서 있어 (가운데는 안 장면이 덮음) 겹침 비율도 카메라 자리 (화면 가운데 240) 기준
	var mt_want: float = ((side.view_travel() - side.travel_at(1, true)) * _row() + 240.0) / (w * glen.call(1))
	if not (mids.has("gap_mid_to_sea") or side._row_piece(last_k, true)[0] == "gap_mid_to_sea") or mt.slice(1, 3) != ["v1_mountain", "v3_sea"] or absf(mt[3] - mt_want) > 0.01 or side.sign_village != (-1 if tun.call(1) else 2):
		bad.append("바닷가로: 바탕 %s, 산 %s (기대 비율 %.3f), 표지판 %d" % [mids, mt, mt_want, side.sign_village])
	# 바닷가에서 나옴 (3번 → 1번): 첫 사이 조각 바탕 = gap_mid_from_sea
	_put(side, side.travel_at(2, true) + (w * Feel.SIDE_GAP_PIECES / 2.0 - 240.0) / _row())
	await _frames(2)
	mids = side.pieces_shown.filter(func(p): return p[0] == "mid").map(func(p): return p[2])
	mt = side.fades_shown.filter(func(f): return f[0] == "mountain")[0]
	if not mids.has("gap_mid_from_sea") or mt.slice(1, 3) != ["v3_sea", "v1_mountain"] or side.sign_village != 0:
		bad.append("바닷가에서: 바탕 %s, 산 %s, 표지판 %d" % [mids, mt, side.sign_village])
	# 2번 마을 전환 바탕이 생기면 (Codex): 1번 → 2번 사이 구간 = gap_mid_to_v2, 2번 마지막 조각 = gap_mid_from_v2 (사이 구간은 바닷가로 들어가는 것)
	var fake := ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	var keep_tex: Dictionary = side._tex.duplicate()
	side._tex["gap_mid_to_v2"] = fake
	side._tex["gap_mid_from_v2"] = fake
	var v2_gap: int = vp + glen.call(0) + vp   # 2번 마을 뒤 사이 구간 (U89 터널) 첫 조각
	var v2: Array = [side._row_piece(vp, true)[0], side._row_piece(v2_gap - 1, true)[0], side._row_piece(v2_gap, true)[0], side._row_piece(v2_gap + glen.call(1) - 1, true)[0],
			side._row_piece(v2_gap - 2, true)[0]]
	side._tex = keep_tex
	var want_v2: Array = ["gap_mid_to_v2", Feel.SIDE_VILLAGES[1][4], "gap_mid_from_v2", "gap_mid_to_sea", Feel.SIDE_VILLAGES[1][4]] if glen.call(1) > 1 \
			else ["gap_mid_to_v2", "gap_mid_from_v2", "gap_mid_to_sea", "gap_mid_to_sea", Feel.SIDE_VILLAGES[1][4]]   # 사이 구간이 2조각 이상이면 나오는 전환은 그 첫 조각
	if v2 != want_v2:
		bad.append("2번 마을 전환 바탕 %s (기대 %s)" % [v2, want_v2])
	var bridge: Array = side.drawn.keys().filter(func(k): return k.contains("bridge"))
	_report(bad.is_empty() and bridge.is_empty(),
			"⑥ 마을 바꾸기: 조각 순서 %s (되풀이), 마을 끝 담 끝 (보도 위) → 사이 구간 조각 %d개 (가운데 표지판 + 다음 마을 이름 \"%s\" 글자 층, 큰 화면 2배 이상만) → 뒤집은 다음 마을 담 끝, 먼 마을이 사이 구간을 지나는 만큼 겹쳐 바뀜, 바닷가 들 때 산 → 바다·gap_mid_to_sea, 날 때 gap_mid_from_sea, 2번 마을 전환 바탕은 파일이 있을 때만 (들 때 사이 구간·날 때 마을 마지막 조각), U89 터널 = 이음 %d번에 한 번 %d조각 (표지판 없음), 다리 없음 %s" % [
			want_order, Feel.SIDE_GAP_PIECES, tr("SIDE_VILLAGE_2"), every, Feel.SIDE_TUNNEL_PIECES, bad.slice(0, 4)])


## U4 (사용자 답): 표지판 가운데가 트럭 옆을 지나면 다음 마을 이름이 위쪽 가운데에 SIDE_BANNER_SECONDS 동안 (글자 층, 큰 화면·작은 창 둘 다),
## 처음·끝 페이드, 움직임 줄이기면 페이드 없이. ⑥ 다음이라 큰 운전 화면에서 시작 → 끝에 [작게]
func _banner() -> void:
	var side = m.town.side
	var t = m.town
	var bad := []
	var l: Label = t._banner
	var sign_at: float = side.travel_at(0, true) + (480.0 * Feel.SIDE_GAP_PIECES / 2.0 - side.door_x()) / _row()   # 1→2 표지판 가운데가 트럭 옆에 오는 땅
	t.banner_step(Feel.SIDE_BANNER_SECONDS)   # ⑥에서 땅을 옮기다 지난 표지판 글자는 끝냄
	_put(side, sign_at - 3.0)
	await _frames(2)
	var early: bool = l.visible
	_put(side, sign_at + 3.0)   # 막 지남
	await _frames(2)
	t.banner_step(Feel.SIDE_BANNER_SECONDS / 2.0)   # 게임 시간은 멈춰 있어 진짜 초를 직접 (가운데 = 페이드 없음)
	var view_c: Vector2 = t.to_view(Vector2(Feel.BIG_CANVAS.x / 2.0, Feel.SIDE_BANNER_Y))
	var big_ok: bool = l.is_visible_in_tree() and l.text == tr("SIDE_VILLAGE_2") and l.modulate.a == 1.0 and not m.stage.is_ancestor_of(l) \
			and l.get_global_rect().get_center().distance_to(view_c) <= 1.5
	var big_rect: Rect2 = l.get_global_rect()
	await Walk.to_small(self, m)   # 작은 창에서도 남은 시간만큼
	t.banner_step(0.0)
	var small_ok: bool = l.is_visible_in_tree() and l.get_global_rect().get_center().distance_to(t.to_view(Vector2(Feel.BIG_CANVAS.x / 2.0, Feel.SIDE_BANNER_Y))) <= 1.5 \
			and m.canvas_rect.encloses(l.get_global_rect()) and not t._sign_label.is_visible_in_tree()
	t.banner_step(Feel.SIDE_BANNER_SECONDS / 2.0 - Feel.SIDE_BANNER_FADE / 2.0)   # 끝 페이드 가운데
	var fading: float = l.modulate.a
	t.banner_step(Feel.SIDE_BANNER_FADE)
	var gone: bool = not l.visible
	Prefs.set_value("ui/reduce_motion", true)
	t.show_village_banner(2)
	t.banner_step(0.0)
	var calm: bool = l.visible and l.modulate.a == 1.0 and l.text == tr("SIDE_VILLAGE_3")
	t.banner_step(Feel.SIDE_BANNER_SECONDS)
	Prefs.set_value("ui/reduce_motion", false)
	if early or not big_ok or not small_ok or absf(fading - 0.5) > 0.05 or not gone or not calm or l.visible:
		bad.append("지나기 전 %s, 큰 화면 %s %s \"%s\" (기대 가운데 %s), 작은 창 %s, 끝 페이드 %.2f, 사라짐 %s, 움직임 줄이기 %s" % [early, big_ok, big_rect, l.text, view_c, small_ok, fading, gone, calm])
	_report(bad.is_empty(), "⑥ 마을 이름: 표지판이 트럭 옆을 지나면 위쪽 가운데에 \"%s\" %.1f초 (글자 층, 큰 화면·작은 창 둘 다, 처음·끝 %.1f초 페이드, 움직임 줄이기면 페이드 없이), 작은 창은 표지판 판 위 글자 없음 %s" % [
			tr("SIDE_VILLAGE_2"), Feel.SIDE_BANNER_SECONDS, Feel.SIDE_BANNER_FADE, bad])


# ---------------- ⑦ 지나가는 차 (U3) ----------------

func _passers() -> void:
	var side = m.town.side
	var bad := []
	var keep_helpers: int = side.helpers
	m.set_process(false)   # main이 매 프레임 옆 화면 상태를 덮지 않게 (배수·하는 일을 직접)
	var keep_road: Dictionary = side.road_rival
	side.road_rival = {}   # v11 U61 시골도 순위 → 길 라이벌 = 바로 위 회사 빠르기 (check_power ⑩). 여기는 길 라이벌이 없을 때의 지나가는 차
	var p: float = Trip.lap_stop_progress(m.balance, m.state, 0)
	var n: int = Trip.stops(m.balance, m.state, 0)
	var px := Feel.SIDE_PASS_PX
	var cases := []
	for c: Array in [[1.0, "drive"], [7.75, "drive"], [1.0, "stop"], [7.75, "stop"]]:
		side.set_state("town", c[0], p, n, c[1])
		# v11 U81: 화면 빠르기 = 자기 빠르기 (땅에 대해) − 땅 (흐름 배수 3배 상한 × px, 섰으면 0. U10 ×3 이상은 선 곳에서도 안 섬)
		var drive := minf(c[0], Feel.ROAD_FLOW_CAP) * px
		var ground := drive if c[1] == "drive" or c[0] >= Feel.SIDE_SPRAY_MULT else 0.0
		if absf(side.ground_px() - ground) > 0.01:
			bad.append("×%s %s 땅 %.1f칸/초 (기대 %.1f)" % [c[0], c[1], side.ground_px(), ground])
		for kind: String in Feel.SIDE_PASSERS:
			var own: float = Feel.SIDE_PASSERS[kind][0] * px
			if kind not in Feel.SIDE_SELF_PASSERS:   # 라이벌: 우리와 차이가 화면 너비 ÷ SIDE_PASS_STAY보다 작으면 그만큼 (v11 U84 머무는 시간 상한), 뒤로는 안 감
				var gap: float = Feel.BIG_CANVAS.x / Feel.SIDE_PASS_STAY
				if absf(own - drive) < gap:
					own = drive + (1.0 if own >= drive else -1.0) * gap
				own = maxf(own, 0.0)   # v11 U86 우리가 서도 라이벌은 안 섬
			var want := own - ground
			side.spawn_passer(kind)
			var v: float = side.passer["v"]
			var from_left: bool = side.passer["x"] < 0.0
			cases.append("%s ×%s %s: %.0f칸/초" % [kind, c[0], c[1], v])
			if absf(v - want) > 0.01 or from_left != (v > 0.0) or v < -ground - 0.01:
				bad.append("%s ×%s %s: 빠르기 %.1f (기대 %.1f), 왼쪽에서 %s" % [kind, c[0], c[1], v, want, from_left])
	# 배수 낮음 (×1): 라이벌 트럭이 우리를 추월 (+), 자전거·경운기는 우리가 추월 (−). 높음 (×7.75): 다 우리가 추월 (U81: 땅보다 빨리 뒤로는 안 감)
	side.set_state("town", 1.0, p, n, "drive")
	var low := { "rival": side.passer_speed("rival_truck"), "bike": side.passer_speed("bicycle") }
	side.set_state("town", 7.75, p, n, "drive")
	var high: float = side.passer_speed("rival_truck")
	if not (low["rival"] > 0.0 and low["bike"] < 0.0 and high < 0.0 and high >= -Feel.ROAD_FLOW_CAP * px):
		bad.append("추월 방향: ×1 라이벌 %.1f·자전거 %.1f, ×7.75 라이벌 %.1f" % [low["rival"], low["bike"], high])
	# 보조 트럭: 샀을 때만, 반대 차선 (왼쪽으로, 뒤집음)
	side.helpers = 0
	var none := range(300).filter(func(_i): return side.pick_passer()[1]).size()
	side.helpers = 1
	var some := range(300).filter(func(_i): return side.pick_passer()[1]).size()
	side.spawn_passer(Feel.SIDE_TRUCK, true)
	var hv: float = side.passer["v"]
	if none != 0 or some < 60 or some > 150 or hv >= 0.0 or absf(hv + (Feel.SIDE_HELPER_MULT + Feel.ROAD_FLOW_CAP) * px) > 0.01:   # U81 자기 빠르기 (왼쪽) − 땅
		bad.append("보조 트럭: 안 샀을 때 %d번, 샀을 때 300번 중 %d번, 빠르기 %.1f" % [none, some, hv])
	# 그림: 위쪽 차선 바퀴, 우리 바퀴 안 가림, 로고 (라이벌 = 시골 라이벌, 보조 트럭 = 우리 뒤집어)
	# U89 덧 4: 앞 확인 (_villages)이 땅을 터널에 놓아서, 게임 시간이 멈춘 채면 어두워짐이 안 끝나 안 장면 (지나가는 차 안 그림)이 남음 → 1번 마을 처음에서 다시
	_put(side, side.travel_at(0))
	side.cut()
	await _frames(2)
	var road: Dictionary = side.road
	for spec: Array in [["rival_truck", false], [Feel.SIDE_TRUCK, true], ["bicycle", false], ["cultivator", false]]:
		side.spawn_passer(spec[0], spec[1])
		side.passer["x"] = 200.0
		await _frames(2)
		var shown: Array = side.passers_shown
		var tex: Texture2D = side.tex(spec[0])
		var lift: float = 0.0 if tex == null else tex.get_height() - tex.get_image().get_used_rect().end.y
		var pw: float = side.pass_wheel_y()   # 다듬기 5 ㄴ: 먼 차선 = 아스팔트 윗가장자리 가까이, 우리 바퀴보다 16칸 이상 위 (같은 줄에서 뚫고 가 보이지 않게)
		if shown.size() != 1 or absf(shown[0][1].end.y - 1.0 - lift - pw) > 0.5 or shown[0][1].end.y - 1.0 - lift >= road["dash_y"] \
				or pw > road["asphalt_top"] + 4.0 or road["wheel_y_own"] - pw < 16.0 or shown[0][3] != spec[1]:
			bad.append("%s 그림 %s (바퀴 %s, 점선 %s, 아스팔트 위 %s, 우리 바퀴 %s)" % [spec[0], shown, pw, road["dash_y"], road["asphalt_top"], road["wheel_y_own"]])
		var want_logo: int = -1 if spec[1] else Feel.SIDE_RIVAL if spec[0] == "rival_truck" else -99
		if want_logo != -99 and not side.logos_shown.any(func(l): return l[0] == want_logo and shown[0][1].encloses(l[1])):
			bad.append("%s 로고 %s" % [spec[0], side.logos_shown])
	# 움직임: 진짜 1초 → 자기 빠르기만큼 − 땅이 실제로 흐른 칸 (여기선 땅을 안 옮김 = 자기 빠르기만), 화면 밖으로 나가면 없어짐
	side.spawn_passer("bicycle")
	side.passer["x"] = 200.0
	var x0: float = side.passer["x"]
	side._move_passer(1.0)
	var moved: float = side.passer["x"] - x0
	side._move_passer(100.0)
	if absf(moved - side.passer_own("bicycle")) > 0.01 or not side.passer.is_empty():
		bad.append("움직임 1초 %.1f, 나간 뒤 %s" % [moved, side.passer])
	side.helpers = keep_helpers
	side.road_rival = keep_road
	m.set_process(true)
	await _frames(2)
	_report(bad.is_empty(), "⑦ 지나가는 차: 화면 빠르기 = 자기 빠르기 (땅에 대해, 라이벌 = 배수 × %s) − 땅 (3배 상한, 섰으면 0, U10 ×%s 이상은 선 곳에서도 안 섬, U81 땅보다 빨리 뒤로 안 감) — ×1이면 라이벌 트럭이 우리를 추월·자전거·경운기는 우리가 추월, ×7.75면 다 우리가 추월, 보조 트럭은 샀을 때만 반대로 (300번 중 %d번), 위쪽 차선 바퀴·로고 %s %s" % [
			px, Feel.SIDE_SPRAY_MULT, some, cases, bad.slice(0, 4)])


# ---------------- 회사 로고·게시판 포스터 (U3) ----------------

func _logos() -> void:
	var side = m.town.side
	var bad := []
	m.set_process(false)
	await _frames(2)
	# 우리 트럭 옆면 = 우리 회사 로고 (v11 U55 GameState.logo, 15장 중)
	var logo_file: String = Logos.path(m.state.logo)
	var has_files := ResourceLoader.exists(logo_file)
	# 우리 로고 중 트럭 위에 있는 것 (U4: 조각 섞기에 따라 2번 마을 게시판 포스터도 우리 로고라 첫 것만 보면 안 됨)
	var mine: Array = side.logos_shown.filter(func(l): return l[0] == -1 and side.truck_drawn.encloses(l[1]))
	if mine.size() != 1 or mine[0][2] != (logo_file if has_files else "color"):
		bad.append("트럭 옆면 로고 %s (트럭 %s)" % [mine, side.truck_drawn])
	if side.logo_n(-1) != m.state.logo or side.logo_tex(77) != null or side.logo_tex(-2, 15) != null:
		bad.append("쓸 수 없는 로고를 읽음")
	# 게시판: 2번 마을 v2_row_4 조각을 화면 왼쪽 끝에
	var k := 0
	while side._row_piece(k, false)[0] != "v2_row_4":
		k += 1
	_put(side, (k * 480.0 + 0.5) / _row())
	var orders := {}
	var small_k := {}   # U60 순위 → 작은 종이 로고 배수 (1배 미만이면 안 그림)
	for rank: int in [0, 2, 5]:
		side.rank = rank
		await _frames(2)
		orders[rank] = side.posters_shown.map(func(ps): return [ps[0], ps[1]])
		var shown: Array = side.posters_shown
		for i in shown.size():
			var ps: Array = shown[i]
			var logo: Array = side.logos_shown.filter(func(l): return l[0] == ps[0] and ps[2].encloses(l[1]))
			# U4: 로고가 안 가려져야 → v11 U55: 종이 두 장을 먼저 그리고 로고를 위에 그림 (새 로고가 넓어 큰 종이 로고가 작은 종이 끝에 1칸 걸림).
			# 그래서 로고는 제 종이 안 + 두 로고끼리 안 겹침 + 로고가 종이보다 나중에 그려짐 (logos_shown 순서)
			var others: Array = side.logos_shown.filter(func(l): return l[0] != ps[0] and shown.any(func(o): return o[0] == l[0] and o[2].encloses(l[1])))
			# U60 작은 종이는 정수배만 (Feel.SIDE_POSTER_LOGO_MIN): 1배로 안 들어가면 로고 없음. 큰 종이는 늘 (1/2배)
			var lt: Texture2D = side.logo_tex(ps[0])
			var used := Vector2(lt.get_image().get_used_rect().size) if lt != null else Vector2(24, 24)
			var lk: float = SideView.logo_scale(used, side._logo_spot(ps[1], ps[2], false).size)
			var want: bool = lk >= Feel.SIDE_POSTER_LOGO_MIN.get(ps[1], 0.0)
			if ps[1] == "poster_small":
				small_k[rank] = lk
			if want == logo.is_empty() or (ps[1] == "poster_big" and logo.is_empty()) or (not logo.is_empty() and others.any(func(l): return l[1].intersects(logo[0][1]))) \
					or (not logo.is_empty() and logo[0][1].size != (used * lk).floor()):
				bad.append("순위 %d 포스터 %s 로고 %s (배수 %s, 그려야 %s, 겹침 %s)" % [rank, ps, logo, lk, want, others])
	var rival := Feel.SIDE_RIVAL
	if orders[0] != [[rival, "poster_big"], [-1, "poster_small"]] or orders[2] != [[-1, "poster_big"], [rival, "poster_small"]] or orders[5] != orders[0]:
		bad.append("포스터 순서 (뒤가 위) %s" % [orders])
	side.rank = 0
	m.set_process(true)
	await _frames(2)
	_report(bad.is_empty(), "회사 로고: 우리 트럭 옆면 = %d번 (%s, U55 GameState.logo), 0~14 밖은 안 읽음, 2번 마을 게시판 = 우리 + 시골 라이벌 포스터 (창업 전·%d위 밖 = 라이벌이 큰 종이, 1~%d위 = 우리가 큰 종이, 작은 종이는 오른쪽 아래에 위로, 로고끼리 안 가려짐. U60 작은 종이 로고는 정수배만, 1배로 안 들어가면 없음: 작은 종이 배수 %s) %s %s" % [
			m.state.logo, "그림" if has_files else "그림 없음 → 회사 색 네모", Feel.SIDE_POSTER_TOP_RANK, Feel.SIDE_POSTER_TOP_RANK, small_k, orders, bad.slice(0, 3)])
	if not has_files:
		print("[참고] %s 그림이 아직 안 들어옴 (--import 전?) → 회사 색 네모로 봄" % logo_file)


# ---------------- ⑧ 그림 파일·manifest ----------------

## manifest 두 모양 + 깨진 파일 (계산만, 시험 폴더 user://)
func _manifest() -> void:
	# a = 그림 페인 manifest 모양 (U4): 낱개 자리는 항목 키 ([그림 왼쪽 x, 맨 아래 줄 y], <키>_behind), 로고 자리는 singles, 맨 위 cap_bottom
	var a := { "files": [{ "file": "v1_row_1.png", "layer": "row", "w": 480, "h": 102, "y": 80, "doors": [[120, 170]], "ends": ["wall", "grass"],
				"cat": [31, 86], "laundry": [236, 100], "laundry_behind": true },
			{ "file": "road.png", "layer": "road", "w": 480, "h": 36, "y": 184 }], "road": { "wheel_y_own": 212, "dash_y": 200 },
			"singles": [{ "file": "truck.png", "w": 73, "h": 43, "logo": [6, 5, 36, 21] }], "cap_bottom": 180 }
	var b := { "files": { "v1_row_1": { "y": 81 } }, "wheel_y_own": 211, "asphalt_top": 188 }
	for pair: Array in [["a/", JSON.stringify(a)], ["b/", JSON.stringify(b)], ["broken/", "{ not json"]]:
		DirAccess.make_dir_recursive_absolute(TEST_DIR + pair[0])
		var f := FileAccess.open(TEST_DIR + pair[0] + "manifest.json", FileAccess.WRITE)
		f.store_string(pair[1])
		f.close()
	var ra := SideView.read_manifest(TEST_DIR + "a/manifest.json")
	var rb := SideView.read_manifest(TEST_DIR + "b/manifest.json")
	var broken := SideView.read_manifest(TEST_DIR + "broken/manifest.json")
	var none := SideView.read_manifest(TEST_DIR + "none/manifest.json")
	var sv := SideView.new()
	sv.use_dir(TEST_DIR + "a/")
	var wheel: float = sv.truck_rect().end.y - 1.0   # 바퀴 맨 아래 줄
	var road_a: Dictionary = sv.road.duplicate()
	var cat_w: float = Feel.SIDE_PROP_SHAPES["v1_cat"][0].x   # 시험 폴더엔 그림이 없어 도형 크기
	var laundry_w: float = Feel.SIDE_PROP_SHAPES["v1_laundry"][0].x
	var spots: Array = sv.props("v1_row_1", [80, 182])
	var shape_ok: bool = spots.has(["v1_cat", Vector2(31 + floorf(cat_w / 2.0), 87), false]) and spots.has(["v1_laundry", Vector2(236 + floorf(laundry_w / 2.0), 101), true]) 			and spots.size() == 2 and sv._logo_spot("truck", Rect2(100, 50, 73, 43), false) == Rect2(106, 55, 36, 21) 			and sv._logo_spot("truck", Rect2(100, 50, 73, 43), true) == Rect2(131, 55, 36, 21) and sv._ends("v1_row_1") == ["wall", "grass"] 			and sv._ends("gap_row_2") == ["grass", "grass"] and road_a["cap_bottom"] == 180.0
	sv.free()
	var ok: bool = ra["files"]["v1_row_1"]["y"] == 80.0 and ra["files"]["v1_row_1"]["doors"] == [[120.0, 170.0]] and ra["files"].has("road") \
			and ra["road"] == { "wheel_y_own": 212.0, "dash_y": 200.0, "cap_bottom": 180.0 } and rb["files"]["v1_row_1"]["y"] == 81.0 and rb["road"] == { "wheel_y_own": 211.0, "asphalt_top": 188.0 } \
			and broken == { "files": {}, "road": {} } and none == broken and absf(wheel - 212.0) <= 1.0 and road_a["asphalt_bottom"] == Feel.SIDE_ROAD["asphalt_bottom"]
	_report(ok and shape_ok, "⑧ manifest 읽기: 목록 모양 (y 80·문 자리·길 숫자 묶음) %s, 이름 묶음 모양 (맨 위 길 숫자) %s, 깨진 파일·없는 파일 = 빈 것, 시험 manifest 바퀴 맨 아래 줄 212 → 트럭 %.1f, 없는 길 숫자는 기본값. 그림 페인 모양: 낱개 자리 키 (왼쪽 x → 가운데, 맨 아래 줄, 빨래는 집 줄 뒤) %s, singles 트럭 로고 자리 (뒤집으면 좌우로), ends, cap_bottom %s" % [
			ra["road"], rb["road"], wheel, spots, shape_ok])


## 지금 폴더: 파일이 있는 층 = 그림 (그림 크기 그대로), 없는 층 = 도형. 없는 폴더로 바꾸면 전부 도형 + 기본 길 숫자 → 되돌림
func _art() -> void:
	var side = m.town.side
	var bad := []
	var files := 0
	var shapes := 0
	for travel: float in [0.0, 700.0, 1500.0, 2900.0]:
		_put(side, travel)
		await _frames(2)
		for p: Array in side.pieces_shown:
			var path: String = Feel.SIDE_DIR + p[2] + ".png"
			if ResourceLoader.exists(path):
				files += 1
				if not side.drawn.has(path) or p[3].size != Vector2(side.tex(p[2]).get_size()):
					bad.append("%s 그림이 있는데 안 그림" % path)
			else:
				shapes += 1
				if not side.drawn.has("shape:" + p[0]):
					bad.append("%s 그림이 없는데 도형도 안 그림" % path)
	var truck_path := Feel.SIDE_DIR + Feel.SIDE_TRUCK + ".png"
	if not side.drawn.has(truck_path if ResourceLoader.exists(truck_path) else "shape:truck"):
		bad.append("트럭 그림/도형 안 그림 %s" % [side.drawn.keys()])
	side.use_dir("res://art/style/side_none/")
	await _frames(2)
	var all_shapes: bool = side.drawn.keys().all(func(k): return k.begins_with("shape:")) and side.road == Feel.SIDE_ROAD \
			and (ORDER + ["truck"]).all(func(n): return side.drawn.has("shape:" + n))
	side.use_dir(Feel.SIDE_DIR)
	await _frames(2)
	_report(bad.is_empty() and all_shapes, "⑧ 그림이 있는 조각은 그림 (%d번), 없는 조각은 도형 (%d번), 없는 폴더면 층 7개 + 트럭 전부 도형·기본 길 숫자 %s" % [files, shapes, bad.slice(0, 5)])
	if files == 0:
		print("[참고] %s에 그림이 아직 없어 이번에는 전부 도형으로 봄 (그림 페인이 넣고 --import 한 뒤 다시 돌리면 그림 쪽도 확인)" % Feel.SIDE_DIR)


# ---------------- U15 노선별 옆 화면 (주택가·고속도로) ----------------

## U15 [지시서 v11 U15 6]: ① 노선마다 그 노선 조각만 (하늘·먼 산·먼 마을·바탕·집 줄·길·앞쪽 이름 = Feel.SIDE_ROUTE_VILLAGES, 물류센터·주유소는 그 노선 그림이
## 없으면 시골 것), 그림 파일이 없는 조각은 도형. ② 고속도로: 서는 곳마다 서는 곳 조각(<앞글자>_stop_*) 문이 트럭 옆 (문 없는 조각에 안 섬), 화면 속 문은 서는 곳 조각에만.
## ③ 그림 페인 manifest가 서는 곳 조각 문 자리를 주면 코드 그대로 그 자리에 섬. ④ 노선이 바뀌면 이번 바퀴 끝 물류센터 뒤 (그때 화면 밖) 조각부터 새 노선 —
## 창업 (바퀴 중간 → 주택가)·장거리 의뢰 (v11 U25: 받으면 바퀴 끝 → 고속도로) 둘 다 화면 속 조각은 그대로, 새 노선은 사이 구간부터 (먼 층·하늘·길이 겹쳐 바뀜)
func _routes() -> void:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var keep := [s.company_stage, LongJob.active(s), tk.lap_route, tk.star]   # [1] = 의뢰 중이었나 (U25: 옛 노선 스위치 tk.route 대신)
	var bad := []
	# ① 노선마다 조각 이름 + 그림 없으면 도형
	var shapes := {}
	for r: String in ["town", "city", "long", "downtown"]:   # U20: 주택가·도시는 장마다 따로
		await _route_state(r, keep[0])
		shapes[r] = 0
		if side.segs != [[0, r, -1]] or side.route_now != r:
			bad.append("%s: 노선 구간 %s, 지금 노선 %s" % [r, side.segs, side.route_now])
		for travel: float in [side.travel_at(0), side.travel_at(0, true) - 200.0, side.travel_at(0, true) + 300.0, side.travel_at(1) + 600.0]:   # U16: 둘째 동네 (시내 = 도시)
			_put(side, travel)
			await _frames(2)
			for pc: Array in side.pieces_shown:
				if not _route_piece_ok(side, r, pc[0], pc[2]):
					bad.append("%s %s 조각 %d = %s" % [r, pc[0], pc[1], pc[2]])
				if not ResourceLoader.exists(Feel.SIDE_DIR + pc[2] + ".png"):
					shapes[r] += 1
					if not side.drawn.has("shape:" + pc[0]):
						bad.append("%s %s 그림이 없는데 도형도 안 그림" % [r, pc[2]])
	var city_depot: String = side.route_art("city", "depot")
	var long_gas: String = side.route_art("long", "gas")
	if city_depot != (Feel.SIDE_ROUTE_VILLAGES["city"]["depot"] if ResourceLoader.exists(Feel.SIDE_DIR + Feel.SIDE_ROUTE_VILLAGES["city"]["depot"] + ".png") else Feel.SIDE_DEPOT) \
			or long_gas != (Feel.SIDE_ROUTE_VILLAGES["long"]["gas"] if ResourceLoader.exists(Feel.SIDE_DIR + Feel.SIDE_ROUTE_VILLAGES["long"]["gas"] + ".png") else Feel.SIDE_GAS):
		bad.append("물류센터·주유소 그림: 주택가 %s, 고속도로 %s" % [city_depot, long_gas])
	_report(bad.is_empty(), "U15 ① 노선마다 그 노선 조각만 (하늘·산·먼 마을·바탕·집 줄·길·앞쪽 = SIDE_ROUTE_VILLAGES, 주택가 s1·sgap, 고속도로 h1·hgap), 물류센터·주유소는 그 노선 그림이 없으면 시골 것 (주택가 물류센터 %s, 고속도로 주유소 %s), 그림이 없는 조각은 도형 (도형 조각 수 %s) %s" % [
			city_depot, long_gas, shapes, bad.slice(0, 5)])
	# ② 고속도로 서는 곳 = 서는 곳 조각 문 옆
	bad = []
	var stop_line := await _long_stops(side, bad)
	_report(bad.is_empty(), "U15 ② 고속도로: %s, 화면 속 문은 서는 곳 조각에만 (가드레일·들판 집 줄 = 문 없음) %s" % [stop_line, bad.slice(0, 5)])
	# ③ manifest 문 자리 (그림 페인이 서는 곳 조각을 넣으면 코드 그대로)
	bad = []
	var man := { "files": { "h1_stop_1": { "doors": [[100, 90]] }, "h1_stop_2": { "doors": [[380, 90]] } } }
	DirAccess.make_dir_recursive_absolute(TEST_DIR + "u15/")
	var f := FileAccess.open(TEST_DIR + "u15/manifest.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(man))
	f.close()
	side.use_dir(TEST_DIR + "u15/")
	var man_line := await _long_stops(side, bad, [100.0, 380.0])
	side.use_dir(Feel.SIDE_DIR)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR + "u15/manifest.json"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR + "u15/"))
	_report(bad.is_empty(), "U15 ③ manifest가 서는 곳 조각 문 자리 (h1_stop_1 x 100, h1_stop_2 x 380)를 주면 코드 그대로 그 문에 섬: %s %s" % [man_line, bad.slice(0, 5)])
	# ④ 노선이 바뀔 때 물류센터에서만 갈아탐
	bad = []
	var w := 480.0
	await _route_state("town", keep[0])
	tk.lap_clock = 0.0
	_put(side, side.travel_at(0))
	await _frames(2)
	tk.lap_clock = Trip.lap_seconds(b, s, 0) * 0.4   # 바퀴 중간 (이번 바퀴 끝 물류센터는 화면 밖 앞)
	await _frames(2)
	var before: Array = side.pieces_shown.map(func(pc): return [pc[0], pc[1], pc[2]])
	var off := floorf(side.travel * _row())
	var depot_k: int = side._depot_k
	s.company_stage = GameState.AGENCY   # 창업 → 바퀴 중간에 Trip.route_id "city"
	await _frames(2)
	var after: Array = side.pieces_shown.map(func(pc): return [pc[0], pc[1], pc[2]])
	# v11 U78: 창업으로 바퀴 시간 식이 바뀌면 이번 바퀴 물류센터를 그 자리에서 다시 정함 (U11 [QA] 그대로, 집 줄로는 화면 밖).
	# 앞쪽 풀(1.1)은 집 줄(1.0)보다 앞을 따라서, 화면 오른쪽 끝에 걸린 앞쪽 조각이 새 물류센터 앞 풀로 바뀌는 것만 괜찮음 (노선 바꾸기와 상관없음)
	var moved_depot := after.filter(func(x): return not before.has(x) and x[0] == "front" and (side.depots.has(side.front_k(x[1])) or side.gases.has(side.front_k(x[1]))))
	if not moved_depot.is_empty():
		print("    창업으로 옮긴 물류센터 앞 풀 %s (물류센터 %d → %d)" % [moved_depot, depot_k, side._depot_k])
	var same: bool = after.size() == before.size() and before.all(func(x): return after.has(x) or (x[0] == "front" and moved_depot.any(func(y): return y[1] == x[1])))
	var seg: Array = side.segs[-1]
	var mid_line := "창업 (바퀴 중간): 이번 바퀴 물류센터 조각 %d, 주택가 구간 시작 %d (그때 화면 오른쪽 끝 %.0f칸 → 조각 %d)" % [depot_k, seg[0], off + w, ceili((off + w) / w)]
	if Trip.route_id(s, 0) != "city" or seg[1] != "city" or seg[0] != depot_k + 1 or seg[0] * w < off + w or not same \
			or side.section(depot_k)[5] != "town" or side.section(seg[0])[5] != "city" or not side.section(seg[0])[1]:
		bad.append("%s, 구간 %s, 화면 조각 그대로 %s (바뀐 것 %s)" % [mid_line, side.segs, same, after.filter(func(x): return not before.has(x))])
	var first: Array = side.section(seg[0])   # v11 U89 노선이 바뀌는 사이 구간은 늘 터널 (터널 그림이 있으면)
	_put(side, (seg[0] * w + w * first[6] / 2.0 - 240.0 + 0.5) / _row())   # 새 노선 첫 사이 구간 가운데가 화면 가운데
	side._tunnel_known = false   # U89 덧 4 그 자리 그림 바로 (터널이면 안 그림: 시간이 멈춘 확인이라 어두워짐이 반에서 멈추면 카메라가 출구에 섬)
	await _frames(2)
	var fades: Array = side.fades_shown.filter(func(fd): return fd[0] in ["sky", "far", "road"])
	var center := _piece_at(side, 240.0)
	var want_center: Array = [Feel.SIDE_TUNNEL["in"], Feel.SIDE_TUNNEL["inside"], Feel.SIDE_TUNNEL["out"]] if first[7] else []
	if fades.size() != 3 or not fades.all(func(fd): return fd[2] == side._fade_img(fd[0], 3) and fd[1] == side._fade_img(fd[0], seg[2]) and absf(fd[3] - 0.5) < 0.01) \
			or center.is_empty() or first[7] != side.has_tunnels() or (first[7] and not want_center.has(center[2])) or (not first[7] and not center[2].begins_with("sgap_row_")) \
			or side.sign_village != (-1 if first[7] else 3):
		bad.append("주택가 들어가는 사이 구간: 겹쳐 바뀜 %s, 가운데 조각 %s, 표지판 %d" % [fades, center.slice(2, 3), side.sign_village])
	# 주택가 → 고속도로: 장거리 의뢰를 받으면 다음 바퀴부터 → 바퀴 끝 물류센터에 닿는 프레임에 바뀜 (준비: 전화가 울릴 때까지 켜 둔 시간 → 받기)
	tk.star = maxi(tk.star, b.routes["long"]["unlock_star"])
	var took: bool = Walk.ring_long(m) and LongJob.accept(s, b)
	var key: String = Feel.SIDE_LONG_JOBS.get(LongJob.job_id(s), "long")   # U26 받은 의뢰 지역 맵 (C17 ①: 전화마다 무게로)
	tk.lap_clock = 0.0
	_put(side, side.travel_at(0))
	await _frames(2)
	tk.lap_clock = Trip.lap_seconds(b, s, 0) - 0.01
	await _frames(2)
	var on_city: bool = Trip.route_id(s, 0) == "city"
	tk.lap_cargo = Trip.lap_cargo(b, s, 0)
	tk.lap_delivered = tk.lap_cargo   # 다 배송함 → 바퀴 끝만
	m._advance_truck(0, 0.02)
	await _frames(2)
	seg = side.segs[-1]
	var dock := _piece_at(side, side.truck_rect().get_center().x)
	off = floorf(side.travel * _row())
	var shown_routes: Array = side.pieces_shown.filter(func(pc): return pc[0] == "row").map(func(pc): return side.section(pc[1])[5])
	var end_line := "장거리 의뢰 %s (바퀴 끝): 물류센터 조각 %s 앞에서 %s 구간 시작 %d, 화면 속 집 줄 노선 %s (의뢰 '%s')" % [took, dock.slice(1, 3), key, seg[0], shown_routes, LongJob.job_id(s)]
	if not took or not on_city or Trip.route_id(s, 0) != "long" or seg[1] != key or dock.is_empty() or SideView.piece_kind(dock[2]) != "depot" or seg[0] <= dock[1] \
			or seg[0] * w < off + w - 1.0 or shown_routes.has(key) or side.route_now != key:
		bad.append("%s, 구간 %s, 바뀌기 전 주택가 %s" % [end_line, side.segs, on_city])
	_report(bad.is_empty(), "U15 ④ 노선은 물류센터에서만 갈아탐 (화면 속 조각은 그대로, 새 노선은 사이 구간부터 하늘·먼 마을·길이 겹쳐 바뀜): %s / %s %s" % [mid_line, end_line, bad.slice(0, 4)])
	# 되돌림
	s.company_stage = keep[0]
	if LongJob.active(s) and not keep[1]:   # 준비로 받은 의뢰를 끝냄 (실패 알림은 버림)
		LongJob.fail(s, m.balance, "leave")
		s.take_events()
	m.town.long_map = "long"   # U26 준비로 받은 의뢰 지역 맵을 되돌림 (의뢰가 끝나도 main은 안 바꿈)
	tk.lap_route = keep[2]
	tk.star = keep[3]
	tk.lap_cargo = 0
	side.cut()
	tk.lap_clock = _first("drive") + 0.5
	await _frames(2)


## U15: 상태를 노선 r로 (town = 원래 단계 stage0, city = 대리점, long = 대리점 + 장거리 여는 단계 + 이번 바퀴 장거리), 그 노선 평균 건수로.
## 옆 화면은 처음처럼 (cut) → 다음 프레임에 그 노선 조각으로
func _route_state(r: String, stage0: int) -> void:
	var s = m.state
	var tk = s.truck(0)
	s.company_stage = stage0 if r == "town" else (GameState.AGENCY + 1 if r == "downtown" else GameState.AGENCY)   # U20: 도시 = 3장
	tk.star = m.balance.routes["long"]["unlock_star"] if r == "long" else 0
	tk.lap_route = "long" if r == "long" else ""
	tk.lap_cargo = 0
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	m.town.side.cut()
	await _frames(2)


## U15: 노선 r 화면의 층 조각 이름이 그 노선 것인가
func _route_piece_ok(side, r: String, layer: String, img: String) -> bool:
	var info: Dictionary = Feel.SIDE_ROUTE_VILLAGES[r]
	var vs: Array = info["villages"].map(func(v): return Feel.SIDE_VILLAGES[v])
	match layer:
		"sky":   # U16 하늘·길은 마을마다
			return vs.any(func(v): return v[6] == img)
		"road":
			return vs.any(func(v): return v[7] == img)
		"mountain":
			return vs.any(func(v): return v[2] == img)
		"far":
			return vs.any(func(v): return v[3] == img)
		"mid":
			return vs.any(func(v): return v[4] == img) or img == info["gap_mid"] or img.begins_with(info["gap"] + "_mid_")
		"row":   # v11 U89 터널 조각 (입구·안·출구)도
			return vs.any(func(v): return img.begins_with(v[1] + "_row_") or img.begins_with(v[1] + "_stop_") or img == v[1] + "_join_row") or img.begins_with(info["gap"] + "_row_") \
					or img in [Feel.SIDE_TUNNEL["in"], Feel.SIDE_TUNNEL["inside"], Feel.SIDE_TUNNEL["out"]] or img in [side.tunnel_img("in", r), side.tunnel_img("out", r)] \
					or info["villages"].any(func(v): return img == side.place_art(v, r, "depot") or img == side.place_art(v, r, "gas"))   # U16 동네 것 → 노선 것 → 시골 것
		"front":
			return vs.any(func(v): return img.begins_with(v[1] + "_front_")) or img == info["gap"] + "_front_1"
	return false


## U15 고속도로 한 바퀴 서는 곳마다 (싣는 중부터, 진행대로): 트럭 옆 조각 = 서는 곳 조각이고 그 문이 트럭 옆 (±2칸), 화면 속 문은 서는 곳 조각에만.
## door_xs가 있으면 문이 조각 안 그 x 중 하나 (manifest). 한 줄 요약을 돌려줌
func _long_stops(side, bad: Array, door_xs := []) -> String:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	await _route_state("long", s.company_stage)
	tk.lap_clock = 0.0
	_put(side, side.travel_at(0))
	await _frames(2)
	var n := 0
	var kinds := {}
	for st: float in _stop_starts():
		tk.lap_clock = st
		await _frames(2)
		n += 1
		var x: float = side.door_x()
		var pc := _piece_at(side, x)
		var near: Array = side.doors_shown.filter(func(d): return absf(d.x - x) <= 2.0)
		if pc.is_empty() or SideView.piece_kind(pc[2]) != "stop" or near.is_empty() or side.last_stop.is_empty() or not side.last_stop[5] \
				or (not door_xs.is_empty() and not door_xs.any(func(dx): return absf(near[0].x - pc[3].position.x - dx) <= 1.0)):
			bad.append("서는 곳 %d: 트럭 옆 조각 %s, 문 %s (트럭 옆 %.1f)" % [n, pc.slice(1, 3), side.doors_shown, x])
		else:
			kinds[pc[2]] = kinds.get(pc[2], 0) + 1
		for d: Vector2 in side.doors_shown:
			var under := _piece_at(side, d.x)
			if under.is_empty() or SideView.piece_kind(under[2]) != "stop":
				bad.append("서는 곳 %d: 서는 곳 조각이 아닌 %s에 문 %s" % [n, under.slice(2, 3), d])
	if n != Trip.stops(b, s, 0):
		bad.append("서는 곳 %d곳 (Trip.stops %d)" % [n, Trip.stops(b, s, 0)])
	return "+%d 한 바퀴 서는 곳 %d곳 (Trip.stops %d) 전부 서는 곳 조각 문 옆 %s" % [tk.star, n, Trip.stops(b, s, 0), kinds]


# ---------------- U16 도시 (시내 노선 두 번째 동네) ----------------

## U19 [지시서 v11 U19 "처음 10분 안내"]: 새 게임에서 지금 할 일을 빛나는 테두리 + 세모 + 글 한 줄로 가리킴
## ① 차례 = 첫 배달(운전 화면 트럭) → [마을로 가기] → 정비소 (마을 건물 → [강화]) → 튜닝숍 (마을 건물 → [돌리기]) → 물류센터 (마을 건물 → [기사] 탭 → 능력치 [+]),
##    다른 가게에 있으면 [뒤로]를 가리킴, 가게 잡담 중·작은 창에선 숨김, 글은 한 줄, 진짜 클릭이 안내 밑으로 그대로 감
## ② 다 하면 다시 안 뜸 ③ 설정 [처음 안내] 끄기 → 숨김, 켜기 → 다시 ④ 마을로 가기를 한 것은 설정 파일에 남아 다시 켜도 그대로
func _guide() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	Prefs.read_file()
	var g: Node = await _launch("side")
	var gd = g.guide
	var s = g.state
	var bad := []
	var seen := []
	var expect := func(st: String, r: Rect2, what: String) -> void:
		await _frames(2)
		seen.append("%s=%s" % [st, what])
		if gd.step != st or not gd.visible or not gd.target.is_equal_approx(r):
			bad.append("%s: 단계 %s 보임 %s 자리 %s (기대 %s %s)" % [what, gd.step, gd.visible, gd.target, st, r])
		elif gd.label.get_line_count() != 1 or gd.label.text != tr("GUIDE_%s" % st.to_upper()):
			bad.append("%s: 글 '%s' %d줄" % [what, gd.label.text, gd.label.get_line_count()])
	var hidden := func(what: String) -> void:
		await _frames(2)
		if gd.visible:
			bad.append("%s인데 안내가 보임 (%s)" % [what, gd.step])
	# ① 작은 창은 숨김 → 큰 운전 화면: 트럭
	await hidden.call("작은 창")
	Walk.tap_small(self, g)
	await _frames(3)
	var t: Rect2 = g.town._truck_rect()
	await expect.call("parcel", Rect2(g.town.to_view(t.position), t.size * g.town.zoom), "운전 트럭")
	s.parcels_total = 1   # 첫 배달 끝 (계산 쪽 값)
	s.money = 0
	await hidden.call("마을로 가기 단계, 첫 강화 돈 전 (v11 U41)")
	s.money = 1000000000000   # U41 첫 강화 돈이 됨 → 운전 화면 "다음 강화" 줄을 가리킴 (GUIDE_NEXT)
	await _frames(2)
	seen.append("enhance=다음 강화 줄")
	if gd.step != "enhance" or not gd.visible or not gd.target.is_equal_approx(g.to_village_button.get_global_rect()) or gd.label.text != tr("GUIDE_NEXT"):
		bad.append("돈이 참: 단계 %s 보임 %s 자리 %s ([마을로 가기] %s, v11 U83) '%s'" % [gd.step, gd.visible, gd.target, g.to_village_button.get_global_rect(), gd.label.text])
	s.money = 0
	await hidden.call("마을로 가기 단계, 돈을 다시 씀")
	Walk.click(self, g.to_village_button.get_global_rect().get_center())   # 안내 위를 누름 → 아래 버튼으로 감
	await _frames(3)
	if g.view != g.View.VILLAGE:
		bad.append("안내 위로 [마을로 가기]를 눌렀는데 화면 %s" % g.view)
	await expect.call("enhance", g.village.building_rects()["car_center"], "마을 정비소")
	Walk.click(self, g.village.building_rects()["car_center"].get_center())
	await _frames(3)
	await hidden.call("정비소 잡담")
	await Walk.skip_talk(self, g)
	await expect.call("enhance", g.panel.engine._enhance_button.get_global_rect(), "정비소 [강화]")
	s.truck(0).star = 1   # 첫 강화 성공 (계산 쪽 값)
	await expect.call("setting", g.back_button.get_global_rect(), "정비소에서 [뒤로]")
	Walk.click(self, g.back_button.get_global_rect().get_center())
	await _frames(3)
	await expect.call("setting", g.village.building_rects()["tuning"], "마을 튜닝숍")
	await Walk.open_building(self, g, "tuning")
	if g.panel.setting.roll_button.is_visible_in_tree():
		await expect.call("setting", g.panel.setting.roll_button.get_global_rect(), "튜닝숍 [돌리기]")
	else:
		await hidden.call("[돌리기]가 안 보이는 튜닝숍")
	s.setting_rolls = 1
	await expect.call("ability", g.back_button.get_global_rect(), "튜닝숍에서 [뒤로]")
	await Walk.open_building(self, g, "depot")
	await expect.call("ability", g.panel.tab_buttons["driver"].get_global_rect(), "물류센터 [기사] 탭")
	Walk.click(self, g.panel.tab_buttons["driver"].get_global_rect().get_center())
	await _frames(2)
	var add: Button = g.panel.driver.add_buttons.values()[0]
	await expect.call("ability", add.get_global_rect(), "능력치 [+]")
	_report(bad.is_empty(), "U19 안내 ① 차례·자리: %s, 잡담·작은 창 숨김, 글 한 줄, 클릭은 안내 밑으로 %s" % [" → ".join(seen), bad.slice(0, 4)])
	# ② 다 하면 안 뜸
	bad = []
	s.abilities[s.abilities.keys()[0] if not s.abilities.is_empty() else "nego"] = 1
	await hidden.call("다 한 뒤")
	_report(bad.is_empty() and g.guide_step() == "", "U19 안내 ② 다 하면 다시 안 뜸 (단계 '%s') %s" % [g.guide_step(), bad])
	# ③ 설정 끄기·켜기 (진짜 클릭)
	bad = []
	s.abilities.clear()
	await _frames(2)
	var on_before: bool = gd.visible
	Walk.click(self, g.settings_button.get_global_rect().get_center())
	await _frames(2)
	Walk.click(self, g.settings.pref_buttons["ui/guide"][false].get_global_rect().get_center())
	Walk.click(self, g.settings.close_button.get_global_rect().get_center())
	await hidden.call("설정에서 끈 뒤")
	Walk.click(self, g.settings_button.get_global_rect().get_center())
	await _frames(2)
	Walk.click(self, g.settings.pref_buttons["ui/guide"][true].get_global_rect().get_center())
	Walk.click(self, g.settings.close_button.get_global_rect().get_center())
	await _frames(2)
	if not on_before or not gd.visible or gd.step != "ability":
		bad.append("켜기 전 %s, 다시 켠 뒤 %s %s" % [on_before, gd.visible, gd.step])
	_report(bad.is_empty(), "U19 안내 ③ 설정 [처음 안내] 끄기 → 숨김, 켜기 → 다시 (진짜 클릭) %s" % [bad])
	# ④ 다시 켜도 마을로 가기는 한 것으로
	await _close(g)
	g = await _launch("side")
	var kept: bool = g.guide_village and ScreenMode.load_value(g.HINT_SECTION, g.GUIDE_VILLAGE_KEY, false) == true
	_report(kept, "U19 안내 ④ 마을로 가기를 한 것은 설정 파일에 남음 (다시 켜도 %s)" % g.guide_village)
	await _close(g)


## U18 ①: 시내·고속도로 사이 구간 앞쪽 = 그 사이 구간 앞쪽 그림(sgap_front_1·hgap_front_1)이 없으면 들어오기 전 동네 앞쪽 그림을 이어서
## (s1_front_*·d1_front_*·h1_front_*, 도형 초록 + 울타리 없음, 이웃 조각 그림 다름). 시골은 gap_front_1 그대로, 그림 폴더를 가리면 사이 구간 앞쪽 도형 그대로
func _gap_fronts() -> void:
	var side = m.town.side
	var keep: int = m.state.company_stage
	var bad := []
	var seen := {}
	for r: String in ["city", "downtown", "long", "town"]:
		await _route_state(r, keep)
		var gap: String = Feel.SIDE_ROUTE_VILLAGES[r]["gap"] + "_front_1"
		var gap_art := ResourceLoader.exists(Feel.SIDE_DIR + gap + ".png")
		seen[r] = {}
		for v in Feel.SIDE_ROUTE_VILLAGES[r]["villages"].size():
			for d in range(-400, 401, 50):   # 사이 구간 조각이 화면 가운데를 지나는 동안 (앞쪽 조각은 화면 가운데 집 줄 자리로 정함)
				_put(side, side.travel_at(v, true) + d)
				await _frames(2)
				var fr: Array = side.pieces_shown.filter(func(p): return p[0] == "front")
				for i in fr.size():
					var img: String = fr[i][2]
					seen[r][img] = true
					if not gap_art and img == gap:
						bad.append("%s 사이 구간 앞쪽이 그림 없는 %s (도형)" % [r, img])
					if not ResourceLoader.exists(Feel.SIDE_DIR + img + ".png"):
						bad.append("%s 앞쪽 %s 그림 없음" % [r, img])
					if i > 0 and img == fr[i - 1][2] and img != gap:
						bad.append("%s 이웃 앞쪽 조각이 같은 그림 %s" % [r, img])
	var want := { "city": ["s1_front_"], "downtown": ["d1_front_"], "long": ["h1_front_"], "town": ["gap_front_1"] }
	for r: String in want:
		for pre: String in want[r]:
			if not seen[r].keys().any(func(n): return n.begins_with(pre)):
				bad.append("%s 사이 구간 근처에 %s 없음 (본 것 %s)" % [r, pre, seen[r].keys()])
	side.use_dir("res://art/style/side_none/")
	await _route_state("city", keep)
	_put(side, side.travel_at(0, true))
	await _frames(2)
	var shape_fronts: Array = side.pieces_shown.filter(func(p): return p[0] == "front").map(func(p): return p[2])
	if not shape_fronts.has("sgap_front_1") or not side.drawn.has("shape:front"):
		bad.append("그림 폴더를 가렸는데 시내 사이 구간 앞쪽 %s (도형 %s)" % [shape_fronts, side.drawn.has("shape:front")])
	side.use_dir(Feel.SIDE_DIR)
	await _route_state("town", keep)
	_report(bad.is_empty(), "U18 ① 사이 구간 앞쪽: sgap·hgap 앞쪽 그림이 없으면 들어오기 전 동네 앞쪽 그림을 이어서 (시내 %s, 고속도로 %s, 도형·같은 그림 이웃 없음), 시골 gap_front_1 그대로, 그림을 가리면 도형 %s" % [
			seen["city"].keys() + seen["downtown"].keys(), seen["long"].keys(), bad.slice(0, 5)])


## U16 → U20 [지시서 v11 U20]: 도시 노선 (3장, Trip.route_id "downtown") = 도시 d1 → 사이 구간 (sgap, 주택가 것을 빌림) → 도시 d1 … (조각 순서·이름,
## v11 U91: 도시 5곳 d1 → d2 … d5 → d1, 마을 사이 = 다음 마을 이음 그림 (<앞글자>_join_row, 바탕 그대로), 첫 마을로 돌아오는 사이 구간만 sgap·전환 바탕.
## 사이 구간 바탕 = sgap_mid_to_d1, 도시 마지막 조각 바탕 = sgap_mid_from_d1 — 그림이나 도형 색이 있을 때). 사이 구간 가운데: 표지판 = 도시, 표지판을 지나면 마을 이름 "도시".
## 도시 안: 하늘·길 = d1 것, 그림이 없는 도시 집 줄은 높은 건물 도형 (집 도형보다 높은 벽). 물류센터·주유소 = 도시 것 (셔터 가운데 = 트럭 가운데 ±2)
func _downtown() -> void:
	var s = m.state
	var tk = s.truck(0)
	var side = m.town.side
	var t = m.town
	var keep := [s.company_stage, LongJob.active(s), tk.lap_route, tk.star]   # [1] = 의뢰 중이었나 (U25: 옛 노선 스위치 tk.route 대신)
	var bad := []
	await _route_state("downtown", keep[0])
	tk.lap_clock = _first("drive") + 0.5
	var gp := Feel.SIDE_GAP_PIECES
	var vs: Array = Feel.SIDE_ROUTE_VILLAGES["downtown"]["villages"]
	var d := vs.find(5)
	var every: int = side.tunnel_every("downtown")   # v11 U89 이음 every번에 한 번 터널
	var tun := func(q: int): return every > 0 and posmod(q, every) == posmod(Feel.SIDE_TUNNEL_AT, every)
	var glen := func(q: int): return Feel.SIDE_TUNNEL_PIECES if tun.call(q) else gp
	var per := 0   # 이음 every개 (터널 하나 포함)를 한 번 도는 조각 수
	for q in maxi(every, 1):
		per += Feel.SIDE_VILLAGE_PIECES + glen.call(q)
	var want_order := []   # U91 도시 다섯 곳을 한 바퀴 돌고 d1까지
	for q in maxi(every, 1) * vs.size() + 1:
		var v: int = vs[posmod(q, vs.size())]
		for j in Feel.SIDE_VILLAGE_PIECES:
			want_order.append(Feel.SIDE_VILLAGES[v][1])
		for j in glen.call(q):
			want_order.append(("터널 " if tun.call(q) else "사이 ") + Feel.SIDE_VILLAGES[v][1])
	# 조각 순서·이름·바탕
	side.depots.clear()
	side.gases.clear()
	var order := []
	for k in want_order.size():
		var sec: Array = side.section(k)
		var pre: String = Feel.SIDE_VILLAGES[sec[0]][1]
		var row: String = side._row_piece(k, false)[0]
		var mid: String = side._row_piece(k, true)[0]
		order.append(("터널 " if sec[1] and sec[7] else "사이 " if sec[1] else "") + pre)
		var want_mid: String = Feel.SIDE_VILLAGES[sec[0]][4]
		var join: String = side.join_row(sec[4])   # U91 다음 마을 이음 그림 (없으면 "" = sgap)
		if join != "" and (sec[1] or sec[2] == Feel.SIDE_VILLAGE_PIECES - 1):   # U91 이음과 그 앞 마을 끝 = 도시 바탕 그대로
			want_mid = Feel.SIDE_VILLAGES[sec[4]][4] if sec[1] else want_mid
		elif sec[1]:   # 들어가는 전환 (U89 터널이면 첫 조각은 나오는 전환, U89 덧 가운데 조각 = 산 앞면·안 그림에 가려지는 노선 사이 구간 바탕)
			want_mid = "sgap_mid_from_d1" if sec[6] > 1 and sec[2] == 0 else ("sgap_mid_to_d1" if sec[2] == sec[6] - 1 else Feel.SIDE_ROUTE_VILLAGES["downtown"]["gap_mid"])
		elif sec[2] == Feel.SIDE_VILLAGE_PIECES - 1 and sec[6] == 1:   # 도시에서 나오는 마지막 조각 (뒤가 1조각 사이 구간일 때)
			want_mid = "sgap_mid_from_d1"
		var want_row: String = Feel.SIDE_TUNNEL["in" if sec[2] == 0 else ("out" if sec[2] == sec[6] - 1 else "inside")] if sec[1] and sec[7] else ""
		if sec[1] and not sec[7] and join != "":
			want_row = join
		if (want_row != "" and row != want_row) or (want_row == "" and not row.begins_with("sgap_row_" if sec[1] else pre + "_row_")) or mid != want_mid:
			bad.append("조각 %d %s: 집 줄 %s, 바탕 %s (기대 %s)" % [k, sec, row, mid, want_mid])
	if order != want_order:
		bad.append("순서 %s" % [order])
	# 도시 → 도시 사이 구간 가운데 (U20: 같은 동네라 먼 층은 안 바뀜. U91 마지막 마을 d5 → 첫 마을 d1로 돌아오는 sgap)
	var last := vs.size() - 1
	_put(side, side.travel_at(last, true) + (480.0 * gp / 2.0 - 240.0) / _row())
	await _frames(2)
	var center := _piece_at(side, 240.0)
	var mids: Array = side.pieces_shown.filter(func(pc): return pc[0] == "mid").map(func(pc): return pc[2])
	if center.is_empty() or not center[2].begins_with("sgap_row_") or side.sign_village != 5 or not mids.has("sgap_mid_to_d1"):
		bad.append("사이 구간 가운데: 가운데 %s, 표지판 %d, 바탕 %s" % [center.slice(2, 3), side.sign_village, mids])
	var fade_text := "바탕 %s" % [mids]
	# 표지판을 지나면 마을 이름 "도시"
	var sign_at: float = side.travel_at(last, true) + (480.0 * gp / 2.0 - side.door_x()) / _row()
	t.banner_step(Feel.SIDE_BANNER_SECONDS)
	_put(side, sign_at - 3.0)
	await _frames(2)
	_put(side, sign_at + 3.0)
	await _frames(2)
	t.banner_step(0.0)
	var banner_ok: bool = t._banner_left > 0.0 and t._banner.text == tr("SIDE_VILLAGE_D1")   # 앞 확인(⑫ 튜닝숍)이 가게 화면이라 보이는지는 ⑥이 봄 — 여기선 떴나만
	var banner_text: String = t._banner.text
	t.banner_step(Feel.SIDE_BANNER_SECONDS)
	if not banner_ok:
		bad.append("마을 이름 '%s'" % banner_text)
	# 도시 안: 하늘·길, 높은 건물 도형
	_put(side, side.travel_at(d) + 600.0)
	side.log = []
	await _frames(2)
	var towers: Array = side.log.filter(func(e): return e[0] == "rect" and Feel.COLOR_SIDE_TOWER_V["d1"].has(e[2]) and e[1].size.y > Feel.SIDE_HOUSE_SIZE.y)
	side.log = null
	var shown: Dictionary = {}
	for pc: Array in side.pieces_shown:
		shown[pc[0]] = shown.get(pc[0], []) + [pc[2]]
	var d1_art: bool = ResourceLoader.exists(Feel.SIDE_DIR + "d1_row_1.png")
	if shown.get("sky", []).is_empty() or not shown.get("sky", []).all(func(n): return n == "d1_sky") or shown.get("road", []).is_empty() or not shown.get("road", []).all(func(n): return n == "d1_road") or (not d1_art and towers.is_empty()):
		bad.append("도시 안: 하늘 %s, 길 %s, 높은 건물 도형 %d개 (그림 %s)" % [shown.get("sky"), shown.get("road"), towers.size(), d1_art])
	# 물류센터 = 지금 지나는 동네 것
	var docks := []
	tk.lap_clock = 0.0   # 싣는 중 → 땅을 옮기면 가장 가까운 조각이 물류센터
	for i in vs.size():
		_put(side, side.travel_at(i) + 960.0 / _row())
		await _frames(2)
		var cx: float = side.truck_rect().get_center().x
		var pc := _piece_at(side, cx)
		var want: String = Feel.SIDE_VILLAGE_ART.get(Feel.SIDE_VILLAGES[vs[i]][1], {}).get("depot", "")
		if want == "" or not ResourceLoader.exists(Feel.SIDE_DIR + want + ".png"):
			want = side.route_art("downtown", "depot")
		docks.append("%s %s" % [Feel.SIDE_VILLAGES[vs[i]][1], pc.slice(2, 3)])
		if pc.is_empty() or pc[2] != want or absf(pc[3].position.x + side.dock_x(want) - cx) > 2.0:
			bad.append("%s 물류센터 %s (기대 %s, 셔터 %.1f / 트럭 %.1f)" % [Feel.SIDE_VILLAGES[vs[i]][1], pc.slice(1, 4), want,
					(pc[3].position.x + side.dock_x(want)) if not pc.is_empty() else -1.0, cx])
	var gas_d: String = side.place_art(5, "downtown", "gas")
	if gas_d != ("d_gas_row" if ResourceLoader.exists(Feel.SIDE_DIR + "d_gas_row.png") else side.route_art("downtown", "gas")) or SideView.piece_kind(gas_d) != "gas":
		bad.append("도시 주유소 %s" % gas_d)
	_report(bad.is_empty(), "U16·U20 도시: 도시 노선 조각 %s → … (사이 구간 바탕 sgap_mid_to_d1, 도시 마지막 조각 sgap_mid_from_d1), 사이 구간 가운데 표지판 = 도시 · [%s], 지나면 마을 이름 '%s', 도시 안 하늘·길 d1 · 높은 건물 도형 %d개, 물류센터 = 그 동네 것 %s, 도시 주유소 %s %s" % [
			want_order, fade_text, banner_text, towers.size(), docks, gas_d, bad.slice(0, 4)])
	s.company_stage = keep[0]
	if LongJob.active(s) and not keep[1]:   # 준비로 받은 의뢰를 끝냄 (실패 알림은 버림)
		LongJob.fail(s, m.balance, "leave")
		s.take_events()
	m.town.long_map = "long"   # U26 준비로 받은 의뢰 지역 맵을 되돌림 (의뢰가 끝나도 main은 안 바꿈)
	tk.lap_route = keep[2]
	tk.star = keep[3]
	tk.lap_cargo = 0
	side.cut()
	tk.lap_clock = _first("drive") + 0.5
	await _frames(2)


# ---------------- ⑨ 그림 층 글자 0 ----------------

func _no_text() -> void:
	var in_stage: Array = m.town.side_stage.find_children("*", "Control", true, false)
	var src := FileAccess.get_file_as_string("res://scripts/ui/side_view.gd")
	var draws_text := ["draw_string", "draw_char", "draw_multiline", "Label", "Font"].filter(func(w): return src.contains(w))
	var labels := m.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree() and l.text != "")
	_report(in_stage.is_empty() and draws_text.is_empty() and not labels.is_empty() and labels.all(func(l): return not m.stage.is_ancestor_of(l)),
			"⑨ 그림 층 글자 0: 옆 화면 캔버스 안 Control %d개, side_view.gd 글자 그리기 %s, 보이는 글자 %d개는 전부 캔버스 밖 (원래 해상도 층)" % [in_stage.size(), draws_text, labels.size()])


# ---------------- ⑩ 스위치 ----------------

func _back() -> void:
	var b := await _launch("back")
	var t = b.town
	var side_nodes: Array = b.stage.find_children("*", "SubViewport", true, false)
	# 옛 작은 창 글자 = 위쪽에 돈 → 그 아래 배수 (시간당 없음)
	var small_ok: bool = t.side == null and t.side_show == null and side_nodes.is_empty() and t.picture.visible and not t._hourly_label.visible \
			and t._speed_label.visible and t._speed_label.position.x == t._hud.position.x and t._speed_label.position.y > t._hud.position.y \
			and t._speed_label.position.y < Feel.SIDE_SMALL_CANVAS.y / 4.0 and Vector2i(b.stage.size) == Feel.BACK_SMALL_CANVAS \
			and Rect2i(b.canvas_rect) == Rect2i(Vector2i.ZERO, Feel.BACK_SMALL_CANVAS) and b.small_canvas() == Feel.BACK_SMALL_CANVAS
	Walk.tap_small(self, b)
	await _frames(3)
	var big_ok: bool = b.is_full() and t.picture.visible and t.picture.canvas == Vector2(Feel.BIG_CANVAS) and t._hourly_label.visible
	_report(Feel.DRIVE_VIEW == "side" and small_ok and big_ok,
			"⑩ 스위치: Feel.DRIVE_VIEW 기본 \"%s\" (옆 화면, 옛 뒤 그림 숨김 = ②), drive_view \"back\"이면 옆 화면 노드 없음·옛 뒤 그림이 작은 창(세로 %s)·큰 화면에 보임·작은 창 글자 자리 그대로 (작은 창 %s, 큰 화면 %s)" % [
			Feel.DRIVE_VIEW, Feel.BACK_SMALL_CANVAS, small_ok, big_ok])
	await _close(b)


# ---------------- ⑫ U9 ----------------

## 가게 손님 NPC: 가게 그림 하나를 따로 띄워 (main이 매 프레임 손님을 다시 넣지 않게) 명장 → 그림 파일이 없으면 층에 손님 없음·도형 없음,
## 그림이 있으면 (가게 NPC 그림을 잠깐 빌림) 가게 NPC보다 먼저(뒤에) 그림
func _guest_npc() -> void:
	var pic = Shop.Picture.new()
	root.add_child(pic)
	pic.set_shop("car_center")
	pic.set_guest("master")
	await _frames(2)
	var none: Array = pic.layers.duplicate()
	var no_art: bool = pic.guest == "master" and pic.guest_art == null and not none.has("guest")
	pic.guest_art = pic.npc
	pic.queue_redraw()
	await _frames(2)
	var with_art: Array = pic.layers.duplicate()
	root.remove_child(pic)
	pic.queue_free()
	var src: String = FileAccess.get_file_as_string("res://scripts/ui/shop.gd")
	_report(no_art and with_art.find("guest") >= 0 and with_art.find("guest") < with_art.find("npc") and not src.contains("SHOP_GUEST_RECT"),
			"⑫ 가게 손님 NPC (U9): 명장 날 그림(npc_master_normal.png)이 없으면 층 %s (손님 없음, 도형 없음), 그림이 있으면 %s (가게 NPC 뒤)" % [none, with_art])


## 튜닝숍 ECU: 지금 줄만 → 줄 아래 % (income_gain now), 고르는 중 (새 것이 더 좋음) → 두 박스 아래 now·new, 새 쪽만 강조, 지금 줄 아래 글자는 숨김,
## 새 박스를 누름 → 그 값이 지금 줄 아래로, 같은 줄이 다시 나옴 → 강조 없음, 잡옵만 → income_gain 값 (v11 C13: 잡옵도 짝 옵션의 1/4 효과라 0보다 큼)
func _cube_gain() -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var keep_star: int = t.star
	t.star = 5   # ECU 열림
	var ecu: Dictionary = t.part("ecu")
	ecu["grade"] = 0
	ecu["lines"] = ["speed"]
	ecu["pending"] = null
	await Walk.open_setting(self, m)
	var st = m.panel.setting
	Walk.click(self, st.part_buttons["ecu"].get_global_rect().get_center())
	await _frames(3)
	var bad := []
	var shown := []
	var g: Dictionary = Setting.income_gain(s, b, 0, "ecu")
	shown.append(st._gain.text)
	if st.selected != "ecu" or not st._gain.is_visible_in_tree() or st._gain.text != st.gain_text(g["now"]) or g["now"] <= 0.0 or st._choose.visible:
		bad.append("지금 줄만: '%s' (계산 %s)" % [st._gain.text, g])
	ecu["pending"] = { "grade": 1, "lines": ["speed", "speed"] }
	await _frames(3)
	g = Setting.income_gain(s, b, 0, "ecu")
	shown.append([st._old_gain.text, st._new_gain.text])
	if not st._choose.visible or st._gain.visible or st._old_gain.text != st.gain_text(g["now"]) or st._new_gain.text != st.gain_text(g["new"]) or g["new"] <= g["now"] \
			or st._new_gain.get_theme_color("font_color") != Feel.COLOR_SETTING_GAIN_BETTER or st._old_gain.get_theme_color("font_color") != Feel.COLOR_TEXT:
		bad.append("고르는 중: '%s' / '%s' (계산 %s)" % [st._old_gain.text, st._new_gain.text, g])
	var took: float = g["new"]
	Walk.click(self, st.new_box.get_global_rect().get_center())
	await _frames(3)
	shown.append(st._gain.text)
	if ecu["pending"] != null or st._gain.text != st.gain_text(took):
		bad.append("새 것 고른 뒤: '%s' (고른 값 %s)" % [st._gain.text, took])
	ecu["pending"] = { "grade": 1, "lines": ["speed", "speed"] }   # 같은 줄
	await _frames(3)
	shown.append([st._old_gain.text, st._new_gain.text])
	if st._old_gain.text != st._new_gain.text or st._old_gain.get_theme_color("font_color") != Feel.COLOR_TEXT or st._new_gain.get_theme_color("font_color") != Feel.COLOR_TEXT:
		bad.append("같은 값인데 강조: '%s' / '%s'" % [st._old_gain.text, st._new_gain.text])
	ecu["pending"] = null
	ecu["lines"] = ["junk_ride"]
	await _frames(3)
	shown.append(st._gain.text)
	var junk_gain: float = Setting.income_gain(s, b, 0, "ecu")["now"]
	if st._gain.text != st.gain_text(junk_gain) or junk_gain <= 0.0:
		bad.append("잡옵만: '%s' (income_gain %s)" % [st._gain.text, junk_gain])
	ecu["lines"] = []
	t.star = keep_star
	await Walk.to_drive(self, m)
	_report(bad.is_empty(), "⑫ 큐브 시간당 수익 %% (U9, 값 = Setting.income_gain): 지금 줄 아래 → 고르는 화면 두 박스 아래 (새 것이 높으면 새 쪽만 강조) → 새 박스 고르면 그 값 → 같으면 강조 없음 → 잡옵만 = income_gain (C13: 0보다 큼): %s %s" % [shown, bad])


# ---------------- 도우미 ----------------

## 땅 거리를 직접 놓음 (계획을 지워 다음 프레임 set_state가 그 자리에서 다시 계획 → 그대로 남음. U8: 싣는 중이면 가장 가까운 물류센터 문으로 옮겨짐)
func _put(side, travel: float) -> void:
	side.travel = travel
	side.plan = []


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤, 급송 벨 끔). view = drive_view
func _launch(view: String) -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SIDE_SMALL_CANVAS if view == "side" else Feel.BACK_SMALL_CANVAS
	var node: Node = load(MAIN_SCENE).instantiate()
	node.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	node.now_local_override = now
	node.drive_view = view
	root.add_child(node)
	node.screen.mode_changed.connect(func(mode):
		root.size = node.small_canvas() * node.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	node.screen.small_scale_changed.connect(func(k):
		if node.screen.mode == ScreenMode.Mode.SMALL:
			root.size = node.small_canvas() * k)
	node.state.rush_enabled = false   # 벨이 아이콘을 끼우지 않게
	# v11 U92 C46 주유가 매 바퀴 (json fuel_every_laps 1): 바퀴 끝 = 물류센터만인 확인 (U8 짐 싣기·U10 뿌리기 바퀴 끝·마을 바꾸기·U15 노선 갈아탐)은
	# 예전처럼 3바퀴마다로 봄. 주유 바퀴는 U11 ④가 fuel_laps로 따로 보고, 바퀴마다 주유는 check_side_motion ⑥이 봄
	node.balance.fuel_every_laps = maxi(node.balance.fuel_every_laps, 3)
	Engine.time_scale = 0.0
	await _frames(3)
	return node


## lap_clock을 from부터 0.01초씩 (계산만) 훑어 Trip.phase가 want인 첫 때 (보는 트럭 0, lap_clock은 그대로 둠)
func _first(want: String, from := 0.0) -> float:
	var t = m.state.truck(0)
	var keep: float = t.lap_clock
	var c := from
	var out := -1.0
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) == want:
			out = c
			break
		c += 0.01
	t.lap_clock = keep
	return out


func _close(node: Node) -> void:
	root.remove_child(node)
	node.queue_free()
	await process_frame


## 시험 저장·설정·manifest 파일 지우고 Prefs도 기본값으로
func _clean() -> void:
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	for d: String in ["a/", "b/", "broken/"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR + d + "manifest.json"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR + d))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR))
	Prefs.read_file()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])


## v11 U78 집 줄 층 빠르기 (Feel.SIDE_LAYERS "row". U78 전 0.8 → 1.0): 땅 거리 ↔ 화면 칸
func _row() -> float:
	return Feel.SIDE_LAYERS.filter(func(l): return l[0] == "row")[0][1]
