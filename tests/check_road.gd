## v11 U73 런닝머신 느낌 줄이기 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 17 / U73"). 진짜 게임 화면(main.tscn)의 옆 화면을 직접 몰아 (main 멈춤) 시계를 고정.
## ① 트럭 앞뒤 (sway_x, 기준 자리 truck_rect에서): 서 있다 출발 → SIDE_START_SECONDS 안에 앞으로 SIDE_START_PX쯤 나갔다 돌아옴, 달리는 동안
##    흐름 빠르기만큼 천천히 오감 (±SIDE_DRIFT_PX 안, 늘 같지 않음), 섬 → SIDE_STOP_PX쯤 밀렸다 SIDE_STOP_SECONDS 뒤 0 (서 있으면 0 = 문·셔터 맞춤 그대로),
##    움직임 줄이기면 늘 0
## ② 도로 띠 (A7 art/style/road): 시골 길 = marks_rural, 주택가 = marks_suburb, 도시 = marks_city (y 187, 480칸 조각, 같은 장이 바로 안 이어짐),
##    길과 같은 빠르기 (땅이 d만큼 가면 띠도 d칸), 고속도로 등 다른 길은 없음, 길 층 뒤·트럭 앞
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_road.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_road.json"
const TEST_SETTINGS := "user://test_road_settings.cfg"
const DT := 0.05

var m: Node
var side
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _p := 0.5


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(960, 540))
	m.state.rush_enabled = false
	await _frames(3)
	await Walk.to_drive(self, m)
	side = m.town.side
	m.set_process(false)   # 옆 화면 상태는 여기서만
	await _sway()
	_report("① 트럭 앞뒤: 출발 앞으로 나갔다 돌아옴, 달리며 천천히 오감, 섬 살짝 밀렸다 0, 움직임 줄이기면 0")
	await _marks()
	_report("② 도로 띠: 시골·주택가·도시 무늬 (y 187, 같은 장이 안 이어짐), 길과 같은 빠르기, 다른 길은 없음")
	m.set_process(true)
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 옆 화면 한 걸음: 상태 → 시계 DT → 그림 (트럭 앞뒤는 그릴 때 정함)
func _step(route: String, phase: String, mult := 1.0) -> float:
	if phase == "drive":
		_p += 0.01
	side.set_state(route, mult, _p, 20, phase)
	side._process(DT)
	side.queue_redraw()
	await process_frame
	return side.sway_x


func _sway() -> void:
	var stop0 := []
	for i in 20:   # 1초 섬
		stop0.append(await _step("town", "stop"))
	var start := []
	for i in roundi(Feel.SIDE_START_SECONDS / DT):
		start.append(await _step("town", "drive"))
	var drift := []
	for i in roundi(Feel.SIDE_DRIFT_SECONDS / DT):
		drift.append(await _step("town", "drive"))
	var stop := []
	for i in roundi((Feel.SIDE_STOP_SECONDS + 0.3) / DT):
		stop.append(await _step("town", "stop"))
	print("    출발 %s\n    달림 %s\n    섬 %s" % [start, drift, stop])
	var peak: float = start.max()
	var amp := Feel.SIDE_DRIFT_PX
	_check(stop0[-1] == 0.0 and peak >= Feel.SIDE_START_PX * 0.8 and start.find(peak) > 0 and start.find(peak) < start.size() - 1,
			"출발: 서 있을 때 %s, 가장 앞 %s (기대 %s쯤, 가운데쯤)" % [stop0[-1], peak, Feel.SIDE_START_PX])
	_check(drift.all(func(x): return absf(x) <= amp + 1.0) and drift.max() != drift.min(), "달림: %s~%s (±%s 안, 늘 같지 않음)" % [drift.min(), drift.max(), amp])
	var after: Array = stop.slice(roundi(Feel.SIDE_STOP_SECONDS / DT) + 1)
	_check(stop.max() >= Feel.SIDE_STOP_PX * 0.6 and after.all(func(x): return x == 0.0), "섬: 가장 앞 %s (기대 %s쯤), %s초 뒤 %s (0)" % [stop.max(), Feel.SIDE_STOP_PX, Feel.SIDE_STOP_SECONDS, after])
	# 서 있을 때 그린 트럭 = 기준 자리 (문·셔터 맞춤)
	_check(side.truck_drawn.position.x == side.truck_rect().position.x, "서 있을 때 그린 트럭 %s ≠ 기준 %s" % [side.truck_drawn.position, side.truck_rect().position])
	Prefs.set_value("ui/reduce_motion", true)
	var calm := []
	for i in 10:
		calm.append(await _step("town", "drive"))
	for i in 10:
		calm.append(await _step("town", "stop"))
	Prefs.set_value("ui/reduce_motion", false)
	_check(calm.all(func(x): return x == 0.0), "움직임 줄이기인데 %s" % [calm])


func _marks() -> void:
	var rows := []
	for c: Array in [["town", "marks_rural"], ["city", "marks_suburb"], ["downtown", "marks_city"], ["long", ""]]:
		side.cut()
		for i in 4:
			await _step(c[0], "drive")
		var shown: Array = side.marks_shown
		var names: Array = shown.map(func(x): return x[0])
		rows.append([c[0], names])
		if c[1] == "":
			_check(shown.is_empty(), "%s 길인데 띠 %s" % [c[0], names])
			continue
		var ok: bool = not shown.is_empty() and names.all(func(n): return String(n).begins_with(c[1])) \
				and shown.all(func(x): return x[1].position.y == Feel.SIDE_MARKS_Y and x[1].size == Vector2(480, 29))
		_check(ok, "%s 띠 %s (기대 %s, y %s)" % [c[0], shown, c[1], Feel.SIDE_MARKS_Y])
		# 길과 같은 빠르기: 땅이 d만큼 가면 띠 조각도 d칸
		var x0: float = shown[0][1].position.x if not shown.is_empty() else 0.0
		var t0: float = side.travel
		var n0: String = names[0] if not names.is_empty() else ""
		await _step(c[0], "drive")
		var same: Array = side.marks_shown.filter(func(x): return x[0] == n0)
		var moved: float = x0 - (same[0][1].position.x if not same.is_empty() else x0)
		var want: float = floorf(side.travel) - floorf(t0)
		_check(not same.is_empty() and absf(moved - want) < 0.01 and want > 0.0, "%s 띠 %.0f칸 (땅 %.0f칸)" % [c[0], moved, want])
	print("    띠: %s" % [rows])
	var seq: Array = Feel.SIDE_ROAD_MARKS["road"]
	_check(range(seq.size()).all(func(i): return seq[i] != seq[(i + 1) % seq.size()]) and seq.all(func(n): return ResourceLoader.exists(Feel.SIDE_MARKS_DIR + n + ".png")),
			"섞는 차례 %s (같은 장이 이어지거나 그림이 없음)" % [seq])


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
	_now.clear()
