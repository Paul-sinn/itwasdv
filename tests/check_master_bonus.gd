## v11 다듬기 7 U56 명장 화면 글 완료 기준 (docs/PROTOTYPE_V11.md "C32 명장 보너스 셋 다"·"U56", 앞선 U54). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 켜진 보너스는 계산 쪽 Visitor.master_bonuses_on (명장 날 셋 다, 아니면 []), 값은 Economy.enhance_cost·base_enhance_cost·Enhance.chances_for, 숫자는 balance
## ① 보너스 글 셋 = "강화 비용 20% 할인"·"성공 확률 ×1.2"·"10% 확률로 한 단계 더" (json 순서), Fmt.master_lines = 세 줄,
##    "다른 날엔"·퍼짐 감소 키 없음, 명장 아닌 날 master_bonuses_on = []
## ② 명장 방문 알림 = "오늘 명장이 와 있어요!" + 세 줄 = master_bonuses_on (알림 = 판), 960×540 캔버스 안
## ③ 명장 날 정비소 [강화] (+20, 960×540): "명장 방문 중: a · b · c" 셋 한 줄 (2줄 이하, 판·스크롤 보이는 칸 안), 비용 줄 = 할인된 값 + 옆에 작게 원래 값
##    (둘 다 처음 보이는 칸 안: 네 줄로 쓰면 스크롤 아래로 밀림, rec56 첫 녹화),
##    성공 확률 = 기본 × 1.2, [강화] 진짜 클릭 → 빠진 돈 = 보여 준 비용. 다음 날(명장 없음): 명장 줄·원래 값 없음, 비용 = 기본, 성공 확률 = 기본
## ④ 명장 대화 (봉투 진짜 클릭) "오늘 효과:" + 세 줄, [방문] 칸 "이번 방문 보너스:" + 세 줄 (둘 다 4줄, 창 안), "다른 날엔" 줄 없음
## ⑤ en: 위 글에 한글·키 없음, 정비소 명장 줄 2줄 이하·판 안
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
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_master_bonus.json"
const TEST_SETTINGS := "user://test_master_bonus_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const STAR := 20
const DAY := 86400
const LINES_KO := "· 강화 비용 20% 할인\n· 성공 확률 ×1.2\n· 10% 확률로 한 단계 더"
const INLINE_KO := "강화 비용 20% 할인 · 성공 확률 ×1.2 · 10% 확률로 한 단계 더"   ## 정비소 판은 한 줄로 (네 줄이면 960×540에서 비용 줄이 스크롤 아래, rec56)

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
	_report("① 보너스 글 셋 = 강화 비용 20% 할인·성공 확률 ×1.2·10% 확률로 한 단계 더, 세 줄, '다른 날엔'·퍼짐 감소 키 없음, 명장 아닌 날 []")
	await _visit()
	await _notice()
	_report("② 명장 방문 알림 = '오늘 명장이 와 있어요!' + 세 줄 = master_bonuses_on, 960×540 캔버스 안")
	await _garage()
	_report("③ 명장 날 정비소 [강화]: '명장 방문 중: 셋' 한 줄 (판 안), 비용 = 할인된 값 + 원래 값 (처음 보이는 칸 안), 성공 = 기본 × 1.2, [강화] → 빠진 돈 = 비용, 다음 날엔 셋 다 없음")
	await _dialogs()
	_report("④ 명장 대화 '오늘 효과:' + 세 줄, [방문] 칸 '이번 방문 보너스:' + 세 줄, '다른 날엔' 줄 없음")
	await _en()
	_report("⑤ en 글에 한글·키 없음, 정비소 명장 줄 2줄 이하·판 안")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 준비: 이번 주 손님 = 명장, 오늘 = 고른 요일 → 다음 tick에 방문 (check_v7bal _visit·check_v6b와 같은 방법). 보너스는 계산 쪽이 정함 (셋 다)
func _visit() -> void:
	var s = m.state
	var t: int = m.now_local()
	s.master_unlocked = true
	s.visit_week = Master.week_index(t)
	s.visit_who = "master"
	s.visit_weekday = Master.weekday(t)
	s.visit_status = ""
	await _frames(3)


# ---------------- ① ----------------

