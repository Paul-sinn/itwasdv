## v11 U97 보험사 수리 스위치 완료 기준 (docs/PROTOTYPE_V11.md "C54·U97 바꿈"·덧, 약속은 _reports/core_v11_c54.md 맨 위). U70 보험 세이프 연출 기준도 이어서.
## 진짜 게임 화면(main.tscn) 정비소 [강화]에 진짜 클릭.
## ① 보험사 날만 [강화] 바로 아래 [터지면 보험사 수리] 스위치 (기본 꺼짐) + 줄 "수리비 $N (다시 올리려면 평균 $M)" (Enhance.repair_cost·Economy.climb_back_cost, 흐림),
##    진짜 클릭 → 켜짐 (Enhance.repair_on·저장 repair_day, 보험 색 줄) → 다시 클릭 → 꺼짐, +17 이하는 "이 단계는 안 퍼져요 (수리는 +18부터)", 다른 날은 스위치·줄 없음, 판 안·[강화]와 안 겹침
## ② 켰는데 돈이 모자람 (강화 비용 + 수리비 − 1) → 빨간 "돈이 모자라 수리 못 함 · 수리비 …", 그대로 누르면 평소 퍼짐 (+15, 스페어 1개 씀, 수리비 안 나감)
## ③ (C56) 켜고 돈이 되면 스페어 0개여도 [강화]가 눌리고 위 줄 "스페어 0/0" (빨강 아님). 켠 채 퍼짐: 창 없이 계기판 "insured" — 바늘이 끝을 넘었다 제자리, 빨간 번쩍 → 파란 방패, 유리 글 "보험이 막았다! −$N" (보험 색) + "그대로 +N",
##    단계·스페어 그대로, 빠진 돈 = 강화 비용 + 수리비 N (= 결과 repair), 가게 글 "보험사가 고쳤어요! 수리비 −$N (+N 그대로)"
## ④ 끈 채 퍼짐: 고급 스페어면 "premium" 금색 "고급 스페어가 받쳤다 +17", 보통이면 "destroy" 빨강 "엔진 퍼짐… +15" (U70 그대로)
## ⑤ 옛 보험 없음: 번역에 옛 가입·보험료·제휴 할인·복구 보험 키 없음, scripts/ui가 옛 함수 (insure_fee·insured_at·is_insured·insurer_event·join_insurance)·옛 숫자를 안 부름,
##    보험사 대화 창 = 스위치 안내 + 수리비 규칙 + [닫기]만 ([예]·[아니오]·"가입됨" 없음), 방문 알림 새 글
## ⑥ en 글 (스위치·줄·빨간 줄·안 퍼짐·계기판·가게 글·대화 창·알림)에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_insure.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Master = preload("res://scripts/core/master.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_insure.json"
const TEST_SETTINGS := "user://test_insure_settings.cfg"
const STAR := 20
const OLD_KEYS := ["GARAGE_INSURED_SAFE", "GARAGE_INSURE_LINE", "GARAGE_COST_PARTNER", "GARAGE_RECOVERY_NOTE", "RESULT_DESTROY_RECOVERY", "NPC_INSURED",
		"NPC_EVENT_PARTNER_DISCOUNT", "NPC_EVENT_RECOVERY", "NPC_EVENT_NAME_PARTNER_DISCOUNT", "NPC_EVENT_NAME_RECOVERY", "NPC_YES", "NPC_NO"]
