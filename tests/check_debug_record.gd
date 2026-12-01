## v11 U106 디버그 키 누른 수·1위 처음 찍은 때 기록 (docs/PROTOTYPE_V11.md "U106"). 진짜 게임 화면(main.tscn)에 진짜 키.
## ① F1 두 번·F4 한 번 (진짜 키) → 키마다 셈 (F1 2 · F4 1), 저장하면 저장 옆 기록 파일에 남고 다시 켜도 (새 main) 그대로
## ② 장 1위 처음 (알림 chapter_first) → 그때 켜 둔 초·F1 수·날짜, 같은 장이 또 와도 처음 것 그대로
## ③ 디버그 줄 "F1 2번 · 켜 둔 H시간 · 합쳐서 H+2시간" + "시골 1위 …시간 (F1 2번)"
## ④ F3 (처음부터) → 0부터 (기록 파일도 새로), 저장이 없는 새 판도 0부터
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_debug_record.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_debug_record.json"
const TEST_SETTINGS := "user://test_debug_record_settings.cfg"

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
	m = await _launch()
	var debug_file: String = m._debug_path()
	var empty0: bool = m.debug_log.is_empty() and not FileAccess.file_exists(debug_file)
	for k in [KEY_F1, KEY_F1, KEY_F4]:
		Walk.key(self, k)
		await _frames(2)
	m.state.stats["seconds_on"] = 7200.0   # 준비: 켜 둔 2시간
	m._save()
	var counted: bool = m.debug_count(KEY_F1) == 2 and m.debug_count(KEY_F4) == 1 and FileAccess.file_exists(debug_file)
	root.remove_child(m)
	m.queue_free()
	m = await _launch()   # 다시 켬 (같은 저장)
	var kept: bool = m.debug_count(KEY_F1) == 2 and m.debug_count(KEY_F4) == 1
	_check(empty0 and counted and kept, "새 판 빔 %s, 셈 %s (F1 %d F4 %d, 파일 %s), 다시 켜도 %s" % [empty0, counted, m.debug_count(KEY_F1), m.debug_count(KEY_F4), debug_file, kept])
	_report("① F1·F4 키마다 셈 → 저장 옆 기록 파일 → 다시 켜도 그대로")

	var on: float = float(m.state.stats.get("seconds_on", 0.0))
	m.state.add_event({ "type": "chapter_first", "chapter": 1 })
	await _frames(3)
	m.state.stats["seconds_on"] = on + 3600.0
	m.state.add_event({ "type": "chapter_first", "chapter": 1 })   # 같은 장이 또 와도 처음 것
	await _frames(3)
	var r1: Dictionary = m.debug_log.get("rank1", {}).get("1", {})
	var first_ok: bool = is_equal_approx(float(r1.get("seconds_on", -1.0)), on) and int(r1.get("f1", -1)) == 2 and String(r1.get("date", "")).length() >= 16
	print("    1위 기록 %s (켜 둔 초 %s)" % [r1, on])
	_check(first_ok, "1위 기록 %s (기대 켜 둔 %s · F1 2)" % [r1, on])
	_report("② 장 1위 처음 → 켜 둔 초·F1 수·날짜, 또 와도 처음 것")

	m._update_debug_label()
	var text: String = m._debug_label.text
	var on_h: float = float(m.state.stats["seconds_on"]) / 3600.0
	var want := "F1 2번 · 켜 둔 %.1f시간 · 합쳐서 %.1f시간" % [on_h, on_h + 2.0]
	var want_r1 := "시골 1위 %.1f시간 (F1 2번)" % (on / 3600.0 + 2.0)
	print("    디버그 줄: %s" % text.replace("\n", " / "))
	_check(text.contains(want) and text.contains(want_r1), "디버그 줄 '%s' (기대 '%s' · '%s')" % [text, want, want_r1])
	_report("③ 디버그 줄 'F1 N번 · 켜 둔 H시간 · 합쳐서 H+N시간' + 1위 때 시간")

	Walk.key(self, KEY_F3)
	await _frames(3)
	var reset_ok: bool = m.debug_count(KEY_F1) == 0 and not m.debug_log.has("rank1")
	root.remove_child(m)
	m.queue_free()
	Save.delete_file(TEST_SAVE)   # 저장이 없는 새 판
	m = await _launch()
	var fresh_ok: bool = m.debug_log.is_empty() and not FileAccess.file_exists(m._debug_path())
	_check(reset_ok and fresh_ok, "F3 뒤 0 %s, 새 판 0·파일 없음 %s" % [reset_ok, fresh_ok])
	_report("④ F3·새 판이면 0부터")

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m._debug_path()))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.state.rush_enabled = false
	Prefs.set_value("ui/guide", false)
	await _frames(3)
	main.screen.enter_full()
	await _frames(3)
	return main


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
