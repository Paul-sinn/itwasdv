## v4 U1 완료 기준 자동 확인: 차고 [세팅] 칸 (세팅 돌리기). 진짜 게임 화면(main.tscn)에 진짜 키·클릭을 넣어서 확인한다.
## ① 적재함·ECU, +4에서 ECU 잠김 (버튼은 이름만 + 잠김 줄 "ECU · 엔진 +5에 열려요", v9 U5), +5에서 열림
## ② 돌리기 → 돈이 roll_cost만큼 줄고 예전 것 / 새 것 고르는 박스 두 개, 돌리기 버튼은 그대로 켜짐 (v10c U9: 고르지 않고 다시 돌리기)
## ③ 새 것 / 예전 것을 고르면 줄·등급 글자가 그대로 반영
## ④ "천장 n/N"이 돌릴 때마다 오르고 등급업 뒤 새 등급 기준으로. 등급업·천장 도달 알림
## ⑤ 등급업 확률·옵션별 확률 글자 = Setting.up_chance·option_chances
## ⑥ 돈이 모자라면 버튼 꺼짐 + 모자란 금액
## ⑦ 고르는 화면에서 껐다 켜도 고르는 화면이 다시 뜸   ⑧ 돌린 직후·고른 직후 저장
## ⑨ 강화 칸의 퍼짐 확률 = Enhance.chances_for, 시간당 수입 = 세팅 반영 값
## ⑩ en에서도 탭이 뜨고 키·한글이 안 보임   ⑪ 잡옵 줄은 수치 없이 이름만, 회색
## v6-bal U1 ① ECU 오버부스트 설명에 "10" 없음 (ko·en)   ③ 적재함 한 바퀴 적재량: 21.6 → "21.6", 20 → "20"
## v11 U22 ① 등급 아이콘: 부품 제목·줄마다·고르는 박스 제목 왼쪽에 등급 색 네모 + D·C·B·A·S (줄 = 그 줄 등급 Setting.line_grade), 글자와 안 겹침
##         ② [?] → 확률 창: 등급업·천장 = 칸 글자, 줄마다 등급 = Setting.line_grade_chances, 옵션 표 = option_chances, Esc로 닫힘, 캔버스 안
##         ③ 돌린 결과 세 줄이 전부 부품 등급일 때만 반짝임 한 번 (SettingTab.all_top)
## v11 U24 ① 사이드 스텝 탭·물류센터 [기사] 능력치 상하차 줄: 상하차 속도 합계 줄 (v11 U80 이름) + 막대 = Trip.unload_cut·unload_zero (0초면 금색)
##         ② 사이드 스텝을 처음 열 때만 안내 한마디   ③ [?] 창 글자가 안 줄고(굴림 칸) 상하차 설명 줄
##         ④ 고르는 화면 줄이 "(수익 +x%)"까지 한 줄에   ⑤ 운전 화면 스티커 2배 (10칸), 로고·서로 안 겹침, 넘치면 최근 것
## 돌리는 동안 배송이 나면 돈이 바뀌어서, 확인하는 동안 게임 시간을 멈춘다 (뜸은 진짜 시간이라 그대로 지나감).
## 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_setting.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄

