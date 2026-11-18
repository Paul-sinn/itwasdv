## v10b 가짜 3D 운전 화면 완료 기준 (docs/PROTOTYPE_V10B.md "화면 없는 확인"). 진짜 게임 화면(main.tscn) + 순수 함수(road.gd).
## ① 투영: 멀수록 작고 지평선 쪽, 가까울수록 크고 아래 (단조), 180·480 둘 다 캔버스 안
## ② 흐름 속도: 배수 1·2·3·12에서 1·2·3·3배 (+ 게임 화면: 달리면 흐르고 싣는 중엔 멈춤)
## ③ 배수 글자: 3.64 → "×3.6", 24.8 → "×24" (+ 게임 화면 작은 창·큰 화면 글자 = Trip.speed_mult, 오버부스트 바퀴는 2배 + 반짝임)
## ④ 속도 단계 경계 (2·5·12) (+ 게임 화면: 단계 2면 잔상·터보 불꽃·속도선)
## ⑤ 배달 단계 경계 (70·40·15%) (+ 섰을 때 흐름 0·0·0.35·1배, 게임 화면 기본 = 서서 기사가 내림, 계산 시간은 그대로)
## ⑥ 맵: town·city·long 다른 길가 묶음, long은 길가에 집·창고 0이고 설 때만 창고 (+ 게임 화면 맵이 노선대로)
## ⑦ 돌발 2종(갓길 타이어 교체 / 휴게소 + 말풍선 "잠깐 쉬어갈게요")·연속 배송(옆집까지 뛰어감)이 걸린 상태에서 그 그림이 보임
## ⑧ 트럭 그림: 파일이 있으면 그림 (64x64 바닥 가운데, 안 늘림), 없으면 도형 (둘 다)
## ⑨ 그림 층(캔버스 SubViewport)에 글자 0 (말풍선도 원래 해상도 층)
## ⑩ 작은 창 ↔ 큰 화면 200번 (진짜 클릭), 노선 바꾸기 100번 뒤에도 오류 0
## ⑪ 기존 확인 전부는 이 파일 밖 (run_tests + check_*.gd)
## 게임 상태는 Engine.time_scale = 0으로 멈추고 lap_clock을 Trip.phase가 원하는 값이 되는 곳에 놓음 (그림만 보는 확인)
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1)
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v10b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Walk = preload("res://tests/ui_walk.gd")
const Save = preload("res://scripts/core/save.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Road = preload("res://scripts/ui/road.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const MAIN_SCENE := "res://scenes/main.tscn"
const TEST_SAVE := "user://test_v10b.json"
const TEST_SETTINGS := "user://test_v10b_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _canvas_texts := []   ## ⑨ 말풍선이 떠 있을 때 캔버스 안에서 찾은 글자 노드


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	_projection()
	_report("① 투영: 멀수록 작고 지평선 쪽, 가까울수록 크고 아래 (단조), 180·480 둘 다 캔버스 안")

	# 진짜 게임 화면 (진짜 저장·설정 파일은 안 건드림. 저장은 창 닫기 때만이라 quit()로 끝내면 안 생김)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.SMALL_CANVAS
	m = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	await _frames(3)
	var pic = m.town.picture
	var b = m.balance
	var s = m.state

	for pair: Array in [[1.0, 1.0], [2.0, 2.0], [3.0, 3.0], [12.0, 3.0]]:
		_check(is_equal_approx(Road.flow_mult(pair[0]), pair[1]), "배수 %s → 흐름 %s배 (기대 %s)" % [pair[0], Road.flow_mult(pair[0]), pair[1]])
	Engine.time_scale = 0.0
	await _put("load")
	var before: float = pic.travel
	Engine.time_scale = 1.0
	await _frames(5)
	Engine.time_scale = 0.0
	_check(is_equal_approx(pic.travel, before), "싣는 중인데 길이 흐름 (%s → %s)" % [before, pic.travel])
	await _put("drive")
	before = pic.travel
	Engine.time_scale = 1.0
	await _frames(10)
	Engine.time_scale = 0.0
	_check(pic.travel > before, "달리는 중인데 길이 안 흐름 (%s → %s)" % [before, pic.travel])
	_report("② 흐름 속도: 배수 1·2·3·12 → 1·2·3·3배, 게임 화면은 달리면 흐르고 싣는 중엔 멈춤")

	for pair: Array in [[3.64, "3.6"], [24.8, "24"], [1.0, "1.0"], [9.99, "9.9"], [10.0, "10"], [2.0, "2.0"], [12.4, "12"]]:
		_check(Road.mult_text(pair[0]) == pair[1], "배수 %s → '%s' (기대 '%s')" % [pair[0], Road.mult_text(pair[0]), pair[1]])
	_check(tr("DRIVE_SPEED") % Road.mult_text(3.64) == "×3.6" and tr("DRIVE_SPEED") % Road.mult_text(24.8) == "×24", "앞에 ×가 안 붙음")
	await _speed_text("작은 창")
	await Walk.to_drive(self, m)
	await _speed_text("큰 화면")
	s.truck(0).star = 20   # 준비: +20 = 3배
	await _frames(2)
	var plain: String = m.town._speed_label.text
	s.truck(0).boost_lap = true
	var lit := false
	for k in 20:
		await process_frame
		lit = lit or m.town._speed_label.modulate != Color.WHITE
	var boosted: String = m.town._speed_label.text
	_check(plain == "×3.0" and boosted == "×6.0", "+20 '%s' → 오버부스트 바퀴 '%s' (기대 ×3.0 → ×6.0)" % [plain, boosted])
	_check(lit, "오버부스트 바퀴인데 배수 글자가 안 반짝임")
	s.truck(0).boost_lap = false
	await _frames(2)
	_check(m.town._speed_label.modulate == Color.WHITE, "오버부스트가 끝났는데 글자가 계속 반짝임")
	_report("③ 배수 글자: 3.64 → ×3.6, 24.8 → ×24, 작은 창·큰 화면 = Trip.speed_mult, 오버부스트 바퀴 2배 + 반짝임")

	for pair: Array in [[1.0, 0], [1.99, 0], [2.0, 1], [4.99, 1], [5.0, 2], [11.99, 2], [12.0, 3], [24.8, 3]]:
		_check(Road.speed_stage(pair[0]) == pair[1], "배수 %s → 단계 %d (기대 %d)" % [pair[0], Road.speed_stage(pair[0]), pair[1]])
	var stage_acts := {}
	for k in 4:
		stage_acts[k] = Road.acts([1.0, 2.0, 5.0, 12.0][k], "drive", 0, "", "town", false)
	_check(stage_acts[0] == ["exhaust"], "단계 0은 배기 연기만이어야: %s" % [stage_acts[0]])
	_check(stage_acts[1].has("wind") and not stage_acts[1].has("afterimage"), "단계 1 = 바람선: %s" % [stage_acts[1]])
	_check(stage_acts[2].has("wind") and stage_acts[2].has("afterimage") and stage_acts[2].has("turbo") and stage_acts[2].has("speed_lines")
			and not stage_acts[2].has("light_streak"), "단계 2 = 바람선 + 잔상·터보·속도선: %s" % [stage_acts[2]])
	_check(stage_acts[3].has("light_streak") and stage_acts[3].has("afterimage"), "단계 3 = 앞 단계 + 빛줄기: %s" % [stage_acts[3]])
	s.truck(0).boost_lap = true   # +20 오버부스트 = 6배 → 단계 2
	await _put("drive")
	_check(pic.acts.has("afterimage") and pic.acts.has("speed_lines") and m.town.truck.flaming(),
			"+20 오버부스트(6배) 달리는 중인데 단계 2 효과가 없음: %s, 불꽃 %s" % [pic.acts, m.town.truck.flaming()])
	s.truck(0).boost_lap = false
	await _frames(2)
	_check(not m.town.truck.flaming(), "3배로 돌아왔는데 터보 불꽃이 남음")
	_report("④ 속도 단계 경계 2·5·12, 게임 화면 6배에서 잔상·터보 불꽃·속도선")

	for pair: Array in [[1.0, 0], [0.70, 0], [0.69, 1], [0.40, 1], [0.39, 2], [0.15, 2], [0.149, 3], [0.0, 3]]:
		_check(Road.delivery_stage(pair[0]) == pair[1], "남는 몫 %s → 배달 모습 %d (기대 %d)" % [pair[0], Road.delivery_stage(pair[0]), pair[1]])
	for d in 4:
		_check(is_equal_approx(Road.flow(1.0, "stop", d), [0.0, 0.0, 0.35, 1.0][d]), "배달 모습 %d: 섰을 때 흐름 %s" % [d, Road.flow(1.0, "stop", d)])
		_check(Road.acts(1.0, "stop", d, "", "town", false).has(["walk", "throw", "throw", "fly"][d]), "배달 모습 %d 그림 이름이 없음" % d)
	_check(Road.flow(3.0, "load", 0) == 0.0 and Road.flow(3.0, "incident", 3) == 0.0, "싣는 중·돌발인데 흐름이 0이 아님")
	var lap_before: float = Trip.lap_seconds(b, s, 0)
	await _put("stop")
	await _frames(10)
	_check(pic.acts.has("walk") and pic.acts.has("house"), "처음(남는 몫 %s) 집 앞인데 서서 내리는 기사가 없음: %s" % [Trip.unload_left(b, s, 0), pic.acts])
	_check(is_equal_approx(Trip.lap_seconds(b, s, 0), lap_before), "그림이 계산 시간을 바꿈: %s → %s" % [lap_before, Trip.lap_seconds(b, s, 0)])
	_report("⑤ 배달 단계 경계 70·40·15%, 섰을 때 흐름 0·0·0.35·1배, 게임 화면 서서 기사가 내림, 계산 시간 그대로")

	await _maps()
	_report("⑥ 맵: town·city·long 다른 길가 묶음, long은 길가 집·창고 0이고 설 때만 창고, 게임 화면 맵이 노선대로, 길 자리 300곳 그려도 오류 0")

	await _incidents()
	_report("⑦ 돌발: 갓길 타이어 교체 / 휴게소 + 말풍선 '잠깐 쉬어갈게요', 주택가 연속 배송: 기사가 옆집까지 뛰어감")
	_check(_canvas_texts.is_empty(), "캔버스 안에 글자·버튼: %s" % [_canvas_texts])
	_canvas_texts = _no_text_in_canvas()
	_check(_canvas_texts.is_empty(), "(끝날 때) 캔버스 안에 글자·버튼: %s" % [_canvas_texts])
	_report("⑨ 그림 층에 글자 0 (말풍선이 떠 있을 때도, 지금도)")

	var truck := Truck.new()
	_check(truck.art == null, "그림 파일이 없는데 트럭 그림이 있음 (지금은 %s 없음)" % Truck.ART_PATH)
	_check(Truck.load_art("res://art/style/없는_그림.png") == null, "없는 파일인데 null이 아님")
	_check(truck.body_rect() == Rect2(Truck.rear_box().position, Vector2(Feel.TRUCK_REAR_SIZE.x, Feel.TRUCK_REAR_SIZE.y + Feel.WHEEL_RADIUS * 1.2)),
			"그림 없을 때 도형 자리가 v10a와 다름: %s" % truck.body_rect())
	truck.position = Vector2(90, Feel.TRUCK_REAR_BOTTOM)
	truck.art = ImageTexture.create_from_image(Image.create(64, 64, false, Image.FORMAT_RGBA8))
	_check(truck.body_rect() == Rect2(90 - 32, Feel.TRUCK_REAR_BOTTOM - 64, 64, 64), "그림 64x64가 바닥 가운데·그대로 크기가 아님: %s" % truck.body_rect())
	truck.free()
	m.town.truck.art = ImageTexture.create_from_image(Image.create(64, 64, false, Image.FORMAT_RGBA8))
	await _frames(3)   # 그림으로 그려도 오류 없음 (ErrorWatch)
	m.town.truck.art = null
	await _frames(3)
	_report("⑧ 트럭 그림: 파일 있으면 64x64 바닥 가운데 그대로, 없으면 도형 (둘 다 그려짐)")

	await _round_trips()
	_report("⑩ 작은 창 ↔ 큰 화면 200번 (진짜 클릭), 노선 바꾸기 100번 → 오류 0, 맵 = 노선")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


# ---------------- ① 순수 계산 ----------------

func _projection() -> void:
	for canvas: Vector2 in [Vector2(Feel.SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		_check(is_equal_approx(Road.row_y(1.0, canvas.y), canvas.y), "z=1이 캔버스 아래 끝이 아님 (%s)" % canvas)
		_check(is_equal_approx(Road.row_y(Road.far(), canvas.y), Feel.HORIZON_Y), "가장 먼 곳이 지평선이 아님 (%s)" % canvas)
		var last_y := INF
		var last_w := INF
		var last_step := 1 << 20
		var z := 1.0
		while z <= Road.far():
			var y := Road.row_y(z, canvas.y)
			var edge := Road.project(z, Feel.ROAD_RUMBLE, canvas)
			_check(y < last_y and Road.half_width(z) < last_w, "z=%.2f: 멀어졌는데 위로·작게 안 감" % z)
			_check(Road.size_step(z) <= last_step and Feel.ROAD_SIZE_STEPS.has(Road.size_step(z)), "z=%.2f: 크기 단계 %d가 단계 밖이거나 커짐" % [z, Road.size_step(z)])
			_check(edge.x <= canvas.x and Road.project(z, -Feel.ROAD_RUMBLE, canvas).x >= 0.0 and y >= Feel.HORIZON_Y and y <= canvas.y,
					"z=%.2f: 길이 캔버스 %s 밖 (%s)" % [z, canvas, edge])
			last_y = y
			last_w = Road.half_width(z)
			last_step = Road.size_step(z)
			z += 0.05
	_check(Road.size_step(1.0) == 64 and Road.size_step(2.0) == 32 and Road.size_step(4.0) == 16 and Road.size_step(Road.far()) == 8,
			"크기 단계 64·32·16·8이 거리 1·2·4·끝에서 안 맞음")
	# 480 캔버스는 같은 길을 넓게: 가운데 180칸이 작은 창과 같은 자리
	var off := (Feel.BIG_CANVAS.x - Feel.SMALL_CANVAS.x) / 2.0
	_check(is_equal_approx(Road.project(3.0, 1.0, Vector2(Feel.BIG_CANVAS)).x - off, Road.project(3.0, 1.0, Vector2(Feel.SMALL_CANVAS)).x),
			"큰 화면 가운데 180칸이 작은 창 길과 안 맞음")
	# 띠는 먼 것부터, 달리면 다가옴
	var b0: Array = Road.bands(0.0)
	_check(b0.size() > 1 and b0[0][0] > b0[-1][0], "띠가 먼 것부터가 아님")
	_check(Road.bands(0.1)[-1][0] < b0[-1][0] or Road.bands(0.1)[-1][2] != b0[-1][2], "달려도 띠가 안 다가옴")
	# 서는 곳(집·창고)이 작은 창 안에 보임
	var door := Road.project(Feel.STOP_Z, Feel.STOP_SIDE, Vector2(Feel.SMALL_CANVAS))
	_check(door.x < Feel.SMALL_CANVAS.x and door.y < Feel.TRUCK_REAR_BOTTOM, "서는 곳 문 앞 %s가 작은 창 밖" % door)


# ---------------- ③ 게임 화면 배수 글자 ----------------

func _speed_text(where: String) -> void:
	await _frames(2)
	var want: String = "×" + Road.mult_text(Trip.speed_mult(m.balance, m.state, m.town.view_truck))
	_check(m.town._speed_label.is_visible_in_tree() and m.town._speed_label.text == want,
			"%s 배수 글자 '%s' (기대 '%s', 보임 %s)" % [where, m.town._speed_label.text, want, m.town._speed_label.is_visible_in_tree()])


# ---------------- ⑥ 맵 ----------------

func _maps() -> void:
	var b = m.balance
	var s = m.state
	var pic = m.town.picture
	var kinds := {}
	for route: String in ["town", "city", "long"]:
		var seen := {}
		for t: float in [0.0, 37.0, 50.0, 300.0]:
			for item: Array in Road.roadside(route, t):
				seen[item[0]] = true
				_check(item[1] >= Feel.ROAD_NEAR_CLIP and item[1] <= Road.far(), "%s: 길가 물체 거리 %s가 보이는 곳 밖" % [route, item[1]])
		kinds[route] = seen.keys()
	_check(Feel.ROAD_MAPS["town"]["sides"] != Feel.ROAD_MAPS["city"]["sides"], "시골·주택가 길가 묶음이 같음")
	_check(not kinds["long"].has("house") and not kinds["long"].has("warehouse"), "고속도로 길가에 집·창고가 있음: %s" % [kinds["long"]])
	_check(Road.acts(1.0, "stop", 0, "", "long", false).has("warehouse") and Road.acts(1.0, "stop", 0, "", "city", false).has("house"),
			"고속도로는 창고에, 주택가는 집에 서야 함")
	_check(Road.map("모르는_노선") == Feel.ROAD_MAPS["town"], "모르는 노선이 시골로 안 감")

	s.truck(0).star = 10   # 준비: 장거리가 열리는 단계
	_check(pic.route == "town", "처음(개인 기사) 맵이 시골(town)이 아님: %s" % pic.route)
	await _sweep(pic)
	s.company_stage = GameState.AGENCY
	await _frames(2)
	_check(pic.route == "city", "대리점 맵이 주택가(city)가 아님: %s" % pic.route)
	await _sweep(pic)
	s.truck(0).lap_route = "long"
	await _frames(2)
	_check(pic.route == "long", "장거리 바퀴 맵이 고속도로(long)가 아님: %s" % pic.route)
	await _sweep(pic)
	await _put("stop")
	_check(pic.acts.has("warehouse") and not pic.acts.has("house"), "고속도로에서 섰는데 창고가 아님: %s" % [pic.acts])


## 길을 여러 자리로 옮겨 가며 그림 (오류는 ErrorWatch가 잡음). 먼저 지평선·아래 끝에 0.001칸도 안 되는 띠가 생기는 자리
## (draw_colored_polygon이면 "triangulation failed"였던 곳), 그다음 고르게 300곳
func _sweep(pic) -> void:
	var seg := Feel.ROAD_SEGMENT
	var horizon := ceilf(Road.far() / seg) * seg - Road.far() + 0.0002
	var spots: Array[float] = [horizon, horizon + seg, 2.0 * seg - 1.0 - 0.0002, 3.0 * seg - 1.0 - 0.0002]
	for k in 300:
		spots.append(k * 0.0137)
	pic.set_process(false)   # 그 자리 그대로 그리게 (_process가 travel을 더하지 않게)
	for t in spots:
		pic.travel = t
		pic.queue_redraw()
		await process_frame
	pic.set_process(true)


# ---------------- ⑦ 돌발·연속 배송 ----------------

func _incidents() -> void:
	var b = m.balance
	var s = m.state
	var pic = m.town.picture
	var t = s.truck(0)
	# 장거리 바퀴 + 돌발 500초 (준비. 종류는 그 바퀴 incident 이벤트 대신 main.incident_kinds에 넣음)
	t.lap_route = "long"
	t.lap_delay = 500.0
	m.incident_kinds[0] = "flat"
	await _put("incident")
	var x: float = m.town.truck.position.x
	_check(pic.acts.has("flat") and is_equal_approx(x, pic.canvas.x / 2.0 + Feel.INCIDENT_TRUCK_SHIFT),
			"펑크 돌발인데 갓길 그림이 없거나 트럭이 안 비킴: %s, x %s" % [pic.acts, x])
	_check(not m.town._bubble.visible, "펑크인데 휴게소 말풍선이 보임")
	m.incident_kinds[0] = "drowsy"
	await _put("drive")
	await _put("incident")
	var bubble: Label = m.town._bubble
	_check(pic.acts.has("rest") and pic._stop_kind == "rest", "졸음운전 돌발인데 휴게소 그림이 없음: %s / %s" % [pic.acts, pic._stop_kind])
	_check(bubble.is_visible_in_tree() and bubble.text == "잠깐 쉬어갈게요" and m.canvas_rect.encloses(bubble.get_global_rect()),
			"휴게소 말풍선 '%s' 보임 %s, 캔버스 안 %s" % [bubble.text, bubble.is_visible_in_tree(), m.canvas_rect.encloses(bubble.get_global_rect())])
	_canvas_texts = _no_text_in_canvas()
	await _put("drive")
	_check(not bubble.visible and is_equal_approx(m.town.truck.position.x, pic.canvas.x / 2.0), "돌발이 끝났는데 말풍선·비킨 자리가 남음")
	t.lap_delay = 0.0
	t.lap_route = ""

	# 주택가 연속 배송: 1번 집 앞에 섰다가 끝나는 순간 2번 집도 같이 (chain 이벤트) → 기사가 옆집까지
	var n: int = Trip.stops(b, s, 0)
	t.lap_chain = PackedByteArray()
	t.lap_chain.resize(n)
	t.lap_chain.fill(0)
	t.lap_chain[1] = 1   # 2번 집은 1번 집에서 같이
	var stop_end := -1.0
	var c := 0.0
	var seen_stop := false
	while c < Trip.lap_seconds(b, s, 0):   # 1번 집 앞에 서 있다가 다시 달리는 때
		t.lap_clock = c
		var here: String = Trip.phase(b, s, 0)
		if here == "stop" and is_equal_approx(Trip.lap_stop_progress(b, s, 0), 1.0):
			seen_stop = true
		elif seen_stop:
			stop_end = c
			break
		c += 0.01
	_check(stop_end > 0.0, "1번 집 앞에 서는 때를 못 찾음")
	t.lap_clock = stop_end - 0.02
	t.lap_delivered = 0
	Engine.time_scale = 1.0
	var ran := false
	for k in 3000:
		await process_frame
		if pic.acts.has("chain"):
			ran = true
			break
	Engine.time_scale = 0.0
	_check(ran and pic._chain_left > 0.0, "연속 배송이 걸렸는데 옆집까지 뛰어가는 그림이 없음: %s" % [pic.acts])


## 캔버스(SubViewport) 안의 글자·버튼 노드 이름들
func _no_text_in_canvas() -> Array:
	var texts := []
	for node in m.stage.find_children("*", "", true, false):
		if node is Label or node is Button or node is RichTextLabel or node is LineEdit:
			texts.append(node.name)
	return texts


# ---------------- ⑩ 200번·100번 ----------------

func _round_trips() -> void:
	var b = m.balance
	var s = m.state
	Engine.time_scale = 1.0
	var bad := 0
	for i in 200:
		await Walk.to_drive(self, m)   # 진짜 누르기
		var big_ok: bool = m.screen.mode == ScreenMode.Mode.FULL and m.town.view == "drive" and m.town._speed_label.is_visible_in_tree()
		await Walk.to_small(self, m)   # 진짜 [작게]
		var small_ok: bool = m.screen.mode == ScreenMode.Mode.SMALL and m.town.view == "small" and m.town._speed_label.is_visible_in_tree()
		if not (big_ok and small_ok):
			bad += 1
			if bad <= 3:
				_check(false, "%d번째: 큰 화면 %s / 작은 창 %s" % [i + 1, big_ok, small_ok])
	_check(bad == 0, "200번 중 %d번 상태가 틀림" % bad)
	var wrong := 0
	for i in 100:
		Trip.set_route(b, s, 0, ["city", "long", "auto"][i % 3])
		s.truck(0).lap_route = "long" if i % 2 == 0 else ""
		await _frames(2)
		wrong += 0 if m.town.picture.route == Trip.route_id(s, 0) else 1
	_check(wrong == 0, "노선 바꾸기 100번 중 %d번 맵이 노선과 다름" % wrong)
	Engine.time_scale = 0.0


# ---------------- 도우미 ----------------

## 내 트럭 lap_clock을 Trip.phase가 want인 곳에 놓고 (게임 시간은 멈춘 채) 그림이 따라오게 몇 프레임
func _put(want: String) -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var found := false
	var c := 0.0
	while c < Trip.lap_seconds(b, s, 0):
		t.lap_clock = c
		if Trip.phase(b, s, 0) == want:
			found = true
			break
		c += 0.05
	_check(found, "phase '%s'인 때를 못 찾음" % want)
	await _frames(3)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(ok: bool, what: String) -> void:
	if not ok:
		_now.append(what)


func _report(name: String) -> void:
	checks += 1
	if _now.is_empty():
		print("[통과] " + name)
	else:
		fails += 1
		print("[실패] " + name)
		for f in _now:
			print("      - " + f)
	_now = []
