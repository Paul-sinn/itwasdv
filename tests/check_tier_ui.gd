## v11 U67 2번 엔진 구간 보너스 화면 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 15 / 다듬기 19 U67", 계산 C38·C39 Tier.*). 진짜 게임 화면(main.tscn) 정비소 [강화]에 진짜 클릭.
## ① 정비소 다음 구간 줄: +3 = "다음 구간 +5까지 2단계 · 적재 +1건" (흐린 색), +4 = 미리 보기 "다음 성공이면 구간 +5 · 적재 +1건" (금색),
##    다 닿음 (+25 이상) = "구간 덤을 다 받았어요 · 적재 +5건"
## ② +4 → +5 성공 = 구간 처음 닿음: 계기판 큰 불꽃 (first_tier) + 아래 글 "구간 달성: 적재 +1건", 동네 알림 "내 트럭 엔진 +5 구간 달성 · 적재 +1건"
## ③ 스펙 판 (U66) "엔진 구간" 줄: +7 = "+5 · 적재 +1건" + 작은 글 "다음 +10까지 3단계 · 적재 +1건", 구간 전 = "아직 없음"
## ④ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_tier_ui.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Tier = preload("res://scripts/core/tier.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_tier_ui.json"
const TEST_SETTINGS := "user://test_tier_ui_settings.cfg"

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
	m.state.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 다듬기 26: 돈을 1조로 두면 시골 1위 → "시골 1위!" 창이 정비소를 덮어 [강화]가 안 눌림 (check_wide와 같음: 이미 1위 한 장)
	ScreenMode.save_value(m.panel.INTRO_SECTION, m.panel.GARAGE_INTRO_KEY, true)
	Prefs.set_value("ui/guide", false)
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1440, 810))
	m.screen.enter_full()
	await _frames(3)
	Engine.time_scale = 0.0
	m.suspense_scale = 0.3
	if Tier.list(m.balance).is_empty():
		print("[보류] json에 engine.tiers가 없음 (C39 전)")
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	await _line()
	_report("① 정비소 다음 구간 줄 (+3 남은 단계·덤, +4 금색 미리 보기, +25 다 받음)")
	await _reach()
	_report("② +4 → +5 성공: 계기판 큰 불꽃 + '구간 달성: 적재 +1건', 동네 알림")
	await _spec()
	_report("③ 스펙 판 '엔진 구간' 줄 (받은 덤 합 + 다음 구간), 구간 전 '아직 없음'")
	await _en()
	_report("④ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _set_star(star: int) -> void:
	var t = m.state.truck(0)
	t.star = star
	t.top_star = star
	m.state.money = 1000000000000
	await _frames(3)


func _line() -> void:
	var lab: Label = m.panel.engine.tier_label
	var rows := []
	for star in [3, 4, 25]:
		await _set_star(star)
		rows.append([star, lab.text, lab.get_theme_color("font_color"), lab.is_visible_in_tree()])
	print("    %s" % [rows])
	var perk1 := tr("TIER_PERK_CARGO") % 1
	_check(rows[0][1] == tr("GARAGE_TIER_NEXT") % [5, 2, perk1] and rows[0][2] == Feel.COLOR_DIM and rows[0][3]
			and rows[1][1] == tr("GARAGE_TIER_PREVIEW") % [5, perk1] and rows[1][2] == Feel.COLOR_STAR
			and rows[2][1] == tr("GARAGE_TIER_ALL") % (tr("TIER_PERK_CARGO") % Tier.list(m.balance).size()), "%s" % [rows])


func _seed(want: int) -> void:
	var c := Enhance.chances_for(m.balance, m.state, 0)
	var probe := RandomNumberGenerator.new()
	for k in 100000:
		probe.seed = k
		if Enhance.decide_chances(c, Enhance.random01(probe)) == want:
			m.rng.seed = k
			return


func _reach() -> void:
	await _set_star(4)
	_seed(Enhance.Result.SUCCESS)
	var q0: int = m.town._notice_queue.size()
	var shown0: Array = m.town._notice_queue.duplicate()
	Walk.click(self, m.panel.engine._enhance_button.get_global_rect().get_center())
	var g = m.gauge
	var res := []
	var n := 0
	while res.is_empty() and n < 3000:
		await process_frame
		n += 1
		if g.phase == "result":
			res = [g.result, g.note_label.text, g.first_tier]
	while (g.phase != "" or m.enhancing) and n < 6000:
		await process_frame
		n += 1
	await _frames(3)
	var want_note := tr("TIER_REACHED") % (tr("TIER_PERK_CARGO") % 1)
	var want_notice := tr("NOTICE_TIER") % [tr("TRUCK_TAB_MINE"), 5, tr("TIER_PERK_CARGO") % 1]
	var notices: Array = m.town._notice_queue.duplicate() + ([m.town._notice.text] if "_notice" in m.town and m.town._notice != null else [])
	var seen: bool = notices.any(func(x): return String(x).contains(want_notice))
	print("    결과 %s, 단계 %d, 알림 %s" % [res, m.state.truck(0).star, notices])
	_check(res.size() == 3 and res[0] == "success" and String(res[1]).begins_with(want_note) and res[2] and m.state.truck(0).star == 5 and seen,
			"%s 알림 %s" % [res, notices])


func _spec() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	var out := []
	for star in [7, 2]:
		await _set_star(star)
		var spec: Dictionary = m._spec_data(0)
		var row: Array = spec["rows"].filter(func(r): return r["name"] == tr("SPEC_TIER"))
		out.append(row[0] if not row.is_empty() else {})
	print("    스펙 %s" % [out])
	var perk1 := tr("TIER_PERK_CARGO") % 1
	_check(out[0].get("value", "") == "+5 · " + perk1 and out[0].get("note", "") == tr("SPEC_TIER_NOTE") % [10, 3, perk1]
			and out[1].get("value", "") == tr("SPEC_TIER_NONE") and out[1].get("note", "") == tr("SPEC_TIER_NOTE") % [5, 3, perk1], "%s" % [out])


func _en() -> void:
	TranslationServer.set_locale("en")
	var perk := Fmt.tier_perks({ "cargo": 1, "income": 0.05, "enhance_cut": 0.1, "overboost": 0.02, "long_job": 1 })
	var texts := [tr("GARAGE_TIER_NEXT") % [5, 2, perk], tr("GARAGE_TIER_PREVIEW") % [5, perk], tr("GARAGE_TIER_ALL") % perk, tr("TIER_REACHED") % perk,
			tr("NOTICE_TIER") % [tr("TRUCK_TAB_MINE"), 5, perk], tr("SPEC_TIER"), tr("SPEC_TIER_NONE"), tr("SPEC_TIER_NOTE") % [10, 3, perk]]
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