const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Tier = preload("res://scripts/core/tier.gd")
const Trip = preload("res://scripts/core/trip.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const UnloadBar = preload("res://scripts/ui/unload_bar.gd")
const TEST_SAVE := "user://test_town_setting.json"
const TEST_SETTINGS := "user://test_setting_settings.cfg"
const RICH := 1000000000   ## 돌리기에 넉넉한 돈
## 캔버스 안 확인용 가장 긴 줄 (U23: 노선 꼬리표 + 값 + 실제 수익, 긴 잡옵 이름)
const LONG_LINES_OLD := [{ "option": "city_fare", "grade": 3 }, { "option": "junk_scent", "grade": 2 }, { "option": "maint_cut", "grade": 2 }]
const LONG_LINES_NEW := [{ "option": "city_fare", "grade": 4 }, { "option": "fuel_cut", "grade": 3 }, { "option": "junk_radio", "grade": 3 }]
## 돌리기 결과를 고정 (④가 운에 달리지 않게: 이 seed면 등급업 전에 천장 +1을 2번 넘게 봄)
const SEED := 20261113

var fails := PackedStringArray()
var checks := 0
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")   # 아래에서 한국어 글자를 비교함 (OS 언어와 상관없이)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	Save.delete_file(TEST_SAVE)
	var b := Balance.load_file()
	var m := await _launch()
	Engine.time_scale = 0.0   # 시간이 멈추면 배송 굴리기도 없음 → 아래 돌리기만 rng를 씀
	m.rng.seed = SEED
	var p = m.panel
	var st = p.setting
	var t = m.state.truck(0)

	# ① [세팅] 칸: 적재함·ECU·타이어·휠(v7a, 창업 전 잠김)·터보(v7b, 대리점 + +10), +4에서 ECU 잠김, +5에서 열림
	await Walk.open_setting(self, m)
	await _frames(3)
	_check(p.building == "tuning" and p.current_tab() != "visit" and st.visible and not p.engine.visible, "튜닝숍인데 세팅(부품 탭)이 아님")
	for i in 4:
		_key(KEY_F4)
	await _frames(2)
	var cargo_btn: Button = st.part_buttons.get("cargo_box")
	var ecu_btn: Button = st.part_buttons.get("ecu")
	var locked_ok: bool = st.part_buttons.size() == 5 and st.part_buttons["tire"].disabled and st.part_buttons["turbo"].disabled and st.part_buttons["side_step"].disabled \
			and t.star == 4 and not cargo_btn.disabled and ecu_btn.disabled \
			and ecu_btn.text == "ECU" and st._lock_note.is_visible_in_tree() and st._lock_note.text.split("\n").has("ECU · 엔진 +5에 열려요")
	var locked_text: String = st._lock_note.text
	_key(KEY_F4)
	await _frames(2)
	_report(locked_ok and not ecu_btn.disabled and ecu_btn.text == "ECU" and not st._lock_note.text.contains("ECU"),
			"① [세팅] 칸에 '%s'·ECU, +4에서 [ECU] 꺼짐 + 잠김 줄 '%s', +5에서 '%s'(켜짐)·ECU 줄 없어짐" % [cargo_btn.text, locked_text.replace("\n", " / "), ecu_btn.text])

	# ⑤ 등급업 확률·옵션별 확률 (적재함 순정, ECU 순정)
	var prob_ok := true
	for part in ["cargo_box", "ecu"]:
		_click(st.part_buttons[part].get_global_rect().get_center())
		await _frames(3)
		prob_ok = prob_ok and st.selected == part and not st._up.text.contains("등급업") and SettingTab.up_text(b, m.state, 0, 0).contains("등급업 확률 " + Fmt.percent(Setting.up_chance(b, 0, m.state)))
		var chances := Setting.option_chances(b, part, 0, m.state)   # v9c: 지금 회사 단계 (창업 전엔 운임 두 개 빠짐)
		for op in chances:
			if not st._chances.text.contains("%s %s" % [st.option_name(op), Fmt.percent(chances[op])]):
				prob_ok = false
				print("    %s %s 확률 글자가 없음: %s" % [part, op, st._chances.text])
		prob_ok = prob_ok and not st._chances.text.contains(st.option_name("engine_guard"))   # 순정에서는 안 뽑힘
		print("    %s: %s / %s" % [part, st._up.text, st._chances.text])
	_report(prob_ok, "⑤ 등급업 확률·옵션별 확률 글자 = Setting.up_chance·option_chances (적재함·ECU 순정, 엔진 보호는 순정에서 안 보임)")

	# v6-bal U1 ① ECU: 오버부스트 설명 (줄 3개일 때 큰 화면 여러 크기에서 차고가 캔버스 안)
	var ecu_was: Dictionary = t.part("ecu").duplicate(true)
	_click(ecu_btn.get_global_rect().get_center())
	await _frames(3)
	var boost_note: String = st._effect.text
	_report(st._effect.is_visible_in_tree() and boost_note == "오버부스트: 걸리면 그 바퀴 내내 운전 속도 %s배" % Fmt.num(b.overboost_mult)
			and not boost_note.contains("10"),
			"v6-bal U1 ① ECU 오버부스트 설명 '%s' (\"10\" 없음)" % boost_note)
	t.part("ecu")["grade"] = 4
	t.part("ecu")["lines"] = ["overboost", "engine_guard", "junk_scent"]
	await _check_fits(m, "v6-bal ECU 오버부스트 설명 + 줄 3개")
	t.part("ecu").merge(ecu_was, true)

	# v6-bal U1 ③ 적재함: 한 바퀴 적재량 (소수점 있으면 한 자리, 없으면 정수)
	var cargo_was: Dictionary = t.part("cargo_box").duplicate(true)
	_click(cargo_btn.get_global_rect().get_center())
	await _frames(3)
	var cargo_texts := []
	var cargo_avgs := []
	var k: float = Setting.option_value(b, "cargo", 1)   # 스트리트 적재량 한 줄 (v7-bal: 5.5%)
	for setup in [[0, []], [1, ["cargo"]]]:   # 줄 없음 = 20건, 스트리트 적재량 한 줄
		t.part("cargo_box")["grade"] = setup[0]
		t.part("cargo_box")["lines"] = setup[1]
		await _frames(2)
		cargo_texts.append(st._effect.text)
		cargo_avgs.append(Trip.cargo(b, m.state, 0))
	t.part("cargo_box").merge(cargo_was, true)
	await _frames(2)
	# v11 C46 한 바퀴 3배: 기본 적재는 노선 stops_mult만큼 (시골 +0 = 60 + 엔진 구간 덤) → 줄 없음을 Trip.cargo로 보고, 한 줄이면 그 × (1 + 줄 값)
	var base: float = cargo_avgs[0]
	var want_cargo := base * (1.0 + k)
	_report(st._effect.is_visible_in_tree() and cargo_texts == ["한 바퀴 적재량 %s건" % Fmt.num(base, 1), "한 바퀴 적재량 %s건" % Fmt.num(want_cargo, 1)]
			and base >= 20.0 and is_equal_approx(cargo_avgs[1], want_cargo),
			"v6-bal U1 ③ 적재함 평균 적재량 %s → %s" % [cargo_avgs, cargo_texts])
	_click(cargo_btn.get_global_rect().get_center())
	await _frames(3)

	# ⑥ 돈 모자람: 버튼 꺼짐 + 모자란 금액, 눌러도 안 돌아감
	var cost0 := Setting.roll_cost(b, 0, m.state)
	m.state.money = cost0 - 1234
	await _frames(3)
	var short_ok: bool = st.roll_button.disabled and st._wait.visible and st._wait.text.begins_with(Fmt.money(1234) + " 모자람")
	_click(st.roll_button.get_global_rect().get_center())
	await _until_rolled(m)
	_report(short_ok and m.state.money == cost0 - 1234 and t.part("cargo_box")["pending"] == null,
			"⑥ 돈이 %s 모자라면 돌리기 버튼 꺼짐 + '%s', 눌러도 안 돌아감" % [Fmt.money(1234), st._wait.text])

	# ② 돌리기 → 돈 −roll_cost, 고르는 화면, 돌리기 버튼은 켜짐 (U9)  ⑧ 돌린 직후 저장
	m.state.money = RICH
	await _frames(3)
	m.suspense_scale = 0.1
	_click(st.roll_button.get_global_rect().get_center())
	await _frames(1)
	var in_suspense: bool = m.rolling and st.roll_button.disabled
	await _until_rolled(m)
	await _frames(3)
	var cp: Dictionary = t.part("cargo_box")
	_report(in_suspense and m.state.money == RICH - cost0 and cp["pending"] != null and st._choose.visible and not st.roll_button.disabled
			and not st._wait.visible,
			"② 돌리기 → 돈 −%s (roll_cost), 고르는 화면이 뜸, 돌리기 버튼은 켜짐 (U9)" % Fmt.money(RICH - m.state.money))
	var saved_roll = _saved_part("cargo_box", b)

	# ③ 새 것 고르기 → 줄·등급 글자 반영. 처음(줄 없음)도 고르는 화면에 "줄 없음"
	var first_old_text: String = st._old_lines.get_child(0).text
	var pending: Dictionary = cp["pending"].duplicate(true)
	_click(st.new_box.get_global_rect().get_center())
	await _frames(3)
	var took_ok: bool = cp["pending"] == null and cp["grade"] == pending["grade"] and cp["lines"] == pending["lines"] \
			and _shown_ok(st, b, pending["grade"], pending["lines"]) and not st._choose.visible
	var saved_choose = _saved_part("cargo_box", b)
	# 예전 것 고르기 → 그대로
	var before_grade: int = cp["grade"]
	var before_lines: Array = cp["lines"].duplicate()
	_click(st.roll_button.get_global_rect().get_center())
	await _until_rolled(m)
	await _frames(3)
	_click(st.old_box.get_global_rect().get_center())
	await _frames(3)
	var kept_ok: bool = cp["pending"] == null and cp["grade"] == before_grade and cp["lines"] == before_lines \
			and _shown_ok(st, b, before_grade, before_lines)
	_report(first_old_text == tr("SETTING_NO_LINES") and took_ok and kept_ok,
			"③ 처음 고르는 화면 예전 칸 '%s', 새 것 → %s %s, 예전 것 → 그대로 (글자: '%s' / %s)" % [
			first_old_text, st.grade_name(pending["grade"]), pending["lines"], st._grade.text, _line_texts(st._lines)])
	_report(saved_roll != null and saved_roll["pending"] != null and saved_choose != null and saved_choose["pending"] == null
			and saved_choose["lines"] == pending["lines"],
			"⑧ 돌린 직후 저장 파일에 고르기 전 상태(pending), 고른 직후 저장 파일에 고른 줄")

	# ④ 천장: 돌릴 때마다 n+1 (예전 것 고름), 등급업이 나오면 새 것을 골라 새 등급 기준 "천장 0/N"
	var ceil_ok := true
	var steps := 0
	var upgraded := false
	# 순정은 천장이 없음 (setting.ceiling 0 = 확률로만) → 스트리트에서 천장 3번 앞부터
	cp["grade"] = 1
	cp["counters"][1] = Setting.ceiling(b, 1) - 3
	await _frames(2)
	for i in Setting.ceiling(b, cp["grade"]) + 2:
		var g: int = cp["grade"]
		var n: int = cp["counters"][g]
		ceil_ok = ceil_ok and st._up.text == "%d/%d" % [n, Setting.ceiling(b, g)] and is_equal_approx(st.ceil_bar.value, 100.0 * n / Setting.ceiling(b, g))   # v11 U82 천장 = 막대 + 옆 숫자
		_click(st.roll_button.get_global_rect().get_center())
		await _until_rolled(m)
		await _frames(3)
		if cp["pending"]["grade"] > g:
			ceil_ok = ceil_ok and st.result_text().contains("등급업") and st._new_title.text.contains(tr("SETTING_GRADE_UP"))
			_click(st.new_box.get_global_rect().get_center())
			await _frames(3)
			ceil_ok = ceil_ok and st._up.text == "0/%d" % Setting.ceiling(b, g + 1)
			upgraded = true
			print("    %d번째에 등급업 → '%s'" % [i + 1, st._up.text])
			break
		ceil_ok = ceil_ok and st._up.text == "%d/%d" % [n + 1, Setting.ceiling(b, g)] and is_equal_approx(st.ceil_bar.value, 100.0 * (n + 1) / Setting.ceiling(b, g))
		steps += 1
		_click(st.old_box.get_global_rect().get_center())
		await _frames(3)
	# 천장 도달: ECU 순정 카운터를 천장 바로 앞으로 두고 돌리면 무조건 등급업 + "천장 도달" 알림
	t.part("ecu")["grade"] = 1   # 순정은 천장 없음
	t.part("ecu")["counters"][1] = Setting.ceiling(b, 1) - 1
	_click(ecu_btn.get_global_rect().get_center())
	await _frames(3)
	_click(st.roll_button.get_global_rect().get_center())
	await _until_rolled(m)
	await _frames(3)
	var pity_text: String = st.result_text()
	_report(ceil_ok and steps >= 2 and upgraded and pity_text == tr("SETTING_RESULT_PITY") % [st.grade_name(1), st.grade_name(2)],
			"④ 천장 숫자가 돌릴 때마다 +1 (%d번 확인, 2번 이상이어야 함), 등급업 뒤 새 등급 기준으로, 천장 도달 알림 '%s'" % [steps, pity_text])

	# ⑦ 고르는 화면(ECU)에서 껐다 켜도 다시 뜸
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)   # 창 닫기 = 저장
	await _close(m)
	m = await _launch()
	Engine.time_scale = 0.0
	p = m.panel
	st = p.setting
	t = m.state.truck(0)
	_report(t.part("ecu")["pending"] != null and p.building == "tuning" and p.current_tab() == "ecu" and st.selected == "ecu" and st._choose.visible,
			"⑦ 고르는 화면에서 껐다 켜도 [세팅] 칸 ECU 고르는 화면이 다시 뜸")
	_click(st.new_box.get_global_rect().get_center())
	await _frames(3)

	# ⑪ 잡옵 줄: 수치 없이 이름만. U23 줄 색 = 부품 등급 줄 금색 / 아래 줄 회색 (잡옵이어도 같은 규칙)
	var c2: Dictionary = t.part("cargo_box")
	c2["grade"] = 1
	c2["lines"] = [{ "option": "speed", "grade": 1 }, { "option": "junk_cupholder", "grade": 0 }, { "option": "junk_cupholder", "grade": 1 }]
	c2["pending"] = null
	_click(st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(3)
	var speed: Label = st._lines.get_child(0)
	var junk: Label = st._lines.get_child(1)
	var junk_top: Label = st._lines.get_child(2)
	_report(junk.text.begins_with(tr("SETTING_OPT_JUNK_CUPHOLDER")) and junk.text == _want_line(st, b, c2["lines"][1], 1) and junk.get_theme_color("font_color") == Feel.COLOR_SETTING_LINE_LOW
			and junk_top.get_theme_color("font_color") == Feel.COLOR_SETTING_LINE_TOP and junk_top.text == _want_line(st, b, c2["lines"][2], 1)
			and speed.text.begins_with("이동 속도 +%s" % Fmt.percent(Setting.option_value(b, "speed", 1))) and speed.text == _want_line(st, b, c2["lines"][0], 1)
			and speed.get_theme_color("font_color") == Feel.COLOR_SETTING_LINE_TOP,
			"⑪ U23 줄 색: 부품 등급 줄 '%s'·'%s' 금색, 아래 줄 '%s' 회색 (잡옵은 이름만 + 실제 수익)" % [speed.text, junk_top.text, junk.text])

	await _u22(m, b)
	await _u23_reveal(m)
	await _u23_more(m, b)
	await _u24(m, b)

	# 고르는 화면이 가장 길 때(레이싱 3줄 → 프로토타입 3줄, 긴 이름) 여러 창 크기에서 차고가 캔버스 안
	c2["grade"] = 3
	c2["lines"] = LONG_LINES_OLD
	c2["pending"] = { "grade": 4, "lines": LONG_LINES_NEW }   # U23 가장 긴 줄 = 꼬리표 + 값 + (수익 +N.N%)
	await _check_fits(m, "ko 고르는 화면")

	# ⑨ 강화 칸: 퍼짐 확률 = chances_for (엔진 보호 3줄), 시간당 수입 = 세팅 반영
	var ecu: Dictionary = t.part("ecu")
	ecu["grade"] = 4
	ecu["lines"] = ["engine_guard", "engine_guard", "engine_guard"]
	ecu["pending"] = null
	t.star = 20
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	var c := Enhance.chances_for(b, m.state, 0)
	var plain := GameState.new_game()   # 같은 단계, 세팅·능력치 없음
	plain.truck(0).star = t.star
	var hourly := Trip.hourly_net(b, m.state, 0)   # v11 U45 시간당
	_report(p.engine._danger.text == tr("GARAGE_DANGER") % Fmt.percent(c["destroy"]) and c["destroy"] < Enhance.chances(b, 20)["destroy"]
			and p.engine._chances_all.text == tr("GARAGE_CHANCES") % [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])]
			and p.engine._income.text.begins_with(tr("GARAGE_HOURLY") % Fmt.money(roundi(hourly))) and hourly != Trip.hourly_net(b, plain, 0),
			"⑨ 강화 칸 '%s' / '%s' (엔진만이면 퍼짐 %s), '%s' (세팅 없으면 시간당 %s)" % [
			p.engine._danger.text, p.engine._chances.text, Fmt.percent(Enhance.chances(b, 20)["destroy"]), p.engine._income.text, Fmt.count(roundi(Trip.hourly_net(b, plain, 0)))])
	await _close(m)

	# ⑩ en: 탭이 뜨고, 돌리고 고르는 동안 보이는 글자에 한글·키가 없음
	TranslationServer.set_locale("en")
	Save.delete_file(TEST_SAVE)
	m = await _launch()
	Engine.time_scale = 0.0
	p = m.panel
	st = p.setting
	m.state.money = RICH
	m.suspense_scale = 0.1
	await Walk.open_setting(self, m)
	await _frames(3)
	var texts := _visible_texts(m)
	_click(st.roll_button.get_global_rect().get_center())
	await _until_rolled(m)
	await _frames(3)
	texts.append_array(_visible_texts(m))
	var bad := texts.filter(func(x): return _hangul.search(x) != null or x.begins_with("SETTING_") or x.begins_with("GARAGE_"))
	_report(st.visible and st._choose.visible and bad.is_empty() and p.tab_buttons["cargo_box"].text == tr("SETTING_PART_CARGO_BOX") and _hangul.search(p.tab_buttons["cargo_box"].text) == null,
			"⑩ en에서도 튜닝숍 [%s] 탭이 뜨고 돌린 뒤 보이는 글자 %d개에 한글·키 없음 %s" % [p.tab_buttons["cargo_box"].text, texts.size(), bad])
	print("    en 보이는 글자: %s" % [texts])
	# v6-bal U1 ① en ECU 오버부스트 설명 (ECU는 +5에 열림)
	m.state.truck(0).star = 5
	await _frames(2)
	_click(st.part_buttons["ecu"].get_global_rect().get_center())
	await _frames(3)
	var en_note: String = st._effect.text
	_report(st._effect.is_visible_in_tree() and en_note.begins_with("Overboost") and _hangul.search(en_note) == null and not en_note.contains("10"),
			"v6-bal U1 ① en ECU 오버부스트 설명 '%s' (\"10\"·한글 없음)" % en_note)
	_click(st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(2)
	var c3: Dictionary = m.state.truck(0).part("cargo_box")
	c3["grade"] = 3
	c3["lines"] = LONG_LINES_OLD
	c3["pending"] = { "grade": 4, "lines": LONG_LINES_NEW }
	await _check_fits(m, "en 고르는 화면")
	await _close(m)

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## 큰 화면 3배 이상 창 크기(1440x810 / 1600x900 / 3440x1440 + 창 모드 크기 2개)에서 차고가 캔버스(정수배, 남는 곳 검정) 안에 들어오나
## (2배 960x540에서 넘치는 것은 check_v10a [참고])
func _check_fits(m: Node, tag: String) -> void:
	var bad := []
	for size in [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2000, 1200)]:
		root.size = size
		await _frames(4)
		var pr: Rect2 = m.panel.get_global_rect()
		if m.canvas_scale < 3 or not m.canvas_rect.encloses(pr):
			bad.append("%dx%d 차고 %s 캔버스 %s" % [size.x, size.y, pr, m.canvas_rect])
	root.size = Vector2i(1600, 900)
	await _frames(3)
	_report(bad.is_empty(), "%s: 가장 길 때 창 크기 5가지에서 차고가 캔버스 안 %s" % [tag, bad])


