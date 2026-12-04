## 다듬기 26 버그 둘 (docs/PROTOTYPE_V11.md "다듬기 26"): 문워크 (달리다 화면이 뒤로 감) / 장거리 중 작은 창을 늘리면 트럭이 터널로 달려감.
## 진짜 게임 화면 (main.tscn, 새 판), 작은 창. main·옆 화면 _process를 1/60초씩 직접 돌림 (F2 = 그 프레임 게임 시간 CHEAT_TIME_SCALE배).
## ① 새 판 시골·장거리 × 폭 480 / 960 / 1920 / 3440 (사용자 모니터 폭, 화면 없는 확인의 모니터 한도보다 넓어 옆 화면 폭을 직접 넣음),
##    F2를 SWITCH초마다 켜고 끔: 어두워지는 중이 아닐 때 (터널 안 그림 포함) 그림 땅 (카메라)이 뒤로 가는 프레임 0, 트럭 화면 x가 한 프레임에 3칸 넘게 뒤로 가는 프레임 0,
##    바퀴 끝 도착 자리가 셔터 (주유기)를 지나친 거리 (짐 싣기 처음 옮겨 대기가 뒤로 가는 칸) ≤ OVERSHOOT칸
## ② 장거리 폭 480, 다음 터널 입구가 화면 안 (왼쪽 200칸 ~ 오른쪽 끝 60칸 앞)에 왔을 때 창을 1920으로: 카메라가 뒤로 안 감, 그 터널은 달려 들어가기 없음,
##    트럭은 평소 자리 (밀림 0)에서 땅대로 구멍에 들어가 어두워짐
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_moonwalk.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_moonwalk.json"
const TEST_SETTINGS := "user://test_moonwalk_settings.cfg"
const DT := 1.0 / 60.0
const SECONDS := 90.0     ## 한 경우 진짜 초 (F2 켠 동안은 게임 시간 60배)
const SWITCH := 10.0      ## F2를 이 진짜 초마다 켜고 끔
const OVERSHOOT := 20.0   ## 바퀴 끝 도착이 셔터를 지나쳐도 되는 칸 (옮겨 대기로 살짝 물러남)
const WIDTHS := [480, 960, 1920, 3440]

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	for w: int in WIDTHS:
		for long in [false, true]:
			await _launch(w)
			if long:
				m.cheat_long()
			var r := _watch(true, -1)
			print("    폭 %d %s: [뒤로 간 프레임, 트럭이 뒤로 튄 프레임, 짐 싣기 %d번 중 셔터 지나친 가장 큰 칸, 달려 들어가기, 어두워짐] %s" % [w, "장거리" if long else "새 판 시골", r[3], [r[0].size(), r[1].size(), r[2], r[4], r[5]]])
			for b in (r[0] + r[1]).slice(0, 4):
				print("      [초, 하는 일, 화면 변화, 트럭 x 변화, 땅] %s" % [b])
			_check(r[0].is_empty() and r[1].is_empty() and r[2] <= OVERSHOOT and r[3] > 0, "폭 %d %s" % [w, "장거리" if long else "시골"])
			_drop()
	_report("① 시골·장거리 × 폭 480·960·1920·3440, F2 %.0f초마다 켜고 끔: 화면·트럭이 뒤로 안 감, 셔터를 %.0f칸 넘게 지나쳐 뒤로 옮겨 대지 않음" % [SWITCH, OVERSHOOT])
	await _launch(480)
	m.cheat_long()
	var r := _watch(false, 1920, 240.0)
	print("    480 → 1920: [뒤로 간 프레임, 트럭이 뒤로 튄 프레임, 늘린 터널, 그 터널 달리기, 늘린 뒤 가장 큰 트럭 밀림, 그 터널로 어두워짐] %s" % [[r[0].size(), r[1].size(), r[6], r[7], r[8], r[9]]])
	for b in (r[0] + r[1]).slice(0, 4):
		print("      [초, 하는 일, 화면 변화, 트럭 x 변화, 땅] %s" % [b])
	_check(r[6] >= 0 and r[0].is_empty() and r[1].is_empty() and r[7] == 0 and r[8] <= 0.5 and r[9], "창 늘림 %s" % [r.slice(6)])
	_drop()
	_report("② 장거리 터널 입구가 화면 안일 때 창을 늘림: 화면이 뒤로 안 감, 트럭이 안 달려감 (밀림 0), 땅대로 구멍에 들어가 어두워짐")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch(w: int) -> void:
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	Engine.time_scale = 1.0
	root.size = Feel.SIDE_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	Prefs.set_value("ui/guide", false)
	m.screen.enter_small()
	await _frames(3)
	m.screen.set_small_width(w)
	await _frames(3)
	m.town.side.view_w = w   # 화면 없는 확인의 모니터 한도 (Feel.HEADLESS_USABLE)보다 넓게도
	Engine.time_scale = 0.0
	m.set_process(false)
	m.town.side.set_process(false)
	await _frames(2)


