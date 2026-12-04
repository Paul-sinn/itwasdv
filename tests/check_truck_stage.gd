## v11 U110 트럭 단계 겉모습 (A17c 채택, docs/PROTOTYPE_V11.md "U110", 그림 _reports/art_v11_a17c.md). 진짜 게임 화면(main.tscn), 진짜 프레임. 준비 (단계·바퀴 시계)만 손으로.
## ① 큰 운전 화면 달리는 내 트럭: +14 없음 / +15 은색 휠 / +18 휠 + flame_18 / +21 flame_21 / +24 flame_24 (그림 자리 = 트럭 왼쪽 위 + (−24, −14), 104×64),
##    장이 12fps로 넘어감, 불꽃은 트럭보다 먼저 (= 뒤에) 그림, 휠은 트럭 뒤에
## ② 서 있을 때 (물류센터 싣기) 불꽃 없음, 휠은 그대로
## ③ 움직임 줄이기면 불꽃 첫 장만, 트럭 이펙트를 끄면 불꽃·빛 없음 (휠은 그대로)
## ④ 밤 (night > 0, U108이 넣음)이면 +18부터 차체 아래 빛 (+21 = 파란빛 색 곱함), 낮이면 없음
## ⑤ 지나가는 우리 보조 트럭도 그 트럭 단계대로 (뒤집어 오른쪽 끝 기준)
## ⑥ U46 차 밑 네온 빛·구간 색 배기 불꽃은 바꿔 끼워 없음 (김·잔상·불티·테두리는 그대로)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_truck_stage.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_truck_stage.json"
const TEST_SETTINGS := "user://test_truck_stage_settings.cfg"
const BIG := Vector2i(1440, 810)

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
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = BIG
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	Prefs.set_value("ui/guide", false)
	Prefs.set_value("ui/truck_fx", true)
	Prefs.set_value("ui/reduce_motion", false)
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG)
	m.screen.enter_full()
	await _frames(3)
	Engine.time_scale = 0.0   # 바퀴 시계는 손으로
	await _stages()
	_report("① 달리는 내 트럭 +14 없음 / +15 휠 / +18·+21·+24 그 불꽃 (트럭 왼쪽 위 + (−24, −14), 12fps, 불꽃은 트럭 뒤·휠은 트럭 위)")
	await _standing()
	_report("② 서 있을 때 (싣기) 불꽃 없음, 휠 그대로")
	await _calm_off()
	_report("③ 움직임 줄이기면 불꽃 첫 장만, 트럭 이펙트 끄면 불꽃·빛 없음 (휠 그대로)")
	await _night()
	_report("④ 밤이면 +18부터 차체 아래 빛 (+21 파란빛), 낮이면 없음")
	await _helper()
	_report("⑤ 지나가는 보조 트럭도 그 트럭 단계대로 (뒤집음)")
	await _u46()
	_report("⑥ U46 차 밑 네온 빛·구간 색 배기 불꽃 없음 (바꿔 끼움)")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 바퀴 시계를 want 하는 일 (load / drive) 한가운데로
func _phase(want: String) -> void:
	var t = m.state.truck(0)
	var c := 0.0
	var lap: float = Trip.lap_seconds(m.balance, m.state, 0)
	while c < lap and Trip.phase(m.balance, m.state, 0) != want:
		c += 0.05
		t.lap_clock = c
	if want == "drive":
		t.lap_clock = c + 1.0
	m.town.side.plan = []
	await _frames(4)
	while want == "drive" and not m.town.side.acts.has("exhaust") and c < lap:   # 바퀴 시계가 운전이어도 옆 화면 트럭이 집 앞에 서 있으면 (배달) 불꽃 끔 → 달리는 순간으로
		c += 0.25
		t.lap_clock = c + 1.0
		await _frames(2)


func _mine() -> Array:
	return m.town.side.truck_fx_shown.filter(func(x): return x[0] == "me")


func _stages() -> void:
	var t = m.state.truck(0)
	var side = m.town.side
	var want := { 14: [], 15: ["wheel:parts_15"], 18: ["flame:flame_18", "wheel:parts_15"], 21: ["flame:flame_21", "wheel:parts_15"], 24: ["flame:flame_24", "wheel:parts_15"] }
	var order: Array = []
	for star: int in want:
		t.star = star
		await _phase("drive")
		var got: Array = _mine().map(func(x): return "%s:%s" % [x[1], x[2]])
		if star == 21:
			order = side.truck_fx_shown.map(func(x): return x[1])
		var r: Rect2 = side.truck_drawn
		var at := r.position + Feel.TRUCK_FX_OFFSET
		var placed: bool = _mine().all(func(x): return Rect2(x[4]).position.is_equal_approx(at) and Rect2(x[4]).size == Vector2(104, 64))
		print("    +%d 달림: %s (자리 %s, 트럭 %s)" % [star, got, placed, r])
		_check(got == want[star] and placed, "+%d: %s (기대 %s), 자리 %s" % [star, got, want[star], placed])
	# 장이 넘어감 (12fps): 진짜 시간으로 달리는 동안 불꽃 장 번호가 여럿 (집 앞에 서면 그동안은 없음. 3초 안에 4장)
	t.star = 21
	Engine.time_scale = 1.0
	var frames := {}
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() < t0 + 3000 and frames.size() < 4:
		await process_frame
		for x: Array in _mine():
			if x[1] == "flame":
				frames[x[3]] = true
	Engine.time_scale = 0.0
	print("    +21 불꽃 장 %s (%d ms)" % [frames.keys(), Time.get_ticks_msec() - t0])
	_check(frames.size() >= 4, "불꽃 장이 안 넘어감 %s" % [frames.keys()])
	# 그리는 차례: 불꽃 (트럭 그리기 전) → 휠 (트럭 그린 뒤)
	_check(order.find("flame") >= 0 and order.find("flame") < order.find("wheel"), "그리는 차례 %s" % [order])