## 세팅 칸 글자가 그 등급·줄을 보여 주나
func _shown_ok(st, b: Balance, grade: int, lines: Array) -> bool:
	if not st._grade.text.contains(st.grade_name(grade)):
		return false
	for i in lines.size():
		if st._lines.get_child(i).text != _want_line(st, b, lines[i], grade):
			return false
	return true


## 줄 하나가 보여야 할 글자: 이름·값 (line_text) + U23 실제 수익 (line_income이 0이 아니면 " (수익 +N.N%)"). 지금 [세팅] 칸 트럭·부품 기준
func _want_line(st, b: Balance, line, grade: int) -> String:
	var text: String = st.line_text(b, Setting.line_option(line), Setting.line_grade(line, grade))
	var v := Setting.line_income(b, st._s, st.truck, st.selected, line)
	return text if v == 0.0 else text + " " + SettingTab.income_text(v)


# ---------------- v11 U22 ----------------

func _u22(m: Node, b: Balance) -> void:
	var st = m.panel.setting
	var t = m.state.truck(0)
	var cp: Dictionary = t.part("cargo_box")
	# ① 아이콘: 지금 줄 (C11 ① 뒤면 줄마다 다른 등급도), 고르는 화면 두 박스
	cp["grade"] = 3
	cp["lines"] = [{ "option": "speed", "grade": 3 }, { "option": "fuel_cut", "grade": 2 }, { "option": "junk_radio", "grade": 2 }] if _c11() else ["speed", "fuel_cut", "junk_radio"]
	cp["pending"] = null
	await _frames(3)
	var bad := []
	_icon_bad(st, st._grade, 3, bad)
	for i in cp["lines"].size():
		_icon_bad(st, st._lines.get_child(i), Setting.line_grade(cp["lines"][i], 3), bad)
	var shown := _icon_letters(st, st._lines)
	cp["pending"] = { "grade": 4, "lines": [{ "option": "speed", "grade": 4 }, { "option": "cargo", "grade": 3 }, { "option": "junk_scent", "grade": 3 }] if _c11() else ["speed", "cargo", "junk_scent"] }
	await _frames(3)
	_icon_bad(st, st._old_grade, 3, bad)
	_icon_bad(st, st._new_grade, 4, bad)
	for i in 3:
		_icon_bad(st, st._new_lines.get_child(i), Setting.line_grade(cp["pending"]["lines"][i], 4), bad)
	_report(bad.is_empty(), "U22 ① 등급 아이콘 (부품 제목·줄마다·고르는 박스): 지금 줄 %s, 새 것 %s, 글자 왼쪽·안 겹침 %s" % [shown, _icon_letters(st, st._new_lines), bad])
	_click(st.old_box.get_global_rect().get_center())
	await _frames(3)

	# ② [?] 확률 창
	var o = m.odds
	_click(st.odds_button.get_global_rect().get_center())
	await _frames(3)
	var g: int = cp["grade"]
	var want_lines := []
	for i in Setting.line_count(b, g):
		var odds: Dictionary = Setting.line_grade_chances(b, g, i)
		var ks := odds.keys()
		ks.sort()
		ks.reverse()
		want_lines.append("%d번째 줄: %s" % [i + 1, " · ".join(ks.map(func(k): return "%s %s" % [st.grade_name(k), Fmt.percent(odds[k])]))])
	var got_lines: Array = o.line_rows.filter(func(l): return l.visible).map(func(l): return l.text)
	var chances := Setting.option_chances(b, "cargo_box", g, m.state)
	var want_ops := chances.keys().map(func(op): return "%s %s" % [st.option_name(op), Fmt.percent(chances[op])])
	var got_ops := []
	for i in o.option_names.size():
		if o.option_names[i].visible:
			got_ops.append("%s %s" % [o.option_names[i].text, o.option_chances[i].text])
	var odds_ok: bool = o.visible and o.title.text == "적재함 · 레이싱 확률" and o.up_label.text.contains("등급업 확률") and o.up_label.text.ends_with(st._up.text) and got_lines == want_lines and got_ops == want_ops and m.canvas_rect.encloses(o.get_global_rect())
	print("    [?] 창: %s / %s / %s / %s" % [o.title.text, o.up_label.text, got_lines, got_ops])
	_key(KEY_ESCAPE)
	await _frames(2)
	_report(odds_ok and not o.visible and m.view == m.View.SHOP, "U22 ② [?] → 확률 창 (등급업·천장 = 칸 글자, 줄마다 등급 = line_grade_chances %s, 옵션 %d개 = option_chances), 캔버스 안, Esc로 닫힘" % [got_lines, got_ops.size()])

	# ③ 반짝임: 돌릴 때마다 세 줄이 전부 부품 등급이면 한 번 (아니면 없음)
	m.state.money = RICH
	m.suspense_scale = 0.1
	var seen := { true: 0, false: 0 }
	var spark_bad := []
	for k in 400:   # C11 ①: 세 줄 전부 부품 등급은 0.15² ≈ 2% → 둘 다 볼 때까지 (seed 고정이라 늘 같은 수)
		if k >= 12 and seen[true] > 0:
			break
		cp["grade"] = 1 if k < 4 else 3   # 1 = 두 줄 (반짝임 없음), 3 = 세 줄
		cp["pending"] = null
		m.state.money = RICH
		await _frames(2)
		var before: int = st.sparkles_shown
		_click(st.roll_button.get_global_rect().get_center())
		await _until_rolled(m)
		await _frames(2)
		var pend: Dictionary = cp["pending"]
		var top := SettingTab.all_top(pend["lines"], pend["grade"])
		var drawn: bool = st._new_grade.get_children().any(func(c): return c is SettingTab.Sparkle)
		seen[top] += 1
		if st.sparkles_shown - before != (1 if top else 0) or (top and not drawn):
			spark_bad.append("%d번째: 줄 %s 등급 %d → 반짝임 %d번 그림 %s" % [k + 1, pend["lines"], pend["grade"], st.sparkles_shown - before, drawn])
		_click(st.old_box.get_global_rect().get_center())
		await _frames(2)
	_report(spark_bad.is_empty() and seen[true] > 0 and seen[false] > 0, "U22 ③ 세 줄이 전부 부품 등급일 때만 반짝임 (전부 %d번 / 아님 %d번) %s" % [seen[true], seen[false], spark_bad.slice(0, 3)])


