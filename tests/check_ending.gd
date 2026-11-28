## v11 U19 엔딩 완료 기준 (docs/PROTOTYPE_V11.md "뼈대 닫기 > U19", U20 "장 구조"로 고침). 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣는다.
## 처음 1위는 계산 쪽이 보내는 알림 { "type": "chapter_first", "chapter": k } (Company.check_first와 같은 것)을 시험 상태에 넣어 만든다
## (진짜 1위·[도시 진출]·다시 보기까지는 check_chapter).
## ① 큰 화면에서 주택가 1위(2장) → 작은 축하 "주택가 1위!" (막대·날 없음, 사다리 시골·주택가 완료) + 알림, [계속하기]로 닫힘.
##    도시 1위(3장) → 엔딩 창 "도시 1위!", 막대 2개·"N일 걸렸어요" = Company.ending 값, 사다리 5칸 (세계 최고의 택배회사·전국 잠김, 도시·주택가·시골 완료) + 알림
## ② 작은 창에서 도시 1위 → 창 없이 알림만, 큰 화면을 열면 그때 엔딩 창
## ③ 물류센터 [기사] [엔딩 다시 보기]: 도시 1위 전엔 없음 (뒤엔 있음·누르면 같은 창은 check_chapter ⑤)
## ④ 사무실 [순위] 맨 위 줄 = 다음 순위까지 (Company.next_gap, 2위면 "1위까지"), 1위면 그 장 "주택가 1위!"
## ⑤ Esc: 엔딩 창부터 닫음 (화면 그대로), 2·3·5배에서 창이 캔버스 안
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_ending.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_ending.json"
const TEST_SETTINGS := "user://test_ending_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }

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

	await _big_first()
	_report("① 큰 화면: 주택가 1위 → 작은 축하 (막대 없음, 사다리 5칸) / 도시 1위 → 엔딩 창 (제목·막대·날 = Company.ending, 사다리 5칸), [계속하기]로 닫힘, 알림")
	await _small_first()
	_report("② 작은 창에서 도시 1위 → 알림만, 큰 화면을 열면 엔딩 창")
	await _record_again()
	_report("③ 물류센터 [기사] [엔딩 다시 보기]: 도시 1위 전엔 없음")
	await _rank_line()
	_report("④ 사무실 [순위] 맨 위 줄 = 다음 순위까지 (next_gap, 2위면 '1위까지'), 1위면 '주택가 1위!'")
	await _esc_fit()
	_report("⑤ Esc로 엔딩 창부터 닫힘 (화면 그대로), 2·3·5배에서 캔버스 안")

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


## 처음부터 + 대리점 (순위가 있는 단계)
func _fresh_agency() -> void:
	m.ending.visible = false
	m._cheat_reset()
	m.state.company_stage = GameState.AGENCY
	await _frames(2)


## 계산 쪽이 장 k에서 처음 1위에 보내는 알림 (Company.check_first와 같은 모양). 3장이면 그 장으로 옮겨 둠
func _first_place(k: int) -> void:
	m.state.company_stage = k - 1
	m.state.add_event({ "type": "chapter_first", "chapter": k })
	await _frames(3)


