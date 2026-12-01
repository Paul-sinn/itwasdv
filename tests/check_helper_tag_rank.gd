## v11 U104 길 위 보조 트럭 이름표 + 순위 팝업 완료 기준 (docs/PROTOTYPE_V11.md "U104"). 진짜 게임 화면(main.tscn), 진짜 프레임·클릭. 준비 (대리점·보조 트럭·단계)만 손으로.
## ① 큰 운전 화면: 지나가는 우리 보조 트럭 위에 "2호차 +12" (트럭 지붕 바로 위 가운데, 그 트럭 단계), 3호차를 사면 차례로 "3호차 +N"도.
##    라이벌 트럭·다른 차에는 이름표 없음
## ② 작은 창: 같은 트럭 위에 "2호차"만 (단계 없음)
## ③ 운전 화면 왼쪽 위 "N위"를 진짜로 누르면 그 아래 작은 순위 팝업: 제목 = 사무실 [순위] 제목, "다음 순위까지 …", 1위 줄 + 내 근처 줄 (내 줄 = 사무실 내 줄과 같은 글),
##    사이가 떨어지면 "⋯". 다시 누르면 닫힘, [×]·Esc로도 닫힘, 작은 창으로 가면 닫힘
## ④ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_helper_tag_rank.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const OfficeTab = preload("res://scripts/ui/office_tab.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_helper_tag_rank.json"
const TEST_SETTINGS := "user://test_helper_tag_rank_settings.cfg"
const BIG := Vector2i(1440, 810)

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
	root.size = BIG
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	Prefs.set_value("ui/guide", false)
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG)
	m.screen.enter_full()
	await _frames(3)
	var s = m.state
	var b = m.balance
	s.company_stage = GameState.AGENCY   # 준비: 대리점 + 2호차 (+12)
	s.money = 10 ** 12
	_check(Company.buy_helper(b, s), "2호차를 못 들임")
	s.trucks[1].star = 12
	s.money = 0
	await _frames(3)
	await _big_tag()
	_report("① 큰 운전 화면 지나가는 보조 트럭 위 '2호차 +12'·'3호차 +N' 차례로, 라이벌·다른 차엔 없음")
	await _small_tag()
	_report("② 작은 창 '2호차'만")
	await _popup()
	_report("③ 'N위' 누르면 그 아래 순위 팝업 (사무실과 같은 제목·내 줄, 1위 + 근처, ⋯), 다시 누름·[×]·Esc·작은 창이면 닫힘")
	await _en()
	_report("④ en 글에 한글·키 없음")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 지나가는 차 하나를 내보내 x에 두고 2프레임 (spawn_passer = 진짜 내보내기, 차례도 그대로)
func _pass(kind: String, helper: bool) -> void:
	var side = m.town.side
	side.passer = {}
	side.spawn_passer(kind, helper)
	side.passer["x"] = 200.0
	await _frames(2)
	side.passer["x"] = 200.0
	await _frames(1)


func _big_tag() -> void:
	var t = m.town
	var side = t.side
	await _pass(Feel.SIDE_TRUCK, true)
	var r: Rect2 = side.passer_rect()
	var tag: Label = t.helper_tag
	var top: Vector2 = t.to_view(Vector2(r.get_center().x, r.position.y))
	var tr_ := tag.get_global_rect()
	print("    큰 화면 이름표 '%s' %s (트럭 지붕 가운데 %s)" % [tag.text, tr_, top])
	_check(tag.visible and tag.text == "2호차 +12", "이름표 '%s' 보임 %s (기대 '2호차 +12')" % [tag.text, tag.visible])
	_check(tr_.end.y <= top.y + 1.0 and tr_.end.y >= top.y - 3.0 * Feel.HELPER_TAG_LIFT * t.zoom and absf(tr_.get_center().x - top.x) <= 1.0,
			"이름표 자리 %s가 트럭 지붕 %s 바로 위 가운데가 아님" % [tr_, top])
	s3()
	await _frames(3)
	await _pass(Feel.SIDE_TRUCK, true)
	var second: String = tag.text
	await _pass(Feel.SIDE_TRUCK, true)
	var third: String = tag.text
	print("    3호차 들인 뒤 차례: '%s' → '%s'" % [second, third])
	_check(([second, third] as Array).has("3호차 +7") and ([second, third] as Array).has("2호차 +12"), "차례 '%s' '%s' (기대 2호차 +12 / 3호차 +7 둘 다)" % [second, third])
	await _pass("rival_truck", false)
	_check(not tag.visible, "라이벌 트럭에 이름표 '%s'" % tag.text)
	var other: String = Feel.SIDE_PASSERS.keys()[0]
	await _pass(other, false)
	_check(not tag.visible, "%s에 이름표 '%s'" % [other, tag.text])
	m.town.side.passer = {}


func s3() -> void:   # 준비: 도시 진출 + 3호차 (+7) (대리점은 보조 트럭 1대까지)
	m.state.company_stage = GameState.CITY
	m.state.money = 10 ** 12
	_check(Company.buy_helper(m.balance, m.state), "3호차를 못 들임")
	m.state.trucks[2].star = 7
	m.state.money = 0