## U23 ① 줄 하나씩 공개: 돌린 직후 새 박스 줄이 0 → 1 → 2 → 3줄, 셋째 줄 전 사이가 더 김, 공개 중엔 [돌리기]·박스 안 눌림.
## 움직임 줄이기면 한 번에. 진짜 클릭
func _u23_reveal(m: Node) -> void:
	var st = m.panel.setting
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	var keep = Prefs.get_value("ui/reduce_motion")
	var gaps := {}
	var bad := []
	for reduce: bool in [false, true]:
		Prefs.set_value("ui/reduce_motion", reduce)
		cp["grade"] = 3
		cp["pending"] = null
		m.state.money = RICH
		m.suspense_scale = 1.0
		await _frames(2)
		_click(st.roll_button.get_global_rect().get_center())
		var counts := []   # 프레임마다 새 박스에 보이는(투명 아닌) 줄 수
		while m.rolling:   # v11 U68: 공개 중 누르기 = 건너뛰기 (check_tuning_fx)라 여기선 안 누름
			await _frames(1)
			if cp["pending"] == null:
				continue
			var n: int = st._new_lines.get_children().filter(func(l): return l.visible and l.modulate.a > 0.5).size()
			if counts.is_empty() or counts[-1] != n:
				counts.append(n)
		await _frames(1)   # 마지막 줄이 나온 프레임에 rolling이 끝나서 한 번 더
		var last: int = st._new_lines.get_children().filter(func(l): return l.visible and l.modulate.a > 0.5).size()
		if counts.is_empty() or counts[-1] != last:
			counts.append(last)
		var t: Array = st.revealed
		gaps[reduce] = [t[1] - t[0], t[2] - t[1]] if t.size() == 3 else []
		var step_ms := Feel.SETTING_FLIP_STEP * 1000.0   # v11 U68 줄 사이가 고름 (셋째 전 뜸 없음)
		if not reduce and (counts != [0, 1, 2, 3] or gaps[reduce].is_empty() or gaps[reduce].any(func(g): return g < step_ms * 0.7 or g > step_ms * 1.8)):
			bad.append("공개 줄 수 %s, 사이 ms %s" % [counts, gaps[reduce]])
		if reduce and (counts.is_empty() or counts[0] != 3):
			bad.append("움직임 줄이기: 줄 수 %s" % [counts])
		_click(st.old_box.get_global_rect().get_center())
		await _frames(2)
	Prefs.set_value("ui/reduce_motion", keep)
	m.suspense_scale = 0.1
	_report(bad.is_empty(), "U23 ①·U68 줄 하나씩 공개: 새 박스 0→1→2→3줄, 줄 사이 %s ms (고르게 약 %.0f ms), 움직임 줄이기면 한 번에 %s" % [gaps.get(false), Feel.SETTING_FLIP_STEP * 1000.0, bad])


