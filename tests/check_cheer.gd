## v11 U71 작은 축하 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 16 / U71"). 진짜 게임 화면(main.tscn) 정비소 [강화]에 진짜 클릭.
## ① 강화 연속 성공: 두 번째 성공부터 계기판 아래 글 "2연속 성공!" (금색), 유지가 나면 끊겨 다음 성공은 글 없음 (표시만, 저장 안 함)
## ② 누적 수익 큰 자리 돌파: 켠 첫 프레임은 재기만 (알림 없음), $999,999 → $1M을 넘으면 작은 알림 "누적 수익 $1M 돌파!" 한 번, 같은 자리 안은 없음,
##    여러 자리를 한 번에 넘으면 큰 것 하나
## ③ en 글에 한글·키 없음
## (시간당 수익 최고 기록은 계산 쪽에 저장 값이 없어 건너뜀 — 보고)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_cheer.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_cheer.json"
const TEST_SETTINGS := "user://test_cheer_settings.cfg"

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Vector2i(1440, 810)
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	ScreenMode.save_value(m.panel.INTRO_SECTION, m.panel.GARAGE_INTRO_KEY, true)
	Prefs.set_value("ui/guide", false)
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1440, 810))
	m.screen.enter_full()
	await _frames(3)
	Engine.time_scale = 0.0
	m.suspense_scale = 0.3
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	await _streak()
	_report("① 두 번째 성공부터 계기판 아래 '%d연속 성공!' (금색), 유지가 나면 끊김" % Feel.CHEER_STREAK_FROM)
	await _money()
	_report("② 누적 수익: 첫 프레임 알림 없음, $1M을 넘으면 '누적 수익 $1M 돌파!' 한 번, 같은 자리 안 없음, 여러 자리는 큰 것 하나")
	await _en()
	_report("③ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _seed(want: int) -> void:
	var c := Enhance.chances_for(m.balance, m.state, 0)
	var probe := RandomNumberGenerator.new()
	for k in 100000:
		probe.seed = k
		if Enhance.decide_chances(c, Enhance.random01(probe)) == want:
			m.rng.seed = k
			return


## [강화] 한 번 → [결과, 계기판 아래 글, 아래 글 색]
func _press(want: int) -> Array:
	m.state.truck(0).star = 5
	m.state.money = 1000000000000
	await _frames(4)
	_seed(want)
	Walk.click(self, m.panel.engine._enhance_button.get_global_rect().get_center())
	var g = m.gauge
	var out := ["", "", Color.BLACK]
	var n := 0
	while (g.phase != "result" or out[0] == "") and n < 3000:
		await process_frame
		n += 1
		if g.phase == "result":
			out = [g.result, g.note_label.text, g.note_label.get_theme_color("font_color")]
	while (g.phase != "" or m.enhancing) and n < 6000:
		await process_frame
		n += 1
	await _frames(2)
	return out


func _streak() -> void:
	var a := await _press(Enhance.Result.SUCCESS)
	var b := await _press(Enhance.Result.SUCCESS)
	var c := await _press(Enhance.Result.SUCCESS)
	var d := await _press(Enhance.Result.FAIL)
	var e := await _press(Enhance.Result.SUCCESS)
	print("    성공 %s / %s / %s, 유지 %s, 성공 %s" % [a, b, c, d, e])
	_check(a[0] == "success" and a[1] == "" and b[1] == tr("CHEER_STREAK") % 2 and b[2] == Feel.COLOR_STAR and c[1] == tr("CHEER_STREAK") % 3
			and d[0] == "fail" and e[0] == "success" and e[1] == "", "%s %s %s %s %s" % [a, b, c, d, e])


func _money() -> void:
	var s = m.state
	s.stats["money_earned"] = 999000000   # 기준 $999K (여기까지 넘은 자리 알림은 셈에서 뺌)
	await _frames(3)
	var n0: int = m.cheers_shown.size()
	s.stats["money_earned"] = 999999000   # $999,999 (같은 자리)
	await _frames(3)
	var same: int = m.cheers_shown.size() - n0
	s.stats["money_earned"] = 1000000000   # $1M
	await _frames(3)
	var one: Array = m.cheers_shown.slice(n0)
	s.stats["money_earned"] = 1500000000   # 같은 자리 ($1.5M)
	await _frames(3)
	var still: int = m.cheers_shown.size() - n0
	s.stats["money_earned"] = 250000000000   # $250M: 두 자리를 한 번에
	await _frames(3)
	var jump: Array = m.cheers_shown.slice(n0)
	var queued: bool = m.town._notice_queue.any(func(x): return (x.call() if x is Callable else str(x)) == tr("CHEER_MONEY") % "$1M")
	print("    같은 자리 %d, $1M %s, $1.5M 뒤 %d, $250M 뒤 %s, 알림 줄 %s" % [same, one, still, jump, queued])
	_check(same == 0 and one == [tr("CHEER_MONEY") % "$1M"] and still == 1 and jump.size() == 2 and jump[1] == tr("CHEER_MONEY") % "$100M",
			"같은 %d 하나 %s 그대로 %d 큰 것 %s" % [same, one, still, jump])
	# 켠 첫 프레임: 큰 누적 수익으로 켜도 알림 없음 (main 시작 때 _earned_seen = −1)
	m._earned_seen = -1
	var n1: int = m.cheers_shown.size()
	s.stats["money_earned"] = 9000000000000
	await _frames(3)
	_check(m.cheers_shown.size() == n1, "처음 잰 프레임에 알림 %s" % [m.cheers_shown.slice(n1)])


func _en() -> void:
	TranslationServer.set_locale("en")
	var texts := [tr("CHEER_STREAK") % 3, tr("CHEER_MONEY") % "$1M"]
	TranslationServer.set_locale("ko")
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	print("    en: %s" % [texts])
	_check(texts.all(func(t): return not _hangul.search(t) and not key.search(t)), "en %s" % [texts])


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
