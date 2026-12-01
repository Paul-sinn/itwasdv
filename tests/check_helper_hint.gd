## v11 U102 보조 트럭 사라는 안내 완료 기준 (docs/PROTOTYPE_V11.md "U102"). 진짜 게임 화면(main.tscn), 진짜 프레임. 준비 (대리점·돈·경험치)만 손으로.
## ① 다음 보조 트럭 값 (Company.helper_price)의 절반 전: 줄 없음. 절반 이상·모자람: 큰 운전 화면 펼친 판 맨 아래 "2호차까지 $M 남음 · 약 …" (판 안),
##    접으면·작은 창이면 줄 없음
## ② 살 수 있게 되면: 알림 "보조 트럭을 살 수 있어요 (사무실)" 한 번 (프레임이 더 돌아도 한 번), 순위 옆 점 (작은 창에서도), 마을 사무실 건물 점, 줄은 사라짐.
##    돈이 다시 모자라면 점이 사라짐
## ③ 보조 기사 포인트가 남으면 (도시 뒤) 같은 점, 다 찍으면 사라짐
## ④ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_helper_hint.gd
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
const TEST_SAVE := "user://test_helper_hint.json"
const TEST_SETTINGS := "user://test_helper_hint_settings.cfg"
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
	Engine.time_scale = 0.0   # 돈이 저절로 안 바뀌게
	await _hint_line()
	_report("① 절반 전 줄 없음 → 절반 이상 '2호차까지 $M 남음 · 약 …' (펼친 판 맨 아래, 판 안) → 접힘·작은 창엔 없음")
	await _ready_dot()
	_report("② 살 수 있게 되면 알림 한 번·순위 옆 점 (작은 창에서도)·마을 사무실 점, 줄 사라짐, 돈이 모자라면 점 사라짐")
	await _points_dot()
	_report("③ 보조 기사 포인트가 남으면 같은 점, 다 찍으면 사라짐")
	await _en()
	_report("④ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _hint_line() -> void:
	var s = m.state
	var b = m.balance
	var t = m.town
	s.company_stage = GameState.AGENCY   # 준비: 대리점 (보조 트럭을 살 수 있는 장)
	var price := Company.helper_price(b, s)
	s.money = int(price * 0.4)
	await _frames(3)
	var none_ok: bool = price > 0 and not t.helper_label.is_visible_in_tree()
	s.money = int(price * 0.6)
	await _frames(3)
	var want := "2호차까지 %s 남음 · %s" % [Fmt.money(price - s.money), Fmt.wait_text(m.Economy.seconds_to_afford(price, s.money, Company.hourly_net(b, s)))]
	var plate: Rect2 = t.hud_plate.get_global_rect()
	var line_ok: bool = t.helper_label.is_visible_in_tree() and t.helper_label.text == want and plate.encloses(t.helper_label.get_global_rect()) \
			and t.helper_label.get_global_rect().position.y >= t._hourly_label.get_global_rect().end.y - 0.5
	var text: String = t.helper_label.text
	t.set_folded(true)
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	var folded_ok: bool = not t.helper_label.is_visible_in_tree()
	t.set_folded(false)
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await Walk.to_small(self, m)
	await _frames(2)
	var small_ok: bool = not t.helper_label.is_visible_in_tree()
	m.screen.enter_full()
	await _frames(3)
	print("    값 %s, 40%% 줄 %s, 60%% '%s', 접힘 숨김 %s, 작은 창 숨김 %s" % [Fmt.money(price), not none_ok, text, folded_ok, small_ok])
	_check(none_ok and line_ok and folded_ok and small_ok, "없음 %s 줄 %s ('%s' 기대 '%s') 접힘 %s 작은 창 %s" % [none_ok, line_ok, text, want, folded_ok, small_ok])


func _ready_dot() -> void:
	var s = m.state
	var b = m.balance
	var t = m.town
	var price := Company.helper_price(b, s)
	var n0: int = _notices().size()
	s.money = price
	for i in 30:
		await process_frame
	var got: Array = _notices().slice(n0)
	var ready_ok: bool = got == ["보조 트럭을 살 수 있어요 (사무실)"] and t.office_dot.is_visible_in_tree() and not t.helper_label.is_visible_in_tree()
	await Walk.to_small(self, m)
	await _frames(2)
	var small_ok: bool = t.office_dot.is_visible_in_tree()
	m.screen.enter_full()
	await _frames(3)
	await Walk.to_village(self, m)
	await _frames(3)
	var v = m.village
	var r: Rect2 = v._signs[v.OFFICE].get_global_rect()   # 간판 "사무실" 바로 오른쪽
	var dr: Rect2 = v.office_dot.get_global_rect() if v.office_dot != null else Rect2()
	var village_ok: bool = v.office_dot != null and v.office_dot.is_visible_in_tree() and dr.position.x >= r.end.x and dr.position.x <= r.end.x + dr.size.x * 2.0 			and absf(dr.get_center().y - r.get_center().y) <= 1.0
	await Walk.to_drive(self, m)
	s.money = price - 1
	await _frames(3)
	var gone_ok: bool = not t.office_dot.is_visible_in_tree()
	print("    알림 %s, 점 %s, 작은 창 점 %s, 마을 점 %s (사무실 %s), 모자라면 점 꺼짐 %s" % [got, ready_ok, small_ok, village_ok, r, gone_ok])
	_check(ready_ok and small_ok and village_ok and gone_ok, "살 수 있음 %s 작은 창 %s 마을 %s 꺼짐 %s 알림 %s" % [ready_ok, small_ok, village_ok, gone_ok, got])


func _points_dot() -> void:
	var s = m.state
	var b = m.balance
	var t = m.town
	s.money = 1000000000000
	Company.buy_helper(b, s)
	s.company_stage = GameState.CITY   # 준비: 도시 (보조 기사 능력치 열림), 더 살 수 있는 보조 트럭은 돈 0으로 막음
	s.money = 0
	var xp := 0
	for lv in range(1, 4):
		xp += Driver.xp_need(b, lv)
	Driver.add_xp(s, b, xp, 1)
	await _frames(3)
	var on_ok: bool = Ability.points_left(s, 1) > 0 and t.office_dot.is_visible_in_tree()
	while Ability.points_left(s, 1) > 0:
		var id: String = Ability.ids(b).filter(func(x): return Ability.can_add(b, s, x, 1)).front()
		Ability.add(b, s, id, 1)
	await _frames(3)
	var off_ok: bool = not t.office_dot.is_visible_in_tree()
	_check(on_ok and off_ok, "포인트 점 %s, 다 찍은 뒤 꺼짐 %s" % [on_ok, off_ok])


func _en() -> void:
	TranslationServer.set_locale("en")
	var texts := [tr("TOWN_HELPER_HINT") % [tr("TRUCK_TAB_HELPER") % 3, Fmt.money(123456), Fmt.wait_text(3600.0)], tr("NOTICE_HELPER_READY")]
	TranslationServer.set_locale("ko")
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	print("    en: %s" % [texts])
	_check(texts.all(func(x): return not _hangul.search(x) and not key.search(x)), "en %s" % [texts])


func _notices() -> Array:
	return m.town.notices_shown + m.town._notice_queue


func _real(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout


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