## U23 ② 특수 옵션 번쩍 ④ 줄 옆 실제 수익 ⑤ [?] 창 설명 ③ 졸업 축하·탭 테두리·트럭 스티커 (진짜 클릭. 끝나면 다시 [세팅] 칸)
## 규칙이 아직 껍데기면(C13 ① 전: 특수가 안 뜸 / graduation이 빈 값) 그 줄은 [보류]로 찍고 넘어감
func _u23_more(m: Node, b: Balance) -> void:
	var st = m.panel.setting
	var t = m.state.truck(0)
	var cp: Dictionary = t.part("cargo_box")
	var keep = Prefs.get_value("ui/reduce_motion")
	Prefs.set_value("ui/reduce_motion", false)
	m.suspense_scale = 0.1

	# ② 레이싱 적재함을 돌려서 특수 줄이 나온 결과·안 나온 결과를 둘 다 볼 때까지: 번쩍 수 = 특수 줄 수, 번쩍 판이 켜짐
	if not Setting.option_chances(b, "cargo_box", 3, m.state).keys().any(func(op): return Setting.is_special(b, op)):
		print("[보류] U23 ② 특수 옵션 번쩍: 적재함 레이싱에 특수 옵션이 아직 안 뜸 (C13 ① 전)")
	else:
		var seen := { true: 0, false: 0 }
		var flash_bad := []
		for k in 1000:
			if seen[true] > 0 and seen[false] > 0:
				break
			cp["grade"] = 3
			cp["pending"] = null
			m.state.money = RICH
			await _frames(2)
			var before: int = m.specials_flashed
			_click(st.roll_button.get_global_rect().get_center())
			await _until_rolled(m)
			var lit: bool = m.panel._flash.color.a > 0.0
			await _frames(2)
			var n: int = cp["pending"]["lines"].filter(func(l): return Setting.is_special(b, Setting.line_option(l))).size()
			seen[n > 0] += 1
			if m.specials_flashed - before != n or (n > 0 and not lit):
				flash_bad.append("%d번째: 줄 %s → 번쩍 %d번, 판 %s" % [k + 1, cp["pending"]["lines"], m.specials_flashed - before, lit])
			_click(st.old_box.get_global_rect().get_center())
			await _frames(2)
		_report(flash_bad.is_empty() and seen[true] > 0 and seen[false] > 0,
				"U23 ② 특수 옵션 줄이 나오면 가게 화면 번쩍 (특수 나옴 %d번 / 안 나옴 %d번) %s" % [seen[true], seen[false], flash_bad.slice(0, 3)])

	# ④ 줄 옆 실제 수익: 줄마다 Setting.line_income이 0이 아니면 "(수익 +N.N%)"를 붙임 (지금 줄·고르는 두 박스)
	cp["grade"] = 3
	cp["lines"] = [{ "option": "fuel_cut", "grade": 3 }, { "option": "speed", "grade": 2 }, { "option": "junk_ride", "grade": 2 }]
	cp["pending"] = null
	await _frames(3)
	var inc_bad := []
	var with_income := 0
	for i in cp["lines"].size():
		var v := Setting.line_income(b, m.state, 0, "cargo_box", cp["lines"][i])
		var want: String = st.line_text(b, Setting.line_option(cp["lines"][i]), Setting.line_grade(cp["lines"][i], 3)) + ("" if v == 0.0 else " " + SettingTab.income_text(v))
		with_income += 1 if v != 0.0 else 0
		if st._lines.get_child(i).text != want:
			inc_bad.append("'%s' ≠ '%s'" % [st._lines.get_child(i).text, want])
	if with_income == 0:
		print("[보류] U23 ④ 줄 옆 실제 수익: line_income이 아직 다 0 (C13 ① 전). 글자는 0이면 안 붙는 것만 봄 %s" % [inc_bad])
	_report(inc_bad.is_empty(), "U23 ④ 줄 옆 실제 수익 = line_income (0이 아닌 줄 %d개): %s %s" % [with_income, _line_texts(st._lines), inc_bad])

	# ⑤ [?] 창 설명: 잡옵 짝 줄 (이 부품 잡옵 전부), 특수가 뜨면 특수 규칙 줄, 지금 단계에서 안 뜨는 옵션이 있으면 "…뜸" 줄
	var keep_stage: int = m.state.company_stage
	m.state.company_stage = 0
	_click(st.odds_button.get_global_rect().get_center())
	await _frames(3)
	var o = m.odds
	var chances := Setting.option_chances(b, "cargo_box", 3, m.state)
	var note_bad := []
	for op: String in chances:
		if Setting.option_kind(b, op) == "junk" and not o.notes.text.contains("%s → %s" % [st.option_name(op), st.option_name(Setting.junk_pair(b, op))]):
			note_bad.append("잡옵 %s 짝 없음" % op)
	var has_special: bool = chances.keys().any(func(op): return Setting.is_special(b, op))
	if has_special != o.notes.text.contains(tr("SETTING_ODDS_SPECIAL")):
		note_bad.append("특수 규칙 줄 %s" % has_special)
	var later: Array = Setting.option_chances(b, "cargo_box", 3).keys().filter(func(op): return not chances.has(op))
	for op: String in later:
		if not o.notes.text.contains(st.option_name(op)):
			note_bad.append("나중에 뜨는 %s 없음" % op)
	print("    [?] 창 설명: %s" % o.notes.text.replace("\n", " / "))
	_report(o.notes.visible and note_bad.is_empty() and not o.notes.text.contains("SETTING_"),
			"U23 ⑤ [?] 창 설명: 잡옵 짝·특수 규칙(%s)·나중에 뜨는 옵션 %s %s" % [has_special, later, note_bad])
	_key(KEY_ESCAPE)
	await _frames(2)

	# ③ 졸업: 프로토 적재함 새 줄 = 이동 속도 3줄 (다 프로토) → 고르면 축하 (반짝이) + 탭 테두리, 잡옵 3줄 → 장난 스티커. 운전 화면 짐칸 옆 스티커
	var speed3 := [{ "option": "speed", "grade": 4 }, { "option": "speed", "grade": 4 }, { "option": "speed", "grade": 4 }]
	var junk3 := [{ "option": "junk_cupholder", "grade": 4 }, { "option": "junk_cupholder", "grade": 3 }, { "option": "junk_cupholder", "grade": 3 }]
	var keep_lines: Array = cp["lines"]
	cp["grade"] = 4
	cp["lines"] = speed3
	var rules_in: bool = Setting.graduation(b, t, "cargo_box")["kind"] == "speed3"
	cp["lines"] = keep_lines
	t.stickers = []
	var frame: Panel = st._grad_frame(st.part_buttons["cargo_box"])
	var grad_bad := []
	var before_frame: bool = frame.visible
	if not rules_in:   # 축하는 못 봄. 스티커 그리기·탭 테두리는 기록(TruckState.stickers)을 직접 넣어서 봄
		print("[보류] U23 ③ 졸업 축하: Setting.graduation이 아직 빈 값 (C13 ① 전). 스티커·테두리는 기록을 직접 넣어 확인")
		t.stickers = [{ "part": "cargo_box", "kind": "speed3", "perfect": true }, { "part": "cargo_box", "kind": "junk3", "perfect": false }]
	else:
		for want: Array in [[speed3, "speed3", true, "SETTING_GRAD_PERFECT"], [junk3, "junk3", false, "SETTING_GRAD_JUNK"]]:
			cp["pending"] = _fake_pending(b, t, "cargo_box", 4, want[0])
			await _frames(3)
			var shown_before: int = m.graduations_shown.size()
			_click(st.new_box.get_global_rect().get_center())
			await _frames(3)
			var got: Array = m.graduations_shown.slice(shown_before)
			var text: String = tr(want[3]) % [st.part_name("cargo_box"), tr("SETTING_GRAD_" + String(want[1]).to_upper())]
			if got.size() != 1 or got[0]["kind"] != want[1] or got[0]["perfect"] != want[2] or st.result_text() != text:
				grad_bad.append("%s → 축하 %s, 한마디 '%s'" % [want[1], got, st.result_text()])
	await _frames(2)
	var ecu_frame: Panel = st._grad_frame(st.part_buttons["ecu"])
	if before_frame or not frame.visible or ecu_frame.visible:
		grad_bad.append("탭 테두리: 전 %s → 뒤 %s, ECU %s" % [before_frame, frame.visible, ecu_frame.visible])
	# 운전 화면 짐칸 옆 (옆 화면일 때만)
	var side = m.town.side
	if side != null:
		await Walk.to_drive(self, m)   # 가게 → 마을
		_key(KEY_ESCAPE)   # 마을 → 운전
		await _frames(3)
		var drawn: Array = side.stickers_shown.map(func(x): return [x[0], x[1]])
		if m.view != m.View.DRIVE or drawn != [["speed3", true], ["junk3", false]] or not side.stickers_shown.all(func(x): return side.truck_drawn.encloses(x[2])):
			grad_bad.append("트럭 스티커 %s (트럭 %s, 화면 %s)" % [side.stickers_shown, side.truck_drawn, m.view])
		print("    트럭 스티커: %s / 트럭 %s" % [side.stickers_shown, side.truck_drawn])
		await Walk.open_setting(self, m)
		await _frames(3)
	_report(grad_bad.is_empty(), "U23 ③ 졸업%s: 적재함 탭 금 테두리 (ECU는 없음), 운전 화면 짐칸 옆 스티커 (반짝이·장난) %s" % [
			" (이동 속도 3줄 다 프로토 → 반짝이 축하, 잡옵 3줄 → 장난 축하)" if rules_in else "", grad_bad])
	m.state.company_stage = keep_stage
	Prefs.set_value("ui/reduce_motion", keep)


