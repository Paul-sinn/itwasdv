## v11 U80 스펙 판 상하차 속도 줄 완료 기준 (docs/PROTOTYPE_V11.md "U80"). 진짜 게임 화면(main.tscn)에 진짜 마우스.
## ① 이름 "상하차 속도", 값은 숫자 하나 "+N%" (= Trip.unload_cut), 막대 없음, 이름·값·작은 글에 "80%" 없음.
##    같은 뜻 다른 화면 글 (튜닝숍 합계 줄·0초 글·첫 안내·확률 보기 설명)도 "상하차 줄임" → "상하차 속도"
## ② 80% 넘음 (사이드 스텝 상하차 줄 셋): 값이 넘은 그대로 "+N%" (80%에서 안 자름), 0초 금색 + "싣기·정차 0초!"
## ③ 마우스를 그 줄에 올리면 말풍선 "80% 이상부터 상하차 0초" (창 안), 다른 줄·판 밖이면 없음, 판을 닫으면 없음
## ④ 사이드 스텝(상하차 튜닝)이 열리기 전 (대리점 전): 값만 — 작은 글·말풍선 없음, 판 글에 "80%" 없음
## ⑤ en: 이름 "Unload speed", 말풍선·판 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_spec_unload.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_spec_unload.json"
const TEST_SETTINGS := "user://test_spec_unload_settings.cfg"
const BIG := Vector2i(960, 540)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣]")
var _key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	_prep()
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _open()
	_names()
	_report("① 이름 '상하차 속도', 값 '+N%' 하나, 막대·'80%' 없음, 다른 화면 같은 뜻 글도 '상하차 속도'")
	await _over()
	_report("② 80% 넘음: 값이 넘은 그대로 (안 자름), 0초 금색 + '싣기·정차 0초!'")
	await _tip()
	_report("③ 줄에 마우스 → 말풍선 '80% 이상부터 상하차 0초' (창 안), 다른 줄·판 밖·닫으면 없음")
	await _locked()
	_report("④ 사이드 스텝이 열리기 전: 값만 (작은 글·말풍선 없음, '80%' 없음)")
	await _en()
	_report("⑤ en: 'Unload speed', 말풍선·판 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 준비 (메모리에서만): 대리점 (사이드 스텝 열림), 내 트럭 +12에 능력치 상하차 10 + 사이드 스텝 상하차 줄·방향제 (check_spec와 같음)
func _prep() -> void:
	var s = m.state
	s.rank_best = 1
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }
	s.company_stage = GameState.AGENCY
	s.money = 0
	var t = s.truck(0)
	t.star = 12
	s.abilities["unload"] = 10
	_lines(t, "side_step", [["unload_speed", 2], ["junk_scent", 2]])


func _lines(t, part: String, lines: Array) -> void:
	var p: Dictionary = t.part(part)
	p["grade"] = 4
	p["lines"] = lines.map(func(x): return { "option": x[0], "grade": x[1] })


func _names() -> void:
	var b = m.balance
	var cut := Trip.unload_cut(b, m.state, 0)
	var u := _row("SPEC_UNLOAD")
	var at := Fmt.percent(b.unload_zero_at)
	var row_texts: Array = [] if u.is_empty() else [u["name"].text, u["value"].text, u["note"].text if u["note"] != null else ""]
	var others := { "UNLOAD_SUM": tr("UNLOAD_SUM") % ["1%", at, at], "UNLOAD_ZERO": tr("UNLOAD_ZERO") % "85%", "SETTING_UNLOAD_GUIDE": tr("SETTING_UNLOAD_GUIDE") % at,
			"SETTING_ODDS_UNLOAD": tr("SETTING_ODDS_UNLOAD") }
	var bad_others := others.keys().filter(func(k): return not others[k].contains("상하차 속도") or others[k].contains("줄임"))
	print("    줄 %s, 합 %s, 다른 화면 %s" % [row_texts, cut, others.values()])
	_check(not u.is_empty() and u["name"].text == "상하차 속도" and u["value"].text == "+" + Fmt.percent(cut) and u["bar"] == null and cut > 0.0 and cut < b.unload_zero_at
			and not row_texts.any(func(x): return String(x).contains(at)) and bad_others.is_empty(), "줄 %s 다른 화면 %s" % [row_texts, bad_others])


func _over() -> void:
	var b = m.balance
	var t = m.state.truck(0)
	var keep: Array = t.part("side_step")["lines"].duplicate(true)
	_lines(t, "side_step", [["unload_speed", 4], ["unload_speed", 4], ["unload_speed", 4]])
	await _frames(2)
	var cut := Trip.unload_cut(b, m.state, 0)
	var u := _row("SPEC_UNLOAD")
	print("    넘음: 합 %s, 줄 %s / %s" % [cut, u["value"].text if not u.is_empty() else "", u["note"].text if not u.is_empty() and u["note"] != null else ""])
	_check(cut > b.unload_zero_at + 0.05 and not u.is_empty() and u["value"].text == "+" + Fmt.percent(cut) and u["value"].text != "+" + Fmt.percent(b.unload_zero_at)
			and u["value"].get_theme_color("font_color") == Feel.COLOR_UNLOAD_ZERO and u["note"] != null and u["note"].text == tr("SPEC_UNLOAD_ZERO") and u["bar"] == null,
			"합 %s 줄 %s" % [cut, u["value"].text if not u.is_empty() else u])
	t.part("side_step")["lines"] = keep
	await _frames(2)