func _texts() -> void:
	var b = m.balance
	_check(b.master_bonus_ids == ["cost_cut", "success_mult", "double_step"], "보너스 id %s" % [b.master_bonus_ids])
	var texts := []
	for id: String in b.master_bonus_ids:
		texts.append(Fmt.master_bonus(b.master_bonuses, id))
	_check(texts == ["강화 비용 20% 할인", "성공 확률 ×1.2", "10% 확률로 한 단계 더"], "보너스 글 %s" % [texts])
	var lines := Fmt.master_lines(b.master_bonuses, b.master_bonus_ids)
	_check(lines == LINES_KO, "세 줄 '%s'" % lines)
	var csv := FileAccess.get_file_as_string("res://locale/strings.csv")
	_check(not csv.contains("MASTER_BONUS_DESTROY_CUT") and not csv.contains("MASTER_OTHER_DAYS") and not csv.contains("다른 날엔") and not csv.contains("Other days"),
			"번역 파일에 퍼짐 감소·다른 날엔 글이 남음")
	_check(Visitor.master_bonuses_on(m.state, b).is_empty() and Visitor.today(m.state) == "", "명장 오기 전 켜진 보너스 %s" % [Visitor.master_bonuses_on(m.state, b)])
	print("    보너스 %s" % [texts])


# ---------------- ② ----------------

func _notice() -> void:
	var b = m.balance
	var on: Array = Visitor.master_bonuses_on(m.state, b)
	var want := "오늘 명장이 와 있어요!\n" + LINES_KO
	var town = m.town
	_check(on == b.master_bonus_ids and Visitor.today(m.state) == "master", "명장 날 켜진 보너스 %s (오늘 %s)" % [on, Visitor.today(m.state)])
	_check(town.notices_shown.has(want) or town._notice_queue.has(want), "알림 '%s' 없음 (뜬 것 %s, 줄 %s)" % [want, town.notices_shown, town._notice_queue])
	await _until(func(): return town._notice.visible and town._notice.text == want, 10.0)
	await _frames(2)
	var nr: Rect2 = town._notice.get_global_rect()
	_check(town._notice.text == want and m.canvas_rect.encloses(nr), "알림 칸 '%s' %s (캔버스 %s)" % [town._notice.text, nr, m.canvas_rect])
	print("    알림: '%s' %s" % [town._notice.text.replace("\n", " / "), nr])


# ---------------- ③ ----------------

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
	var ml: Label = e._master_line
	var mr: Rect2 = ml.get_global_rect()
	var sr: Rect2 = m.panel._scroll.get_global_rect()
	var cr: Rect2 = e._cost.get_global_rect()
	var wr: Rect2 = e._cost_was.get_global_rect()
	var pr: Rect2 = m.panel.get_global_rect()
	_check(cost == roundi(base * (1.0 - b.master_bonuses["cost_cut"])) and cost < base, "비용 %d (기본 %d)" % [cost, base])
	_check(ml.visible and ml.text == "명장 방문 중: " + INLINE_KO and e.detail_lines().has(ml.text),   # v11 U82 명장 줄은 [?] 창
			"명장 줄 '%s' %d줄 %s (판 %s, 스크롤 칸 %s)" % [ml.text, ml.get_line_count(), mr, pr, sr])
	_check(sr.encloses(cr), "비용 줄 %s·원래 값 %s가 처음 보이는 칸 %s 밖 (명장 줄에 밀림)" % [cr, wr, sr])
	_check(e._cost.is_visible_in_tree() and e._cost.text == "비용 %s" % Fmt.money(cost), "비용 줄 '%s' (기대 할인된 %s)" % [e._cost.text, Fmt.money(cost)])
	_check(e._cost_was.visible and e._cost_was.text == "원래 %s · 명장 할인 −20%%" % Fmt.money(base) and e.detail_lines().has(e._cost_was.text),   # v11 U82 원래 값은 [?] 창
			"원래 값 '%s' %s (비용 줄 %s, 판 %s)" % [e._cost_was.text, wr, cr, pr])
	var c: Dictionary = Enhance.chances_for(b, s, 0)
	var want_s: float = minf(b.success[STAR] * b.master_bonuses["success_mult"], 1.0 - c["destroy"])
	_check(absf(c["success"] - want_s) < 1e-9 and c["success"] > b.success[STAR]
			and e._chances_all.text == tr("GARAGE_CHANCES") % [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])],
			"성공 확률 %s (기본 %s × %s) 줄 '%s'" % [c["success"], b.success[STAR], b.master_bonuses["success_mult"], e._chances.text])
	print("    '%s' / '%s'  '%s'  '%s'" % [ml.text.replace("\n", " / "), e._cost.text, e._cost_was.text, e._chances.text])
	# [강화] 진짜 클릭 → 빠진 돈 = 보여 준 비용 (+ 보험료, 명장 날엔 0)
	s.rank_best = 1   # v11 C44 라이벌 올림 뒤 +20 → +21이 순위를 넘어 "N위 달성!" 보너스가 들어와 빠진 돈이 그만큼 적어 보임 → 보상은 안 끼게 (check_align과 같이)
	var best0: int = s.rank_best
	var ranks0: int = m.town.ranks_shown.size()
	var money0: int = s.money
	var fee: int = Enhance.insure_fee(s, b, 0)
	var btn_off: bool = e._enhance_button.disabled
	m.panel._scroll.ensure_control_visible(e._enhance_button)   # 960×540에선 판이 길어 [강화]가 스크롤 아래 (사람도 굴려서 누름)
	await _frames(2)
	await _click_held(e._enhance_button.get_global_rect().get_center())
	var started: bool = m.enhancing or m.gauge.phase != "" or money0 != s.money
	await _until(func(): return not m.enhancing and m.gauge.phase == "", 5.0)
	await _frames(2)
	_check(started and money0 - s.money == cost + fee and fee == 0, "[강화] 눌림 %s (꺼짐 %s), 빠진 돈 %d (보여 준 비용 %d + 보험료 %d), 순위 최고 %d → %d, 순위 오름 글 %s" % [
			started, btn_off, money0 - s.money, cost, fee, best0, s.rank_best, m.town.ranks_shown.slice(ranks0)])
	# 다음 날 (같은 주, 명장 떠남): 명장 줄·원래 값 없음, 비용·성공 확률 = 기본
	t.star = STAR
	m.now_local_override += DAY
	await _frames(3)
	var c2: Dictionary = Enhance.chances_for(b, s, 0)
	_check(Visitor.master_bonuses_on(s, b).is_empty() and not ml.visible and not e._cost_was.visible and e._cost.text == "비용 %s" % Fmt.money(base)
			and c2["success"] == b.success[STAR] and e._chances_all.text == tr("GARAGE_CHANCES") % [Fmt.percent(c2["success"]), Fmt.percent(c2["fail"]), Fmt.percent(c2["destroy"])],
			"다음 날: 켜진 보너스 %s, 명장 줄 %s, 원래 값 %s, 비용 '%s' (기대 %s), 성공 '%s'" % [Visitor.master_bonuses_on(s, b), ml.visible, e._cost_was.visible, e._cost.text, Fmt.money(base), e._chances.text])
	m.now_local_override -= DAY
	await _frames(3)