func _standing() -> void:
	var t = m.state.truck(0)
	t.star = 24
	t.lap_clock = 0.0
	await _phase("load")
	var got: Array = _mine().map(func(x): return x[1])
	print("    +24 싣는 중: %s (하는 일 %s)" % [got, Trip.phase(m.balance, m.state, 0)])
	_check(got == ["wheel"], "서 있을 때 %s (기대 휠만)" % [got])


func _calm_off() -> void:
	var t = m.state.truck(0)
	t.star = 24
	await _phase("drive")
	Prefs.set_value("ui/reduce_motion", true)
	Engine.time_scale = 1.0
	var frames := {}
	var end := Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < end:
		await process_frame
		for x: Array in _mine():
			if x[1] == "flame":
				frames[x[3]] = true
	Engine.time_scale = 0.0
	Prefs.set_value("ui/reduce_motion", false)
	Prefs.set_value("ui/truck_fx", false)
	m.hour_override = 0.0   # v11 U108 밤 (main이 매 프레임 시각으로 night를 정함)
	await _frames(3)
	var off: Array = _mine().map(func(x): return x[1])
	Prefs.set_value("ui/truck_fx", true)
	m.hour_override = 12.0
	print("    움직임 줄이기 불꽃 장 %s / 이펙트 끔 (밤) %s" % [frames.keys(), off])
	_check(frames.keys() == [0], "움직임 줄이기 불꽃 장 %s (기대 [0])" % [frames.keys()])
	_check(off == ["wheel"], "트럭 이펙트 끔: %s (기대 휠만)" % [off])


func _night() -> void:
	var t = m.state.truck(0)
	var side = m.town.side
	var rows := []
	for star: int in [15, 18, 21, 24]:
		t.star = star
		m.hour_override = 0.0   # U108 밤
		await _frames(3)
		var glow: Array = _mine().filter(func(x): return x[1] == "glow")
		m.hour_override = 12.0
		await _frames(3)
		var day: Array = _mine().filter(func(x): return x[1] == "glow")
		rows.append([star, glow.size(), day.size()])
		_check(glow.size() == (1 if star >= 18 else 0) and day.is_empty(), "+%d 밤 빛 %d 낮 %d" % [star, glow.size(), day.size()])
	print("    [단계, 밤 빛, 낮 빛] %s" % [rows])


func _helper() -> void:
	var s = m.state
	var side = m.town.side
	s.company_stage = GameState.AGENCY   # 준비: 2호차 +21
	s.money = 10 ** 12
	_check(Company.buy_helper(m.balance, s), "2호차를 못 들임")
	s.truck(1).star = 21
	s.money = 0
	await _frames(3)
	side.passer = {}
	side.spawn_passer(Feel.SIDE_TRUCK, true)
	side.passer["x"] = 200.0
	await _frames(3)
	var r: Rect2 = side.passer_rect()
	var got: Array = side.truck_fx_shown.filter(func(x): return x[0] == "helper")
	var names: Array = got.map(func(x): return "%s:%s" % [x[1], x[2]])
	var right_at := Vector2(r.end.x - Feel.TRUCK_FX_OFFSET.x - 104.0, r.position.y + Feel.TRUCK_FX_OFFSET.y)
	print("    2호차 +21 지나감: %s (자리 %s, 트럭 %s)" % [names, got.map(func(x): return x[4]), r])
	_check(names == ["flame:flame_21", "wheel:parts_15"] and got.all(func(x): return Rect2(x[4]).position.is_equal_approx(right_at)), "보조 트럭 %s 자리 %s" % [names, got.map(func(x): return x[4])])
	side.passer = {}


func _u46() -> void:
	var t = m.state.truck(0)
	var side = m.town.side
	t.star = 24
	await _phase("drive")
	var aura: Array = side.fx_shown.filter(func(f): return f[0] == "aura")
	var layers: Array = aura[0][2] if not aura.is_empty() else []
	print("    +24 U46 겹 %s" % [layers])
	_check(not aura.is_empty() and not layers.has("glow") and not layers.has("flame") and layers.has("outline"), "U46 겹 %s" % [layers])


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