const OLD_CALLS := ["insure_fee", "insured_at", "is_insured", "insurer_event", "join_insurance", "partner_discount", "recovery_star", "insure_fee_mult", "insured_day"]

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
	await _switch()
	_report("① 보험사 날만 [강화] 아래 스위치 (기본 꺼짐) + '수리비 $N (다시 올리려면 평균 $M)', 진짜 클릭 켬·끔·저장, +17 이하 '안 퍼져요', 다른 날 없음, 판 안")
	await _short()
	_report("② 켰는데 돈 모자람 → 빨간 '돈이 모자라 수리 못 함', 누르면 평소 퍼짐 (+15, 스페어 씀, 수리비 안 나감)")
	await _repaired()
	_report("③ 켠 채 퍼짐: 창 없이 계기판 'insured' (바늘 넘었다 제자리, 빨간 번쩍 → 방패), '보험이 막았다! −$N' + '그대로 +N', 빠진 돈 = 강화 비용 + 수리비")
	await _premium()
	_report("④ 끈 채 퍼짐: 고급 스페어 'premium' 금색 '+17', 보통 'destroy' 빨강 '+15'")
	_old()
	_report("⑤ 옛 보험 (가입·보험료·제휴 할인·복구 보험) 글·화면·부르는 곳 없음, 대화 창 = 스위치 안내 + 수리비 규칙 + [닫기], 방문 알림 새 글")
	await _en()
	_report("⑥ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 굴림이 want가 나오는 씨앗 (수리는 굴린 뒤라 굴리는 확률 그대로)
func _seed_raw(want: int) -> bool:
	var c: Dictionary = Enhance.chances_for(m.balance, m.state, 0)
	var probe := RandomNumberGenerator.new()
	for k in 200000:
		probe.seed = k
		if Enhance.decide_chances(c, Enhance.random01(probe)) == want:
			m.rng.seed = k
			return true
	return false


## 준비: 단계·돈·스페어, insurer면 오늘 보험사가 와 있음 (v9 주간 방문, 진짜 프레임 Visitor.tick), 아니면 방문 없음. 스위치는 늘 꺼진 채로 시작
func _prep(insurer: bool, premium: int, spares: int, star := STAR) -> void:
	var s = m.state
	s.truck(0).star = star
	s.money = 1000000000000
	s.spares = spares
	s.premium_spares = premium
	s.use_premium = premium > 0
	s.repair_day = -1
	var t: int = m.now_local()
	s.master_unlocked = true
	s.visit_week = Master.week_index(t)
	s.visit_who = "insurer" if insurer else ""
	s.visit_weekday = Master.weekday(t) if insurer else -1
	s.visit_status = ""
	await _frames(5)


## 스위치 진짜 클릭 (판이 길면 스크롤해서)
func _click_switch() -> void:
	m.panel._scroll.ensure_control_visible(m.panel.engine.repair_button)
	await _frames(2)
	Walk.click(self, m.panel.engine.repair_button.get_global_rect().get_center())
	await _frames(3)


func _switch() -> void:
	var e = m.panel.engine
	var b = m.balance
	await _prep(false, 0, 1)
	var none_ok: bool = not e.repair_button.is_visible_in_tree() and not e._repair_note.is_visible_in_tree()
	await _prep(true, 0, 1)
	var fix: int = Enhance.repair_cost(m.state, b, 0)
	var avg := roundi(Economy.climb_back_cost(b, STAR))
	var want := tr("GARAGE_REPAIR_COST") % [Fmt.money(fix), Fmt.money(avg)]
	var off_ok: bool = Visitor.today(m.state) == "insurer" and e.repair_button.is_visible_in_tree() and not e.repair_button.button_pressed and not Enhance.repair_on(m.state) \
			and e.repair_button.text == "터지면 보험사 수리" and e._repair_note.text == want and fix > 0 and fix == Economy.repair_cost(b, STAR) \
			and e._repair_note.get_theme_color("font_color") == Feel.COLOR_DIM
	var row: Rect2 = e._enhance_button.get_global_rect()   # v11 U111 [강화]는 혼자 한 줄 (아랫줄 [+17까지]·[고급 스페어]는 뜰 때만)
	var sw: Rect2 = e.repair_button.get_global_rect()
	var note: Rect2 = e._repair_note.get_global_rect()
	var place_ok: bool = sw.position.y >= row.end.y - 0.5 and note.position.y >= sw.end.y - 0.5 and m.panel.get_global_rect().encloses(sw) \
			and not sw.intersects(e._enhance_button.get_global_rect()) and e.repair_button.get_theme_icon("unchecked").get_height() >= Feel.REPAIR_SWITCH_HEIGHT
	await _click_switch()
	var saved = _saved()
	var on_ok: bool = Enhance.repair_on(m.state) and e.repair_button.button_pressed and saved != null and saved.repair_day == m.state.visitor_day \
			and e._repair_note.text == want and e._repair_note.get_theme_color("font_color") == Feel.COLOR_INSURED
	var on_text: String = e._repair_note.text
	await _click_switch()
	var off_again: bool = not Enhance.repair_on(m.state) and not e.repair_button.button_pressed and _saved().repair_day == -1
	m.state.truck(0).star = 17
	await _frames(3)
	var safe_ok: bool = e.repair_button.is_visible_in_tree() and Enhance.repair_cost(m.state, b, 0) == 0 and e._repair_note.text == "이 단계는 안 퍼져요 (수리는 +18부터)"
	print("    스위치 '%s' %s, 줄 '%s' / 켬 '%s' / +17 '%s', 수리비 %s = min(%s × %s, 평균 %s × %s)" % [e.repair_button.text, sw, want, on_text, e._repair_note.text,
			Fmt.money(fix), Fmt.money(b.cost[STAR]), b.repair_mult, Fmt.money(avg), b.repair_cap_share])
	_check(none_ok and off_ok and place_ok and on_ok and off_again and safe_ok,
			"다른 날 없음 %s, 꺼짐 %s, 자리 %s ([강화] %s 스위치 %s 줄 %s), 켬 %s, 다시 끔 %s, +17 %s" % [none_ok, off_ok, place_ok, row, sw, note, on_ok, off_again, safe_ok])


func _short() -> void:
	var e = m.panel.engine
	var b = m.balance
	await _prep(true, 0, 1)
	await _click_switch()
	var cost: int = Economy.enhance_cost(b, STAR, m.state)
	var fix: int = Enhance.repair_cost(m.state, b, 0)
	m.state.money = cost + fix - 1
	await _frames(3)
	var want := tr("GARAGE_REPAIR_SHORT") % [Fmt.money(fix), Fmt.money(roundi(Economy.climb_back_cost(b, STAR)))]
	var red_ok: bool = Enhance.repair_on(m.state) and not Enhance.repair_ready(m.state, b, 0) and e._repair_note.text == want \
			and e._repair_note.text.begins_with("돈이 모자라 수리 못 함") and e._repair_note.get_theme_color("font_color") == Feel.COLOR_DANGER
	m.state.money = cost + fix
	await _frames(3)
	var ready_ok: bool = Enhance.repair_ready(m.state, b, 0) and e._repair_note.get_theme_color("font_color") == Feel.COLOR_INSURED
	m.state.money = cost + fix - 1
	await _frames(2)
	var ok_seed := _seed_raw(Enhance.Result.DESTROY)
	var money0: int = m.state.money
	var r := await _press()
	print("    모자람 '%s' → %s, 단계 %d, 스페어 %d, 빠진 돈 %s" % [want, r.slice(0, 3), m.state.truck(0).star, m.state.spares, Fmt.money(money0 - m.state.money)])
	_check(red_ok and ready_ok and ok_seed and r[0] == "destroy" and m.state.truck(0).star == b.broken_drop_to and m.state.spares == 0 and money0 - m.state.money == cost,
			"빨간 줄 %s, 돈 되면 보험 색 %s, 퍼짐 %s → +%d 스페어 %d 빠진 돈 %d (강화 비용 %d)" % [red_ok, ready_ok, r[0], m.state.truck(0).star, m.state.spares, money0 - m.state.money, cost])


## [강화]를 누르고 계기판 결과를 끝까지 보며 [결과, 유리 글, 아래 글, 글 색, 그린 것들, 바늘 가장 큰 값, 바늘 끝 값]
func _press() -> Array:
	var g = m.gauge
	await _frames(4)   # 지난 결과 글로 바뀐 배치가 자리 잡은 뒤 (en 글이 길어 단추가 밀림)
	m.panel._scroll.ensure_control_visible(m.panel.engine._enhance_button)
	await _frames(2)
	Walk.click(self, m.panel.engine._enhance_button.get_global_rect().get_center())
	var seen := {}
	var top := 0.0
	var last := 0.0
	var res := ["", "", "", Color.BLACK]
	var n := 0
	var popup := false   # 결과 동안 창이 떴나 (U97: 터질 때 창 없음)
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
		popup = popup or m.ask.visible or m.npc_dialog.visible
		await process_frame
		n += 1
	while m.enhancing and n < 8000:
		await process_frame
		n += 1
	await _frames(2)
	return res + [seen.keys(), top, last, popup]


func _repaired() -> void:
	var b = m.balance
	await _prep(true, 0, 1)
	await _click_switch()
	var cost: int = Economy.enhance_cost(b, STAR, m.state)
	var fix: int = Enhance.repair_cost(m.state, b, 0)
	var e = m.panel.engine
	m.state.spares = 0   # v11 C56: 수리 준비됨이면 +18 이상도 스페어 없이 누름 → 위 줄 "스페어 0/0" (빨강 아님)
	await _frames(3)
	var nospare: bool = not e._enhance_button.disabled and e._spares.text == tr("GARAGE_SPARE_NEED") % [0, 0] and e._spares.get_theme_color("font_color") == Feel.COLOR_TEXT
	var nospare_text: String = e._spares.text
	m.state.spares = 1
	await _frames(2)
	var ok_seed := _seed_raw(Enhance.Result.DESTROY) and Enhance.repair_ready(m.state, b, 0)
	var spares0: int = m.state.spares
	var money0: int = m.state.money
	var r := await _press()
	var shop: String = m.panel._result.text
	print("    수리: 씨앗 %s, %s, 단계 %d, 스페어 %d → %d, 빠진 돈 %s (비용 %s + 수리비 %s), 가게 글 '%s'" % [ok_seed, r, m.state.truck(0).star, spares0, m.state.spares,
			Fmt.money(money0 - m.state.money), Fmt.money(cost), Fmt.money(fix), shop])
	_check(nospare, "스페어 0개·수리 준비됨: [강화] 꺼짐 %s, 위 줄 '%s'" % [e._enhance_button.disabled, nospare_text])
	_check(ok_seed and r[0] == "insured" and r[1] == "보험이 막았다! −%s" % Fmt.money(fix) and r[2] == tr("DRIVE_HOOK_KEEP") % STAR and r[3] == Feel.COLOR_GAUGE_TEXT["insured"]
			and r[4].has("danger") and r[4].has("shield") and r[5] > 1.0 and absf(r[6] - Feel.GAUGE_HOLD_AT) < 0.02 and not r[7]
			and m.state.truck(0).star == STAR and m.state.spares == spares0 and money0 - m.state.money == cost + fix
			and shop == "보험사가 고쳤어요! 수리비 −%s (+%d 그대로)" % [Fmt.money(fix), STAR],
			"수리 %s 단계 %d 스페어 %d→%d 빠진 돈 %d (비용 %d + 수리비 %d) 가게 '%s'" % [r, m.state.truck(0).star, spares0, m.state.spares, money0 - m.state.money, cost, fix, shop])


func _premium() -> void:
	await _prep(true, 1, 0)   # 보험사 날이어도 스위치를 끈 채면 평소 퍼짐
	var ok1 := _seed_raw(Enhance.Result.DESTROY)
	var p := await _press()
	var drop_p: int = m.state.truck(0).star
	await _prep(false, 0, 1)
	var ok2 := _seed_raw(Enhance.Result.DESTROY)
	var d := await _press()
	var drop_d: int = m.state.truck(0).star
	print("    고급 %s (→ +%d)\n    보통 %s (→ +%d)" % [p.slice(0, 4), drop_p, d.slice(0, 4), drop_d])
	_check(ok1 and ok2 and p[0] == "premium" and p[1] == tr("GAUGE_PREMIUM") % drop_p and p[3] == Feel.COLOR_GAUGE_TEXT["premium"] and drop_p == m.balance.premium_drop_to
			and d[0] == "destroy" and d[1] == tr("GAUGE_DESTROY") % drop_d and d[3] == Feel.COLOR_GAUGE_TEXT["destroy"] and drop_p > drop_d,
			"고급 %s / 보통 %s" % [p, d])


func _old() -> void:
	var bad := []
	for k: String in OLD_KEYS:
		if tr(k) != k:
			bad.append(k)
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			var text := FileAccess.get_file_as_string("res://scripts/ui/" + f)
			for w: String in OLD_CALLS:
				if text.contains(w):
					bad.append("%s: %s" % [f, w])
	var d = m.npc_dialog
	m.npc_dialog.open(m.balance, { "who": "insurer" })
	var b = m.balance
	var dialog_ok: bool = d._line.text == "엔진이 퍼져도 걱정 마세요. 오늘은 제가 고쳐 드려요." \
			and d._effect.text == "오늘은 정비소 [강화] 아래 '터지면 보험사 수리'를 켜면, 엔진이 퍼져도 수리비를 내고 단계 그대로예요" \
			and d._rule.text == tr("NPC_INSURER_RULE") % [Fmt.num(b.repair_mult), Fmt.percent(b.repair_cap_share)] and d.close_button.visible \
			and not ("yes_button" in d) and not ("_status" in d)
	var notice: String = m._visitor_notice({ "who": "insurer", "event": "" }, [])
	print("    대화 창 '%s' / '%s' / '%s', 알림 '%s'" % [d._line.text, d._effect.text, d._rule.text, notice])
	d.visible = false
	_check(bad.is_empty() and dialog_ok and notice == "보험사 직원이 왔어요 · 오늘은 엔진이 퍼져도 수리비를 내면 그대로 (정비소 수리 스위치)",
			"옛 것 %s, 대화 창 %s, 알림 '%s'" % [bad, dialog_ok, notice])


func _en() -> void:
	TranslationServer.set_locale("en")
	var e = m.panel.engine
	await _prep(true, 0, 1)
	var texts: Array = [e.repair_button.text, e._repair_note.text]
	await _click_switch()
	var cost: int = Economy.enhance_cost(m.balance, STAR, m.state)
	m.state.money = cost + Enhance.repair_cost(m.state, m.balance, 0) - 1
	await _frames(3)
	texts.append(e._repair_note.text)
	m.state.money = 1000000000000
	_seed_raw(Enhance.Result.DESTROY)
	var r := await _press()
	texts.append_array([r[1], r[2], m.panel._result.text])
	m.state.truck(0).star = 10
	await _frames(3)
	texts.append(e._repair_note.text)
	m.npc_dialog.open(m.balance, { "who": "insurer" })
	texts.append_array([m.npc_dialog._line.text, m.npc_dialog._effect.text, m.npc_dialog._rule.text, m._visitor_notice({ "who": "insurer", "event": "" }, [])])
	m.npc_dialog.visible = false
	TranslationServer.set_locale("ko")
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	print("    en: %s" % [texts])
	_check(texts.size() == 11 and texts.all(func(t): return t != "" and not _hangul.search(t) and not key.search(t)), "en %s" % [texts])


## 저장 파일의 상태 (없으면 null)
func _saved():
	var r := Save.read_file(TEST_SAVE, m.balance)
	return r["state"] if r["status"] == Save.Status.OK else null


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
