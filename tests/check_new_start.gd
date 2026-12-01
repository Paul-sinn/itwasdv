## v11 U109 새 판 시작이 오래 서 있는 것처럼 보이지 않게 (docs/PROTOTYPE_V11.md "C62·U109"). 진짜 게임 화면(main.tscn), 새 저장, 진짜 프레임.
## ① 물류센터에서 싣는 동안 트럭 위 "짐 싣는 중" 말풍선 + 막대가 켜고 첫 싣기부터 차오름 (흐르는 막대 아님, 값 = 바퀴 시계 ÷ 싣는 초), 큰 화면·작은 창 둘 다
## ② 싣는 초 (main._load_seconds) = Trip.phase가 "load"에서 바뀌는 바퀴 시계, 재는 동안 바퀴 시계는 그대로
## ③ 첫 배달 안내 "트럭이 첫 배달을 가요…"는 싣는 동안 안 뜨고 (말풍선을 안 가림) 달릴 때 트럭을 가리킴 (C62 뒤 새 판은 처음부터 달림. 먼저 봄)
## ④ 작은 창 트럭 앞 엔진 단계 글 ("+1" 등) 없음 (U107 ④를 앞당김, 사용자 2026-12-01 작은 창 화면). 큰 화면 왼쪽 위 "+N"은 그대로
## (C62가 오면 새 판 첫 바퀴는 싣기 0초라 ①은 둘째 바퀴부터: 그때는 싣기가 있는 바퀴로 맞춰 봄)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_new_start.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_new_start.json"
const TEST_SETTINGS := "user://test_new_start_settings.cfg"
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
	Prefs.read_file()
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG)
	Engine.time_scale = 0.0   # 바퀴 시계는 손으로
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var town = m.town
	# ③ 새 판 첫 화면 (큰 화면): 싣는 중이면 안내 없음 → 출발하면 트럭. C62 뒤엔 첫 바퀴가 바로 출발이라 처음부터 트럭
	Walk.tap_small(self, m)
	await _frames(4)
	var first: String = Trip.phase(b, s, 0)
	var guide_loading: bool = false
	if first == "load":
		guide_loading = m.guide.visible
		t.lap_clock = _first_not_load() + 0.5   # 출발
		await _frames(3)
	var tr_ := Rect2(town.to_view(town._truck_rect().position), town._truck_rect().size * town.zoom)
	var after: Array = [m.guide.visible, m.guide.step, m.guide.target, m.guide.label.text]
	print("    새 판 첫 바퀴 %s, 싣는 동안 안내 %s / 달릴 때 %s (트럭 %s)" % [first, guide_loading, after, tr_])
	_check(not guide_loading and after[0] and after[1] == "parcel" and Rect2(after[2]).is_equal_approx(tr_) and after[3] == tr("GUIDE_PARCEL"),
			"싣는 동안 안내 %s, 달릴 때 %s" % [guide_loading, after])
	_report("③ 첫 배달 안내는 싣는 동안 안 뜨고 달릴 때 트럭을 가리킴 (C62 뒤 새 판은 처음부터 달림)")
	m.screen.enter_small()
	await _frames(4)
	if Trip.phase(b, s, 0) != "load":   # C62 뒤: 새 판 첫 바퀴는 바로 출발 → 다음 바퀴 싣기로
		t.lap_clock = Trip.lap_seconds(b, s, 0)
		Trip.advance(s, b, 0, 0.001, m.rng)
		t.lap_clock = 0.0
		print("    새 판 첫 바퀴는 싣기 없이 출발 (C62) → 둘째 바퀴 싣기로 봄")
	var load_end := _first_not_load()
	var keep: float = t.lap_clock
	var got: float = m._load_seconds(0)
	_check(absf(got - load_end) <= 0.011 and t.lap_clock == keep and load_end > 0.0, "싣는 초 %.3f (훑어 잰 %.2f), 바퀴 시계 %s → %s" % [got, load_end, keep, t.lap_clock])
	_report("② 싣는 초 = Trip.phase가 load에서 바뀌는 바퀴 시계 (%.1f초), 재도 바퀴 시계 그대로" % load_end)
	var rows := []
	for mode: String in ["small", "big"]:
		if mode == "big":
			Walk.tap_small(self, m)
			await _frames(4)
		for f: float in [0.05, 0.5, 0.9]:
			t.lap_clock = load_end * f
			await _frames(2)
			rows.append([mode, f, town._bubble.visible, town._bubble.text, town.hold_bar.visible, town.hold_bar.indeterminate, snappedf(town.hold_bar.value, 0.001), m.guide.visible])
			_check(town._bubble.visible and town._bubble.text == tr("DRIVE_LOAD_BUBBLE") and town.hold_bar.visible and not town.hold_bar.indeterminate
					and absf(town.hold_bar.value - f) <= 0.01, "%s %.0f%%: 말풍선 %s '%s' 막대 %s 흐름 %s 값 %.3f" % [mode, f * 100.0, town._bubble.visible, town._bubble.text,
					town.hold_bar.visible, town.hold_bar.indeterminate, town.hold_bar.value])
	for r in rows:
		print("    %s" % [r])
	_report("① 싣는 동안 '짐 싣는 중' + 막대가 켜고 첫 싣기부터 차오름 (작은 창·큰 화면)")
	var plus := RegEx.create_from_string("^[+][0-9]+$")
	var labels := func() -> Array: return town.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree() and plus.search(l.text) != null).map(func(l): return l.text)
	t.star = 1
	await _frames(3)
	var big: Array = labels.call()
	m.screen.enter_small()
	await _frames(4)
	var small: Array = labels.call()
	print("    +1: 큰 화면 '+N' 글 %s / 작은 창 %s" % [big, small])
	_check(small.is_empty() and not ("star_tag" in town) and big == ["+1"], "작은 창 '+N' %s (기대 없음), 큰 화면 %s (기대 왼쪽 위 '+1' 하나)" % [small, big])
	_report("④ 작은 창 트럭 앞 엔진 단계 글 없음, 큰 화면 왼쪽 위 '+N'은 그대로")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 바퀴 시계를 0.01초씩 훑어 처음 "load"가 아닌 때 (바퀴 시계는 되돌림)
func _first_not_load() -> float:
	var t = m.state.truck(0)
	var keep: float = t.lap_clock
	var c := 0.0
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) != "load":
			break
		c += 0.01
	t.lap_clock = keep
	return c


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
