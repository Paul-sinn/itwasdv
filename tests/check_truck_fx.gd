## v11 U77 트럭 이펙트 켬/끔 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 19 / U77"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## ① [설정] 게임 묶음 "트럭 이펙트" 켬/끔 (기본 켬, ko·en 글), 끔을 누르면 settings.cfg에 저장 (다시 읽어도 끔), [기본값으로] → 켬
## ② 끄면: 큰 운전 화면 옆 화면에 엔진 구간 겹(오라 전부: 흰 김·윤곽 빛·네온·배기 불꽃·잔상·불티·무지개)·프로토타입 금빛 꼬리 없음,
##    작은 창도 없음, 뒷모습 트럭 겹(tier)도 0. 켜면 다시 있음
## ③ 꺼도 남는 것: 작은 창 "+N" 구간 색 글자, 구간을 처음 넘을 때 번쩍 (tier_flash)
## ④ 움직임 줄이기와 따로: 움직임 줄이기 + 이펙트 켬 = 겹 있음 (멈춘 채), 움직임 줄이기 끔 + 이펙트 끔 = 겹 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_truck_fx.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Power = preload("res://scripts/ui/power.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_truck_fx.json"
const TEST_SETTINGS := "user://test_truck_fx_settings.cfg"
const STAR := 27   ## 구간 6 (무지개까지 겹 전부)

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
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(960, 540))
	m.state.rush_enabled = false
	await _frames(3)
	_prep()
	await _settings()
	_report("① [설정] 게임 묶음 '트럭 이펙트' 켬/끔 (기본 켬, ko·en), 끔 → settings.cfg에 저장, [기본값으로] → 켬")
	await _drawn()
	_report("② 끄면 큰 운전 화면·작은 창 옆 화면에 구간 겹·금빛 꼬리 없음, 뒷모습 겹 0, 켜면 다시 있음")
	await _kept()
	_report("③ 꺼도 작은 창 '+N' 구간 색 글자, 구간 처음 넘을 때 번쩍은 남음")
	await _apart()
	_report("④ 움직임 줄이기와 따로 (줄이기 + 켬 = 겹 있음, 줄이기 끔 + 끔 = 겹 없음)")
	Prefs.set_value("ui/truck_fx", true)
	Prefs.set_value("ui/reduce_motion", false)
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 준비 (메모리에서만): 내 트럭 +27, 세팅 부품 셋을 가장 높은 등급 (프로토타입 금빛 꼬리)
func _prep() -> void:
	var b = m.balance
	var t = m.state.truck(0)
	t.star = STAR
	var top := Setting.max_grade(b)
	for id: String in Setting.part_ids(b).slice(0, Feel.PROTO_TRAIL_PARTS):
		t.part(id)["grade"] = top


func _settings() -> void:
	var bad := []
	if Prefs.get_value("ui/truck_fx") != true:
		bad.append("기본 %s" % Prefs.get_value("ui/truck_fx"))
	await Walk.to_drive(self, m)
	m.settings_button.pressed.emit()
	await _frames(3)
	var sp = m.settings
	var btns: Dictionary = sp.pref_buttons.get("ui/truck_fx", {})
	if btns.size() != 2 or not sp.visible:
		bad.append("설정 줄 단추 %s (창 %s)" % [btns.keys(), sp.visible])
		_check(false, "%s" % [bad])
		return
	var row: Node = btns[true].get_parent()
	var label: Label = row.get_parent().get_child(row.get_index() - 1)   # 줄 이름 = 격자에서 단추 줄 바로 앞 칸
	var title: String = label.text
	TranslationServer.set_locale("en")
	await _frames(2)
	var title_en: String = label.text
	TranslationServer.set_locale("ko")
	await _frames(2)
	if title != "트럭 이펙트" or title_en != "Truck effects" or btns[true].text != tr("SETTINGS_ON") or not btns[true].button_pressed:
		bad.append("줄 '%s' / '%s', 켬 단추 '%s' 눌림 %s" % [title, title_en, btns[true].text, btns[true].button_pressed])
	btns[false].pressed.emit()   # 설정 창 안은 굴러가서 자리 대신 단추 신호 (main이 받는 길 그대로)
	await _frames(2)
	Prefs.read_file()   # 파일에서 다시 읽어도 끔
	if Prefs.get_value("ui/truck_fx") != false or not btns[false].button_pressed:
		bad.append("끔 누른 뒤 (파일) %s, 끔 단추 눌림 %s" % [Prefs.get_value("ui/truck_fx"), btns[false].button_pressed])
	sp.defaults_button.pressed.emit()
	await _frames(2)
	if Prefs.get_value("ui/truck_fx") != true:
		bad.append("[기본값으로] 뒤 %s" % Prefs.get_value("ui/truck_fx"))
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(bad.is_empty(), "%s" % [bad])


