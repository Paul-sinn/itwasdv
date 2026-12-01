## v11 U103 튜닝숍 [세팅] 자동 돌리기 완료 기준 (docs/PROTOTYPE_V11.md "U103"). 진짜 게임 화면(main.tscn), 진짜 클릭·프레임. 준비 (돈·등급·줄·천장 카운터)만 손으로.
## ① [돌리기] 줄 아래 [자동 돌리기] 스위치 하나 (기본 꺼짐, 돈이 모자라면 못 켬). 켜면 한 번에 0.15초쯤 사이로 계속 돌림 (도는 동안 "자동 돌리기 · N번"),
##    천장 막대·숫자는 도는 동안에도 보이고 돌 때마다 오름
## ② 멈춤 ① 등급업 (천장): 등급업 연출·결과 글 → 고르는 화면 (자동으로 안 고름: 지금 줄 그대로), 스위치 꺼짐
## ③ 멈춤 ② 새 결과 시간당 수익 %가 지금 것보다 높음 / ③ 특수 줄 → 고르는 화면 + 한마디 (멈출 이유 판정 auto_stop_reason도 따로)
## ④ 멈춤 ④ 돈 모자람 (돈 = 두 번 값 → 두 번 돌고 멈춤) / ⑤ 다시 누름 → 고르는 화면 + 한마디, 스위치 꺼짐
## ⑤ en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_setting_auto.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_setting_auto.json"
const TEST_SETTINGS := "user://test_setting_auto_settings.cfg"
const PART := "cargo_box"
const SEED := 103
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
	Prefs.set_value("ui/reduce_motion", true)   # 줄 공개·등급업 연출을 바로 (멈춤 판정만 봄)
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG)
	m.screen.enter_full()
	await _frames(3)
	Engine.time_scale = 0.0   # 배송 굴리기 없음 → rng는 돌리기만
	m.rng.seed = SEED
	await Walk.open_tab(self, m, "tuning", PART)   # 튜닝숍 적재함 탭 (진짜 클릭)
	await _frames(3)
	print("    튜닝숍 탭 %s, 세팅 보임 %s, 고른 부품 %s" % [m.panel.current_tab(), m.panel.setting.is_visible_in_tree(), m.panel.setting.selected])
	await _speed()
	_report("① [자동 돌리기] 스위치 (기본 꺼짐, 돈 모자라면 못 켬), 0.15초쯤마다 돌림·'자동 돌리기 · N번', 천장 숫자 보임·오름")
	await _up()
	_report("② 등급업 (천장)에서 멈춤 → 등급업 글·고르는 화면 (지금 줄 그대로), 스위치 꺼짐")
	await _better_special()
	_report("③ 더 좋은 결과·특수 줄에서 멈춤 (판정 auto_stop_reason) → 고르는 화면 + 한마디")
	await _money_off()
	_report("④ 돈 모자람 (두 번 값 → 두 번)·다시 누름에서 멈춤 → 고르는 화면 + 한마디, 스위치 꺼짐")
	await _en()
	_report("⑤ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 준비: 적재함을 grade로, 지금 줄 = 그 등급에서 시간당 수익이 가장 높은 줄 묶음 (새 결과가 더 좋을 수 없게), 고르는 중 없음, 천장 카운터
func _prepare(grade: int, counter := 0) -> void:
	var s = m.state
	var b = m.balance
	var p: Dictionary = s.truck(0).part(PART)
	p["grade"] = grade
	p["pending"] = null
	p["counters"][grade] = counter
	var ops: Array = Setting.option_chances(b, PART, grade, s, false).keys()
	var n := Setting.line_count(b, grade)
	var best := []
	var best_v := -INF
	for combo: Array in _combos(ops, n):
		p["lines"] = combo.map(func(o): return { "option": o, "grade": grade })
		var v: float = Setting.income_gain(s, b, 0, PART)["now"]
		if v > best_v:
			best_v = v
			best = p["lines"]
	p["lines"] = best
	print("    준비: 적재함 %s등급, 줄 %s (시간당 +%.1f%%), 천장 %d" % [grade, best.map(func(l): return l["option"]), best_v * 100.0, counter])


## 순서 없는 n개 고르기 (같은 것 여러 번 됨)
func _combos(ops: Array, n: int, from := 0) -> Array:
	if n == 0:
		return [[]]
	var out := []
	for k in range(from, ops.size()):
		for rest: Array in _combos(ops, n - 1, k):
			out.append([ops[k]] + rest)
	return out


func _switch() -> void:
	Walk.click(self, m.panel.setting.auto_button.get_global_rect().get_center())


## 스위치를 켜고 멈출 때까지 (진짜 프레임, 최대 sec초)
func _run_auto(sec := 10.0) -> void:
	var n0: int = m.auto_stops.size()
	_switch()
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while m.auto_stops.size() == n0 and Time.get_ticks_msec() < end:
		await process_frame
	await _frames(3)


func _speed() -> void:
	var st = m.panel.setting
	var s = m.state
	var b = m.balance
	var top := Setting.max_grade(b)
	_prepare(1)
	var cost := Setting.roll_cost(b, 1, s)
	s.money = cost - 1
	await _frames(3)
	_check(not st.auto_button.button_pressed and st.auto_button.is_visible_in_tree() and st.auto_button.disabled and st.auto_button.text == "자동 돌리기",
			"돈 모자람: 스위치 눌림 %s 보임 %s 꺼짐 %s 글 '%s'" % [st.auto_button.button_pressed, st.auto_button.is_visible_in_tree(), st.auto_button.disabled, st.auto_button.text])
	s.money = cost * 1000
	await _frames(3)
	var below: bool = st.auto_button.get_global_rect().position.y >= st.roll_button.get_global_rect().end.y - 1.0
	_check(not st.auto_button.disabled and below, "돈 됨: 스위치 꺼짐 %s, [돌리기] 아래 %s" % [st.auto_button.disabled, below])
	_switch()
	var ups := []
	var texts := []
	var end := Time.get_ticks_msec() + 1300
	while Time.get_ticks_msec() < end and m.auto_stops.is_empty():
		await process_frame
		if not ups.has(st._up.text) and st._ceil_row.is_visible_in_tree():
			ups.append(st._up.text)
		if not texts.has(st.auto_button.text):
			texts.append(st.auto_button.text)
	var running: bool = st.auto_button.button_pressed and m.auto_stops.is_empty()
	_switch()   # 끔
	await _frames(10)
	var log: Array = m.auto_log
	var gaps := []
	for k in range(1, log.size()):
		gaps.append(log[k][0] - log[k - 1][0])
	gaps.sort()
	var mid: int = gaps[gaps.size() / 2] if not gaps.is_empty() else -1
	print("    1.3초에 %d번 (사이 가운데 %dms), 천장 글 %s, 스위치 글 %s, 멈춤 %s" % [log.size(), mid, ups, texts, m.auto_stops])
	_check(running and log.size() >= 6 and absi(mid - roundi(Feel.SETTING_AUTO_SECONDS * 1000.0)) <= 40, "돌림 %s %d번 사이 %dms" % [running, log.size(), mid])
	_check(ups.size() >= 5 and texts.any(func(x): return x.begins_with("자동 돌리기 · ")), "천장 글 %s / 스위치 글 %s" % [ups, texts])
	_check(top > 1, "준비: 최고 등급 %d" % top)


func _up() -> void:
	var st = m.panel.setting
	var s = m.state
	var b = m.balance
	var cap := Setting.ceiling(b, 1)
	_prepare(1, cap - 3)
	var lines_before: Array = s.truck(0).part(PART)["lines"].duplicate(true)
	s.money = Setting.roll_cost(b, 1, s) * 100
	await _frames(3)
	await _run_auto()
	var stop: Array = m.auto_stops[-1]
	var p: Dictionary = s.truck(0).part(PART)
	print("    멈춤 %s, 고르는 중 %s등급, 지금 %s등급, 글 '%s'" % [stop, p["pending"]["grade"] if p["pending"] != null else null, p["grade"], st.result_text()])
	_check(stop[0] == "up" and stop[1] <= 3 and p["pending"] != null and p["pending"]["grade"] == 2 and p["grade"] == 1 and p["lines"] == lines_before,
			"멈춤 %s, 고르는 중 %s, 지금 등급 %d·줄 그대로 %s" % [stop, p["pending"], p["grade"], p["lines"] == lines_before])
	_check(st._choose.is_visible_in_tree() and not st.auto_button.button_pressed and st.result_text().contains(st.grade_name(2)),
			"고르는 화면 %s 스위치 %s 글 '%s'" % [st._choose.is_visible_in_tree(), st.auto_button.button_pressed, st.result_text()])
	Setting.choose(s, 0, PART, false)


func _better_special() -> void:
	var st = m.panel.setting
	var s = m.state
	var b = m.balance
	var p: Dictionary = s.truck(0).part(PART)
	# 실제로: 지금 줄 없음 (순정 1등급) → 첫 결과가 거의 늘 더 좋음
	_prepare(1)
	p["lines"] = []
	s.money = Setting.roll_cost(b, 1, s) * 100
	await _frames(3)
	await _run_auto()
	var stop: Array = m.auto_stops[-1]
	var gain := Setting.income_gain(s, b, 0, PART)
	print("    줄 없음에서 멈춤 %s, 수익 %s, 글 '%s'" % [stop, gain, st.result_text()])
	_check(stop[0] in ["better", "special", "up"] and p["pending"] != null and p["lines"].is_empty() and st._choose.is_visible_in_tree(),
			"멈춤 %s 고르는 중 %s 줄 %s" % [stop, p["pending"], p["lines"]])
	if stop[0] == "better":
		_check(gain["new"] > gain["now"] and st.result_text() == "%d번 돌려 더 좋은 결과가 나왔어요" % stop[1], "더 좋음: 수익 %s 글 '%s'" % [gain, st.result_text()])
	Setting.choose(s, 0, PART, false)
	# 판정만: 특수 줄 / 더 좋음 / 같음 / 등급업
	var top := Setting.max_grade(b)
	_prepare(top)
	var specials: Array = Setting.option_chances(b, PART, top, s, true).keys().filter(func(o): return Setting.is_special(b, o))
	var plain: Array = p["lines"].duplicate(true)
	p["pending"] = { "grade": top, "lines": plain.duplicate(true), "graduation": {} }
	var same: String = m.auto_stop_reason(0, PART, { "grade_up": false })
	var special := "-"
	if not specials.is_empty():
		var lines := plain.duplicate(true)
		lines[0] = { "option": specials[0], "grade": top }
		p["pending"] = { "grade": top, "lines": lines, "graduation": {} }
		special = m.auto_stop_reason(0, PART, { "grade_up": false })
	p["pending"] = { "grade": top, "lines": plain.duplicate(true), "graduation": {} }
	p["lines"] = []
	var better: String = m.auto_stop_reason(0, PART, { "grade_up": false })
	var up: String = m.auto_stop_reason(0, PART, { "grade_up": true })
	print("    판정: 같음 '%s' 특수(%s) '%s' 더 좋음 '%s' 등급업 '%s'" % [same, specials.slice(0, 1), special, better, up])
	_check(same == "" and better == "better" and up == "up" and (special == "special" or specials.is_empty()), "판정 같음 '%s' 특수 '%s' 더 좋음 '%s' 등급업 '%s'" % [same, special, better, up])
	_check(not specials.is_empty(), "준비: %s 최고 등급에 특수 옵션이 없음" % PART)
	p["pending"] = null
	p["lines"] = plain


func _money_off() -> void:
	var st = m.panel.setting
	var s = m.state
	var b = m.balance
	var top := Setting.max_grade(b)
	var p: Dictionary = s.truck(0).part(PART)
	var cost := Setting.roll_cost(b, top, s)
	var money_ok := false
	var off_ok := false
	for k in 4:   # 특수 줄이 먼저 나오면 다시
		_prepare(top)
		var lines_before: Array = p["lines"].duplicate(true)
		s.money = cost * 2 + 7
		await _frames(3)
		await _run_auto()
		var stop: Array = m.auto_stops[-1]
		print("    돈 두 번 값: 멈춤 %s 남은 돈 %d 글 '%s'" % [stop, s.money, st.result_text()])
		if stop[0] == "money":
			money_ok = stop[1] == 2 and s.money == 7 and p["pending"] != null and p["lines"] == lines_before and st._choose.is_visible_in_tree() \
					and not st.auto_button.button_pressed and st.result_text() == "2번 돌리고 돈이 모자라 멈췄어요" and st.auto_button.disabled
			break
		Setting.choose(s, 0, PART, false)
	Setting.choose(s, 0, PART, false)
	for k in 4:
		_prepare(top)
		s.money = cost * 1000
		await _frames(3)
		var n0: int = m.auto_stops.size()
		_switch()
		var end := Time.get_ticks_msec() + 500
		while Time.get_ticks_msec() < end and m.auto_stops.size() == n0:
			await process_frame
		if m.auto_stops.size() == n0:
			_switch()   # 다시 누름
			var end2 := Time.get_ticks_msec() + 1000
			while Time.get_ticks_msec() < end2 and m.auto_stops.size() == n0:
				await process_frame
		await _frames(3)
		var stop: Array = m.auto_stops[-1]
		print("    다시 누름: 멈춤 %s 글 '%s'" % [stop, st.result_text()])
		if stop[0] == "off":
			off_ok = stop[1] >= 2 and p["pending"] != null and st._choose.is_visible_in_tree() and not st.auto_button.button_pressed \
					and st.result_text() == "%d번 돌리고 멈췄어요" % stop[1] and not st.auto_button.disabled
			break
		Setting.choose(s, 0, PART, false)
	_check(money_ok and off_ok, "돈 모자람 %s / 다시 누름 %s (기록 %s)" % [money_ok, off_ok, m.auto_stops])
	Setting.choose(s, 0, PART, false)


func _en() -> void:
	var st = m.panel.setting
	TranslationServer.set_locale("en")
	await _frames(2)
	var texts := [st.auto_button.text]
	for why: String in ["better", "special", "money", "off"]:
		texts.append(tr("SETTING_AUTO_STOP_" + why.to_upper()) % 3)
	texts.append(tr("SETTING_AUTO_COUNT") % 3)
	print("    en: %s" % [texts])
	for x: String in texts:
		_check(_hangul.search(x) == null and not x.contains("SETTING_"), "en 글 '%s'" % x)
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
