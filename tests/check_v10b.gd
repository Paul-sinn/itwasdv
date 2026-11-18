## v10b 가짜 3D 운전 화면 완료 기준 (docs/PROTOTYPE_V10B.md "화면 없는 확인"). U1에서 만든 것만: ① ② ⑥ ⑧.
## 나머지(③ 배수 글자 ④ 속도 단계 ⑤ 배달 단계 ⑦ 돌발·연속 배송 그림 ⑨ ⑩)는 U2에서 이 파일에 더함.
## ① 투영: 멀수록 작고 지평선 쪽, 가까울수록 크고 아래 (단조), 180·480 둘 다 캔버스 안
## ② 흐름 속도: 배수 1·2·3·12에서 1·2·3·3배 (+ 진짜 게임 화면에서 길이 흐름)
## ⑥ 맵: town·city·long 각각 다른 길가 묶음, long은 집 0·창고 있음 (+ 진짜 게임 화면: 회사 단계·장거리 바퀴대로 맵이 바뀜)
## ⑧ 트럭 그림: 파일이 있으면 그림 (64x64 바닥 가운데, 안 늘림), 없으면 도형 (둘 다)
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1)
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v10b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Road = preload("res://scripts/ui/road.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const MAIN_SCENE := "res://scenes/main.tscn"
const TEST_SAVE := "user://test_v10b.json"
const TEST_SETTINGS := "user://test_v10b_settings.cfg"

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_projection()
	_report("① 투영: 멀수록 작고 지평선 쪽, 가까울수록 크고 아래 (단조), 180·480 둘 다 캔버스 안")
	for pair: Array in [[1.0, 1.0], [2.0, 2.0], [3.0, 3.0], [12.0, 3.0]]:
		_check(is_equal_approx(Road.flow_mult(pair[0]), pair[1]), "배수 %s → 흐름 %s배 (기대 %s)" % [pair[0], Road.flow_mult(pair[0]), pair[1]])

	# 진짜 게임 화면 (진짜 저장·설정 파일은 안 건드림. 저장은 창 닫기 때만이라 quit()로 끝내면 안 생김)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.SMALL_CANVAS
	m = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await _frames(3)
	var pic = m.town.picture
	var before: float = pic.travel
	await _frames(10)
	_check(pic.travel > before, "길이 안 흐름 (travel %s → %s)" % [before, pic.travel])
	_check(is_equal_approx(pic.mult, 1.0), "U1 배수는 임시 1.0인데 %s" % pic.mult)
	_report("② 흐름 속도: 배수 1·2·3·12 → 1·2·3·3배, 게임 화면에서 길이 흐름")

	_maps()
	_check(pic.route == "town", "처음(개인 기사) 맵이 시골(town)이 아님: %s" % pic.route)
	await _sweep(pic)
	m.state.company_stage = GameState.AGENCY
	await _frames(2)
	_check(pic.route == "city", "대리점 맵이 주택가(city)가 아님: %s" % pic.route)
	await _sweep(pic)
	m.state.truck(0).lap_route = "long"
	await _frames(2)
	_check(pic.route == "long", "장거리 바퀴 맵이 고속도로(long)가 아님: %s" % pic.route)
	await _sweep(pic)
	_report("⑥ 맵: town·city·long 다른 길가 묶음, long은 집 0·창고 있음, 게임 화면 맵이 노선대로 바뀜, 길 자리 300곳 그려도 오류 0")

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

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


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


func _maps() -> void:
	var kinds := {}
	for route: String in ["town", "city", "long"]:
		var seen := {}
		for item: Array in Road.roadside(route, 37.0):
			seen[item[0]] = seen.get(item[0], 0) + 1
			_check(item[1] >= Feel.ROAD_NEAR_CLIP and item[1] <= Road.far(), "%s: 길가 물체 거리 %s가 보이는 곳 밖" % [route, item[1]])
		for t: float in [0.0, 50.0, 300.0]:   # 고속도로는 오래 달려도 집 0, 창고는 지나감
			for item: Array in Road.roadside(route, t):
				seen[item[0]] = seen.get(item[0], 0) + 1
		kinds[route] = seen.keys()
		kinds[route].sort()
	_check(Feel.ROAD_MAPS["town"]["sides"] != Feel.ROAD_MAPS["city"]["sides"], "시골·주택가 길가 묶음이 같음")
	_check(kinds["long"] != kinds["town"] and kinds["long"] != kinds["city"], "고속도로 길가가 다른 맵과 같음: %s" % [kinds])
	_check(not kinds["long"].has("house"), "고속도로에 집이 있음")
	var wh := false
	for t in range(0, 60):
		for item: Array in Road.roadside("long", float(t)):
			wh = wh or item[0] == "warehouse"
	_check(wh, "고속도로를 60 달려도 창고가 안 나옴")
	_check(Road.map("모르는_노선") == Feel.ROAD_MAPS["town"], "모르는 노선이 시골로 안 감")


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