func _small_tag() -> void:
	m.screen.enter_small()
	await _frames(4)
	var t = m.town
	var seen := []
	for k in 2:
		await _pass(Feel.SIDE_TRUCK, true)
		seen.append(t.helper_tag.text if t.helper_tag.visible else "")
	print("    작은 창 이름표 %s" % [seen])
	_check(seen.has("2호차") and seen.has("3호차") and seen.all(func(x): return not x.contains("+")), "작은 창 이름표 %s (기대 '2호차'·'3호차', 단계 없음)" % [seen])
	t.side.passer = {}
	m.screen.enter_full()
	await _frames(4)


func _popup() -> void:
	var t = m.town
	var p = m.rank_popup
	var s = m.state
	var b = m.balance
	var rank := Company.rank(b, s)
	_check(rank >= 4, "준비: 순위 %d (사이 '⋯'을 보려면 4위 이하)" % rank)
	_check(not p.visible, "처음부터 팝업이 열려 있음")
	var at: Rect2 = t.rank_rect()
	Walk.click(self, at.get_center())
	await _frames(3)
	var pr: Rect2 = p.get_global_rect()
	var shown: Array = p.rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text)
	var lines: Array = OfficeTab.rank_lines(b, s)
	var me_full: String = lines[rank - 1]["text"]
	print("    'N위' %s 누름 → 팝업 %s\n      제목 '%s' / '%s'\n      줄 %s (⋯ %s)" % [at, pr, p.title.text, p.next_line.text, shown, p.gap_row.visible])
	_check(p.visible and pr.position.y >= at.end.y and pr.position.y <= at.end.y + 2.0 * Feel.RANK_POPUP_GAP * 2.0 and pr.end.x > at.position.x and pr.position.x <= at.position.x + 1.0,
			"팝업 %s 보임 %s ('N위' %s 바로 아래가 아님)" % [pr, p.visible, at])
	_check(p.title.text == tr("RANK_HEAD_" + Company.chapter_id(b, s).to_upper()) and p.next_line.text == OfficeTab.next_text(b, s),
			"제목·다음 순위 '%s' '%s'" % [p.title.text, p.next_line.text])
	var want_rows := _want_rows(rank, lines.size())
	_check(shown.size() == want_rows.size() and shown.has(me_full) and shown[0].begins_with("1. ") and p.gap_row.visible == (want_rows[1] > 1),
			"줄 %s (기대 %d줄, 1위 + 근처, 내 줄 '%s')" % [shown, want_rows.size(), me_full])
	_check(pr.end.x <= m.canvas_rect.end.x + 0.5 and pr.end.y <= m.canvas_rect.end.y + 0.5, "팝업 %s가 캔버스 %s 밖" % [pr, m.canvas_rect])
	Walk.click(self, at.get_center())   # 다시 누름
	await _frames(3)
	var closed_again: bool = not p.visible
	Walk.click(self, at.get_center())
	await _frames(3)
	Walk.click(self, p.close_button.get_global_rect().get_center())
	await _frames(3)
	var closed_x: bool = not p.visible
	Walk.click(self, at.get_center())
	await _frames(3)
	var view_before: int = m.view
	Walk.key(self, KEY_ESCAPE)
	await _frames(3)
	var closed_esc: bool = not p.visible and m.view == view_before and m.is_full()
	Walk.click(self, at.get_center())
	await _frames(3)
	m.screen.enter_small()
	await _frames(4)
	var closed_small: bool = not p.visible
	m.screen.enter_full()
	await _frames(4)
	_check(closed_again and closed_x and closed_esc and closed_small and not p.visible,
			"닫힘: 다시 누름 %s [×] %s Esc %s (화면 그대로) 작은 창 %s" % [closed_again, closed_x, closed_esc, closed_small])
	# 순위마다 보여 줄 줄 (1위 = 나 + 2위, 2위 = 1·2·3위, 꼴찌 = 1위 + 끝 세 줄)
	var n := lines.size()
	for r: int in [1, 2, 3, 5, n]:
		_check(p.shown_rows(r, n) == _want_rows(r, n), "%d위 줄 %s (기대 %s)" % [r, p.shown_rows(r, n), _want_rows(r, n)])
	_check(p.shown_rows(1, n) == [0, 1] and p.shown_rows(0, n).is_empty(), "1위 %s / 순위 없음 %s" % [p.shown_rows(1, n), p.shown_rows(0, n)])


## 팝업이 보여 줄 줄 번호 (rank_popup.shown_rows와 같은 뜻을 확인 쪽에서 따로)
func _want_rows(rank: int, count: int) -> Array:
	var out := [0]
	for row in range(1, count):
		if row >= rank - 1 - Feel.RANK_POPUP_ABOVE and row <= rank - 1 + Feel.RANK_POPUP_BELOW:
			out.append(row)
	return out


func _en() -> void:
	TranslationServer.set_locale("en")
	await _frames(2)
	var t = m.town
	await _pass(Feel.SIDE_TRUCK, true)
	var tag: String = t.helper_tag.text
	Walk.click(self, t.rank_rect().get_center())
	await _frames(3)
	var p = m.rank_popup
	var texts: Array = [tag, p.title.text, p.next_line.text]
	texts.append_array(p.rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text))
	print("    en: %s" % [texts])
	for x: String in texts:
		_check(_hangul.search(x) == null and not x.contains("RANK_") and not x.contains("TRUCK_TAB"), "en 글 '%s'" % x)
	p.visible = false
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
