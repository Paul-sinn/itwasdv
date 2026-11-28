## v11 U20 장 구조 완료 기준 (docs/PROTOTYPE_V11.md "장 구조 > U20"). 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣는다.
## 1위가 되는 힘(능력치·단계·부품 최대)과 돈만 시험 상태로 준비하고, 1위 판정·알림·[도시 진출]은 계산 쪽(Company)이 진짜로 한다.
## ① v11 U61 시골도 순위 (C34): 새 게임에도 사무실 → [순위] "시골 순위" (내 줄 "나 (개인 기사)", 잠긴 줄 세계·전국·도시·주택가), 왼쪽 위 판 "N위",
##    물류센터 [창업] 꺼짐 + "시골 1위가 되면 창업할 수 있어요 (지금 N위)", 할 일 줄 "시골 1위부터". 힘을 채우면 계산 쪽 시골 1위 → 작은 축하 "시골 1위!" + 알림,
##    순위 맨 위 창업 안내, [창업]은 돈 (모자라면 "N 모자람") → 두 번 → 2장: 사무실 [순위] 제목 "주택가 순위", 라이벌 = Company.rival_names·rival_trucks·rival_sales,
##    잠긴 줄 = 도시·전국·세계, [도시 진출] 없음
## ② 주택가 1위: [보조 트럭 사기] 클릭 → 잠김 이유 = Company.helper_lock. 힘을 채우면 계산 쪽 알림 → 작은 축하 "주택가 1위!" + 알림, 순위 맨 위 "주택가 1위!"
## ③ [도시 진출] (Company.can_advance): 누르면 확인 칸 (세금 지금 → 다음 장, 새 라이벌 N곳, 보조 트럭 N대까지 = balance), [취소]면 그대로,
##    [진출하기] → 3장, 알림 "도시 진출!", 저장, 버튼 사라짐
## ④ 도시 순위: 제목 "도시 순위", 라이벌 = 지금 장 것, 잠긴 줄 = 전국·세계, 노선 = Trip.route_id "downtown" (옆 화면 구간도), (U25 노선 스위치는 지움)
##    [보조 트럭 사기] 클릭으로 4대까지 → 트럭 5대 (사무실 줄·운전 화면 트럭), 다 사면 잠김 이유
## ⑤ 도시 1위: 힘을 채우면 엔딩 창 "도시 1위!" (막대·날 = Company.ending, 사다리 도시·주택가·시골 1위 완료) + 알림,
##    물류센터 [기사] [엔딩 다시 보기] → 같은 창
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_chapter.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Ability = preload("res://scripts/core/ability.gd")
const Company = preload("res://scripts/core/company.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_chapter.json"
const TEST_SETTINGS := "user://test_chapter_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)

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
	m._cheat_reset()
	await _frames(2)

	await _found()
	_report("① 시골 순위 (사무실·왼쪽 위 판), [창업] 잠김 '시골 1위가 되면', 시골 1위 → 작은 축하·알림·창업 안내, [창업] 두 번 → 주택가 순위 (제목·라이벌 = Company 값·잠긴 줄 도시·전국·세계), [도시 진출] 없음")
	await _suburb_first()
	_report("② 보조 트럭 잠김 이유 = helper_lock, 주택가 1위 → 작은 축하·알림·순위 맨 위 '주택가 1위!'")
	await _advance()
	_report("③ [도시 진출] → 확인 칸 (세금·새 라이벌·보조 트럭 수 = balance), [취소]는 그대로, [진출하기] → 3장·알림·저장")
	await _downtown()
	_report("④ 도시 순위 (제목·라이벌·잠긴 줄), 노선 downtown·옆 화면, 보조 트럭 4대 → 트럭 5대, 잠김 이유")
	await _downtown_first()
	_report("⑤ 도시 1위 → 엔딩 창 (Company.ending 막대·날, 사다리) + 알림, [엔딩 다시 보기] → 같은 창")

	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	await _frames(3)
	return main


# ---------------- ① ----------------

func _found() -> void:
	var b = m.balance
	var s = m.state
	var o = m.panel.office
	await Walk.to_drive(self, m)
	var rk := Company.rank(b, s)
	_check(Company.chapter(s) == 1 and rk > 1 and m.town._rank_label.is_visible_in_tree() and m.town._rank_label.text == "%d위" % rk,
			"시골 왼쪽 위 순위 '%s' %s (Company.rank %d)" % [m.town._rank_label.text, m.town._rank_label.is_visible_in_tree(), rk])
	await Walk.open_tab(self, m, "office", "rank")   # U61 새 게임에도 사무실
	_rank_shows("시골 순위 (시간당 매출)", ["세계", "전국", "도시", "주택가"])
	_check(o._rank_next.text == ("1위까지 시간당 %s" if rk == 2 else "다음 순위까지 시간당 %s") % Fmt.money(ceili(Company.next_gap(b, s))), "시골 순위 위 줄 '%s'" % o._rank_next.text)
	s.money = Company.agency_price(b) + 1000   # 준비: 창업 돈 (1위 전이라 그래도 잠김)
	await Walk.open_tab(self, m, "depot", "upgrade")
	var d = m.panel.driver
	await _frames(2)
	var want_lock := "대리점 창업 %s · 시골 1위가 되면 창업할 수 있어요 (지금 %d위)" % [Fmt.money(Company.agency_price(b)), rk]
	_check(Company.found_lock(b, s) == "rank1" and d.found_button.disabled and d._agency.text == want_lock, "1위 전 [창업] 꺼짐 %s '%s'\n        (기대 '%s')" % [d.found_button.disabled, d._agency.text, want_lock])
	_check(m._quest_line().contains("시골 1위부터 (지금 %d위)" % rk) or Quest.current(b, s).get("kind", "") != "agency", "할 일 줄 '%s'" % m._quest_line())
	print("    1위 전: '%s' / 할 일 '%s'" % [d._agency.text, m._quest_line()])
	# 시골 1위 (계산 쪽 판정) → 작은 축하·알림
	await _win()
	var e = m.ending
	_check(e.visible and e._title.text == "시골 1위!" and not e.bars[0].is_visible_in_tree() and s.chapter_firsts.has(1), "시골 1위 작은 축하 %s '%s'" % [e.visible, e._title.text])
	_check(_noticed("시골 1위! 물류센터에서 대리점을 창업할 수 있어요"), "시골 1위 알림이 없음")
	_click(e.close_button.get_global_rect().get_center())
	await _frames(2)
	await Walk.open_tab(self, m, "office", "rank")
	_check(Company.rank(b, s) == 1 and o._rank_next.text == "시골 1위! 물류센터에서 대리점을 창업할 수 있어요", "시골 순위 맨 위 '%s' (%d위)" % [o._rank_next.text, Company.rank(b, s)])
	_weak()   # 준비: 힘을 처음으로 (주택가에서 바로 1위가 되지 않게)
	s.money = Company.agency_price(b) - 500   # 돈 모자람
	await Walk.open_tab(self, m, "depot", "upgrade")
	await _frames(2)
	_check(Company.found_lock(b, s) == "money" and d.found_button.disabled and d._agency.text.ends_with(" · %s 모자람" % Fmt.money(500)), "1위 뒤 돈 모자람 '%s'" % d._agency.text)
	s.money = Company.agency_price(b) + 1000
	await _frames(2)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(2)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(3)
	_check(Company.chapter(s) == 2 and Company.chapter_id(b, s) == "suburb", "창업 뒤 장 %d '%s'" % [Company.chapter(s), Company.chapter_id(b, s)])
	await Walk.open_tab(self, m, "office", "rank")
	_rank_shows("주택가 순위 (시간당 매출)", ["세계", "전국", "도시"])
	_check(not o.advance_button.is_visible_in_tree(), "1위 전인데 [도시 진출]이 보임")


## 사무실 [순위]: 제목, 잠긴 줄 (위에서), 라이벌 줄 = 지금 장 Company 값 (매출 큰 순서), 내 줄 = Company.rank
func _rank_shows(head: String, locked: Array) -> void:
	var b = m.balance
	var s = m.state
	var o = m.panel.office
	var names: Array = Company.rival_names(b, s)
	var sales: PackedFloat64Array = Company.rival_sales(b, s)
	var trucks: Array = Array(Company.rival_trucks(b, s))
	_check(o._heads[0].is_visible_in_tree() and o._heads[0].text == head, "제목 '%s' (기대 '%s')" % [o._heads[0].text, head])
	var shown_locked := []
	for l: Label in o.locked_rows:
		if l.is_visible_in_tree():
			shown_locked.append(l.text)
	_check(shown_locked == locked.map(func(n): return "%s 순위표 · 잠김" % n), "잠긴 줄 %s (기대 %s)" % [shown_locked, locked])
	var rows: Array = o.rank_rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text)
	var want := []
	var rank := Company.rank(b, s)
	var r := sales.size() - 1
	for row in sales.size() + 1:
		if row == rank - 1:
			want.append("%d. %s · 시간당 %s" % [row + 1, "나 (개인 기사)" if Company.chapter(s) == 1 else "우리 대리점", Fmt.money(int(Company.hourly_sales(b, s)))])
		else:
			var reward := Company.rank_reward(b, s, row + 1)   # v11 U62 넘으면 받는 보너스 (json 숫자 전이면 0 = 글 없음)
			want.append("%d. %s · 트럭 %d대 · 시간당 %s" % [row + 1, tr(names[r]), trucks[r], Fmt.money(int(sales[r]))] + (" · 넘으면 +%s" % Fmt.money(reward) if reward > 0 else ""))
			r -= 1
	_check(names.size() == sales.size() and not names.is_empty() and rows == want, "순위 줄 %s\n        (기대 %s)" % [rows, want])
	print("    %s: %s" % [head, rows])


