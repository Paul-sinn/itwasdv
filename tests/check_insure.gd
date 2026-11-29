## v11 U70 보험 세이프 연출 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 16 / U70"). 진짜 게임 화면(main.tscn) 정비소 [강화]에 진짜 클릭.
## ① 보험이 막음 (오늘 보험사 가입, 보험 없으면 퍼질 굴림): 계기판 결과 "insured" — 바늘이 끝을 넘어갔다 (터질 뻔) 제자리로 돌아옴,
##    빨간 번쩍 (danger) 뒤 파란 방패 (shield), 유리 글 "보험이 막았다!" (보험 색) + "그대로 +N", 단계·스페어 그대로, 가게 글 RESULT_INSURED
## ② 고급 스페어로 +17에 멈춤: 계기판 결과 "premium" — 유리 글 "고급 스페어가 받쳤다 +17" (금색), 보통 퍼짐은 "destroy" "엔진 퍼짐… +15" (빨강)
## ③ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_insure.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Master = preload("res://scripts/core/master.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_insure.json"
const TEST_SETTINGS := "user://test_insure_settings.cfg"
const STAR := 20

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
	root.size = Vector2i(1440, 810)   # 960×540은 고급 스페어 줄이 생기면 [강화]가 판 아래 끝에 걸려 클릭이 안 닿음 (보고)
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
	m.suspense_scale = 0.5
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	await _insured()
	_report("① 보험이 막음: 계기판 'insured' (바늘이 끝을 넘었다 제자리, 빨간 번쩍 → 파란 방패), '보험이 막았다!' + '그대로 +N', 단계·스페어 그대로")
	await _premium()
	_report("② 고급 스페어 +17: 'premium' 금색 '고급 스페어가 받쳤다 +17', 보통 퍼짐은 'destroy' 빨강 '엔진 퍼짐… +15'")
	await _en()
	_report("③ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 보험 없는 굴림 (Enhance._rolled)이 want가 나오는 씨앗 (보험이면 퍼짐 → 유지 + insured)
func _seed_raw(want: int) -> bool:
	var c: Dictionary = Enhance._rolled(m.balance, m.state, 0)
	var probe := RandomNumberGenerator.new()
	for k in 200000:
		probe.seed = k
		if Enhance.decide_chances(c, Enhance.random01(probe)) == want:
			m.rng.seed = k
			return true
	return false


func _prep(insured: bool, premium: int, spares: int) -> void:
	var s = m.state
	s.truck(0).star = STAR
	s.money = 1000000000000
	s.spares = spares
	s.premium_spares = premium
	s.use_premium = premium > 0
	if insured:   # 오늘 보험사가 옴 (check_v7bal _visit와 같음) → 가입 (그날)
		var t: int = m.now_local()
		s.master_unlocked = true
		s.visit_week = Master.week_index(t)
		s.visit_who = "insurer"
		s.visit_weekday = Master.weekday(t)
		s.visit_status = ""
		await _frames(3)
		s.insured_day = s.visitor_day
	else:   # 보험사 방문도 없앰 (복구 보험 이벤트면 보통 스페어도 +17에서 다시라서)
		s.visit_who = ""
		s.insurer_event = ""
		s.insured_day = -2
		await _frames(3)
	await _frames(2)


## [강화]를 누르고 계기판 결과를 끝까지 보며 [결과, 유리 글, 아래 글, 글 색, 그린 것들, 바늘 가장 큰 값, 바늘 끝 값]
func _press() -> Array:
	var g = m.gauge
	await _frames(4)   # 지난 결과 글로 바뀐 배치가 자리 잡은 뒤 (en 글이 길어 단추가 밀림)
	Walk.click(self, m.panel.engine._enhance_button.get_global_rect().get_center())
	var seen := {}
	var top := 0.0
	var last := 0.0
	var res := ["", "", "", Color.BLACK]
	var n := 0
	while (g.phase != "result" or res[0] == "") and n < 3000:
		await process_frame
		n += 1
		if g.phase == "result":
			res = [g.result, g.label.text, g.note_label.text, g.label.get_theme_color("font_color")]
	while g.phase == "result" and n < 6000:
		for f: Array in g.fx_shown:
			seen[f[0]] = true
		var v: float = g.needle()
		top = maxf(top, v)
		last = v
		await process_frame
		n += 1
	while m.enhancing and n < 8000:
		await process_frame
		n += 1
	await _frames(2)
	return res + [seen.keys(), top, last]


func _insured() -> void:
	await _prep(true, 0, 1)
	var ok_seed := _seed_raw(Enhance.Result.DESTROY) and Visitor.is_insured(m.state)
	var spares0: int = m.state.spares
	var r := await _press()
	print("    보험: 씨앗 %s, %s, 단계 %d, 스페어 %d → %d, 가게 글 '%s'" % [ok_seed, r, m.state.truck(0).star, spares0, m.state.spares, m.panel._result.text if "_result" in m.panel else ""])
	var shop_ok: bool = true
	if "_result" in m.panel:
		shop_ok = m.panel._result.text == tr("RESULT_INSURED") % STAR
	_check(ok_seed and r[0] == "insured" and r[1] == tr("GAUGE_INSURED") and r[2] == tr("DRIVE_HOOK_KEEP") % STAR and r[3] == Feel.COLOR_GAUGE_TEXT["insured"]
			and r[4].has("danger") and r[4].has("shield") and r[5] > 1.0 and absf(r[6] - Feel.GAUGE_HOLD_AT) < 0.02
			and m.state.truck(0).star == STAR and m.state.spares == spares0 and shop_ok,
			"보험 %s 단계 %d 스페어 %d→%d" % [r, m.state.truck(0).star, spares0, m.state.spares])


func _premium() -> void:
	await _prep(false, 1, 0)
	var ok1 := _seed_raw(Enhance.Result.DESTROY)
	var p := await _press()
	var drop_p: int = m.state.truck(0).star
	await _prep(false, 0, 1)
	var ok2 := _seed_raw(Enhance.Result.DESTROY)
	var d := await _press()
	var drop_d: int = m.state.truck(0).star
	print("    고급 %s (→ +%d)\n    보통 %s (→ +%d)" % [p, drop_p, d, drop_d])
	_check(ok1 and ok2 and p[0] == "premium" and p[1] == tr("GAUGE_PREMIUM") % drop_p and p[3] == Feel.COLOR_GAUGE_TEXT["premium"] and drop_p == m.balance.premium_drop_to
			and d[0] == "destroy" and d[1] == tr("GAUGE_DESTROY") % drop_d and d[3] == Feel.COLOR_GAUGE_TEXT["destroy"] and drop_p > drop_d,
			"고급 %s / 보통 %s" % [p, d])


func _en() -> void:
	TranslationServer.set_locale("en")
	await _prep(true, 0, 1)
	_seed_raw(Enhance.Result.DESTROY)
	var r := await _press()
	await _prep(false, 1, 0)
	_seed_raw(Enhance.Result.DESTROY)
	var p := await _press()
	TranslationServer.set_locale("ko")
	var texts: Array = [r[1], r[2], p[1], p[2]]
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	print("    en: %s" % [texts])
	_check(texts.all(func(t): return t != "" and not _hangul.search(t) and not key.search(t)), "en %s" % [texts])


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
