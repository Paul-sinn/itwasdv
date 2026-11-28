## v11 다듬기 5 U54 명장 화면 글 완료 기준 (docs/PROTOTYPE_V11.md "C30 명장 보너스 바꾸기"·"U54"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 값은 계산 쪽 그대로 (Economy.enhance_cost·base_enhance_cost, balance master_bonuses·master_bonus_ids)
## ① 보너스 글: 셋 = 강화 비용 20% 할인·성공 확률 ×1.2·한 단계 더 10% (json 순서), 퍼짐 감소 글·키 없음, "다른 날엔: 나머지 둘"
## ② 명장 "강화비 할인" 날 정비소 [강화] (+20): 명장 줄, 비용 줄 = 할인된 값 (Economy.enhance_cost = 기본 × 0.8), 옆에 작게 "원래 N원 · 명장 할인 −20%"
##    (같은 줄 오른쪽·판 안), [강화] 진짜 클릭 → 빠진 돈 = 보여 준 비용. 다른 보너스 날엔 원래 값 줄 없음·비용 = 기본
## ③ 명장 대화 (봉투 진짜 클릭): "오늘 효과: 강화 비용 20% 할인" 아래 작게 "다른 날엔: …", [방문] 칸 "이번 방문 보너스: …" 아래 "다른 날엔: …"
## ④ en: 위 글에 한글·키 없음, 비용 줄·원래 값이 판 안
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_master_bonus.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Master = preload("res://scripts/core/master.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_master_bonus.json"
const TEST_SETTINGS := "user://test_master_bonus_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const STAR := 20

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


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
	m.now_local_override = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 18, "hour": 12, "minute": 0, "second": 0 })
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	m.suspense_scale = 0.01
	await _frames(3)
	Engine.time_scale = 0.0
	await Walk.to_drive(self, m)
	await _frames(2)

	_texts()
	_report("① 보너스 셋 = 강화 비용 20% 할인·성공 확률 ×1.2·한 단계 더 10%, 퍼짐 감소 글·키 없음, '다른 날엔: 나머지 둘'")
	await _visit("cost_cut")
	await _garage()
	_report("② 강화비 할인 날 정비소 [강화]: 명장 줄, 비용 = 할인된 값, 옆에 작게 '원래 N원 · 명장 할인 −20%', [강화] → 빠진 돈 = 보여 준 비용, 다른 보너스 날엔 원래 값 줄 없음")
	await _dialogs()
	_report("③ 명장 대화 '오늘 효과: 강화 비용 20% 할인' 아래 '다른 날엔: …', [방문] 칸 '이번 방문 보너스' 아래 '다른 날엔: …'")
	await _en()
	_report("④ en 글에 한글·키 없음, 비용 줄·원래 값이 판 안")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 준비: 이번 주 손님 = 명장, 오늘 = 고른 요일, 보너스 = bonus (check_v7bal _visit·check_v6b와 같은 방법)
func _visit(bonus: String) -> void:
	var s = m.state
	var t: int = m.now_local()
	s.master_unlocked = true
	s.visit_week = Master.week_index(t)
	s.visit_who = "master"
	s.visit_weekday = Master.weekday(t)
	s.visit_status = ""
	await _frames(2)
	s.master_bonus = bonus
	await _frames(2)


# ---------------- ① ----------------

func _texts() -> void:
	var b = m.balance
	_check(b.master_bonus_ids == ["cost_cut", "success_mult", "double_step"], "보너스 id %s" % [b.master_bonus_ids])
	var texts := []
	for id: String in b.master_bonus_ids:
		texts.append(Fmt.master_bonus(b.master_bonuses, id))
	_check(texts == ["강화 비용 20% 할인", "강화 성공 확률 ×1.2", "강화 성공 때 10% 확률로 한 단계 더"], "보너스 글 %s" % [texts])
	var csv := FileAccess.get_file_as_string("res://locale/strings.csv")
	_check(not csv.contains("MASTER_BONUS_DESTROY_CUT") and not csv.contains("줄어듦") and not csv.contains("Blow-up chance -"), "번역 파일에 퍼짐 감소 글이 남음")
	var others := Fmt.master_others(b.master_bonuses, b.master_bonus_ids, "cost_cut")
	_check(others == "다른 날엔: 강화 성공 확률 ×1.2, 강화 성공 때 10% 확률로 한 단계 더", "다른 날엔 '%s'" % others)
	print("    보너스 %s / %s" % [texts, others])


# ---------------- ② ----------------

