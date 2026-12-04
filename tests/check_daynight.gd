## v11 U108 낮과 밤 (docs/PROTOTYPE_V11.md 다듬기 23 "다"). 진짜 게임 화면(main.tscn), 진짜 프레임·키. 준비 (시각 고정)만 손으로.
## ① 시각 → 색조·밤 정도 (Feel.DAY_KEYS): 12시 흰색·0, 0시 밤 색·1, 6시 아침·18.5시 노을 이름, 사이는 이어짐 (6.75시가 6시와 7.5시 사이)
## ② 창문 불빛에서 앞에 선 차 자리 빼기 (SideView.uncovered): 남은 넓이 = 조각 − 겹친 곳, 남은 네모는 차와 안 겹침
## ③ 큰 운전 화면 한낮: 색조·불빛 겹 숨김 / 한밤: 색조 겹 (밤 색), 불빛 겹에 창문 (보이는 집 줄 조각 중 불빛 그림이 있는 것)·내 트럭 전조등,
##    (가로등은 도시 조각이라 녹화로 봄: _reports/rec108)
## ④ 마을 그림도 같은 색조
## ⑤ 디버그 F11 (진짜 키): 시각이 Feel.DAY_DEBUG_STEP시씩 앞당겨지고 위에 "시각 HH:MM (이름)"
## ⑥ 불빛 그림: 시골 v1·도시 d1 집 줄 조각마다 night/ 그림이 있고 lamps.json을 읽음 (자리가 그 조각 그림 안)
## ⑦ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_daynight.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_daynight.json"
const TEST_SETTINGS := "user://test_daynight_settings.cfg"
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
	_keys()
	_report("① 시각 → 색조·밤 정도 (12시 낮, 0시 밤, 아침·노을 이름, 사이는 이어짐)")
	_cover()
	_report("② 창문 불빛에서 앞에 선 차 자리 빼기")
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
	await _drive()
	_report("③ 큰 운전 화면: 한낮 겹 숨김 / 한밤 색조 + 창문·전조등")
	await _village()
	_report("④ 마을 그림도 같은 색조")
	await _f11()
	_report("⑤ 디버그 F11: 시각을 앞당기고 위에 시각·이름")
	_art()
	_report("⑥ 시골·도시 집 줄 조각마다 창문 불빛 그림, lamps.json")
	_en()
	_report("⑦ en 글에 한글·키 없음")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _keys() -> void:
	var noon := SideView.day_look(12.0)
	var mid := SideView.day_look(0.0)
	var late := SideView.day_look(24.0 + 0.0)
	var dawn := SideView.day_look(6.0)
	var sun := SideView.day_look(18.5)
	var between := SideView.day_look(6.75)
	var after := SideView.day_look(7.5)
	print("    12시 %s / 0시 %s / 24시 %s / 6시 %s / 18.5시 %s / 6.75시 %s" % [noon, mid, late, dawn, sun, between])
	_check(noon[0] == Color.WHITE and noon[1] == 0.0 and noon[2] == "DAY_NOON", "12시 %s" % [noon])
	_check(mid[1] == 1.0 and mid[2] == "DAY_NIGHT" and (mid[0] as Color).v < 0.7 and mid[0] == late[0], "0시 %s 24시 %s" % [mid, late])
	_check(dawn[2] == "DAY_MORNING" and sun[2] == "DAY_SUNSET" and sun[0] != Color.WHITE, "6시 %s 18.5시 %s" % [dawn, sun])
	var c: Color = between[0]
	_check(c.r >= minf(dawn[0].r, after[0].r) and c.r <= maxf(dawn[0].r, after[0].r) and between[1] > 0.0 and between[1] < dawn[1],
			"6.75시 %s 가 6시 %s 와 7.5시 %s 사이" % [between, dawn, after])
	var jumps := 0   # 0.25시마다 색이 크게 튀지 않음
	for k in 96:
		var a: Color = SideView.day_look(k * 0.25)[0]
		var b: Color = SideView.day_look(k * 0.25 + 0.25)[0]
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.3:
			jumps += 1
	_check(jumps == 0, "0.25시마다 색이 크게 바뀐 곳 %d" % jumps)


func _cover() -> void:
	var r := Rect2(0, 0, 100, 60)
	var car := Rect2(30, 40, 40, 30)
	var parts: Array = SideView.uncovered(r, [car])
	var area := 0.0
	var hit := false
	for p: Rect2 in parts:
		area += p.get_area()
		hit = hit or p.intersects(car)
	var want := r.get_area() - r.intersection(car).get_area()
	var apart: Array = SideView.uncovered(r, [Rect2(200, 0, 10, 10)])
	print("    조각 %s − 차 %s → %s (넓이 %.0f, 기대 %.0f) / 안 겹침 %s" % [r, car, parts, area, want, apart])
	_check(is_equal_approx(area, want) and not hit, "남은 넓이 %.0f (기대 %.0f), 차와 겹침 %s" % [area, want, hit])
	_check(apart == [r], "안 겹치면 그대로 %s" % [apart])