## v11 U24 ①~⑤ (진짜 클릭: 부품 탭·[?]·가게 탭·고르는 박스, 휠 굴림)
func _u24(m: Node, b: Balance) -> void:
	var st = m.panel.setting
	var s: GameState = m.state
	var t = s.truck(0)
	var keep_stage: int = s.company_stage
	var keep_abilities: Dictionary = s.abilities.duplicate()
	s.company_stage = maxi(s.company_stage, GameState.AGENCY)   # 사이드 스텝은 대리점부터
	var ss: Dictionary = t.part("side_step")
	ss["grade"] = 1
	ss["lines"] = [{ "option": "unload_speed", "grade": 1 }, { "option": "speed", "grade": 0 }]
	ss["pending"] = null
	ScreenMode.save_value("first_run", "unload_guide_seen", false)   # 처음 실행처럼
	st._unload_guided = false
	await _frames(2)

	# ② 처음 안내: 사이드 스텝 탭을 처음 누르면 한마디 (settings.cfg에 적음), 다른 탭 → 다시 눌러도 안 나옴
	_click(st.part_buttons["side_step"].get_global_rect().get_center())
	await _frames(3)
	var guide: String = tr("SETTING_UNLOAD_GUIDE") % Fmt.percent(b.unload_zero_at)
	var first: String = st.result_text()
	var saved = ScreenMode.load_value("first_run", "unload_guide_seen", false)
	_click(st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(2)
	_click(st.part_buttons["side_step"].get_global_rect().get_center())
	await _frames(3)
	var second: String = st.result_text()
	_report(first == guide and saved == true and second == "" and m.panel._result.text == "",
			"U24 ② 사이드 스텝 처음 열 때 안내 '%s' (설정 파일 %s), 두 번째 '%s'" % [first, saved, second])

	# ① 합계 줄·막대 = Trip.unload_cut / unload_zero_at (보통 = 흐린 색), 0초면 "싣기·정차 0초!" 금색 + 막대 꽉
	var u = st.unload
	var bad := []
	var cut := Trip.unload_cut(b, s, 0)
	var at := Fmt.percent(b.unload_zero_at)
	var want := "상하차 속도 합계 %s / %s (%s 이상이면 싣기·정차 0초)" % [Fmt.percent(cut), at, at]   # v11 U80 이름 "상하차 속도"
	if not u.is_visible_in_tree() or u.text.text != want or Trip.unload_zero(b, s, 0) or u.text.get_theme_color("font_color") != Feel.COLOR_DIM \
			or not is_equal_approx(u.bar.value, minf(cut, b.unload_zero_at)) or not is_equal_approx(u.bar.max_value, b.unload_zero_at) \
			or u.get_index() <= st._effect.get_index() or u.get_index() >= st._ceil_row.get_index():
		bad.append("보통: '%s' (기대 '%s'), 막대 %s/%s, 자리 %d" % [u.text.text, want, u.bar.value, u.bar.max_value, u.get_index()])
	var normal_text: String = u.text.text
	# 0초: 상하차 3줄 프로토 + 능력치 상하차 최대
	ss["grade"] = 4
	ss["lines"] = [{ "option": "unload_speed", "grade": 4 }, { "option": "unload_speed", "grade": 4 }, { "option": "unload_speed", "grade": 4 }]
	s.abilities["unload"] = b.abilities["unload"]["max_points"]
	await _frames(3)
	var zero_text := "(규칙 전)"
	if not Trip.unload_zero(b, s, 0):
		print("[보류] U24 ① 0초 금색: 상하차 3줄 프로토 + 능력치 최대인데 Trip.unload_zero가 거짓 (합계 %s, C14 ① 더하기 규칙 전)" % Fmt.percent(Trip.unload_cut(b, s, 0)))
	else:
		zero_text = u.text.text
		if zero_text != "싣기·정차 0초! (상하차 속도 합계 %s)" % Fmt.percent(Trip.unload_cut(b, s, 0)) or u.text.get_theme_color("font_color") != Feel.COLOR_UNLOAD_ZERO \
				or u._fill.bg_color != Feel.COLOR_UNLOAD_ZERO or u.bar.value != u.bar.max_value:
			bad.append("0초: '%s', 색 %s, 막대 %s/%s" % [zero_text, u.text.get_theme_color("font_color"), u.bar.value, u.bar.max_value])
	# 고르는 중엔 숨김
	ss["pending"] = { "grade": 4, "lines": [{ "option": "speed", "grade": 4 }] }
	await _frames(2)
	if u.is_visible_in_tree():
		bad.append("고르는 중에도 보임")
	ss["pending"] = null
	# 물류센터 [기사] 능력치 상하차 줄 아래 같은 글 (내 트럭)
	await Walk.open_tab(self, m, "depot", "driver")
	await _frames(3)
	var du = m.panel.driver.unload
	var depot_text: String = du.text.text if du != null else ""
	if du == null or not du.is_visible_in_tree() or depot_text != UnloadBar.line(b, s, 0) or du.get_parent() != m.panel.driver._ability_descs["unload"].get_parent():
		bad.append("물류센터 '%s' (기대 '%s')" % [depot_text, UnloadBar.line(b, s, 0)])
	_report(bad.is_empty(), "U24 ① 상하차 속도 합계: 사이드 스텝 '%s' → 0초 '%s', 물류센터 능력치 '%s' %s" % [normal_text, zero_text, depot_text, bad])

	# ③ [?] 창: 글자가 안 줄어듦 (창 배수 = 차고 배수, 줄은 보통 크기), 캔버스 안, 굴림 칸이 휠로 내려감, 상하차 설명 줄
	await Walk.open_setting(self, m)
	_click(st.part_buttons["side_step"].get_global_rect().get_center())
	await _frames(2)
	var odds_bad := []
	for size in [Vector2i(1440, 810), Vector2i(1600, 900)]:
		root.size = size
		await _frames(4)
		_click(st.odds_button.get_global_rect().get_center())
		await _frames(3)
		var o = m.odds
		var k: float = Feel.GARAGE_SCALE * m._ui_scale
		var row_px: int = o.option_names[0].get_theme_font_size("font_size")
		if not o.visible or not is_equal_approx(o._scale, k) or row_px != roundi(Feel.PANEL_TEXT_SIZE * k) or not m.canvas_rect.encloses(o.get_global_rect()):
			odds_bad.append("%dx%d: 배수 %s (차고 %s), 표 글자 %dpx, 창 %s 캔버스 %s" % [size.x, size.y, o._scale, k, row_px, o.get_global_rect(), m.canvas_rect])
		if not o.notes.text.contains(tr("SETTING_ODDS_UNLOAD")) or not o.notes.text.contains(UnloadBar.line(b, s, 0)):
			odds_bad.append("설명에 상하차 줄 없음: %s" % o.notes.text.replace("\n", " / "))
		if o._inner.size.y > o._scroll.size.y + 1.0:   # 넘치면 휠로 굴러감
			var wheel := InputEventMouseButton.new()
			wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
			wheel.pressed = true
			wheel.position = o._scroll.get_global_rect().get_center()
			wheel.global_position = wheel.position
			for i in 3:
				Input.parse_input_event(wheel)
			await _frames(3)
			if o._scroll.scroll_vertical <= 0:
				odds_bad.append("%dx%d 휠로 안 굴러감 (안 %s > 칸 %s)" % [size.x, size.y, o._inner.size.y, o._scroll.size.y])
		print("    [?] 창 %dx%d: 배수 %.2f, 표 글자 %dpx, 칸 %.0f / 안 %.0f, 굴림 %d" % [size.x, size.y, o._scale, row_px, o._scroll.size.y, o._inner.size.y, o._scroll.scroll_vertical])
		_key(KEY_ESCAPE)
		await _frames(2)
	root.size = Vector2i(1600, 900)
	await _frames(3)
	_report(odds_bad.is_empty(), "U24 ③ [?] 창 글자 보통 크기(안 줄어듦)·굴림·상하차 설명 줄 (창 크기 2가지) %s" % [odds_bad])

	# ④ 고르는 화면: 가장 긴 줄(꼬리표 + 값 + 실제 수익)도 한 줄 (글자는 SETTING_LINE_MIN_FIT배까지 줄어도 됨, …로 잘리면 안 됨)
	_click(st.part_buttons["cargo_box"].get_global_rect().get_center())
	var c2: Dictionary = t.part("cargo_box")
	c2["grade"] = 3
	c2["lines"] = LONG_LINES_OLD
	c2["pending"] = { "grade": 4, "lines": LONG_LINES_NEW }
	var fit_bad := []
	var sizes_seen := []
	for size in [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440)]:
		root.size = size
		await _frames(4)
		var r := _one_line(st)
		fit_bad.append_array(r[0])
		sizes_seen.append(r[1])
	root.size = Vector2i(1600, 900)
	await _frames(3)
	_report(fit_bad.is_empty() and st._choose.is_visible_in_tree(), "U24 ④ 고르는 화면 줄이 한 줄 (창 크기 3가지, 글자 px %s) %s" % [sizes_seen, fit_bad])
	c2["pending"] = null

	# ⑤ 스티커 2배: 5장 → 최근 4장 (로고 양옆 2칸씩), 10칸 네모, 트럭 안, 서로·우리 로고와 안 겹침
	t.stickers = [{ "part": "cargo_box", "kind": "speed3", "perfect": true }, { "part": "ecu", "kind": "own3", "perfect": false },
			{ "part": "tire", "kind": "build", "perfect": false }, { "part": "turbo", "kind": "junk3", "perfect": false },
			{ "part": "side_step", "kind": "special_speed2", "perfect": true }]
	var side = m.town.side
	if side == null:
		print("[보류] U24 ⑤ 스티커: 옆 화면이 아님")
	else:
		await Walk.to_drive(self, m)
		_key(KEY_ESCAPE)
		await _frames(3)
		var sb := []
		var drawn: Array = side.stickers_shown.map(func(x): return x[0])
		var logo: Array = side.logos_shown.filter(func(x): return x[0] == -1)
		if drawn != ["own3", "build", "junk3", "special_speed2"]:
			sb.append("그린 것 %s" % [drawn])
		for i in side.stickers_shown.size():
			var r: Rect2 = side.stickers_shown[i][2]
			if r.size != Vector2.ONE * Feel.SIDE_STICKER_SIZE or not side.truck_drawn.encloses(r) or (not logo.is_empty() and r.intersects(logo[0][1])):
				sb.append("%d번 %s (트럭 %s, 로고 %s)" % [i, r, side.truck_drawn, logo])
			for j in i:
				if r.intersects(side.stickers_shown[j][2]):
					sb.append("%d번·%d번 겹침" % [j, i])
		print("    스티커 2배: %s / 로고 %s" % [side.stickers_shown, logo])
		_report(sb.is_empty() and Feel.SIDE_STICKER_SIZE == 10.0, "U24 ⑤ 운전 화면 스티커 %d칸 (U23의 2배), 5장 중 최근 4장, 로고·서로 안 겹침 %s" % [Feel.SIDE_STICKER_SIZE, sb])
		await Walk.open_setting(self, m)
		await _frames(3)
	t.stickers = []

	# v11 U37 프로토타입 티: 프로토타입 등급 부품 탭 = 금 테두리 + 반짝임 (그 부품만), 프로토타입 부품 PROTO_TRAIL_PARTS개부터 운전 화면 트럭 뒤 빛 꼬리
	var pb := []
	var top := Setting.max_grade(b)
	var ids: Array = Setting.part_ids(b)
	var keep_grades := {}
	for id: String in ids:
		keep_grades[id] = t.part(id)["grade"]
		t.part(id)["grade"] = 0
	t.part(ids[0])["grade"] = top
	await _frames(2)
	var pf = st._proto_frame(st.part_buttons[ids[0]])
	var other = st._proto_frame(st.part_buttons[ids[1]])
	if not pf.visible or other.visible or not pf.is_processing():
		pb.append("탭 테두리 %s %s (반짝임 %s), %s %s" % [ids[0], pf.visible, pf.is_processing(), ids[1], other.visible])
	var trail_side = m.town.side
	if trail_side == null:
		print("[보류] U37 빛 꼬리: 옆 화면이 아님")
	else:
		var seen := {}
		for n: int in [Feel.PROTO_TRAIL_PARTS - 1, Feel.PROTO_TRAIL_PARTS]:
			for k in ids.size():
				t.part(ids[k])["grade"] = top if k < n else 0
			await Walk.to_drive(self, m)
			_key(KEY_ESCAPE)
			var trail := false
			for i in 240:   # 달리는 동안만 (멈춘 동안은 꼬리 없음)
				await process_frame
				if trail_side.acts.has("exhaust"):
					trail = trail_side.fx_shown.any(func(f): return f[0] == "proto_trail")
					break
			seen[n] = trail
			await Walk.open_setting(self, m)
			await _frames(2)
		if seen.get(Feel.PROTO_TRAIL_PARTS - 1, true) or not seen.get(Feel.PROTO_TRAIL_PARTS, false):
			pb.append("빛 꼬리 (프로토 부품 수 → 보임) %s" % [seen])
		print("    빛 꼬리: %s" % [seen])
	# C26 세트: 부품 전부 프로토타입 → 업적 proto_set + 랩핑 wrap_prototype 알림 한 번 (업적 알림 길)
	var log0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	for id: String in ids:
		t.part(id)["grade"] = top
	await _frames(3)
	var notes: Array = (m.town.notices_shown + m.town._notice_queue).slice(log0)
	var got_wrap: bool = s.wraps.has("wrap_prototype")
	if not got_wrap or not notes.any(func(x): return String(x).contains("랩핑 '프로토타입' 받음")):
		pb.append("세트: 랩핑 %s 알림 %s" % [got_wrap, notes])
	print("    세트 알림: %s" % [notes])
	for id: String in ids:
		t.part(id)["grade"] = keep_grades[id]
	_report(pb.is_empty(), "U37 프로토타입 티: 그 부품 탭만 금 테두리 + 반짝임, 프로토 부품 %d개부터 운전 화면 빛 꼬리, 부품 전부면 랩핑 '프로토타입' 알림 %s" % [Feel.PROTO_TRAIL_PARTS, pb])
	s.abilities = keep_abilities
	s.company_stage = keep_stage