func _garage() -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	t.star = STAR
	s.spares = 5
	var base: int = Economy.base_enhance_cost(b, STAR)
	var cost: int = Economy.enhance_cost(b, STAR, s)
	s.money = cost * 3
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	var e = m.panel.engine
	var cr: Rect2 = e._cost.get_global_rect()
	var wr: Rect2 = e._cost_was.get_global_rect()
	var pr: Rect2 = m.panel.get_global_rect()
	_check(s.active_bonus == "cost_cut" and cost == roundi(base * (1.0 - b.master_bonuses["cost_cut"])) and cost < base,
			"오늘 보너스 '%s', 비용 %d (기본 %d)" % [s.active_bonus, cost, base])
	_check(e._master_line.is_visible_in_tree() and e._master_line.text == "명장 방문 중: 강화 비용 20% 할인", "명장 줄 '%s'" % e._master_line.text)
	_check(e._cost.is_visible_in_tree() and e._cost.text == "비용 %s원" % Fmt.money(cost), "비용 줄 '%s' (기대 할인된 %s)" % [e._cost.text, Fmt.money(cost)])
	_check(e._cost_was.is_visible_in_tree() and e._cost_was.text == "원래 %s원 · 명장 할인 −20%%" % Fmt.money(base)
			and wr.position.x >= cr.end.x and wr.position.y < cr.end.y and wr.end.y > cr.position.y and pr.encloses(wr)
			and e._cost_was.get_theme_font_size("font_size") < e._cost.get_theme_font_size("font_size"),
			"원래 값 '%s' %s (비용 줄 %s, 판 %s)" % [e._cost_was.text, wr, cr, pr])
	print("    '%s'  '%s'" % [e._cost.text, e._cost_was.text])
	# [강화] 진짜 클릭 → 빠진 돈 = 보여 준 비용 (+ 보험료, 명장 날엔 0)
	var money0: int = s.money
	var fee: int = Enhance.insure_fee(s, b, 0)
	var btn_off: bool = e._enhance_button.disabled
	m.panel._scroll.ensure_control_visible(e._enhance_button)   # 960×540에선 판이 길어 [강화]가 스크롤 아래 (사람도 굴려서 누름)
	await _frames(2)
	await _click_held(e._enhance_button.get_global_rect().get_center())
	var started: bool = m.enhancing or m.gauge.phase != "" or money0 != s.money
	await _until(func(): return not m.enhancing and m.gauge.phase == "", 5.0)
	await _frames(2)
	_check(started and money0 - s.money == cost + fee and fee == 0, "[강화] 눌림 %s (꺼짐 %s), 빠진 돈 %d (보여 준 비용 %d + 보험료 %d)" % [started, btn_off, money0 - s.money, cost, fee])
	# 다른 보너스 날: 원래 값 줄 없음, 비용 = 기본
	t.star = STAR
	s.master_bonus = "success_mult"
	await _frames(3)
	_check(s.active_bonus == "success_mult" and not e._cost_was.visible and e._cost.text == "비용 %s원" % Fmt.money(base),
			"성공 확률 날: 원래 값 %s 비용 '%s' (기대 %s)" % [e._cost_was.visible, e._cost.text, Fmt.money(base)])
	s.master_bonus = "cost_cut"
	await _frames(3)


# ---------------- ③ ----------------

func _dialogs() -> void:
	var b = m.balance
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(2)
	var letter = m.town.letter_button
	Walk.click(self, letter.get_global_rect().get_center())
	await _frames(3)
	var d = m.npc_dialog
	var want_others := Fmt.master_others(b.master_bonuses, b.master_bonus_ids, "cost_cut")
	var er: Rect2 = d._effect.get_global_rect()
	var orr: Rect2 = d._others.get_global_rect()
	_check(d.is_visible_in_tree() and d.who == "master" and d._effect.text == "오늘 효과: 강화 비용 20% 할인" and d._others.is_visible_in_tree()
			and d._others.text == want_others and orr.position.y >= er.end.y - 1.0 and d.get_global_rect().encloses(orr)
			and d._others.get_theme_font_size("font_size") < d._effect.get_theme_font_size("font_size"),
			"명장 대화: 창 %s '%s' / '%s' (기대 '%s') %s %s" % [d.is_visible_in_tree(), d._effect.text, d._others.text, want_others, er, orr])
	print("    명장 대화: '%s' / '%s'" % [d._effect.text, d._others.text])
	Walk.click(self, d.close_button.get_global_rect().get_center())
	await _frames(2)
	m._open_call()   # 전화 아이콘과 같은 길 → 전화번호부 ([방문] 칸)
	await _frames(3)
	var vt = m.phone.visit
	_check(vt._bonus.visible and vt._bonus.text == "이번 방문 보너스: 강화 비용 20% 할인" and vt._others.visible and vt._others.text == want_others
			and vt._others.get_index() == vt._bonus.get_index() + 1,
			"[방문] 칸: '%s' / '%s' 보임 %s" % [vt._bonus.text, vt._others.text, vt._others.visible])
	m.phone.visible = false
	await _frames(1)


# ---------------- ④ ----------------

func _en() -> void:
	var b = m.balance
	TranslationServer.set_locale("en")
	var texts := []
	for id: String in b.master_bonus_ids:
		texts.append(Fmt.master_bonus(b.master_bonuses, id))
	texts.append(Fmt.master_others(b.master_bonuses, b.master_bonus_ids, "cost_cut"))
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	var e = m.panel.engine
	texts.append_array([e._cost.text, e._cost_was.text, e._master_line.text])
	var pr: Rect2 = m.panel.get_global_rect()
	var bad := texts.filter(func(x): return _hangul.search(x) != null or x.contains("MASTER_") or x.contains("GARAGE_"))
	_check(bad.is_empty() and e._cost_was.is_visible_in_tree() and pr.encloses(e._cost_was.get_global_rect()) and pr.encloses(e._cost.get_global_rect()),
			"en 글 %s (안 맞는 것 %s), 원래 값 %s 판 %s" % [texts, bad, e._cost_was.get_global_rect(), pr])
	print("    en: %s" % [texts])
	TranslationServer.set_locale("ko")


# ---------------- 도구 ----------------

func _until(ok: Callable, sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while not ok.call() and Time.get_ticks_msec() < end:
		await process_frame


## 사람 클릭처럼: 마우스를 옮기고 누른 채 몇 프레임 뒤에 뗌 (한 프레임 누름·뗌은 못 잡는 버튼이 있음, record_drive HOLD_FRAMES)
func _click_held(pos: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	root.push_input(mm)
	await _frames(2)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		root.push_input(ev)
		await _frames(3)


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
	_now = []
