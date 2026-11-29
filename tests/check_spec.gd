## v11 U66 트럭 스펙 판 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 14"). 진짜 게임 화면(main.tscn)에 진짜 마우스·키.
## ① 열고 닫기: 큰 운전 화면 트럭 위 마우스 → 옅은 테두리 (side.hover_truck), 트럭 누르기 → 판, 다시 누르기·판 밖 누르기·Esc·마을로 가기 → 닫힘
## ② 값 = 계산 함수 (능력치 상하차 10 + 사이드 스텝 상하차 줄 + 방향제 잡옵 + 이동 속도·오버부스트·전체 운임 줄): 상하차 속도 = Trip.unload_cut "+N%" (v11 U80: 막대·"/ 80%" 없음),
##    나눔 = 능력치·줄·방향제, 이동 속도 = Setting.total speed, 운임 = fare_all + 노선 운임, 적재 = Trip.lap_cargo, 0인 합계 (기름값·정비비) 줄 없음,
##    한 바퀴 = Trip.avg_lap_seconds 이고 싣기 + 달리기 + 정차 (+ 돌발) 합과 같음, 시간당 = Power.of (왼쪽 위 판은 v11 U83부터 회사 합 main.company_hourly, 트럭 여럿이면 "전체 시간당")
## ③ 80% 이상: "싣기·정차 0초!" (값·글 = 튜닝숍 상하차 막대의 0초 색), 값은 80%에서 안 자름 (v11 U80)
## ④ 다른 탈것: 판을 연 채 위쪽 탈것 고르기로 2호차 → 판이 그대로 열려 있고 제목·값이 2호차 (능력치 상하차 0)
## ⑤ 세팅 줄 잡옵 글에 짝 효과 값: "실내 방향제 향 개선 (상하차 +N%)" (N = Setting.option_value)
## ⑥ 960×540·1440×810 × ko·en: 판이 캔버스 안, 위 버튼 ([지도]·음표·[설정]·[작게])·탈것 고르기 버튼·왼쪽 위 판·라디오 판과 안 겹침, 줄 글끼리 안 겹침. en 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_spec.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_spec.json"
const TEST_SETTINGS := "user://test_spec_settings.cfg"
const SIZES := [Vector2i(960, 540), Vector2i(1440, 810)]

var m: Node
var big := Vector2i(960, 540)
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
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else big)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	_prep()
	await _drive()
	await _open_close()
	_report("① 트럭 위 마우스 → 테두리, 누르기 → 판, 다시 누르기·판 밖·Esc·마을로 → 닫힘")
	await _values()
	_report("② 상하차 합계·나눔·이동 속도·운임·적재·한 바퀴 나눔·시간당 = 계산 함수 값, 0인 합계 줄 없음")
	await _zero()
	_report("③ 상하차 80% 이상: '싣기·정차 0초!' (0초 색), 값은 넘은 그대로")
	await _other()
	_report("④ 판을 연 채 탈것 고르기로 2호차 → 판 그대로, 2호차 값")
	_junk()
	_report("⑤ 세팅 줄 잡옵 글에 짝 효과 값 ('실내 방향제 향 개선 (상하차 +N%)')")
	await _places()
	_report("⑥ 960×540·1440×810 × ko·en: 판이 캔버스 안, 위 버튼·탈것 고르기·왼쪽 위 판·라디오 판과 안 겹침, en 한글·키 없음")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 준비 (메모리에서만): 대리점 + 2호차, 내 트럭 +12에 능력치 상하차 10·세팅 줄
func _prep() -> void:
	var b = m.balance
	var s = m.state
	s.money = 1000000000000
	s.rank_best = 1
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }
	s.company_stage = GameState.AGENCY
	Company.buy_helper(b, s)
	s.money = 0
	var t = s.truck(0)
	t.star = 12
	s.abilities["unload"] = 10
	_lines(t, "side_step", [["unload_speed", 2], ["junk_scent", 2]])
	_lines(t, "ecu", [["speed", 3], ["overboost", 1]])
	_lines(t, "cargo_box", [["fare_all", 2]])
	s.truck(1).star = 5


func _lines(t, part: String, lines: Array) -> void:
	var p: Dictionary = t.part(part)
	p["grade"] = 4
	p["lines"] = lines.map(func(x): return { "option": x[0], "grade": x[1] })


# ---------------- ① ----------------