## 주택가 1위 작은 축하: 제목, 막대·날 없음, 사다리 (시골·주택가 완료)
func _suburb_shows() -> void:
	var e = m.ending
	_check(e.visible and e._title.text == "주택가 1위!" and e._sub.text.replace(Fmt.WORD_JOINER, "").contains("[도시 진출]"), "축하 창 %s '%s' / '%s'" % [e.visible, e._title.text, e._sub.text])
	var want_steps := ["세계 최고의 택배회사 · 잠김", "전국 · 잠김", "도시 1위 · 잠김", "주택가 1위 · 완료", "시골 1위 · 완료"]
	_check(e.steps.map(func(l): return l.text) == want_steps, "사다리 %s" % [e.steps.map(func(l): return l.text)])
	_check(not e.bars[0].is_visible_in_tree() and not e.days_label.is_visible_in_tree(), "작은 축하인데 막대·날 줄이 보임")
	var mid := _mid_word_breaks(e._sub)
	_check(mid.is_empty(), "설명 줄이 낱말 중간에서 접힘 %s" % [mid])
	var f: Font = e._sub.get_theme_font("font")
	var fs: int = e._sub.get_theme_font_size("font_size")
	var w := [f.get_string_size(e._sub.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, f.get_string_size(e._sub.text.replace(Fmt.WORD_JOINER, ""), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x]
	_check(e._sub.text.contains(Fmt.WORD_JOINER) and is_equal_approx(w[0], w[1]), "낱말 잇기 글자가 폭을 차지함 (글꼴에 없어 네모로 그려질 수 있음) %s" % [w])
	_check(m.canvas_rect.encloses(e.get_global_rect()), "축하 창 %s가 캔버스 밖" % e.get_global_rect())


## 엔딩 창 내용이 Company.ending 값과 같은가
func _ending_shows() -> void:
	var e = m.ending
	var info: Dictionary = m.ending_info()
	_check(e.visible and e._title.text == "도시 1위!", "엔딩 창 %s '%s'" % [e.visible, e._title.text])
	var want_steps := ["세계 최고의 택배회사 · 잠김", "전국 · 잠김", "도시 1위 · 완료", "주택가 1위 · 완료", "시골 1위 · 완료"]
	_check(e.steps.map(func(l): return l.text) == want_steps, "사다리 %s" % [e.steps.map(func(l): return l.text)])
	_check(info.has("my_sales"), "Company.ending에 my_sales가 없음 %s" % info)
	if info.has("my_sales"):
		_check(e.bars[0].is_visible_in_tree() and is_equal_approx(e.bars[0].value, float(info["my_sales"])) and is_equal_approx(e.bars[1].value, float(info["top_rival_sales"])),
				"막대 %s / %s (ending %s)" % [e.bars[0].value, e.bars[1].value, info])
		_check(e.bar_labels[0].text == "우리 대리점 · 시간당 %s" % Fmt.money(int(info["my_sales"])) and e.days_label.text == "%d일 걸렸어요" % int(info["days"]),
				"막대 글 '%s' · 날 '%s'" % [e.bar_labels[0].text, e.days_label.text])
	else:
		_check(not e.bars[0].is_visible_in_tree() and not e.days_label.is_visible_in_tree(), "ending이 없는데 막대·날 줄이 보임")
	_check(m.canvas_rect.encloses(e.get_global_rect()), "엔딩 창 %s가 캔버스 밖" % e.get_global_rect())


## U20 흠 고침: 라벨 글이 낱말 중간에서 접히나 (그 라벨 폭·글꼴로 줄 끊는 자리를 구해, 마지막 줄 말고 줄 끝 앞뒤가 둘 다 띄어쓰기가 아니면 낱말 중간). 접힌 자리 목록
func _mid_word_breaks(l: Label) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var rid := ts.create_shaped_text()
	ts.shaped_text_add_string(rid, l.text, l.get_theme_font("font").get_rids(), l.get_theme_font_size("font_size"), {}, "")
	var br := ts.shaped_text_get_line_breaks(rid, l.size.x, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
	ts.free_rid(rid)
	var bad := []
	for i in range(1, br.size() - 2, 2):
		var end: int = br[i]
		if l.text[end - 1] != " " and l.text[end] != " ":
			bad.append(l.text.substr(maxi(0, end - 3), 6).replace(Fmt.WORD_JOINER, ""))
	return bad


# ---------------- ① ----------------

func _big_first() -> void:
	await _fresh_agency()
	await Walk.to_drive(self, m)
	_check(m.is_full() and not m.ending.visible, "시작: 큰 화면이 아니거나 엔딩 창이 벌써 뜸")
	await _first_place(2)
	await _suburb_shows()
	print("    축하 창: %s / %s" % [m.ending._title.text, m.ending._sub.text])
	_click(m.ending.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not m.ending.visible and m.view == m.View.DRIVE, "[계속하기] 뒤 창 %s 화면 %s" % [m.ending.visible, m.view])
	await _first_place(3)
	await _ending_shows()
	var notes: Array = Array(m.town.notices_shown) + m.town._notice_queue
	_check(notes.any(func(t): return String(t).contains("주택가 1위! 사무실에서")) and notes.any(func(t): return String(t).contains("도시 1위! 도시의 모든")),
			"1위 알림이 없음 %s" % [notes])
	print("    엔딩 창: %s / %s / %s" % [m.ending._title.text, m.ending._sub.text, m.ending.days_label.text if m.ending.days_label.visible else "(날 줄 없음)"])
	_click(m.ending.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not m.ending.visible and m.view == m.View.DRIVE, "[계속하기] 뒤 창 %s 화면 %s" % [m.ending.visible, m.view])


# ---------------- ② ----------------

func _small_first() -> void:
	await _fresh_agency()
	await Walk.to_small(self, m)
	await _first_place(3)
	_check(not m.is_full() and not m.ending.visible and m.ending_pending, "작은 창: 큰 화면 %s, 창 %s, 미뤄 둠 %s" % [m.is_full(), m.ending.visible, m.ending_pending])
	Walk.tap_small(self, m)
	await _frames(4)
	_check(m.is_full(), "작은 창을 눌렀는데 큰 화면이 아님")
	await _ending_shows()
	_check(not m.ending_pending, "띄웠는데 아직 미뤄 둠")
	_click(m.ending.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ③ ----------------

func _record_again() -> void:
	await _fresh_agency()
	await Walk.open_tab(self, m, "depot", "driver")
	var btn: Button = m.panel.driver.record.ending_button
	_check(not Company.ending(m.state, m.balance)["done"] and not btn.is_visible_in_tree(), "도시 1위 전인데 [엔딩 다시 보기]가 보임")


# ---------------- ④ ----------------

func _rank_line() -> void:
	await _fresh_agency()
	await Walk.open_tab(self, m, "office", "rank")
	var o = m.panel.office
	var page: Control = o._pages[o.Page.RANK]
	_check(page.get_child(0) == o._rank_next and o._rank_next.is_visible_in_tree(), "다음 순위 줄이 [순위] 맨 위가 아님")
	var b = m.balance
	var s = m.state
	var rank := Company.rank(b, s)
	var gap := Fmt.money(ceili(Company.next_gap(b, s)))
	var want := "주택가 1위! [도시 진출]로 도시에 갈 수 있어요" if rank == 1 else ("1위까지 시간당 %s" % gap if rank == 2 else "다음 순위까지 시간당 %s" % gap)
	_check(o._rank_next.text == want, "[순위] 맨 위 '%s' (기대 '%s', %d위)" % [o._rank_next.text, want, rank])
	print("    %d위: '%s'" % [rank, o._rank_next.text])


# ---------------- ⑤ ----------------

func _esc_fit() -> void:
	await Walk.open_tab(self, m, "depot", "driver")
	m._open_ending()
	await _frames(2)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(not m.ending.visible and m.view == m.View.SHOP, "Esc 뒤 창 %s 화면 %s" % [m.ending.visible, m.view])
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		m._open_ending()
		await _frames(3)
		_check(m.canvas_rect.encloses(m.ending.get_global_rect()), "%d배 엔딩 창 %s가 캔버스 %s 밖" % [k, m.ending.get_global_rect(), m.canvas_rect])
		m.ending.visible = false
	root.size = BIG_SIZE
	await _frames(2)


# ---------------- 도우미 ----------------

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