func _tip() -> void:
	var sp = m.spec_panel
	var want := tr("SPEC_UNLOAD_TIP") % Fmt.percent(m.balance.unload_zero_at)
	var u := _row("SPEC_UNLOAD")
	var sp_row := _row("SPEC_SPEED")
	var seen := {}
	var at_row: Vector2 = u["name"].get_global_rect().get_center()
	_move(at_row)
	await _frames(2)
	seen["줄"] = [sp.tip_shown, sp.bubble.visible, sp.bubble.get_global_rect()]
	var inside: bool = Rect2(Vector2.ZERO, Vector2(root.size)).encloses(sp.bubble.get_global_rect())
	var near: bool = sp.bubble.get_global_rect().position.distance_to(at_row) < 60.0
	if u["note"] != null:   # 작은 글 위도 같은 줄
		_move(u["note"].get_global_rect().get_center())
		await _frames(2)
		seen["작은 글"] = [sp.tip_shown, sp.bubble.visible]
	_move(sp_row["name"].get_global_rect().get_center())
	await _frames(2)
	seen["다른 줄"] = [sp.tip_shown, sp.bubble.visible]
	_move(sp.get_global_rect().end + Vector2(40, 40))
	await _frames(2)
	seen["판 밖"] = [sp.tip_shown, sp.bubble.visible]
	_move(at_row)
	await _frames(2)
	m.spec_panel.visible = false   # 닫힘 (Esc·다시 누르기와 같은 끝 = visible false)
	await _frames(2)
	seen["닫음"] = [sp.tip_shown, sp.bubble.visible]
	print("    말풍선: %s (창 안 %s, 마우스 곁 %s)" % [seen, inside, near])
	_check(seen["줄"][0] == want and seen["줄"][1] and inside and near and seen.get("작은 글", [want, true])[0] == want
			and seen["다른 줄"] == ["", false] and seen["판 밖"] == ["", false] and seen["닫음"] == ["", false], "%s" % [seen])
	await _open()


func _locked() -> void:
	var b = m.balance
	var s = m.state
	s.company_stage = GameState.SOLO
	await _frames(2)
	var open: bool = Setting.unlocked(b, s, 0, "side_step")
	var u := _row("SPEC_UNLOAD")
	_move(u["name"].get_global_rect().get_center() if not u.is_empty() else Vector2.ZERO)
	await _frames(2)
	var tip: String = m.spec_panel.tip_shown
	var all: Array = _texts()
	print("    대리점 전: 사이드 스텝 열림 %s, 판 %s, 말풍선 '%s'" % [open, all, tip])
	_check(not open and not u.is_empty() and u["value"].text == "+" + Fmt.percent(Trip.unload_cut(b, s, 0)) and u["note"] == null and u["bar"] == null and tip == ""
			and not all.any(func(x): return String(x).contains(Fmt.percent(b.unload_zero_at))), "열림 %s 줄 %s 말풍선 '%s'" % [open, all, tip])
	s.company_stage = GameState.AGENCY
	_move(Vector2.ZERO)
	await _frames(2)


func _en() -> void:
	TranslationServer.set_locale("en")
	await _frames(3)
	var u := _row("SPEC_UNLOAD")
	_move(u["name"].get_global_rect().get_center() if not u.is_empty() else Vector2.ZERO)
	await _frames(2)
	var texts: Array = _texts() + [m.spec_panel.tip_shown, tr("UNLOAD_SUM") % ["1%", "80%", "80%"], tr("UNLOAD_ZERO") % "85%", tr("SETTING_UNLOAD_GUIDE") % "80%", tr("SETTING_ODDS_UNLOAD")]
	print("    en: %s" % [texts])
	_check(not u.is_empty() and u["name"].text == "Unload speed" and m.spec_panel.tip_shown != "" and texts.all(func(t): return not _hangul.search(t) and not _key.search(t)), "%s" % [texts])
	TranslationServer.set_locale("ko")
	_move(Vector2.ZERO)
	await _frames(2)


func _open() -> void:
	if not m.spec_panel.visible:
		Walk.click(self, m._truck_window_rect().get_center())
		await _frames(2)


## 줄 이름 → 줄 노드 { name, value, note, bar, line, tip }
func _row(name_key: String) -> Dictionary:
	for r: Dictionary in m.spec_panel.rows:
		if r["name"].text == tr(name_key):
			return r
	return {}


func _texts() -> Array:
	var out: Array = [m.spec_panel.title.text]
	for r: Dictionary in m.spec_panel.rows:
		out.append("%s %s" % [r["name"].text, r["value"].text])
		if r["note"] != null:
			out.append(r["note"].text)
	return out


func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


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
