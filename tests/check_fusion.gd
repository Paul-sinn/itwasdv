## v11 U114 부품 합성 화면 (docs/PROTOTYPE_V11.md 다듬기 27 U114, 계산 = C65 Gear). 진짜 게임 화면 (main.tscn), 새 저장.
## ① 튜닝숍 적재함 탭 맨 위 "부품 등급" 칸: 스트리트 2개 → "부품 등급 스트리트 · 기본 적재량 +N", "스트리트 2/3", [합성] 꺼짐 → 1개 더 → [합성] 켜짐 →
##    [합성] (pressed) → 부품함 "스포츠 1/3", 제목 스포츠, 합성 연출 시작 + 가게 대화창 "스포츠 적재함! … · 시간당 +$N" (fused 알림), 그 아래 "옵션 등급" 머리,
##    다음 바퀴 적재량 (Trip.lap_cargo) 이 늘어남
## ② [모두 합성]: 적재함·ECU 스트리트 3개씩 → 둘 다 합성 ("합성 2번"), [자동 합성] 켜면 모인 것이 바로 합성, [찾기] → 찾는 부품 = 그 부품 ("찾는 중")
## ③ 드랍 (part_drop, 켜 둔 동안): 다음에 보이는 트럭이 배달한 집에서 부품 아이콘이 트럭 지붕으로 (옆 화면 그림). 작은 창 = 아이콘만 (글 없음), 큰 화면 = 트럭 위 짧은 글
## ④ 합성할 수 있으면 왼쪽 위 판 부품 아이콘 + 마을 튜닝숍 간판 점, 합성하면 꺼짐
## ⑤ 다시 켰을 때 꺼 둔 동안 모인 부품 한 줄 (Trip.apply_offline "gear")
## ⑥ 새 판 첫 합성 안내: 첫 세팅 돌리기 할 일을 끝내면 확정 지급 (스트리트 적재함 3개, 알림 한 줄) → 할 일 줄 "첫 부품 합성", 합성하면 그 할 일이 끝남
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_fusion.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Gear = preload("res://scripts/core/gear.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_fusion.json"
const TEST_SETTINGS := "user://test_fusion_settings.cfg"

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
	await _launch()
	var b = m.balance
	var s = m.state
	var st = m.panel.setting

	# ① 한 부품 합성
	_bag(s, "cargo_box", [0, 2, 0, 0, 0])
	var cargo0: float = Trip.cargo(b, s, 0)   # 다음 바퀴 평균 적재량 (이번 바퀴에 실은 건수 lap_cargo는 그대로)
	await _shop("cargo_box")
	var t1: String = st.gear_title.text
	var bag1: String = st.gear_bag.text
	var off1: bool = st.fuse_button.disabled
	_bag(s, "cargo_box", [0, 3, 0, 0, 0])
	await _frames(2)
	var on1: bool = not st.fuse_button.disabled
	var shown0: int = st.fuses_shown.size()
	st.fuse_button.pressed.emit()
	await _frames(3)
	var cargo1: float = Trip.cargo(b, s, 0)
	var fx: Array = st.fuses_shown.slice(shown0)
	print("    적재함 스트리트 2개: 제목 '%s', 부품함 '%s', [합성] 꺼짐 %s → 3개 [합성] 켜짐 %s → 합성: 제목 '%s', 부품함 '%s', 한마디 %s, 대화창 '%s', 머리 '%s' %s, 바퀴 적재량 %.2f → %.2f" % [
			t1, bag1, off1, on1, st.gear_title.text, st.gear_bag.text, fx, st.result_text(), st.option_caption.text, st.option_caption.visible, cargo0, cargo1])
	_check(t1 == tr("GEAR_TITLE") % st.grade_name(1) + " · " + st.gear_stat_text(b, "cargo_box", 1) and bag1 == "%s 2/%d" % [st.grade_name(1), b.fusion_fuse_n] and off1 and on1,
			"합성 전 '%s' '%s' %s %s" % [t1, bag1, off1, on1])
	_check(Gear.count(s, "cargo_box", 2) == 1 and Gear.level(s, "cargo_box") == 2 and st.gear_bag.text == "%s 1/%d" % [st.grade_name(2), b.fusion_fuse_n]
			and st.gear_title.text.contains(st.grade_name(2)), "합성 뒤 '%s' '%s'" % [st.gear_title.text, st.gear_bag.text])
	_check(fx.size() == 1 and fx[0][1] == 2 and fx[0][3] >= 0 and String(fx[0][2]).begins_with("%s %s!" % [st.grade_name(2), st.part_name("cargo_box")]) and st.result_text() == fx[0][2],
			"한마디·연출 %s / '%s'" % [fx, st.result_text()])
	_check(st.option_caption.visible and st.option_caption.text == tr("GEAR_OPTION_CAPTION") and cargo1 > cargo0, "옵션 머리·적재량 %s %.2f → %.2f" % [st.option_caption.visible, cargo0, cargo1])
	_report("① 튜닝숍 부품 등급 칸: 2/3 → 3개면 [합성] → 스포츠 1/3, 연출 + \"스포츠 적재함! …\", 옵션 등급 머리, 다음 바퀴 적재량 늘어남")

	# ② 모두 합성·자동 합성·찾기
	await _fx_done(st)   # 연출 끝 (그동안 버튼 꺼짐)
	_bag(s, "cargo_box", [0, 3, 0, 0, 0])
	_bag(s, "ecu", [0, 3, 0, 0, 0])
	await _frames(2)
	var all_on: bool = not st.fuse_all_button.disabled
	shown0 = st.fuses_shown.size()
	st.fuse_all_button.pressed.emit()
	await _frames(3)
	var many: Array = st.fuses_shown.slice(shown0)
	print("    [모두 합성] 켜짐 %s → 적재함 %d·ECU %d (스포츠), 한마디 %s" % [all_on, Gear.count(s, "cargo_box", 2), Gear.count(s, "ecu", 2), many])
	_check(all_on and Gear.count(s, "cargo_box", 2) == 1 and Gear.count(s, "ecu", 2) == 1 and many.size() == 1 and String(many[0][2]).begins_with((tr("GEAR_FUSED_MANY") % [2, "$"]).split("$")[0]),
			"모두 합성 %s %s" % [all_on, many])
	await _fx_done(st)
	_bag(s, "cargo_box", [0, 3, 1, 0, 0])
	st.gear_auto_button.toggled.emit(true)
	await _frames(3)
	var auto_ok: bool = s.gear_auto and Gear.count(s, "cargo_box", 1) == 0 and Gear.count(s, "cargo_box", 2) == 2 and st.gear_auto_button.button_pressed
	st.gear_auto_button.toggled.emit(false)
	await _frames(2)
	s.truck(0).star = maxi(s.truck(0).star, Setting.unlock_star(b, "ecu"))   # 준비: ECU 탭이 열리게
	m.panel.show_tab("ecu")
	await _frames(2)
	var want0: String = Gear.wanted(b, s)
	var want_text0: String = st.wanted_button.text
	st.wanted_button.pressed.emit()
	await _frames(2)
	print("    [자동 합성] 켬 → 바로 합성 %s / [찾기] ECU: 찾는 부품 %s → %s, 버튼 '%s' → '%s' (꺼짐 %s)" % [auto_ok, want0, Gear.wanted(b, s), want_text0, st.wanted_button.text, st.wanted_button.disabled])
	_check(auto_ok and not s.gear_auto, "자동 합성 %s %s" % [auto_ok, s.gear_auto])
	_check(want0 == "cargo_box" and Gear.wanted(b, s) == "ecu" and want_text0 == tr("GEAR_WANTED_OFF") and st.wanted_button.text == tr("GEAR_WANTED_ON") and st.wanted_button.disabled,
			"찾기 %s → %s '%s' → '%s'" % [want0, Gear.wanted(b, s), want_text0, st.wanted_button.text])
	_report("② [모두 합성] (두 부품), [자동 합성] 켜면 바로 합성, [찾기] → 찾는 부품 \"찾는 중\"")

	# ③ 드랍: 다음 배달한 집에서 아이콘 → 트럭 (작은 창 = 아이콘만, 큰 화면 = 짧은 글도)
	m.back_button.pressed.emit()
	await _frames(2)
	m.back_button.pressed.emit()
	await _frames(3)
	var rows := []
	for small: bool in [false, true]:
		if small:
			await Walk.to_small(self, m)
			await _frames(3)
		var town = m.town
		var side = town.side
		var floats0: Array = town.payouts().map(func(l): return l.text)
		town.drop_part("cargo_box", 1, tr("GEAR_DROP_TEXT") % [st.grade_name(1), st.part_name("cargo_box")])
		town.show_payout(100, "normal", false, 0)
		var seen := []
		for k in roundi(Feel.GEAR_POP_SECONDS * 60.0):
			side._process(1.0 / 60.0)
			side.queue_redraw()
			await process_frame
			if not side.pops_shown.is_empty():
				seen.append(side.pops_shown[0][2].get_center())
		var texts: Array = town.payouts().map(func(l): return l.text).filter(func(x): return not floats0.has(x) and x.contains(st.part_name("cargo_box")))
		var tr_top: float = side.truck_rect().position.y
		rows.append(["작은 창" if small else "큰 화면", seen.size(), seen.slice(0, 1) + seen.slice(-1), texts])
		_check(seen.size() >= 10 and seen[-1].y <= tr_top + 2.0 and seen.any(func(p): return p.y < tr_top - 4.0) and (texts.is_empty() if small else texts.size() == 1),
				"%s 아이콘 %d프레임 %s, 글 %s (트럭 위 %.0f)" % [rows[-1][0], seen.size(), rows[-1][2], texts, tr_top])
	for r in rows:
		print("    드랍 %s: 아이콘 그린 프레임 %d, 처음·끝 자리 %s, 트럭 위 글 %s" % r)
	_report("③ 드랍: 다음 배달 집 → 트럭 지붕으로 부품 아이콘 (옆 화면), 작은 창은 아이콘만, 큰 화면은 짧은 글")

	# ④ 점: 합성할 수 있으면 왼쪽 위 판 부품 아이콘·마을 튜닝숍 간판 점
	Walk.tap_small(self, m)
	await _frames(3)
	_bag(s, "tire", [0, 0, 0, 0, 0])
	_bag(s, "cargo_box", [0, 3, 0, 0, 0])
	_bag(s, "ecu", [0, 0, 1, 0, 0])
	await _frames(2)
	var dot_on: bool = m.town.gear_dot.visible and m.town.gear_dot.part == "cargo_box"
	m.to_village_button.pressed.emit()
	await _frames(3)
	var sign_on: bool = m.village.tuning_dot != null and m.village.tuning_dot.visible
	Gear.fuse_all(b, s)
	await _frames(2)
	var sign_off: bool = not m.village.tuning_dot.visible
	m.back_button.pressed.emit()
	await _frames(3)
	var dot_off: bool = not m.town.gear_dot.visible
	print("    합성할 수 있음 → 판 아이콘 %s, 간판 점 %s / 합성 뒤 → 판 꺼짐 %s, 간판 꺼짐 %s" % [dot_on, sign_on, dot_off, sign_off])
	_check(dot_on and sign_on and dot_off and sign_off, "점 %s %s %s %s" % [dot_on, sign_on, dot_off, sign_off])
	_report("④ 합성할 수 있으면 왼쪽 위 판 부품 아이콘 + 마을 튜닝숍 간판 점, 합성하면 꺼짐")

	# ⑤ 꺼 둔 동안 모인 부품 한 줄
	s.gear_gift = true
	var rep: Dictionary = Trip.apply_offline(s, b, 3.0 * 3600.0)
	rep["away_seconds"] = 3.0 * 3600.0
	m.offline_report = rep
	var lines: PackedStringArray = m._offline_lines()
	var got: Dictionary = rep.get("gear", {})
	var want_line: String = tr("RETURN_GEAR") % int(got.get("count", 0))
	print("    꺼 둔 3시간: gear %s → 요약 '%s'" % [got, lines[1].replace("\n", " / ") if lines.size() > 1 else lines])
	_check(int(got.get("count", 0)) > 0 and lines.size() > 1 and lines[1].contains(want_line), "꺼 둔 동안 %s %s" % [got, lines])
	m.offline_report = {}
	_report("⑤ 다시 켰을 때 꺼 둔 동안 모인 부품 한 줄")

	# ⑥ 새 판 첫 합성 안내
	_drop()
	await _launch()
	b = m.balance
	s = m.state
	st = m.panel.setting
	var at: int = b.quests.map(func(q): return q["id"]).find("first_setting")
	s.quest_index = at   # 첫 세팅 돌리기 차례에서 한 번 돌린 것으로 (돌리기 화면은 check_setting)
	s.setting_rolls = maxi(s.setting_rolls, 1)
	Quest.check(s, b)
	await _frames(3)
	var bag6 := Gear.count(s, "cargo_box", 1)
	var line6: String = m.town._quest_label.text
	var gift_head: String = tr("NOTICE_GEAR_GIFT").get_slice("%", 0)
	var t6 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t6 < 20000 and not m.town.notices_shown.any(func(x): return String(x).begins_with(gift_head)):   # 할 일 끝 알림 다음 차례
		await process_frame
	var notes6: Array = m.town.notices_shown.filter(func(x): return String(x).begins_with(gift_head))
	print("    첫 세팅 돌리기 끝: 스트리트 적재함 %d개, 할 일 줄 '%s', 알림 %s" % [bag6, line6, notes6])
	await _shop("cargo_box")
	st.fuse_button.pressed.emit()
	await _frames(3)
	var done6: bool = Quest.current(b, s).get("id", "") != "fuse_first"
	print("    합성 → 할 일 '%s' (fuse_first 끝 %s), 합성 수 %d" % [Quest.current(b, s).get("id", ""), done6, s.fusions])
	_check(bag6 == b.fusion_gift["n"] and line6.contains(Fmt.quest_name("fuse_first")) and not notes6.is_empty() and done6 and s.fusions == 1,
			"첫 합성 안내 %d '%s' %s %s" % [bag6, line6, notes6, done6])
	_report("⑥ 새 판: 첫 세팅 돌리기 끝 → 스트리트 적재함 3개 + 알림 → 할 일 줄 \"첫 부품 합성\" → 합성하면 끝")

	# ⑦ 부품 등급 칸이 생겨도 [돌리기]는 스크롤 없이 보임 (진짜 창 녹화에서 판 밖으로 밀린 것을 봄). 새 판 = 잠긴 부품 안내 줄이 있는 때
	_drop()
	await _launch()
	st = m.panel.setting
	var cargo: Dictionary = m.state.truck(0).part("cargo_box")   # 가장 긴 때: 레이싱 줄 3개 (확률 목록 3줄) + 잠긴 부품 안내 (record_drive --tuning과 같은 준비)
	cargo["grade"] = 3
	cargo["lines"] = [["speed", 3], ["fuel_cut", 2], ["junk_radio", 2]].map(func(l): return { "option": l[0], "grade": l[1] })
	cargo["pending"] = null
	for big: Vector2i in [Vector2i(960, 540), Vector2i(1440, 810), Vector2i(1920, 1080)]:
		root.size = big
		await _frames(3)
		await _shop("cargo_box")
		await _frames(3)
		var sc: ScrollContainer = m.panel._scroll
		var view := sc.get_global_rect()
		var roll: Rect2 = st.roll_button.get_global_rect()
		var auto: Rect2 = st.auto_button.get_global_rect()   # [자동 돌리기]도 (check_setting_auto가 진짜 클릭)
		print("    %s: 판 %s, [돌리기] %s (아래로 %.0f칸 넘침, 남은 %.0f칸), [자동 돌리기] 끝 %.0f, 스크롤 %d, 잠김 안내 %s, 부품 등급 칸 %s, 옵션 줄 %d" % [big, view, roll, maxf(0.0, roll.end.y - view.end.y), view.end.y - roll.end.y, auto.end.y, sc.scroll_vertical, st._lock_note.visible, st.gear_panel.visible, cargo["lines"].size()])
		_check(st.roll_button.is_visible_in_tree() and sc.scroll_vertical == 0 and view.encloses(roll) and view.encloses(auto), "%s [돌리기] %s·[자동 돌리기] %s 가 판 %s 밖" % [big, roll, auto, view])
	# 사이드 스텝 (상하차 막대 한 줄 더, 대리점 뒤) 960×540
	m.state.company_stage = GameState.AGENCY
	var step: Dictionary = m.state.truck(0).part("side_step")
	step["grade"] = 3
	step["lines"] = [["unload_speed", 3], ["unload_speed", 2], ["junk_scent", 2]].map(func(l): return { "option": l[0], "grade": l[1] })
	step["pending"] = null
	_bag(m.state, "side_step", [0, 2, 1, 0, 0])   # 부품함 등급 둘 (줄이 가장 긴 때)
	root.size = Vector2i(960, 540)
	await _frames(3)
	await _shop("side_step")
	await _frames(3)
	var sc7: ScrollContainer = m.panel._scroll
	var roll7: Rect2 = st.roll_button.get_global_rect()
	print("    사이드 스텝 960: [돌리기] %s, [자동 돌리기] 끝 %.0f, 판 끝 %.0f (남은 %.0f칸), 상하차 막대 %s, 부품 등급 칸 %s (높이 %.0f, 부품함 '%s')" % [roll7, st.auto_button.get_global_rect().end.y, sc7.get_global_rect().end.y, sc7.get_global_rect().end.y - roll7.end.y, st.unload.visible, st.gear_panel.visible, st.gear_panel.size.y, st.gear_bag.text])
	_check(st.roll_button.is_visible_in_tree() and sc7.scroll_vertical == 0 and sc7.get_global_rect().encloses(roll7), "사이드 스텝 [돌리기] %s 가 판 밖" % [roll7])
	_report("⑦ 큰 화면 960·1440·1920: 튜닝숍 첫 화면에서 [돌리기]가 스크롤 없이 보임 (부품 등급 칸 + 잠긴 부품 안내가 있어도)")

	_drop()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> void:
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.SIDE_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	Prefs.set_value("ui/guide", false)
	Prefs.set_value("ui/reduce_motion", false)
	await _frames(3)
	Walk.tap_small(self, m)   # 큰 화면
	await _frames(3)


func _drop() -> void:
	root.remove_child(m)
	m.free()


## 부품함 그 부품 줄을 통째로 (확인 준비)
func _bag(s, part: String, row: Array) -> void:
	s.gear_bag[part] = row.duplicate()


func _shop(part: String) -> void:
	m.open_building("tuning")
	for k in 12:
		if not m.panel.intro:
			break
		m.panel.skip_talk()
		await process_frame
	m.panel.show_tab(part)
	await _frames(3)


## 합성 연출이 끝날 때까지 (진짜 시간)
func _fx_done(st) -> void:
	var t0 := Time.get_ticks_msec()
	while not st._fuse_fx.is_empty() and Time.get_ticks_msec() - t0 < 3000:
		await process_frame
	await _frames(2)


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
