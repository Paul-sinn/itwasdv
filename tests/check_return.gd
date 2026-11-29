## v11 U69 복귀 화면 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 16 / U69"). 진짜 게임 화면(main.tscn)을 시험 저장(3시간 전에 저장)으로 켬.
## ① 큰 화면을 처음 열면 복귀 팝업의 금액이 $0부터 차오름 (보이는 금액이 늘기만 하고 RETURN_COUNT_SECONDS쯤 끝 금액 = Trip.apply_offline 번 돈),
##    차오르는 동안 큰 글자 뒤 동전, 뜻 글(main_text)은 처음부터 끝 금액, 판 크기는 차오르는 동안 그대로
## ② 차오르는 중 팝업을 누르면 바로 끝 금액 ([확인]은 그대로 닫힘), 움직임 줄이기면 처음부터 끝 금액·동전 없음
## ③ 그동안 바뀐 것 (계산이 한 것만): 꺼 둔 동안 순위가 올랐으면 "순위 N위 → M위", 기사 레벨이 올랐으면 "기사 레벨 N → M", 안 바뀌면 그 줄 없음
## ④ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_return.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_return.json"
const TEST_SETTINGS := "user://test_return_settings.cfg"
const AWAY := 3 * 3600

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
	await _count()
	_report("① 금액이 $0부터 차오름 (늘기만, 약 %.1f초 뒤 끝 금액 = 번 돈), 동전, 뜻 글은 끝 금액, 판 크기 그대로" % Feel.RETURN_COUNT_SECONDS)
	await _skip()
	_report("② 차오르는 중 팝업 누르기 = 바로 끝 금액, [확인] 닫힘, 움직임 줄이기면 처음부터 끝 금액·동전 없음")
	await _changes()
	_report("③ 그동안 바뀐 것: 순위가 오르면 'N위 → M위', 레벨이 오르면 '레벨 N → M', 안 바뀌면 줄 없음")
	await _en()
	_report("④ en 글에 한글·키 없음")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 시험 저장 (prep으로 손본 새 게임)을 AWAY초 전에 저장한 것으로 쓰고 main을 켬 (작은 창 → 짧게 눌러 큰 화면 = 팝업이 뜸)
func _launch(prep := Callable()) -> void:
	if m != null:
		m.queue_free()
		await _frames(2)
	var s := GameState.new_game()
	s.money = 1000
	if prep.is_valid():
		prep.call(s)
	Save.write_file(TEST_SAVE, s, floori(Time.get_unix_time_from_system()) - AWAY)
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(960, 540))
	m.state.rush_enabled = false
	await _frames(3)


func _count() -> void:
	Prefs.set_value("ui/reduce_motion", false)
	await _launch()
	var p = m.popup
	var hidden_small: bool = not p.visible
	Walk.tap_small(self, m)
	var seen := []
	var sizes := {}
	var coins := 0
	var t0 := Time.get_ticks_msec()
	var final_at := -1.0
	var money: int = m.offline_report["money"]
	var final_text: String = tr("RETURN_MAIN") % [Fmt.away(m.offline_report["away_seconds"]), Fmt.money(money)]
	for i in 240:
		await process_frame
		if not p.visible:
			continue
		var txt: String = p._main_label.text
		if seen.is_empty() or seen[-1] != txt:
			seen.append(txt)
		sizes[p.size] = true
		coins = maxi(coins, p.coins_shown)
		if txt == final_text and final_at < 0.0:
			final_at = (Time.get_ticks_msec() - t0) / 1000.0
		if not p.counting and final_at >= 0.0 and i > 10:
			break
	var first: String = seen[0] if not seen.is_empty() else ""
	print("    작은 창 숨김 %s, 보인 글 %d가지 (처음 '%s' … 끝 '%s'), 끝까지 %.2f초, 동전 %d, 판 크기 %s, 뜻 '%s'" % [hidden_small, seen.size(), first, seen[-1] if seen.size() else "", final_at, coins, sizes.keys(), p.main_text()])
	_check(hidden_small and money > 0 and first != final_text and seen.size() >= 10
			and seen[-1] == final_text and final_at >= Feel.RETURN_COUNT_SECONDS * 0.7 and final_at <= Feel.RETURN_COUNT_SECONDS + 0.6 and coins > 0
			and sizes.size() == 1 and p.main_text() == final_text, "차오름 %s 끝 %.2f초 동전 %d 판 %s" % [seen.slice(0, 4), final_at, coins, sizes.keys()])


