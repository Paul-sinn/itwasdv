## v11 U98 보조 트럭 기사 작은 창 완료 기준 (docs/PROTOTYPE_V11.md "U98", 약속은 _reports/core_v11_c56.md 맨 위 표). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## ① 사무실 [트럭·직원] 보조 트럭 줄마다 오른쪽 [기사 Lv.N] (= 그 기사 driver_level, 내 트럭 줄엔 없음). 도시 전 (Ability.unlocked 거짓)이면 버튼 잠김 + 점 없음 +
##    줄들 아래 "기사 능력치는 도시에 진출하면 열려요", 눌러도 창 없음
## ② 도시 뒤 버튼 열림, 찍을 포인트가 남은 기사만 점, 진짜 클릭 → 작은 창 (캔버스 안, 캔버스 폭 절반 남짓): "2호차 기사 Lv.N"·경험치 막대 (= driver_xp / Driver.xp_need)·
##    "남은 포인트 N"·능력치 줄 (Ability.points·value 그 기사). 글 줄 = 제목·포인트·능력치 수뿐 (설명·예시 빌드·"똑같이 찍기" 없음)
## ③ [+] 진짜 클릭 → 그 기사만 찍힘 (내 기사·다른 보조 기사 그대로), 저장 파일에 들어감, 포인트를 다 쓰면 [+] 꺼짐·점 사라짐,
##    [초기화] 한 번 = 확인 글, 두 번 = 그 기사만 0 (포인트 돌려받음)·저장
## ④ 3호차 버튼 → 3호차 기사 창 (다른 값), [×]·Esc·작게 하면 닫힘
## ⑤ 보조 기사 레벨업 알림 = 조용한 한 줄 "2호차 기사 Lv.N" (내 기사 "Lv.N! 포인트 +n"과 다름), 알림 끄기면 안 뜸
## ⑥ en 글 (버튼·잠김 줄·창·알림)에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_helper_driver.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Company = preload("res://scripts/core/company.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_helper_driver.json"
const TEST_SETTINGS := "user://test_helper_driver_settings.cfg"
const BIG := Vector2i(1440, 810)
const LEVELS := 6   ## 2호차 기사를 Lv.1 → 이만큼 올림 (포인트가 생기게)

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
	Engine.time_scale = 0.0   # 배송·경험치가 저절로 안 바뀌게 (값 비교)
	await _locked()
	_report("① 도시 전: 보조 트럭 줄마다 [기사 Lv.N] 잠김·점 없음 + '도시에 진출하면 열려요', 내 트럭 줄엔 없음, 눌러도 창 없음")
	await _open()
	_report("② 도시 뒤: 버튼 열림·포인트 남은 기사만 점, 진짜 클릭 → 작은 창 (Lv·경험치 막대·남은 포인트·능력치 줄), 글 줄 적게, 캔버스 안")
	await _add_reset()
	_report("③ [+] → 그 기사만 찍힘·저장, 다 쓰면 [+] 꺼짐·점 사라짐, [초기화] 두 번 → 그 기사만 0·저장")
	await _other_close()
	_report("④ 3호차 버튼 → 3호차 기사 창, [×]·Esc·작게 하면 닫힘")
	await _notice()
	_report("⑤ 보조 기사 레벨업 = 조용한 한 줄 '2호차 기사 Lv.N' (내 기사 레벨업 글 아님), 알림 끄기면 안 뜸")
	await _en()
	_report("⑥ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 기사 i를 Lv.1에서 n레벨 올리는 경험치
func _xp_for(i: int, n: int) -> int:
	var w = Driver.of(m.state, i)
	var total := -int(w.driver_xp)
	for lv in range(w.driver_level, w.driver_level + n):
		total += Driver.xp_need(m.balance, lv)
	return total if i == 0 else ceili(total / maxf(m.balance.helper_xp_mult, 0.000001))   # v11 C58 보조 기사는 경험치 × helper_xp_mult만 받음


func _locked() -> void:
	var s = m.state
	var b = m.balance
	s.money = 1000000000000
	s.company_stage = GameState.AGENCY   # 준비: 대리점 (보조 트럭), 아직 도시 전
	_check(Company.buy_helper(b, s), "2호차를 못 들임")
	Driver.add_xp(s, b, _xp_for(1, LEVELS), 1)   # 준비: 2호차 기사 경험치 (포인트가 쌓임)
	await _frames(3)
	await Walk.open_tab(self, m, "office", "trucks")
	await _frames(3)
	var o = m.panel.office
	var btn: Button = o.driver_buttons[0]
	var lv: int = s.truck(1).driver_level
	var ok: bool = lv == 1 + LEVELS and Ability.points_left(s, 1) > 0 and not Ability.unlocked(s, 1) and o.driver_buttons.size() == Company.helper_count(s) \
			and btn.is_visible_in_tree() and btn.disabled and btn.text == "기사 Lv.%d" % lv and not o.driver_dots[0].is_visible_in_tree() \
			and o.driver_lock.is_visible_in_tree() and o.driver_lock.text == "기사 능력치는 도시에 진출하면 열려요" \
			and o.driver_lock.get_global_rect().position.y >= o.truck_lines[0].get_global_rect().end.y - 0.5
	var row: Rect2 = o.truck_lines[0].get_parent().get_global_rect()
	var inside: bool = m.panel.get_global_rect().encloses(btn.get_global_rect()) and not btn.get_global_rect().intersects(o.truck_lines[0].get_global_rect()) \
			and row.encloses(btn.get_global_rect())
	Walk.click(self, btn.get_global_rect().get_center())
	await _frames(3)
	print("    잠김: '%s' %s 꺼짐 %s, 점 %s, 아래 '%s', 줄 '%s' (포인트 %d)" % [btn.text, btn.get_global_rect(), btn.disabled, o.driver_dots[0].visible, o.driver_lock.text,
			o.truck_lines[0].text, Ability.points_left(s, 1)])
	_check(ok and inside and not m.helper_dialog.visible, "잠김 %s, 자리 %s, 창 %s" % [ok, inside, m.helper_dialog.visible])


func _open() -> void:
	var s = m.state
	var b = m.balance
	s.company_stage = GameState.CITY   # 준비: 도시 진출 (보조 기사 능력치가 열림)
	_check(Company.buy_helper(b, s), "3호차를 못 들임")
	await _frames(3)
	var o = m.panel.office
	var ok: bool = Ability.unlocked(s, 1) and not o.driver_buttons[0].disabled and not o.driver_buttons[1].disabled and o.driver_dots[0].is_visible_in_tree() \
			and not o.driver_dots[1].is_visible_in_tree() and not o.driver_lock.is_visible_in_tree() and o.driver_buttons[1].text == "기사 Lv.1"
	Walk.click(self, o.driver_buttons[0].get_global_rect().get_center())
	await _frames(3)
	var d = m.helper_dialog
	var w = s.truck(1)
	var need := Driver.xp_need(b, w.driver_level)
	var lines_ok := true
	for id: String in d.ability_lines:
		var key := "ABILITY_" + id.to_upper()
		lines_ok = lines_ok and d.ability_lines[id].text == "%s  %d/%d · %s" % [tr(key), Ability.points(s, id, 1), Ability.max_points(b, id),
				tr(key + "_EFFECT") % Fmt.percent(Ability.value(b, s, id, 1))]
	var texts := _texts(d)
	var r: Rect2 = d.get_global_rect()
	var dialog_ok: bool = d.visible and d.truck == 1 and d.title.text == "2호차 기사 Lv.%d" % w.driver_level and is_equal_approx(d.xp_bar.max_value, float(need)) \
			and is_equal_approx(d.xp_bar.value, float(w.driver_xp)) and d._points.text == "남은 포인트 %d" % Ability.points_left(s, 1) and lines_ok \
			and d.ability_lines.size() == Ability.ids(b).size() and texts.size() == 2 + d.ability_lines.size() \
			and m.canvas_rect.encloses(r) and r.size.x <= m.canvas_rect.size.x * 0.6
	print("    창 %s: %s, 막대 %d / %d" % [r, texts, int(d.xp_bar.value), int(d.xp_bar.max_value)])
	_check(ok and dialog_ok, "버튼·점 %s, 창 %s" % [ok, dialog_ok])


func _add_reset() -> void:
	var s = m.state
	var b = m.balance
	var d = m.helper_dialog
	var o = m.panel.office
	var nego0: int = Ability.points(s, "nego", 1)
	Walk.click(self, d.add_buttons["nego"].get_global_rect().get_center())
	await _frames(3)
	var saved = _saved()
	var one: bool = Ability.points(s, "nego", 1) == nego0 + 1 and Ability.points(s, "nego", 0) == 0 and Ability.points(s, "nego", 2) == 0 \
			and saved != null and Ability.points(saved, "nego", 1) == nego0 + 1 and d.ability_lines["nego"].text.contains("%d/%d" % [nego0 + 1, Ability.max_points(b, "nego")])
	var n := 0
	while Ability.points_left(s, 1) > 0 and n < 200:   # 남은 포인트를 다 씀 (진짜 클릭, 최대면 다음 능력치)
		var id: String = Ability.ids(b).filter(func(x): return Ability.can_add(b, s, x, 1)).front()
		Walk.click(self, d.add_buttons[id].get_global_rect().get_center())
		await _frames(2)
		n += 1
	await _frames(2)
	var spent: bool = Ability.points_left(s, 1) == 0 and d.add_buttons.values().all(func(x): return x.disabled) and not o.driver_dots[0].visible
	Walk.click(self, d.reset_button.get_global_rect().get_center())
	await _frames(2)
	var armed: bool = d.is_reset_armed() and d.reset_button.text == "한 번 더 누르면 초기화" and Ability.points_left(s, 1) == 0
	Walk.click(self, d.reset_button.get_global_rect().get_center())
	await _frames(3)
	saved = _saved()
	var reset: bool = Ability.points_left(s, 1) == int(s.truck(1).ability_points) and Ability.ids(b).all(func(x): return Ability.points(s, x, 1) == 0) \
			and saved != null and Ability.points_left(saved, 1) == int(s.truck(1).ability_points) and o.driver_dots[0].visible
	print("    찍기: 협상 %d → %d (내 기사 %d, 3호차 %d), 다 씀 %d번, 초기화 뒤 포인트 %d" % [nego0, nego0 + 1, Ability.points(s, "nego", 0), Ability.points(s, "nego", 2), n,
			Ability.points_left(s, 1)])
	_check(one and spent and armed and reset, "하나 %s, 다 씀 %s, 확인 글 %s, 초기화 %s" % [one, spent, armed, reset])


func _other_close() -> void:
	var s = m.state
	var d = m.helper_dialog
	var o = m.panel.office
	Walk.click(self, d.close_button.get_global_rect().get_center())
	await _frames(2)
	var closed: bool = not d.visible
	Walk.click(self, o.driver_buttons[1].get_global_rect().get_center())
	await _frames(3)
	var third: bool = d.visible and d.truck == 2 and d.title.text == "3호차 기사 Lv.%d" % s.truck(2).driver_level and d._points.text == "남은 포인트 0"
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	var esc: bool = not d.visible
	Walk.click(self, o.driver_buttons[0].get_global_rect().get_center())
	await _frames(2)
	var again: bool = d.visible and d.truck == 1
	await Walk.to_small(self, m)
	await _frames(2)
	var small: bool = not d.visible
	await _frames(2)
	m.screen.enter_full()
	await _frames(3)
	_check(closed and third and esc and again and small, "[×] %s, 3호차 %s ('%s'), Esc %s, 다시 %s, 작게 %s" % [closed, third, d.title.text, esc, again, small])


func _notice() -> void:
	var s = m.state
	var b = m.balance
	var town = m.town
	var n0: int = town.notices_shown.size() + town._notice_queue.size()
	Driver.add_xp(s, b, _xp_for(1, 1), 1)
	await _frames(3)
	var got: Array = (town.notices_shown + town._notice_queue).slice(n0)
	var want := "2호차 기사 Lv.%d" % s.truck(1).driver_level
	var quiet: bool = got == [want] and not tr("NOTICE_LEVEL").begins_with("%s")
	Prefs.set_value("ui/notices", false)
	var n1: int = town.notices_shown.size() + town._notice_queue.size()
	Driver.add_xp(s, b, _xp_for(2, 1), 2)
	await _frames(3)
	var off: bool = town.notices_shown.size() + town._notice_queue.size() == n1 and s.truck(2).driver_level == 2
	Prefs.set_value("ui/notices", true)
	print("    알림 %s (기대 '%s'), 알림 끄기면 늘어남 %d" % [got, want, town.notices_shown.size() + town._notice_queue.size() - n1])
	_check(quiet and off, "알림 %s, 끄기 %s" % [got, off])


func _en() -> void:
	TranslationServer.set_locale("en")
	var s = m.state
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "trucks")
	await _frames(3)
	Walk.click(self, o.driver_buttons[0].get_global_rect().get_center())
	await _frames(3)
	var d = m.helper_dialog
	var texts: Array = [o.driver_buttons[0].text, tr("OFFICE_DRIVER_LOCKED"), tr("NOTICE_HELPER_LEVEL") % [tr("TRUCK_TAB_HELPER") % 2, 7], d.reset_button.text] + _texts(d)
	s.truck(1).driver_level = Driver.max_level(m.balance)
	await _frames(2)
	texts.append(d.title.text)
	d.visible = false
	TranslationServer.set_locale("ko")
	print("    en: %s" % [texts])
	_check(texts.size() >= 10 and texts.all(func(t): return t != "" and not _hangul.search(t) and not _key.search(t)), "en %s" % [texts])


## 창 안에 보이는 글 (Label만)
func _texts(n: Node) -> Array:
	var out := []
	for c in n.find_children("*", "Label", true, false):
		if c.is_visible_in_tree() and c.text != "":
			out.append(c.text)
	return out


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