func _open_close() -> void:
	var sp = m.spec_panel
	var tr_r: Rect2 = m._truck_window_rect()
	_move(tr_r.get_center())
	await _frames(2)
	var hover: bool = m.town.side.hover_truck
	_move(m.canvas_rect.position + Vector2(10, m.canvas_rect.size.y - 10))
	await _frames(2)
	var off: bool = not m.town.side.hover_truck
	_check(tr_r.size.x > 20 and hover and off, "트럭 자리 %s, 올림 %s, 벗어남 %s" % [tr_r, hover, off])
	var got := []
	Walk.click(self, tr_r.get_center())
	await _frames(2)
	got.append(["열기", sp.visible])
	Walk.click(self, m._truck_window_rect().get_center())
	await _frames(2)
	got.append(["다시 누르기", not sp.visible])
	Walk.click(self, m._truck_window_rect().get_center())
	await _frames(2)
	Walk.click(self, m.canvas_rect.position + Vector2(20, m.canvas_rect.size.y - 20))   # 판 밖 (왼쪽 아래 땅)
	await _frames(2)
	got.append(["밖", not sp.visible and m.view == m.View.DRIVE])
	Walk.click(self, m._truck_window_rect().get_center())
	await _frames(2)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	got.append(["Esc", not sp.visible and m.view == m.View.DRIVE and m.is_full()])
	Walk.click(self, m._truck_window_rect().get_center())
	await _frames(2)
	await Walk.to_village(self, m)
	await _frames(2)
	got.append(["마을", not sp.visible])
	await _drive()
	print("    %s" % [got])
	_check(got.all(func(x): return x[1]), "%s" % [got])


# ---------------- ② ③ ----------------

func _open() -> void:
	if not m.spec_panel.visible:
		Walk.click(self, m._truck_window_rect().get_center())
		await _frames(2)


## 줄 이름 → 줄 노드 { name, value, note, bar }
func _row(name_key: String) -> Dictionary:
	for r: Dictionary in m.spec_panel.rows:
		if r["name"].text == tr(name_key):
			return r
	return {}


func _values() -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	m._pick_vehicle(0)
	await _open()
	await _frames(2)
	var cut := Trip.unload_cut(b, s, 0)
	var lines := Setting.total(b, t, "unload_speed")
	var scent := Setting.option_value(b, "junk_scent", 2)
	var u := _row("SPEC_UNLOAD")
	var bad := []
	if u.is_empty() or u["value"].text != "+" + Fmt.percent(cut) or u["bar"] != null or u["note"] == null \
			or u["note"].text != tr("SPEC_UNLOAD_NOTE") % [Fmt.percent(0.1), Fmt.percent(lines - scent), Fmt.percent(scent)]:
		bad.append("상하차 %s" % [[u["value"].text, u["bar"], u["note"].text if u["note"] != null else null] if not u.is_empty() else u])
	if cut < 0.2 or scent <= 0.0:
		bad.append("준비: 합 %s 방향제 %s" % [cut, scent])
	var want := {
		"SPEC_SPEED": "+" + Fmt.percent(Setting.total(b, t, "speed")),
		"SPEC_FARE": "+" + Fmt.percent(Setting.total(b, t, "fare_all")),
		"SPEC_CARGO": tr("SPEC_CARGO_VALUE") % Trip.lap_cargo(b, s, 0),
		"SPEC_BOOST": "+" + Fmt.percent(Setting.total(b, t, "overboost")),
		"SPEC_LAP": tr("SPEC_SECONDS") % Trip.avg_lap_seconds(b, s, 0),
		"SPEC_HOURLY": "+" + Fmt.money(Power.of(b, s, 0)),
	}
	for k: String in want:
		var r := _row(k)
		if r.is_empty() or r["value"].text != want[k]:
			bad.append("%s %s (기대 %s)" % [k, r["value"].text if not r.is_empty() else "없음", want[k]])
	for k in ["SPEC_FUEL", "SPEC_MAINT"]:
		if not _row(k).is_empty():
			bad.append("0인데 줄 %s" % k)
	var lap: Dictionary = m.spec_panel.spec["rows"].filter(func(r): return r["name"] == tr("SPEC_LAP"))[0]
	var sum: float = lap["parts"].reduce(func(a, x): return a + x, 0.0)
	if absf(sum - Trip.avg_lap_seconds(b, s, 0)) > 0.01:
		bad.append("한 바퀴 나눔 합 %s ≠ %s" % [sum, Trip.avg_lap_seconds(b, s, 0)])
	await create_timer(Feel.POWER_ROLL_SECONDS + 0.1, true, false, true).timeout   # v11 U83 회사 합이 오르면 드르륵 (벽시계)
	var hud: String = m.town._hourly_label.text
	if hud != (tr("DRIVE_HOURLY") if s.trucks.size() == 1 else tr("DRIVE_HOURLY_ALL")) % Fmt.money(m.company_hourly()):
		bad.append("왼쪽 위 판 '%s'" % hud)
	print("    판: %s" % [_texts()])
	_check(m.spec_panel.visible and m.spec_panel.title.text == tr("VEHICLE_STAR") % [tr("TRUCK_TAB_MINE"), 12] and bad.is_empty(), "%s" % [bad])