func _drop() -> void:
	root.remove_child(m)
	m.free()
	Engine.time_scale = 1.0


## secs (SECONDS) 동안 1/60초씩 (fast = F2를 SWITCH초마다). widen > 0 = 다음 터널 입구가 화면 안에 오면 창을 그 폭으로 (그 터널로 어두워지면 끝).
## → [뒤로 간 프레임들, 트럭이 뒤로 튄 프레임들, 셔터 지나친 가장 큰 칸, 짐 싣기 수, 달려 들어가기 수, 어두워짐 수, 늘린 터널 (−1 = 못 늘림), 그 터널 달리기 수,
##    늘린 뒤 그 터널 들어갈 때까지 가장 큰 트럭 밀림, 그 터널로 어두워짐]
func _watch(fast: bool, widen: int, secs := SECONDS) -> Array:
	var side = m.town.side
	var cam0 := -1.0
	var tx0 := 0.0
	var back := []
	var jump := []
	var over := 0.0
	var loads := 0
	var was := ""
	var k0 := -1
	var shift := 0.0
	var dimmed := false
	var dims0: int = side.dims_shown.size()
	for i in roundi(secs / DT):
		var k := Feel.CHEAT_TIME_SCALE if fast and int(i * DT / SWITCH) % 2 == 1 else 1.0
		Engine.time_scale = k if fast else 0.0
		m._process(DT * k)
		side._process(DT * k)
		var row: Array = side._layer("row")
		var v: float = row[1]
		var w: float = side._piece_w(row)
		var x: float = side.travel * v
		if widen > 0 and k0 < 0 and not side._in_tunnel:
			var tn: Array = side._tunnel_near(x, w)
			if not tn.is_empty() and tn[0] * w > x + 200.0 and tn[0] * w < x + side.view_w - 60.0:
				k0 = tn[0]
				m.screen.set_small_width(widen)
				dims0 = side.dims_shown.size()
		if k0 >= 0 and not dimmed:
			shift = maxf(shift, side.truck_shift())
			dimmed = side.dims_shown.size() > dims0
			if dimmed and widen > 0:
				break
		if side.phase == "load" and was != "load":
			loads += 1
			if side._gas_now.size() > 2:
				over = maxf(over, (side._gas_now[0] - side._gas_now[2]) * v)
		was = side.phase
		var cam: float = side.view_travel() * v
		var tx: float = side.truck_rect().position.x + side.truck_shift()
		var dark: bool = side.dim_alpha() > 0.0   # 터널 안 그림도 보임 (그 안에서 뒤로 흐르면 문워크)
		if cam0 >= 0.0 and not dark:
			var row_b := [snappedf(i * DT, 0.01), side.phase, snappedf(cam - cam0, 0.1), snappedf(tx - tx0, 0.1), roundi(x)]
			if cam < cam0 - 0.5:
				back.append(row_b)
			elif tx < tx0 - 3.0:
				jump.append(row_b)
		cam0 = cam
		tx0 = tx
	var runs: Array = side.runs_shown.filter(func(q): return q[0] == k0)
	return [back, jump, over, loads, side.runs_shown.size(), side.dims_shown.size(), k0, runs.size(), shift, dimmed]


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
