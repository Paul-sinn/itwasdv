## v11 U68 튜닝(세팅 돌리기) 연출 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 16 / U68"). 진짜 게임 화면(main.tscn)의 튜닝숍 [세팅]에 진짜 클릭.
## ① 새 줄 셋을 위에서부터 하나씩 뒤집어 깜: 줄 사이 SETTING_FLIP_STEP (합 약 0.6초), 뒤집히는 동안 가로가 0 → 1 (중간에 1보다 작음)
## ② 높은 등급 줄(SETTING_LEAK_GRADE 이상)은 뒤집히기 직전 빛이 샘, 낮은 등급 줄은 없음 (줄 등급을 정해 둔 같은 돌리기 두 번)
## ③ 등급업 (천장 바로 앞에서 돌림 = 천장으로 오름): 줄이 숨은 채 멈춤 (새 박스 등급 = 전 등급) → 터짐 (결과 글·새 등급) → 트럭 끼우기 컷 → 줄 공개,
##    합 2초 안, 연출 중 누르기·[돌리기]는 안 먹음 (건너뛸 수 없음), 그 뒤 줄 공개는 그대로
## ⑤ 천장 달아오름: 천장 카운터 < 천장 × SETTING_CEIL_HOT이면 보통 색, 이상이면 색이 달아오르고 떨림 (움직임 줄이기면 색만)
## ⑥ 건너뛰기: 공개 중 아무 데나 누르기·[돌리기] → 남은 줄 바로 (한 번 누르면 그 프레임에 다 보임), 연타해도 한 번만 돌아감 (돈이 한 번만 줄어듦), 박스가 안 눌림
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_tuning_fx.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_tuning_fx.json"
const TEST_SETTINGS := "user://test_tuning_fx_settings.cfg"

var m: Node
var st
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
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	m.state.rush_enabled = false
	await _frames(3)
	m.state.money = 1000000000000
	m.suspense_scale = 1.0
	await Walk.open_building(self, m, "tuning")
	st = m.panel.setting
	await _frames(3)
	await _flip()
	_report("① 새 줄 셋이 위에서부터 하나씩 뒤집힘: 줄 사이 약 %.0f ms (합 약 %.1f초), 뒤집히는 동안 가로 0 → 1" % [Feel.SETTING_FLIP_STEP * 1000.0, Feel.SETTING_FLIP_STEP * 3.0])
	await _leak()
	_report("② 높은 등급 줄 (%d 이상)만 뒤집히기 직전 빛이 샘" % Feel.SETTING_LEAK_GRADE)
	await _grade_up()
	_report("③ 등급업 (천장): 멈춤 (전 등급) → 터짐·새 등급 → 트럭 끼우기 컷 → 줄 공개, 합 2초 안, 누르기·[돌리기]로 안 건너뜀")
	await _ceiling()
	_report("⑤ 천장 가까우면 (천장 × %.3f 이상) 천장 글이 달아오르고 떨림, 아래면 보통, 움직임 줄이기면 색만" % Feel.SETTING_CEIL_HOT)
	await _skip()
	_report("⑥ 공개 중 누르기·[돌리기] = 남은 줄 바로, 연타해도 한 번만 돌아감, 박스 안 눌림")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 적재함(cargo_box)을 grade 등급·고르는 것 없음으로 두고 진짜 [돌리기] (프레임마다 줄 가로 크기를 모음). 끝나면 예전 것 고름