## 옆 화면 겹 기록 (fx_shown "aura"·"proto_trail") 과 뒷모습 겹 (town.trucks[0].tier)
func _layers() -> Dictionary:
	await _frames(3)
	var side = m.town.side
	var aura: Array = side.fx_shown.filter(func(f): return f[0] == "aura")
	return { "aura": aura[0][2] if not aura.is_empty() else [], "trail": side.fx_shown.any(func(f): return f[0] == "proto_trail"),
			"tier": m.town.trucks[0].tier, "side_tier": side.aura_tier }


func _drawn() -> void:
	await Walk.to_drive(self, m)
	m.state.truck(0).lap_clock = 30.0   # 달리는 중 (배기 불꽃·꼬리는 달릴 때)
	Prefs.set_value("ui/truck_fx", true)
	var on := await _layers()
	Prefs.set_value("ui/truck_fx", false)
	var off := await _layers()
	m.screen.enter_small()
	await _frames(4)
	var small_off := await _layers()
	Prefs.set_value("ui/truck_fx", true)
	var small_on := await _layers()
	m.screen.enter_full()
	await _frames(3)
	print("    켬 %s\n    끔 %s\n    작은 창 끔 %s / 켬 %s" % [on, off, small_off, small_on])
	_check(on["aura"].size() >= 5 and on["trail"] and on["tier"] == Power.tier(STAR) and on["side_tier"] == Power.tier(STAR), "켬 %s" % [on])
	_check(off["aura"].is_empty() and not off["trail"] and off["tier"] == 0 and off["side_tier"] == 0, "끔 %s" % [off])
	_check(small_off["aura"].is_empty() and not small_off["trail"] and small_on["aura"].size() >= 5, "작은 창 끔 %s 켬 %s" % [small_off, small_on])


func _kept() -> void:
	Prefs.set_value("ui/truck_fx", false)
	m.screen.enter_small()
	await _frames(4)
	var tag: Label = m.town.star_tag
	var tag_ok: bool = tag.is_visible_in_tree() and tag.text == "+%d" % STAR and tag.get_theme_color("font_color") == Power.tier_color(Power.tier(STAR))
	m.screen.enter_full()
	await _frames(3)
	var side = m.town.side
	side.tier_flash(Power.tier_color(Power.tier(STAR)))   # 구간을 처음 넘음 (U46)
	await _frames(2)
	var flash: bool = side.fx_shown.any(func(f): return f[0] == "tier_flash")
	_check(tag_ok and flash, "작은 창 '+N' %s '%s' 색 %s, 번쩍 %s" % [tag.is_visible_in_tree(), tag.text, tag.get_theme_color("font_color"), flash])
	Prefs.set_value("ui/truck_fx", true)


func _apart() -> void:
	Prefs.set_value("ui/reduce_motion", true)
	Prefs.set_value("ui/truck_fx", true)
	var calm := await _layers()
	Prefs.set_value("ui/reduce_motion", false)
	Prefs.set_value("ui/truck_fx", false)
	var off := await _layers()
	Prefs.set_value("ui/truck_fx", true)
	print("    줄이기 + 켬 %s / 줄이기 끔 + 끔 %s" % [calm, off])
	_check(calm["aura"].size() >= 1 and off["aura"].is_empty(), "줄이기 + 켬 %s, 끔 %s" % [calm, off])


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
