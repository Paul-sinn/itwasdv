## v11 U73 런닝머신 느낌 줄이기 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 17 / U73"). 진짜 게임 화면(main.tscn)의 옆 화면을 직접 몰아 (main 멈춤) 시계를 고정.
## ① 트럭 앞뒤 (sway_x, 기준 자리 truck_rect에서): 서 있다 출발 → SIDE_START_SECONDS 안에 앞으로 SIDE_START_PX쯤 나갔다 돌아옴, 달리는 동안
##    흐름 빠르기만큼 천천히 오감 (±SIDE_DRIFT_PX 안, 늘 같지 않음), 섬 → SIDE_STOP_PX쯤 밀렸다 SIDE_STOP_SECONDS 뒤 0 (서 있으면 0 = 문·셔터 맞춤 그대로),
##    움직임 줄이기면 늘 0
## ② 도로 띠 (A7 art/style/road): 시골 길 = marks_rural, 주택가 = marks_suburb, 도시 = marks_city (y 187, 480칸 조각, 같은 장이 바로 안 이어짐),
##    길과 같은 빠르기 (땅이 d만큼 가면 띠도 d칸), 고속도로 등 다른 길은 없음, 길 층 뒤·트럭 앞
## ③ v11 U78 (다듬기 19): 층 빠르기 집 줄·바탕·길 = 1.0 (그린 조각이 같은 칸만큼 흐름), 앞 풀 1.0 (U87 덧 [시험], 전엔 1.1) /
##    자전거·경운기 화면 빠르기 = 자기 빠르기 − 땅 흐름 (×1·×3.2·×7.75·×14에서 땅보다 빨리 뒤로 안 감, 땅에 대해 앞으로) /
##    우리 트럭·지나가는 차 바큇살이 돌고 그림자 (바퀴 바닥 줄), 경운기 1칸 덜컹 (자전거는 바퀴가 떠 보여서 안 함), 경운기 배기 연기, 우리 트럭 통통 (원래 있음) /
##    움직임 줄이기면 바큇살·오르내림·연기 멈춤 (그림자는 남음)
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
	await _ground()
	_report("③ U78 집 줄·바탕 = 길 빠르기, 앞 풀 1.0 (U87 덧), 자전거·경운기가 땅보다 빨리 뒤로 안 감, 바큇살·그림자·연기 (v11 U81 경운기 몸 덜컹 없음), 움직임 줄이기면 멈춤")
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


func _ground() -> void:
	var speeds := {}
	for l: Array in Feel.SIDE_LAYERS:
		speeds[l[0]] = l[1]
	_check(speeds["row"] == 1.0 and speeds["mid"] == 1.0 and speeds["road"] == 1.0 and is_equal_approx(speeds["front"], 1.0), "층 빠르기 %s (v11 U87 덧 앞 풀 1.0 [시험])" % [speeds])
	# 그린 조각: 집 줄·바탕·길이 같은 칸만큼 (layers_shown [이름, 빠르기, 흐른 칸, 위])
	side.cut()
	for i in 4:
		await _step("town", "drive")
	var offs := {}
	for l: Array in side.layers_shown:
		offs[l[0]] = l[2]
	_check(offs.has("row") and offs.get("row") == offs.get("road") and offs.get("mid") == offs.get("road"), "흐른 칸 %s" % [offs])
	# 지나가는 차 빠르기 (main 멈춤, 배수를 직접)
	var rows := []
	for mult: float in [1.0, 3.2, 7.75, 14.0]:
		side.set_state("town", mult, _p, 20, "drive")
		var ground: float = minf(mult, Feel.ROAD_FLOW_CAP) * Feel.SIDE_PASS_PX
		for kind: String in Feel.SIDE_SELF_PASSERS:
			var v: float = side.passer_speed(kind)
			rows.append("%s ×%s %.0f (땅 %.0f)" % [kind, mult, v, -ground])
			_check(absf(v - (Feel.SIDE_PASSERS[kind][0] * Feel.SIDE_PASS_PX - ground)) < 0.01 and v > -ground, "%s ×%s 화면 %.1f, 땅 −%.1f" % [kind, mult, v, ground])
	print("    지나가는 차: %s" % [rows])
	# 움직임: 우리 트럭·경운기·자전거
	var seen := await _motion(false)
	var calm := await _motion(true)
	print("    움직임 %s / 움직임 줄이기 %s" % [seen, calm])
	_check(seen["truck_spin"] > 0.2 and seen["cultivator_spin"] > 0.05 and seen["bicycle_spin"] > 0.05 and not seen["bob_cultivator"] and not seen["bob_bicycle"] and seen["puff"]
			and seen["bounce"] and seen["shadow_truck"] and seen["shadow_passer"], "움직임 %s" % [seen])
	_check(calm["truck_spin"] == 0.0 and calm["cultivator_spin"] == 0.0 and calm["bicycle_spin"] == 0.0 and not calm["bob_cultivator"] and not calm["bob_bicycle"] and not calm["puff"]
			and calm["shadow_truck"] and calm["shadow_passer"], "움직임 줄이기 %s" % [calm])
	side.passer = {}


## 달리며 경운기 → 자전거를 화면 가운데에 두고 1초씩: 바큇살이 돈 각도, 오르내림·연기·통통·그림자 (그림자 = 바퀴 바닥 줄)
func _motion(reduce: bool) -> Dictionary:
	Prefs.set_value("ui/reduce_motion", reduce)
	var out := { "truck_spin": 0.0, "cultivator_spin": 0.0, "bicycle_spin": 0.0, "bob_cultivator": false, "bob_bicycle": false, "puff": false, "bounce": false,
			"shadow_truck": false, "shadow_passer": false }
	var a0: float = side.spin
	for kind in ["cultivator", "bicycle"]:
		side.passer = {}
		side.spawn_passer(kind)
		var s0: float = side.passer.get("spin", 0.0)
		for i in roundi(1.0 / DT):
			side.passer["x"] = 200.0   # 화면 가운데에 둠 (빠르기는 따로 봄)
			await _step("town", "drive")
			for f: Array in side.fx_shown:
				match f[0]:
					"bob": out["bob_" + f[1]] = true
					"puff": out["puff"] = true
					"bounce": out["bounce"] = true
					"shadow":
						if f[2] == side.road["wheel_y_own"]:
							out["shadow_truck"] = true
						elif f[2] == side.pass_wheel_y():
							out["shadow_passer"] = true
		out[kind + "_spin"] = absf(side.passer.get("spin", 0.0) - s0)
	out["truck_spin"] = absf(side.spin - a0)
	Prefs.set_value("ui/reduce_motion", false)
	return out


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