# ---------------- ② ----------------

func _suburb_first() -> void:
	var b = m.balance
	var s = m.state
	var o = m.panel.office
	await _buy_all_helpers()
	_check(Company.helper_price(b, s) < 0 and o._buy_note.is_visible_in_tree() and o._buy_note.text == tr(Company.helper_lock(b, s)) and Company.helper_lock(b, s) != "",
			"2장 보조 트럭 다 산 뒤 안내 '%s' (helper_lock '%s', 트럭 %d대)" % [o._buy_note.text, Company.helper_lock(b, s), s.trucks.size()])
	print("    2장 보조 트럭 %d대, 안내 '%s'" % [s.trucks.size() - 1, o._buy_note.text])
	await _win()
	var e = m.ending
	_check(e.visible and e._title.text == "주택가 1위!" and not e.bars[0].is_visible_in_tree(), "작은 축하 %s '%s'" % [e.visible, e._title.text])
	_check(_noticed("주택가 1위! 사무실에서 [도시 진출]을 누를 수 있어요"), "주택가 1위 알림이 없음")
	_click(e.close_button.get_global_rect().get_center())
	await _frames(2)
	await Walk.open_tab(self, m, "office", "rank")
	_check(Company.rank(b, s) == 1 and o._rank_next.text == "주택가 1위! [도시 진출]로 도시에 갈 수 있어요", "순위 맨 위 '%s' (%d위)" % [o._rank_next.text, Company.rank(b, s)])