func _drive() -> void:
	var side = m.town.side
	m.hour_override = 12.0
	await _frames(4)
	var day := [side._shade.visible, side._glow.visible, side.night, side.day_tint]
	m.hour_override = 0.0
	await _frames(4)
	var kinds := {}
	for x: Array in side.lights_shown:
		kinds[x[0]] = int(kinds.get(x[0], 0)) + 1
	var rows: Array = side.pieces_shown.filter(func(p): return p[0] == "row" and side._night_tex(p[2]) != null).map(func(p): return p[2])
	var heads: Array = side.lights_shown.filter(func(x): return x[0] == "head" and x[1] == Feel.SIDE_TRUCK)
	print("    한낮 [색조 겹, 불빛 겹, 밤, 색조] %s / 한밤 색조 %s 밤 %s 불빛 %s (불빛 그림 있는 조각 %s)" % [day, side.day_tint, side.night, kinds, rows])
	_check(day == [false, false, 0.0, Color.WHITE], "한낮 %s" % [day])
	m.hour_override = 12.0
	await _frames(3)
	_check(side.lights_shown.is_empty(), "밤 → 낮 불빛 기록 남음 %s" % [side.lights_shown])
	m.hour_override = 0.0
	await _frames(4)
	_check(side._shade.visible and side._glow.visible and side.night == 1.0 and side.day_tint == SideView.day_look(0.0)[0], "한밤 겹 %s %s 밤 %s" % [side._shade.visible, side._glow.visible, side.night])
	_check(not rows.is_empty() and kinds.get("window", 0) == rows.size(), "창문 %s (기대 %d = 조각 %s)" % [kinds.get("window", 0), rows.size(), rows])
	_check(heads.size() == 1 and (heads[0][2] as Vector2).x > side._truck_r.end.x - 4.0, "전조등 %s (트럭 %s)" % [heads, side._truck_r])


func _village() -> void:
	m.hour_override = 0.0
	await Walk.to_village(self, m)
	await _frames(3)
	var night_mod: Color = m.village.picture.modulate
	m.hour_override = 12.0
	await _frames(3)
	var day_mod: Color = m.village.picture.modulate
	print("    마을 그림 한밤 %s / 한낮 %s" % [night_mod, day_mod])
	_check(night_mod == SideView.day_look(0.0)[0] and day_mod == Color.WHITE, "마을 한밤 %s 한낮 %s" % [night_mod, day_mod])
	await Walk.to_drive(self, m)
	await _frames(3)


func _f11() -> void:
	m.hour_override = -1.0
	m.now_local_override = 12 * 3600   # 1970-01-01 12:00 (현지)
	m.clock_shift = 0.0
	await _frames(2)
	var h0: float = m.day_hour()
	Walk.key(self, KEY_F11)
	await _frames(3)
	var h1: float = m.day_hour()
	var tag: Label = m._font_tag
	var text1: String = tag.text if tag != null else ""
	for k in 3:
		Walk.key(self, KEY_F11)
		await _frames(2)
	var h4: float = m.day_hour()
	var text4: String = tag.text if tag != null else ""
	var dark: float = m.town.side.night
	print("    F11: %.1f시 → %.1f시 '%s' → 세 번 더 %.1f시 '%s' (밤 %.2f)" % [h0, h1, text1, h4, text4, dark])
	_check(h0 == 12.0 and h1 == 12.0 + Feel.DAY_DEBUG_STEP and tag != null and tag.visible and text1 == "시각 15:00 (낮)", "첫 F11 %.1f → %.1f '%s'" % [h0, h1, text1])
	_check(is_equal_approx(h4, fposmod(12.0 + 4.0 * Feel.DAY_DEBUG_STEP, 24.0)) and text4 == "시각 00:00 (밤)" and dark == 1.0, "네 번 %.1f '%s' 밤 %.2f" % [h4, text4, dark])
	m.hour_override = 12.0
	m.now_local_override = -1


func _art() -> void:
	var side = m.town.side
	var missing := []
	for v: String in ["v1", "d1"]:
		for k in 5:
			var img := "%s_row_%d" % [v, k + 1]
			if side.tex(img) != null and side._night_tex(img) == null:
				missing.append(img)
	side._lamps_of("")
	var lamps: Dictionary = side._lamps if side._lamps is Dictionary else {}
	var outside := []
	for img: String in lamps:
		var size: Vector2 = side.tex(img).get_size() if side.tex(img) != null else Vector2.ZERO
		for p: Array in lamps[img]:
			if not Rect2(Vector2.ZERO, size).has_point(Vector2(p[0], p[1])):
				outside.append([img, p])
	print("    불빛 그림 없는 조각 %s / lamps.json 조각 %d개 %s, 그림 밖 %s" % [missing, lamps.size(), lamps.keys(), outside])
	_check(missing.is_empty() and lamps.size() > 0 and outside.is_empty(), "없음 %s, 가로등 조각 %d, 그림 밖 %s" % [missing, lamps.size(), outside])


func _en() -> void:
	TranslationServer.set_locale("en")
	var texts := [tr("DEBUG_CLOCK") % ["21:00", tr("DAY_NIGHT")], tr("DAY_MORNING"), tr("DAY_NOON"), tr("DAY_SUNSET")]
	print("    en: %s" % [texts])
	for x: String in texts:
		_check(_hangul.search(x) == null and not x.contains("_"), "en 글 '%s'" % x)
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