## U24 ④ 고르는 박스 두 개의 보이는 줄이 한 줄에 다 보이나 → [틀린 줄들, 줄마다 글자 px]
func _one_line(st) -> Array:
	var bad := []
	var px := []
	var least: int = ceili(st._px(Feel.SETTING_LINE_SIZE) * Feel.SETTING_LINE_MIN_FIT)
	for box: Node in [st._old_lines, st._new_lines]:
		for l: Label in box.get_children():
			if not l.visible:
				continue
			var fs := l.get_theme_font_size("font_size")
			var room := l.size.x - (l.get_theme_stylebox("normal") as StyleBoxEmpty).content_margin_left
			var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			px.append(fs)
			if w > room + 0.5 or fs < least or l.get_line_count() != 1:
				bad.append("'%s' %dpx 폭 %.0f > 칸 %.0f" % [l.text, fs, w, room])
	return [bad, px]


## C11 ① (줄마다 등급 규칙)이 들어왔나: 둘째 줄에 한 단계 아래 등급이 나옴
func _c11() -> bool:
	return Setting.line_grade_chances(Balance.load_file(), 2, 1).size() > 1


## 글자 l 안 등급 아이콘이 등급 grade (글자·색)이고 글자 왼쪽에서 글자와 안 겹치나. 문제는 bad에
func _icon_bad(st, l: Label, grade: int, bad: Array) -> void:
	var icon: Label = st.icons.get(l)
	if icon == null or not icon.is_visible_in_tree():
		bad.append("'%s' 아이콘 없음" % l.text)
		return
	var color: Color = (icon.get_theme_stylebox("normal") as StyleBoxFlat).bg_color
	var margin: float = l.get_theme_stylebox("normal").content_margin_left
	var r: Rect2 = icon.get_global_rect()
	if icon.text != Feel.SETTING_GRADE_LETTERS[grade] or color != Feel.SETTING_GRADE_COLORS[grade] or margin < icon.size.x or not l.get_global_rect().grow(1.0).encloses(r) or r.position.x > l.get_global_rect().position.x + 1.0:
		bad.append("'%s' 아이콘 '%s' (기대 %s) 여백 %.1f 아이콘 %s 글자 %s" % [l.text, icon.text, Feel.SETTING_GRADE_LETTERS[grade], margin, r, l.get_global_rect()])