## 사무실 [트럭·직원]에서 [보조 트럭 사기]를 살 수 있는 만큼 클릭 (준비: 돈)
func _buy_all_helpers() -> void:
	var b = m.balance
	var s = m.state
	await Walk.open_tab(self, m, "office", "trucks")
	var o = m.panel.office
	for i in 8:
		var price := Company.helper_price(b, s)
		if price < 0:
			break
		s.money = price + 1000
		await _frames(1)
		_click(o.buy_button.get_global_rect().get_center())
		await _frames(3)
	await _frames(2)


## 준비: 힘을 새 게임처럼 (단계 0·부품 순정·능력치 0) — 시골 1위 뒤 창업하자마자 주택가 1위가 되지 않게
func _weak() -> void:
	var b = m.balance
	var s = m.state
	for id in ["unload", "kind", "nego"]:
		s.abilities[id] = 0
	for i in s.trucks.size():
		s.truck(i).star = 0
		for part: String in Setting.part_ids(b):
			s.truck(i).part(part)["grade"] = 0
			s.truck(i).part(part)["lines"] = []


## 준비: 모든 트럭 최대 단계·부품 최고 등급·내 트럭 매출 능력치 최대 (check_v7a _max_out과 같음) → 계산 쪽이 1위 판정·알림 (몇 프레임)
func _win() -> void:
	var b = m.balance
	var s = m.state
	for id in ["unload", "kind", "nego"]:
		s.abilities[id] = Ability.max_points(b, id)
	for i in s.trucks.size():
		s.truck(i).star = b.max_star
		for part: String in Setting.part_ids(b):
			var pt: Dictionary = s.truck(i).part(part)
			pt["grade"] = Setting.max_grade(b)
			var line: String = { "cargo_box": "cargo", "side_step": "unload_speed" }.get(part, "speed")
			pt["lines"] = []
			for k in Setting.line_count(b, Setting.max_grade(b)):
				pt["lines"].append(line)
	for i in 10:
		await _frames(2)
		if m.ending.visible:
			break
	if Company.rank(b, s) != 1:
		_check(false, "전부 최대여도 1위가 아님 (장 %d, 순위 %d, 시간당 %s < 1위 라이벌 %s)" % [Company.chapter(s), Company.rank(b, s),
				Fmt.money(int(Company.hourly_sales(b, s))), Fmt.money(int(Company.rival_sales(b, s)[-1]))])