func _skip() -> void:
	await _launch()
	var p = m.popup
	Walk.tap_small(self, m)
	await _frames(4)
	var mid: bool = p.counting and p._main_label.text != p.main_text()
	Walk.click(self, p._main_label.get_global_rect().get_center())   # 팝업 글자를 누름
	await _frames(2)
	var done: bool = not p.counting and p._main_label.text == p.main_text() and p.visible
	Walk.click(self, p._ok.get_global_rect().get_center())
	await _frames(2)
	var closed: bool = not p.visible
	Prefs.set_value("ui/reduce_motion", true)
	await _launch()
	Walk.tap_small(self, m)
	await _frames(3)
	var calm := [m.popup.counting, m.popup._main_label.text == m.popup.main_text(), m.popup.coins_shown]
	Prefs.set_value("ui/reduce_motion", false)
	print("    가운데 %s → 누르면 끝 %s → [확인] 닫힘 %s, 움직임 줄이기 [차오름, 끝 금액, 동전] %s" % [mid, done, closed, calm])
	_check(mid and done and closed and calm == [false, true, 0], "가운데 %s 끝 %s 닫힘 %s 줄이기 %s" % [mid, done, closed, calm])


## 레벨: 노하우 능력치(최대 20)로 꺼 둔 동안 경험치 → 레벨 오름 (꺼 둔 동안만: _load_save가 바로 뒤에 잰 rank_after·level_after, 켠 뒤 할 일 보상 레벨업은 안 셈).
## 순위 줄은 순위가 올랐을 때만
func _changes() -> void:
	await _launch(func(s):
		s.ability_points = 20   # 저장을 읽을 때 찍은 합 ≤ 받은 포인트를 봄
		s.abilities["knowhow"] = 20
		s.driver_xp = 0
		s.truck(0).star = 15)
	var r: Dictionary = m.offline_report
	Walk.tap_small(self, m)
	await _frames(3)
	var note: String = m.popup.note_text()
	var rank_up: bool = r["rank_after"] < r["rank_before"]
	var level_up: bool = r["level_after"] > r["level_before"]
	var want_rank := tr("RETURN_RANK_UP") % [r["rank_before"], r["rank_after"]]
	var want_level := tr("RETURN_LEVEL_UP") % [r["level_before"], r["level_after"]]
	print("    노하우 20: 순위 %d → %d, 레벨 %d → %d (켠 뒤 %d), 경험치 %d, 글: %s" % [r["rank_before"], r["rank_after"], r["level_before"], r["level_after"], m.state.driver_level, r["xp"], note.replace(char(10), " / ")])
	_check(level_up and note.contains(want_level) and note.contains(want_rank) == rank_up, "레벨 %s 순위 %s 글 %s" % [level_up, rank_up, note])
	await _launch()
	var r2: Dictionary = m.offline_report
	var ch: String = m._offline_changes()
	var rank_line := tr("RETURN_RANK_UP") % [r2["rank_before"], r2["rank_after"]]
	print("    노하우 없음: 순위 %d → %d, 레벨 %d → %d (켠 뒤 %d), 바뀐 것 '%s'" % [r2["rank_before"], r2["rank_after"], r2["level_before"], r2["level_after"], m.state.driver_level, ch])
	_check(r2["level_after"] == r2["level_before"] and not ch.contains(tr("RETURN_LEVEL_UP").split(" ")[0]) and ch.contains(rank_line) == (r2["rank_after"] < r2["rank_before"]),
			"노하우 없음인데 바뀐 것 '%s'" % ch)
	m.offline_report["rank_before"] = 5   # 3시간으로는 순위가 잘 안 바뀌어서 순위 줄은 기록을 바꿔 봄
	m.offline_report["rank_after"] = 3
	var up: String = m._offline_changes()
	_check(up.contains(tr("RETURN_RANK_UP") % [5, 3]), "순위 5 → 3인데 '%s'" % up)
	print("    순위 5 → 3: '%s'" % up)


func _en() -> void:
	TranslationServer.set_locale("en")
	await _launch(func(s): s.ability_points = 20; s.abilities["knowhow"] = 20)
	Walk.tap_small(self, m)
	await _frames(3)
	m.popup.finish_count()
	var texts: Array = [m.popup.main_text(), m.popup.note_text()]
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	print("    en: %s" % [texts.map(func(t): return t.replace("\n", " / "))])
	_check(texts.all(func(t): return not _hangul.search(t) and not key.search(t)), "en %s" % [texts])
	TranslationServer.set_locale("ko")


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