# ---------------- ④ ----------------

func _dialogs() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(2)
	var letter = m.town.letter_button
	Walk.click(self, letter.get_global_rect().get_center())
	await _frames(3)
	var d = m.npc_dialog
	var er: Rect2 = d._effect.get_global_rect()
	_check(d.is_visible_in_tree() and d.who == "master" and d._effect.text == "오늘 효과:\n" + LINES_KO and d._effect.get_line_count() == 4
			and d.get_global_rect().encloses(er) and m.canvas_rect.encloses(d.get_global_rect()) and d.get("_others") == null,
			"명장 대화: 창 %s '%s' %d줄 %s (창 %s)" % [d.is_visible_in_tree(), d._effect.text, d._effect.get_line_count(), er, d.get_global_rect()])
	print("    명장 대화: '%s'" % d._effect.text.replace("\n", " / "))
	Walk.click(self, d.close_button.get_global_rect().get_center())
	await _frames(2)
	m._open_call()   # 전화 아이콘과 같은 길 → 전화번호부 ([방문] 칸)
	await _frames(3)
	var vt = m.phone.visit
	var br: Rect2 = vt._bonus.get_global_rect()
	_check(vt._bonus.is_visible_in_tree() and vt._bonus.text == "이번 방문 보너스:\n" + LINES_KO and vt._bonus.get_line_count() == 4 and not vt._rule.visible
			and m.phone.get_global_rect().encloses(br) and vt.get("_others") == null,
			"[방문] 칸: '%s' %d줄 %s (창 %s), 설명 줄 %s" % [vt._bonus.text, vt._bonus.get_line_count(), br, m.phone.get_global_rect(), vt._rule.visible])
	m.phone.visible = false
	await _frames(1)


# ---------------- ⑤ ----------------

func _en() -> void:
	var b = m.balance
	TranslationServer.set_locale("en")
	var on: Array = Visitor.master_bonuses_on(m.state, b)
	var texts := [Fmt.master_lines(b.master_bonuses, on), m._visitor_notice({ "who": "master" }, on)]
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	var e = m.panel.engine
	var ml: Label = e._master_line
	texts.append_array([e._cost.text, e._cost_was.text, ml.text, e._chances.text])
	var pr: Rect2 = m.panel.get_global_rect()
	var bad := texts.filter(func(x): return _hangul.search(x) != null or x.contains("MASTER_") or x.contains("GARAGE_") or x.contains("NOTICE_"))
	_check(bad.is_empty() and on.size() == 3 and e.detail_lines().has(ml.text) and e.detail_lines().has(e._cost_was.text) and pr.encloses(e._cost.get_global_rect()),   # v11 U82 [?] 창
			"en 글 %s (안 맞는 것 %s), 명장 줄 %d줄 %s, 원래 값 %s 판 %s" % [texts, bad, ml.get_line_count(), ml.get_global_rect(), e._cost_was.get_global_rect(), pr])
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
