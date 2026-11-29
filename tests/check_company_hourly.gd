## v11 U83 왼쪽 위 판 회사 전체 시간당 (docs/PROTOTYPE_V11.md "U83"). 진짜 게임 화면(main.tscn).
## ① 트럭 한 대: "다음 강화" 줄 없음, 그 자리에 "시간당 +N" = 그 트럭 Power.of, 글 크기 HUD_HOURLY_FONT_SIZE
## ② 트럭 세 대: "전체 시간당 +N" = 탈것 고르기 트럭별 시간당 합 = Power.of 합, 2호차를 봐도 같은 값
## ③ 접은 판(알약)에도 회사 합
## ④ 값이 오르면 드르륵 (처음엔 사이 값) + 톡, 끝나면 새 값. 움직임 줄이기면 바로
## ⑤ en 글에 한글·키 없음
## 출력: "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과". 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_company_hourly.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_company_hourly.json"
const TEST_SETTINGS := "user://test_company_hourly_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)

var m: Node
var checks := 0
var fails := 0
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
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	m.state.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: 시골 1위 (창업 조건)
	await _frames(3)
	Engine.time_scale = 0.0   # 배송으로 돈이 바뀌지 않게
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
	await _frames(3)
	var t = m.town
	var s = m.state
	var b = m.balance

	# ①
	s.truck(0).star = 4
	await _roll()
	var want := tr("DRIVE_HOURLY") % Fmt.money(Power.of(b, s, 0))
	var size: int = t._hourly_label.get_theme_font_size("font_size")
	_report(not t.next_line.is_visible_in_tree() and t._hourly_label.is_visible_in_tree() and t._hourly_label.text == want and m.company_hourly() == Power.of(b, s, 0)
			and size == roundi(Feel.HUD_HOURLY_FONT_SIZE * t.text_scale) and t.hud_plate.get_global_rect().grow(0.5).encloses(t._hourly_label.get_global_rect()),
			"① 트럭 한 대: 다음 강화 줄 %s, '%s' (기대 '%s'), 글 %d" % [t.next_line.is_visible_in_tree(), t._hourly_label.text, want, size])

	# ②
	s.money = b.agency_price
	Company.found(b, s)
	s.money = 1000000000000
	await _frames(2)
	m._on_helper_buy_pressed()   # 사무실 [보조 트럭 사기]와 같은 함수 (주택가는 한 대까지)
	await _frames(2)
	s.trucks.append(s.truck(0).get_script().new())   # 셋째 트럭은 바로 넣음 (도시 장 보조 트럭 몫, 확인 준비)
	await _frames(2)
	s.truck(1).star = 6
	s.truck(2).star = 2
	await _roll()
	var items: Array = m._vehicle_groups()[0]["items"]
	var sum := 0
	for it: Dictionary in items:
		sum += int(it["hourly"])
	var all := tr("DRIVE_HOURLY_ALL") % Fmt.money(sum)
	var mine: String = t._hourly_label.text
	await Walk.pick_vehicle(self, m, 1)
	await _frames(2)
	var other: String = t._hourly_label.text
	await Walk.pick_vehicle(self, m, 0)
	await _frames(2)
	_report(s.trucks.size() == 3 and items.size() == 3 and sum == m.company_hourly() and mine == all and other == all,
			"② 트럭 세 대: 탈것 고르기 %s 합 %s = company_hourly %s, 판 '%s' / 2호차를 볼 때 '%s' (기대 '%s')" % [
			items.map(func(it): return it["hourly"]), sum, m.company_hourly(), mine, other, all])

	# ③
	Prefs.set_value("ui/hud_folded", true)
	await create_timer(Feel.HUD_FOLD_SECONDS + 0.2, true, false, true).timeout
	await _frames(2)
	var pill := tr("DRIVE_HOURLY_PILL") % Fmt.money(sum)
	_report(t._fold_mult.is_visible_in_tree() and t._fold_mult.text == pill and not t._hourly_label.is_visible_in_tree(),
			"③ 접은 판: 알약 '%s' 보임 %s (기대 '%s')" % [t._fold_mult.text, t._fold_mult.is_visible_in_tree(), pill])
	Prefs.set_value("ui/hud_folded", false)
	await create_timer(Feel.HUD_FOLD_SECONDS + 0.2, true, false, true).timeout
	await _frames(2)

	# ④
	var before: int = m.company_hourly()
	s.truck(0).star += 3
	await _frames(2)
	var mid: String = t._hourly_label.text
	var popped: bool = t._hourly_label.scale.x > 1.0
	await _roll()
	var after := tr("DRIVE_HOURLY_ALL") % Fmt.money(m.company_hourly())
	var end: String = t._hourly_label.text
	Prefs.set_value("ui/reduce_motion", true)
	s.truck(1).star += 3
	await _frames(2)
	var calm: String = t._hourly_label.text
	var calm_want := tr("DRIVE_HOURLY_ALL") % Fmt.money(m.company_hourly())
	Prefs.set_value("ui/reduce_motion", false)
	_report(m.company_hourly() > before and mid != end and popped and end == after and calm == calm_want,
			"④ 오름: %s → 2프레임 뒤 '%s' (톡 %s) → '%s' (기대 '%s'), 움직임 줄이기 '%s' (기대 '%s')" % [Fmt.money(before), mid, popped, end, after, calm, calm_want])

	# ⑤
	TranslationServer.set_locale("en")
	s.truck(2).star += 1
	await _roll()
	var en: Array = [t._hourly_label.text, t._fold_mult.text, tr("GUIDE_NEXT")]
	TranslationServer.set_locale("ko")
	_report(en.all(func(x): return x != "" and not _hangul.search(x) and not x.begins_with("DRIVE_") and not x.begins_with("GUIDE_")), "⑤ en %s" % [en])

	Engine.time_scale = 1.0
	root.remove_child(m)
	m.queue_free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 값이 바뀐 뒤 드르륵이 끝날 때까지 (벽시계)
func _roll() -> void:
	await _frames(2)
	await create_timer(Feel.POWER_ROLL_SECONDS + 0.15, true, false, true).timeout
	await _frames(2)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