func _icon_letters(st, box: Node) -> Array:
	var out := []
	for l in box.get_children():
		if l.visible:
			out.append("%s %s" % [st.icons[l].text, l.text])
	return out


func _line_texts(box: Node) -> Array:
	var out := []
	for l in box.get_children():
		if l.visible:
			out.append(l.text)
	return out


## 저장 파일에 있는 트럭 0의 부품 상태 (없으면 null)
func _saved_part(part: String, b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	if r["status"] != Save.Status.OK:
		return null
	return r["state"].truck(0).part(part).duplicate(true)


## main 아래 보이는 Label·Button 글자 전부
func _visible_texts(m: Node) -> Array:
	var out := []
	for n in m.find_children("*", "", true, false):
		if (n is Label or n is Button) and n.is_visible_in_tree() and n.text != "":
			out.append(n.text)
	return out


## 작은 창 크기로 띄우고 마을 튜닝숍을 클릭해 큰 화면 건물 화면으로
func _launch() -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	await _frames(3)
	await Walk.open_building(self, m, "tuning")
	_check(m.is_full() and m.panel.visible, "큰 화면으로 안 감")
	return m


func _close(m: Node) -> void:
	root.remove_child(m)
	m.queue_free()
	await process_frame


## 돌리기 뜸이 끝날 때까지 (최대 600프레임)
func _until_rolled(m: Node) -> void:
	await process_frame
	var waited := 0
	while m.rolling and waited < 600:
		await process_frame
		waited += 1


func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	_check(ok, text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])


func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails.append(what)


## U23 꾸민 고르는 중 결과: 졸업 판정(pending["graduation"], 진짜 돌리기는 try_roll이 넣음)도 Setting.graduation으로 채움 (잠깐 그 줄을 지금 줄로 놓고 판정 → 되돌림)
func _fake_pending(b, t, part: String, grade: int, lines: Array) -> Dictionary:
	var p: Dictionary = t.part(part)
	var keep := [p["grade"], p["lines"]]
	p["grade"] = grade
	p["lines"] = lines
	var g: Dictionary = Setting.graduation(b, t, part)
	p["grade"] = keep[0]
	p["lines"] = keep[1]
	return { "grade": grade, "lines": lines, "graduation": g }