# ---------------- ③ ----------------

func _advance() -> void:
	var b = m.balance
	var s = m.state
	var o = m.panel.office
	_check(Company.can_advance(b, s) and o.advance_button.is_visible_in_tree() and o.advance_button.text == "도시 진출" and not o.advance_box.visible,
			"[도시 진출] can_advance %s 보임 %s '%s'" % [Company.can_advance(b, s), o.advance_button.is_visible_in_tree(), o.advance_button.text])
	_click(o.advance_button.get_global_rect().get_center())
	await _frames(2)
	var nxt: Dictionary = b.chapters[2] if b.get("chapters") is Array and b.chapters.size() > 2 else {}
	var want := "도시로 갈까요? 세금 %s → %s · 새 라이벌 %d곳 · 보조 트럭 %d대까지 · 돈은 안 들어요" % [Fmt.percent(b.tax_rates[1]), Fmt.percent(b.tax_rates[2]),
			nxt.get("rivals", []).size(), int(nxt.get("helpers", 0))]
	_check(o.advance_box.is_visible_in_tree() and o._advance_info.text.replace(Fmt.WORD_JOINER, "") == want and not nxt.is_empty(), "확인 칸 %s '%s'\n        (기대 '%s')" % [o.advance_box.visible, o._advance_info.text, want])
	print("    확인 칸: %s" % o._advance_info.text)
	_click(o.advance_no.get_global_rect().get_center())
	await _frames(2)
	_check(not o.advance_box.visible and Company.chapter(s) == 2, "[취소] 뒤 확인 칸 %s 장 %d" % [o.advance_box.visible, Company.chapter(s)])
	_click(o.advance_button.get_global_rect().get_center())
	await _frames(2)
	_click(o.advance_yes.get_global_rect().get_center())
	await _frames(3)
	var saved = Save.read_file(TEST_SAVE, b)
	_check(Company.chapter(s) == 3 and Company.chapter_id(b, s) == "downtown" and saved["status"] == Save.Status.OK and saved["state"].company_stage == 2,
			"[진출하기] 뒤 장 %d '%s', 저장 %s" % [Company.chapter(s), Company.chapter_id(b, s), saved["status"]])
	var want_note := "도시 진출! 이제 도시 택배사 %d곳과 겨뤄요" % Company.rival_names(b, s).size()
	_check(_noticed(want_note), "알림 '%s'이 없음" % want_note)
	_check(not o.advance_button.is_visible_in_tree(), "진출 뒤에도 [도시 진출]이 보임")


# ---------------- ④ ----------------