func _zero() -> void:
	var b = m.balance
	var t = m.state.truck(0)
	var keep: Array = t.part("side_step")["lines"].duplicate(true)
	_lines(t, "side_step", [["unload_speed", 4], ["unload_speed", 4], ["unload_speed", 4]])
	await _frames(2)
	var u := _row("SPEC_UNLOAD")
	var ok: bool = Trip.unload_zero(b, m.state, 0) and not u.is_empty() and u["note"] != null and u["note"].text == tr("SPEC_UNLOAD_ZERO") \
			and u["value"].get_theme_color("font_color") == Feel.COLOR_UNLOAD_ZERO and u["note"].get_theme_color("font_color") == Feel.COLOR_UNLOAD_ZERO \
			and u["bar"] == null and u["value"].text == "+" + Fmt.percent(Trip.unload_cut(b, m.state, 0)) and Trip.unload_cut(b, m.state, 0) > b.unload_zero_at
	_check(ok, "80%% 이상 %s" % [[u["value"].text, u["note"].text if u["note"] != null else null, u["bar"]] if not u.is_empty() else u])
	t.part("side_step")["lines"] = keep
	await _frames(2)


# ---------------- ④ ----------------

func _other() -> void:
	var b = m.balance
	var s = m.state
	await _open()
	await Walk.pick_vehicle(self, m, 1)
	await _frames(2)
	var sp = m.spec_panel
	var u := _row("SPEC_UNLOAD")
	var ok: bool = sp.visible and m._vehicle_now() == 1 and sp.title.text == tr("VEHICLE_STAR") % [tr("TRUCK_TAB_HELPER") % 2, 5] \
			and not u.is_empty() and u["value"].text == "+" + Fmt.percent(Trip.unload_cut(b, s, 1)) \
			and _row("SPEC_HOURLY")["value"].text == "+" + Fmt.money(Power.of(b, s, 1))
	print("    2호차: %s" % [_texts()])
	_check(ok, "열림 %s 보는 탈것 %d 제목 '%s' 상하차 %s" % [sp.visible, m._vehicle_now(), sp.title.text, u["value"].text if not u.is_empty() else ""])
	m._pick_vehicle(0)
	await _frames(2)


# ---------------- ⑤ ----------------

func _junk() -> void:
	var b = m.balance
	var st = m.panel.setting
	var bad := []
	for g in [0, 2, 4]:
		var text: String = st.line_text(b, "junk_scent", g)
		var want := "%s (%s +%s)" % [tr("SETTING_OPT_JUNK_SCENT"), tr("SETTING_PAIR_UNLOAD_SPEED"), Fmt.percent(Setting.option_value(b, "junk_scent", g))]
		if text != want or Setting.option_value(b, "junk_scent", g) <= 0.0:
			bad.append("%d: '%s' (기대 '%s')" % [g, text, want])
	var ride: String = st.line_text(b, "junk_ride", 1)
	print("    잡옵: %s / %s" % [st.line_text(b, "junk_scent", 2), ride])
	_check(st != null and bad.is_empty() and ride.contains(tr("SETTING_PAIR_SPEED")), "%s / %s" % [bad, ride])


# ---------------- ⑥ ----------------

func _places() -> void:
	var sp = m.spec_panel
	var bad := []
	for size: Vector2i in SIZES:
		big = size
		root.size = size
		await _frames(3)
		for loc in ["ko", "en"]:
			TranslationServer.set_locale(loc)
			await _drive()
			await _open()
			m.radio.visible = true
			await _frames(3)
			var r: Rect2 = sp.get_global_rect()
			var where := "%s %s" % [size, loc]
			if not sp.visible or not m.canvas_rect.encloses(r):
				bad.append("%s 판 %s 캔버스 %s" % [where, r, m.canvas_rect])
			for x in [["[지도]", m.map_button], ["음표", m.music_button], ["[설정]", m.settings_button], ["[작게]", m.small_button],
					["탈것 고르기", m.picker.button], ["왼쪽 위 판", m.town.hud_plate], ["라디오 판", m.radio]]:
				if x[1].is_visible_in_tree() and r.intersects(x[1].get_global_rect()):
					bad.append("%s %s %s ↔ 판 %s" % [where, x[0], x[1].get_global_rect(), r])
			for row: Dictionary in sp.rows:   # 이름·값 글이 한 줄에서 안 겹침
				if row["name"].get_global_rect().intersects(row["value"].get_global_rect()):
					bad.append("%s 줄 '%s' ↔ '%s'" % [where, row["name"].text, row["value"].text])
			if loc == "en":
				var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
				for t: String in _texts():
					if _hangul.search(t) or key.search(t):
						bad.append("%s 글 '%s'" % [where, t])
				print("    en: %s" % [_texts()])
			print("    %s: 판 %s 라디오 %s 왼쪽 위 판 %s" % [where, r, m.radio.get_global_rect(), m.town.hud_plate.get_global_rect()])
			m.radio.visible = false
	TranslationServer.set_locale("ko")
	big = SIZES[0]
	root.size = big
	await _drive()
	_check(bad.is_empty(), "%s" % [bad])


# ---------------- 도우미 ----------------

func _texts() -> Array:
	var out: Array = [m.spec_panel.title.text]
	for r: Dictionary in m.spec_panel.rows:
		out.append("%s %s" % [r["name"].text, r["value"].text])
		if r["note"] != null:
			out.append(r["note"].text)
	return out


func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(1)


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