func _roll(grade: int, watch := false) -> Array:
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	cp["grade"] = grade
	cp["pending"] = null
	Walk.click(self, st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(3)
	Walk.click(self, st.roll_button.get_global_rect().get_center())
	var scales := []
	var n := 0
	while (m.rolling or n < 3) and n < 2000:
		await process_frame
		n += 1
		if watch:
			for l: Label in st._new_lines.get_children():
				if l.visible and l.modulate.a > 0.5 and l.scale.x < 0.999:
					scales.append(l.scale.x)
	await _frames(2)
	return scales


func _pick_old() -> void:
	if st.old_box.is_visible_in_tree():
		Walk.click(self, st.old_box.get_global_rect().get_center())
		await _frames(3)


func _flip() -> void:
	var scales := await _roll(2, true)
	var f: Array = st.flips_shown
	var gaps := []
	for i in range(1, f.size()):
		gaps.append(f[i][2] - f[i - 1][2])
	print("    뒤집기 %s, 사이 ms %s, 중간 가로 %d번 (가장 작은 %.2f)" % [f.map(func(x): return [x[0], x[1]]), gaps, scales.size(), scales.min() if scales.size() else -1.0])
	var step := Feel.SETTING_FLIP_STEP * 1000.0
	_check(f.size() == 3 and gaps.all(func(g): return g >= step * 0.7 and g <= step * 1.8) and not scales.is_empty() and scales.min() < 0.9,
			"뒤집기 %s 사이 %s 가로 %s" % [f, gaps, scales.slice(0, 5)])
	await _pick_old()


## 줄 등급: 부품 등급 g의 줄은 g 또는 한 단계 아래 (C11). 레이싱(3) 부품 = 줄 3·2, 스트리트(1) = 줄 1·0 → 빛은 앞만
func _leak() -> void:
	var rows := []
	var bad := []
	for g in [3, 1]:
		var leaks_seen := {}
		var cp: Dictionary = m.state.truck(0).part("cargo_box")
		cp["grade"] = g
		cp["pending"] = null
		Walk.click(self, st.part_buttons["cargo_box"].get_global_rect().get_center())
		await _frames(3)
		Walk.click(self, st.roll_button.get_global_rect().get_center())
		var n := 0
		while (m.rolling or n < 3) and n < 2000:
			await process_frame
			n += 1
			for l: Label in st._leaks:
				leaks_seen[l.get_index()] = true
		var pend = cp["pending"]
		var grades: Array = pend["lines"].map(func(x): return Setting.line_grade(x, pend["grade"])) if pend != null else []
		if pend != null and pend["grade"] != g:
			grades = []   # 등급업이 나면 이번 것은 빼고 다시 (드묾)
		var f: Array = st.flips_shown
		rows.append([g, grades, f.map(func(x): return x[1]), leaks_seen.keys()])
		for i in grades.size():
			var want: bool = grades[i] >= Feel.SETTING_LEAK_GRADE
			if i < f.size() and f[i][1] != want:
				bad.append("부품 %d 줄 %d 등급 %d 빛 %s" % [g, i, grades[i], f[i][1]])
			if want != leaks_seen.has(i):
				bad.append("부품 %d 줄 %d 등급 %d 빛 그림 %s" % [g, i, grades[i], leaks_seen.has(i)])
		await _pick_old()
	print("    빛 샘 [부품 등급, 줄 등급, 빛, 그린 줄]: %s" % [rows])
	_check(bad.is_empty() and rows.all(func(r): return not r[1].is_empty()), "%s %s" % [bad, rows])


func _grade_up() -> void:
	var b = m.balance
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	cp["grade"] = 1
	cp["pending"] = null
	cp["counters"][1] = Setting.ceiling(b, 1) - 1   # 다음 돌리기 = 천장으로 오름
	Walk.click(self, st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(3)
	var money0: int = m.state.money
	var rolls0: int = m.state.setting_rolls
	var n0: int = st.gradeups_shown.size()
	Walk.click(self, st.roll_button.get_global_rect().get_center())
	var during := []   # 연출 중 [새 박스 등급 글, 보이는 줄 수, 위 층 연출]
	var pressed := false
	var n := 0
	while (m.rolling or n < 3) and n < 3000:
		await process_frame
		n += 1
		if st._gradeup:
			during.append([st._new_grade.text, st._new_lines.get_children().filter(func(l): return l.visible and l.modulate.a > 0.5).size(), st._fx.get("kind", "")])
			if not pressed and st._fx.get("kind", "") == "burst":   # 연출 중 누르기·[돌리기] → 안 먹음
				pressed = true
				Walk.click(self, st.new_box.get_global_rect().get_center())
				Walk.click(self, st.roll_button.get_global_rect().get_center())
	await _frames(2)
	var row: Array = st.gradeups_shown[-1] if st.gradeups_shown.size() > n0 else []
	var kinds := {}
	for d: Array in during:
		kinds[d[2]] = true
	var first: Array = during[0] if not during.is_empty() else []
	var total: float = (row[6] - row[3]) / 1000.0 if not row.is_empty() else -1.0
	print("    등급업 %s, 합 %.2f초, 처음 %s, 연출 %s, 돈 %d → %d" % [row, total, first, kinds.keys(), money0, m.state.money])
	_check(not row.is_empty() and row[0] == 1 and row[1] == 2 and row[2] and first.size() == 3 and first[0] == st.grade_name(1) and first[1] == 0
			and kinds.has("burst") and kinds.has("cut") and during.all(func(d): return d[1] == 0) and total > 0.0 and total <= 2.0
			and st.skips == 0 and st.flips_shown.size() == 3 and st.result_text() == tr("SETTING_RESULT_PITY") % [st.grade_name(1), st.grade_name(2)]
			and m.state.setting_rolls - rolls0 == 1 and money0 - m.state.money <= Setting.roll_cost(b, 1, m.state),   # 다듬기 26: 돈 차이는 연출 동안 배달 돈이 섞임 (C62 뒤 새 판 첫 바퀴부터 배달) → 돌린 수 1번 + 돈은 한 번 값 이하
			"등급업 %s 처음 %s 연출 %s 합 %.2f 건너뜀 %d 줄 %d 글 '%s' 돌림 %d번 돈 %d" % [row, first, kinds.keys(), total, st.skips, st.flips_shown.size(), st.result_text(), m.state.setting_rolls - rolls0, money0 - m.state.money])
	await _pick_old()


func _ceiling() -> void:
	var b = m.balance
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	var cap := Setting.ceiling(b, 2)
	cp["grade"] = 2
	cp["pending"] = null
	var rows := []
	var bad := []
	for c: Array in [[0, false], [ceili(cap * Feel.SETTING_CEIL_HOT) - 1, false], [ceili(cap * Feel.SETTING_CEIL_HOT), true], [cap - 1, true]]:
		cp["counters"][2] = c[0]
		var rot := []
		for i in 12:
			await process_frame
			rot.append(st._ceil_row.rotation_degrees)
		var col: Color = st._up.get_theme_color("font_color")
		var hot: bool = col != Feel.COLOR_TEXT
		var shook: bool = rot.any(func(r): return absf(r) > 0.01)
		rows.append([c[0], cap, hot, shook])
		if hot != c[1] or shook != c[1]:
			bad.append("천장 %d/%d 색 %s 떨림 %s (기대 %s)" % [c[0], cap, hot, shook, c[1]])
	Prefs.set_value("ui/reduce_motion", true)
	await _frames(6)
	var calm := [st._up.get_theme_color("font_color") != Feel.COLOR_TEXT, absf(st._ceil_row.rotation_degrees) > 0.01]
	Prefs.set_value("ui/reduce_motion", false)
	cp["counters"][2] = 0
	print("    천장 [카운터, 천장, 색, 떨림] %s, 움직임 줄이기 [색, 떨림] %s" % [rows, calm])
	_check(bad.is_empty() and calm == [true, false], "%s 줄이기 %s" % [bad, calm])


func _skip() -> void:
	var b = m.balance
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	cp["grade"] = 2
	cp["pending"] = null
	cp["counters"][2] = 0
	Walk.click(self, st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(3)
	var money0: int = m.state.money
	var k0: int = st.skips
	Walk.click(self, st.roll_button.get_global_rect().get_center())
	var shown_at_press := -1
	var after_press := -1
	var n := 0
	while (m.rolling or n < 3) and n < 2000:
		await process_frame
		n += 1
		if st.is_revealing() and shown_at_press < 0 and st.flips_shown.size() == 1:   # 첫 줄이 나온 뒤 [돌리기] 연타 + 새 박스 누르기
			shown_at_press = st.flips_shown.size()
			for i in 4:
				Walk.click(self, st.roll_button.get_global_rect().get_center())
			Walk.click(self, st.new_box.get_global_rect().get_center())
			await process_frame
			await process_frame
			after_press = st._new_lines.get_children().filter(func(l): return l.visible and l.modulate.a > 0.5 and l.scale.x > 0.999).size()
	await _frames(3)
	var cost := Setting.roll_cost(b, 2, m.state)
	print("    건너뛰기: 누를 때 %d줄 → 두 프레임 뒤 %d줄, 건너뜀 %d번, 돈 −%d (한 번 %d), 고르는 중 %s" % [shown_at_press, after_press, st.skips - k0, money0 - m.state.money, cost, cp["pending"] != null])
	_check(shown_at_press == 1 and after_press == 3 and st.skips - k0 == 1 and money0 - m.state.money == cost and cp["pending"] != null,
			"누를 때 %d → %d, 건너뜀 %d, 돈 %d (한 번 %d), 고르는 중 %s" % [shown_at_press, after_press, st.skips - k0, money0 - m.state.money, cost, cp["pending"] != null])
	await _pick_old()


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