func _downtown() -> void:
	var b = m.balance
	var s = m.state
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "rank")
	_rank_shows("도시 순위 (시간당 매출)", ["세계", "전국"])
	_check(Trip.route_id(s, 0, b) == "downtown", "도시 노선이 아님 '%s'" % Trip.route_id(s, 0, b))
	await _buy_all_helpers()
	var lines: Array = [o.mine_line] + o.truck_lines
	var shown: Array = lines.filter(func(l): return l.is_visible_in_tree())
	_check(s.trucks.size() == 1 + int(b.chapters[2]["helpers"]) and shown.size() == s.trucks.size() and m.town.trucks.size() == s.trucks.size(),
			"트럭 %d대 (도시 보조 트럭 %d대까지), 사무실 줄 %d, 운전 화면 %d" % [s.trucks.size(), b.chapters[2]["helpers"], shown.size(), m.town.trucks.size()])
	_check(Company.helper_price(b, s) < 0 and o._buy_note.text == tr(Company.helper_lock(b, s)) and Company.helper_lock(b, s) != "",
			"다 산 뒤 안내 '%s' (helper_lock '%s')" % [o._buy_note.text, Company.helper_lock(b, s)])
	print("    도시 트럭 %d대, 안내 '%s'" % [s.trucks.size(), o._buy_note.text])
	# 옆 화면: 운전 화면으로 가서 몇 프레임 → 지금 구간 노선이 도시
	await Walk.to_drive(self, m)
	m.town.pick_truck(0)
	await _frames(3)
	var side = m.town.side
	_check(side.route_now == "downtown" and side.segs[-1][1] == "downtown", "옆 화면 노선 %s 구간 %s" % [side.route_now, side.segs.map(func(g): return g[1])])


# ---------------- ⑤ ----------------

func _downtown_first() -> void:
	var b = m.balance
	var s = m.state
	await _win()
	var e = m.ending
	var info: Dictionary = Company.ending(s, b)
	_check(e.visible and e._title.text == "도시 1위!" and info["done"], "엔딩 창 %s '%s' (done %s)" % [e.visible, e._title.text, info["done"]])
	_ending_matches(info)
	_check(_noticed("도시 1위! 도시의 모든 택배사를 넘었어요"), "도시 1위 알림이 없음")
	print("    엔딩: %s / %s / %s" % [e._title.text, e.bar_labels.map(func(l): return l.text), e.days_label.text])
	_click(e.close_button.get_global_rect().get_center())
	await _frames(2)
	await Walk.open_tab(self, m, "depot", "driver")
	var btn: Button = m.panel.driver.record.ending_button
	var sc := _scroll_of(btn)
	if sc != null:
		sc.ensure_control_visible(btn)
		await _frames(2)
	_check(btn.is_visible_in_tree() and btn.text == "엔딩 다시 보기", "[엔딩 다시 보기] %s '%s'" % [btn.is_visible_in_tree(), btn.text])
	_click(btn.get_global_rect().get_center())
	await _frames(2)
	_check(e.visible and e._title.text == "도시 1위!", "다시 보기 창 %s '%s'" % [e.visible, e._title.text])
	_ending_matches(Company.ending(s, b))
	_click(e.close_button.get_global_rect().get_center())
	await _frames(2)


func _ending_matches(info: Dictionary) -> void:
	var e = m.ending
	var want_steps := ["세계 최고의 택배회사 · 잠김", "전국 · 잠김", "도시 1위 · 완료", "주택가 1위 · 완료", "시골 1위 · 완료"]
	_check(e.steps.map(func(l): return l.text) == want_steps, "사다리 %s" % [e.steps.map(func(l): return l.text)])
	_check(e.bars[0].is_visible_in_tree() and is_equal_approx(e.bars[0].value, float(info["my_sales"])) and is_equal_approx(e.bars[1].value, float(info["top_rival_sales"]))
			and e.days_label.text == "%d일 걸렸어요" % int(info["days"]), "막대 %s / %s, 날 '%s' (ending %s)" % [e.bars[0].value, e.bars[1].value, e.days_label.text, info])
	_check(m.canvas_rect.encloses(e.get_global_rect()), "엔딩 창 %s가 캔버스 밖" % e.get_global_rect())


# ---------------- 도우미 ----------------

func _noticed(text: String) -> bool:
	var notes: Array = Array(m.town.notices_shown) + m.town._notice_queue
	return notes.any(func(t): return String(t).contains(text))


func _scroll_of(c: Node) -> ScrollContainer:
	var p := c.get_parent()
	while p != null and not p is ScrollContainer:
		p = p.get_parent()
	return p


func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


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
