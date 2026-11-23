## v9c U2 (화면 쪽) 완료 기준 자동 확인. 진짜 게임 화면(main.tscn)에 진짜 클릭·진짜 프레임을 넣어서 본다.
## 돈·단계·세팅 줄·보조 트럭을 미리 넣는 것은 준비로만. 숫자는 json을 박지 않고 Balance·계산 함수 값과 비교 (계산 쪽 C2에서 숫자가 바뀌어도 그대로).
## ① 새 옵션 4개 이름 (ko·en) + 설명 줄: 사이드 스텝 [세팅] "연속 배송: …"
##   v11 U23: 장거리 운임·휴게소 패스는 C13에서 지움 → json에 남은 것만 보고, 휴게소 패스 설명 줄은 안 나와야 함. 도시 운임 꼬리표 [도시]
## ② 세팅 줄 꼬리표: 노선 옵션 줄 = "[주택가] 연속 배송 +N%" / "[장거리] 장거리 운임 +N%" (Setting.option_route) + 그 노선 색,
##    다른 줄은 꼬리표·색 없음. 고르는 화면 두 칸도 같음. en "[City]" / "[Long haul]"
## ③ 확률 목록 = Setting.option_chances(b, 부품, 등급, s): 창업 전엔 운임 두 개가 안 보이고, 창업 뒤엔 보임
## ④ 사무실 [트럭]: 트럭마다 [자동] [시내] [장거리], 처음은 자동 눌림 (Trip.route_mode), 더 버는 쪽에 "· 추천" (Trip.best_route),
##    "시간당 주택가 N원 · 장거리 M원" (Trip.route_income. U4: 노선 이름 "시내"는 화면에서 "주택가"), 잠긴 트럭 [장거리] 꺼짐. 클릭 → set_route·저장, 수동이면 "다음 바퀴부터",
##    [자동]이면 안내 없음, 다음 바퀴 노선 = best_route
## ⑤ [순위표] 라이벌마다 "이름 · 트럭 N대 · 시간당 M원" (Company.rival_trucks, rival_sales와 같은 순서), 내 줄엔 트럭 수 없음
## ⑥ 돌발 상황 알림 한 줄 (incident 이벤트, 진짜 프레임): "내 트럭 · 타이어 펑크! 갓길에서 교체 중", "2호차 · 잠깐 쉬어갈게요" (확률은 시험 안에서만 1)
## ⑦ 연속 배송 시내 한 바퀴 (진짜 프레임): "+돈" 수 = 계산 배송 수 = lap_cargo (같이 배송된 집 포함)
## ⑧ ko·en 큰 화면 5가지(3배 이상): [세팅] 사이드 스텝·타이어 (꼬리표 줄 + 설명 줄, 보통·고르는 화면), 사무실 [트럭]·[순위표]가 캔버스 안,
##    [뒤로]·[작게]·[설정]과 안 겹침
## ⑨ 화면 코드가 옛 이름 Trip.route_choice·hourly_income_on을 안 부름   ⑩ en 글자에 한글·키 없음
## 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v9c.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v9c.json"
const TEST_SETTINGS := "user://test_v9c_settings.cfg"
const FIT_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2600, 900)]   ## 큰 화면 3배 이상
const NEW_OPTIONS := ["long_fare", "city_fare", "chain", "rest_pass"]
const KO_NAMES := { "long_fare": "장거리 운임", "city_fare": "주택가 운임", "chain": "연속 배송", "rest_pass": "휴게소 패스" }   ## 지시서 이름
const ROUTES := { "long_fare": "long", "city_fare": "city", "chain": "city", "rest_pass": "long" }   ## NEW_OPTIONS 노선 꼬리표 값
const KO_TAGS := { "city": "[주택가]", "downtown": "[도시]" }   ## U23 장거리 꼬리표는 없어짐
const EN_TAGS := { "city": "[City]", "downtown": "[Downtown]" }
## 꼬리표 시험 줄: 사이드 스텝에 노선 옵션 둘 + 보통 옵션 하나, 타이어에 도시 운임 + 주택가 운임 + 보통 하나
const STEP_LINES := ["chain", "city_fare", "unload_speed"]
const TIRE_LINES := ["downtown_fare", "city_fare", "maint_cut"]   ## U23: 휴게소 패스·장거리 운임 대신 도시 운임

var fails := PackedStringArray()
var checks := 0
var now := 0   ## 고정 현지 시각 (2026-11-18 수요일 12:00)
var en_texts := []   ## en 화면에서 모은 글자 (⑩)
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	now = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 18, "hour": 12, "minute": 0, "second": 0 })
	var b := Balance.load_file()

	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		await _setting_lines(b, loc == "en")
	TranslationServer.set_locale("ko")
	await _chances(b)
	await _office_switch(b)
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		await _rank(b, loc == "en")
		await _incidents(b, loc == "en")
	TranslationServer.set_locale("ko")
	await _chain_lap(b)
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		var bad := await _fit(b, loc == "en")
		_report(bad.is_empty(), "⑧ %s 큰 화면 %d가지: [세팅] 사이드 스텝·타이어 (꼬리표 줄 + 설명, 보통·고르는 화면), 사무실 [트럭] 트럭 3대·[순위표]가 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 %s" % [
				loc, FIT_SIZES.size(), bad])
	TranslationServer.set_locale("ko")
	_old_names()
	var bad := en_texts.filter(func(x): return _untranslated(String(x)))
	_report(bad.is_empty() and en_texts.size() >= 20, "⑩ en 세팅 줄·설명·확률·사무실 스위치·순위표·돌발 상황 알림 글자 %d개에 한글·키 없음 %s" % [en_texts.size(), bad])

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	if not fails.is_empty():
		print("실패한 것:")
		for f in fails:
			print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


# ---------------- ①② 이름·설명·꼬리표 ----------------

func _setting_lines(b: Balance, en: bool) -> void:
	var loc := "en" if en else "ko"
	# 이름: 번역 키가 그대로 안 보이고, ko는 지시서 이름, en은 한글 없음. 노선 꼬리표 값 (json → Setting.option_route)
	var name_bad := []
	var kept := NEW_OPTIONS.filter(func(op): return b.setting_options.has(op))   # U23 C13에서 지운 옵션 빼고
	for op: String in kept:
		var n := tr("SETTING_OPT_" + op.to_upper())
		if n.begins_with("SETTING_") or (not en and n != KO_NAMES[op]) or (en and _hangul.search(n) != null):
			name_bad.append("%s '%s'" % [op, n])
	var routes := kept.map(func(op): return Setting.option_route(b, op))
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	_agency_with_helpers(b, s, 0)
	s.truck(0).star = 10   # 준비: 창업 + 엔진 +10 (부품 5개가 다 열림)
	var step: Dictionary = s.truck(0).part("side_step")
	step["grade"] = 2
	step["lines"] = STEP_LINES.duplicate()
	var tire: Dictionary = s.truck(0).part("tire")
	tire["grade"] = 3
	tire["lines"] = TIRE_LINES.duplicate()
	s.money = 0
	await Walk.open_building(self, m, "tuning")
	var p = m.panel
	var st = p.setting
	await Walk.open_setting(self, m)
	await _frames(2)
	var tags: Dictionary = EN_TAGS if en else KO_TAGS
	var line_bad := []
	var notes := {}
	for part: String in ["side_step", "tire"]:
		_click(st.part_buttons[part].get_global_rect().get_center())
		await _frames(3)
		var d: Dictionary = s.truck(0).part(part)
		line_bad.append_array(_tag_bad(b, st, st._lines, d["grade"], d["lines"], tags))
		notes[part] = st._effect.text if st._effect.is_visible_in_tree() else ""
		# 고르는 화면 두 칸: 새 줄도 꼬리표 (준비: 고르다 만 세팅)
		d["pending"] = { "grade": d["grade"], "lines": d["lines"].duplicate() }
		await _frames(3)
		line_bad.append_array(_tag_bad(b, st, st._old_lines, d["grade"], d["lines"], tags))
		line_bad.append_array(_tag_bad(b, st, st._new_lines, d["grade"], d["lines"], tags))
		if en:
			en_texts.append_array(_texts(st._new_lines))
			en_texts.append(st._chances.text)
		d["pending"] = null
		await _frames(2)
		if en:
			en_texts.append(notes[part])
	var chain_note: String = tr("SETTING_CHAIN_NOTE")
	var all_notes := String(notes["tire"]) + String(notes["side_step"])   # U23 휴게소 패스 설명 줄은 없어짐 (번역 키도 지움)
	var notes_ok: bool = String(notes["side_step"]).split("\n").has(chain_note) and not String(notes["tire"]).contains(chain_note) \
			and not all_notes.contains("휴게소") and not all_notes.contains("Rest-stop")
	if not en:
		_report(name_bad.is_empty() and notes_ok and routes == kept.map(func(op): return ROUTES[op]),
				"① ko 새 옵션 이름 %s (C13 뒤 남은 것), 노선 꼬리표 값 %s, 설명 줄: 사이드 스텝 '%s' / 타이어 '%s' (휴게소 패스 설명 없음) %s" % [
				kept.map(func(op): return tr("SETTING_OPT_" + op.to_upper())), routes, chain_note, notes["tire"], name_bad])
	else:
		_report(name_bad.is_empty() and notes_ok, "① en 새 옵션 이름 %s, 설명 줄 '%s' (휴게소 패스 설명 없음) %s" % [
				kept.map(func(op): return tr("SETTING_OPT_" + op.to_upper())), chain_note, name_bad])
	_report(line_bad.is_empty(), "② %s 세팅 줄 꼬리표: %s / %s (노선 옵션 줄만 꼬리표, U23 줄 색, 보통·고르는 화면 두 칸) %s" % [
			loc, _texts(st._lines), tags.values(), line_bad])
	await _close(m)


## box에 보이는 줄이 lines와 같은 차례로: 노선 옵션이면 "꼬리표 이름 +N%", 아니면 꼬리표 없이. 색은 U23 금색 / 회색,
## 끝에 U23 실제 수익 (line_income이 0이 아니면 " (수익 +N.N%)") (틀린 것 목록)
func _tag_bad(b: Balance, st: Node, box: Node, grade: int, lines: Array, tags: Dictionary) -> Array:
	var bad := []
	if not box.is_visible_in_tree():
		return ["%s 안 보임" % box.name]
	for k in lines.size():
		var op := Setting.line_option(lines[k])
		var l: Label = box.get_child(k)
		var plain := "%s +%s" % [tr("SETTING_OPT_" + op.to_upper()), Fmt.percent(Setting.option_value(b, op, grade))]
		var route := Setting.option_route(b, op)
		var want := plain if route == "" else "%s %s" % [tags[route], plain]
		var income := Setting.line_income(b, st._s, st.truck, st.selected, lines[k])
		if income != 0.0:
			want += " " + SettingTab.income_text(income)
		var color := SettingTab.line_color(Setting.line_grade(lines[k], grade), grade)   # U23 줄 색 = 금색 / 회색 (노선은 꼬리표 글자로)
		if not l.visible or l.text != want or l.get_theme_color("font_color") != color:
			bad.append("'%s' ≠ '%s' (색 %s)" % [l.text, want, l.get_theme_color("font_color")])
	return bad


# ---------------- ③ 확률 목록 ----------------

func _chances(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	await Walk.open_building(self, m, "tuning")
	var p = m.panel
	var st = p.setting
	await Walk.open_setting(self, m)
	await _frames(2)
	_click(st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(3)
	var fares := ["long_fare", "city_fare"].filter(func(op): return b.setting_options.has(op))   # U23 장거리 운임은 C13에서 지움
	var fare_names := fares.map(func(op): return st.option_name(op))
	var before: String = st._chances.text
	var before_ok: bool = _chances_match(st, Setting.option_chances(b, "cargo_box", 0, s)) and not fare_names.any(func(x): return before.contains(x))
	_agency_with_helpers(b, s, 0)   # 준비: 창업
	await _frames(3)
	var after: String = st._chances.text
	var want := Setting.option_chances(b, "cargo_box", 0, s)
	var after_ok: bool = _chances_match(st, want) and fares.all(func(op): return want.has(op)) and fare_names.all(func(x): return after.contains(x))
	_report(before_ok and after_ok, "③ 적재함 확률 목록 = option_chances(…, s): 창업 전 운임 없음 '%s' → 창업 뒤 '%s'" % [before, after])
	await _close(m)


func _chances_match(st: Node, chances: Dictionary) -> bool:
	for op: String in chances:
		if not st._chances.text.contains("%s %s" % [st.option_name(op), Fmt.percent(chances[op])]):
			return false
	return true


# ---------------- ④ 사무실 [트럭] 스위치 ----------------

func _office_switch(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	_agency_with_helpers(b, s, 1)
	s.truck(0).star = b.routes["long"]["unlock_star"] + 2   # 준비: 내 트럭만 장거리 열림
	await _frames(3)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "trucks")
	await _frames(2)
	var first := _switch_bad(b, s, o, 2)
	var start_ok: bool = Trip.route_mode(s, 0) == "auto" and Trip.route_mode(s, 1) == "auto" and o.route_buttons[0]["auto"].button_pressed \
			and o.route_buttons[1]["auto"].button_pressed and o.route_buttons[1]["long"].disabled and not o.route_buttons[0]["long"].disabled \
			and o.route_notes[1].is_visible_in_tree() and o.route_notes[1].text == tr("OFFICE_ROUTE_LOCKED") % b.routes["long"]["unlock_star"]
	var shown := [o.route_buttons[0]["auto"].text, o.route_buttons[0]["city"].text, o.route_buttons[0]["long"].text, o.route_incomes[0].text]
	# 수동: [장거리] → 저장, 이번 바퀴가 시내면 "다음 바퀴부터 장거리"
	_click(o.route_buttons[0]["long"].get_global_rect().get_center())
	await _frames(2)
	var saved = _saved_state(b)
	var long_ok: bool = Trip.route_mode(s, 0) == "long" and saved != null and Trip.route_mode(saved, 0) == "long" \
			and o.route_buttons[0]["long"].button_pressed and not o.route_buttons[0]["auto"].button_pressed \
			and o.route_notes[0].visible == (Trip.route_id(s, 0) != "long") and (not o.route_notes[0].visible or o.route_notes[0].text == "다음 바퀴부터 장거리")
	var long_note: String = o.route_notes[0].text if o.route_notes[0].visible else ""
	# [시내] → 시내
	_click(o.route_buttons[0]["city"].get_global_rect().get_center())
	await _frames(2)
	var city_ok: bool = Trip.route_mode(s, 0) == "city" and o.route_buttons[0]["city"].button_pressed and Trip.route_mode(_saved_state(b), 0) == "city"
	# 잠긴 트럭 [장거리]는 눌러도 그대로
	_click(o.route_buttons[1]["long"].get_global_rect().get_center())
	await _frames(2)
	var locked_ok: bool = Trip.route_mode(s, 1) == "auto" and o.route_buttons[1]["auto"].button_pressed
	# [자동] → 안내 없음, 다음 바퀴 노선 = 그때 더 버는 쪽
	_click(o.route_buttons[0]["auto"].get_global_rect().get_center())
	await _frames(2)
	var auto_ok: bool = Trip.route_mode(s, 0) == "auto" and o.route_buttons[0]["auto"].button_pressed and not o.route_notes[0].visible \
			and Trip.route_mode(_saved_state(b), 0) == "auto"
	var best := Trip.best_route(b, s, 0)
	_roll(m, b, 0)   # 준비: 이번 바퀴를 끝냄 → 다음 바퀴 출발
	await _frames(2)
	var next_ok: bool = Trip.route_id(s, 0) == best and not o.route_notes[0].visible and _switch_bad(b, s, o, 2).is_empty()
	_report(first.is_empty() and start_ok and long_ok and city_ok and locked_ok and auto_ok and next_ok,
			"④ 사무실 [트럭] 2대: %s (자동 눌림, '· 추천' = best_route, 시간당 = route_income) / 잠긴 2호차 [장거리] 꺼짐·눌러도 자동 / [장거리] → 저장 '%s' / [주택가] / [자동] → 안내 없음, 다음 바퀴 %s %s" % [
			shown, long_note, Trip.route_id(s, 0), first])
	await _close(m)


## 트럭 n대의 스위치 글자·눌림·시간당 줄이 계산 값과 같나 (틀린 것 목록)
func _switch_bad(b: Balance, s: GameState, o: Node, n: int) -> Array:
	var bad := []
	if o.route_buttons.size() < n:
		return ["스위치 %d개" % o.route_buttons.size()]
	for i in n:
		var best := Trip.best_route(b, s, i)
		for id: String in ["auto", "city", "long"]:
			var btn: Button = o.route_buttons[i][id]
			var name: String = tr({ "auto": "OFFICE_ROUTE_AUTO", "city": "ROUTE_CITY", "long": "ROUTE_LONG" }[id])
			var want: String = tr("OFFICE_ROUTE_BEST") % name if id == best else name
			if not btn.is_visible_in_tree() or btn.text != want or btn.button_pressed != (id == Trip.route_mode(s, i)):
				bad.append("%d %s '%s' ≠ '%s'" % [i, id, btn.text, want])
		var income := tr("OFFICE_ROUTE_INCOME") % [Fmt.money(int(Trip.route_income(b, s, i, "city"))), Fmt.money(int(Trip.route_income(b, s, i, "long")))]
		if not o.route_incomes[i].is_visible_in_tree() or o.route_incomes[i].text != income:
			bad.append("%d '%s' ≠ '%s'" % [i, o.route_incomes[i].text, income])
	return bad


# ---------------- ⑤ 순위표 트럭 수 ----------------

func _rank(b: Balance, en: bool) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	_agency_with_helpers(b, s, 0)
	await _frames(3)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	var sales := Company.rival_sales(b, s)
	var trucks := Company.rival_trucks(b, s)
	var names := Company.rival_names(b, s)   # U20: 지금 장 라이벌 이름
	var rows: Array = o.rank_rows.map(func(l): return l.text)
	var bad := []
	for k in sales.size():
		var want := tr("RANK_RIVAL_ROW") % [0, tr(names[k]), trucks[k], Fmt.money(int(sales[k]))]
		want = want.substr(want.find(" ") + 1)   # 순위 번호 뒤부터
		if not rows.any(func(x): return String(x).ends_with(want)):
			bad.append(want)
	var me := Company.rank(b, s) - 1
	var me_ok: bool = rows.size() == sales.size() + 1 and String(rows[me]).contains(tr("RANK_ME")) \
			and String(rows[me]) == tr("RANK_ROW") % [me + 1, tr("RANK_ME"), Fmt.money(int(Company.hourly_sales(b, s)))]
	_report(bad.is_empty() and me_ok and trucks.size() == sales.size(),
			"⑤ %s [순위표] 라이벌 %d곳마다 트럭 수 = rival_trucks %s, 내 줄 '%s' %s" % ["en" if en else "ko", sales.size(), trucks, rows[me], bad])
	if en:
		en_texts.append_array(rows)
	await _close(m)


# ---------------- ⑥ 돌발 상황 알림 ----------------

func _incidents(b: Balance, en: bool) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	var mb: Balance = m.balance
	for kind: String in mb.routes["long"]["incidents"]:
		mb.routes["long"]["incidents"][kind]["chance"] = 1.0   # 시험 안에서만 (json 값은 계산 담당): 장거리 바퀴마다 둘 다 걸림
	_agency_with_helpers(mb, s, 1)
	for i in 2:
		s.truck(i).star = mb.max_star   # 준비: 두 대 다 장거리 열림 + 수동 장거리
		Trip.set_route(mb, s, i, "long")
	var log0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	var money0: int = s.money
	Engine.time_scale = 1.0
	var kinds: Array = mb.routes["long"]["incidents"].keys()
	var want := []
	for i in 2:
		var who := tr("TRUCK_TAB_MINE") if i == 0 else tr("TRUCK_TAB_HELPER") % (i + 1)
		for kind: String in kinds:
			want.append(tr({ "flat": "NOTICE_INCIDENT_FLAT", "drowsy": "NOTICE_INCIDENT_DROWSY" }[kind]) % who)
	var got := []
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 5000:
		await process_frame
		got = (m.town.notices_shown + m.town._notice_queue).slice(log0)
		if want.all(func(x): return got.has(x)):
			break
	Engine.time_scale = 0.0
	var on_long: bool = Trip.route_id(s, 0) == "long" and Trip.route_id(s, 1) == "long"
	var ko_ok: bool = en or (want.has("내 트럭 · 타이어 펑크! 갓길에서 교체 중") and want.has("2호차 · 잠깐 쉬어갈게요"))
	_report(on_long and ko_ok and want.all(func(x): return got.has(x)) and s.money >= money0,
			"⑥ %s 장거리 출발 때 돌발 상황 알림 (진짜 프레임, 확률 1은 시험 안에서만): %s / 뜬 것 %s" % ["en" if en else "ko", want, got])
	if en:
		en_texts.append_array(got)
	await _close(m)


# ---------------- ⑦ 연속 배송 한 바퀴 ----------------

func _chain_lap(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var town = m.town
	var s: GameState = m.state
	_agency_with_helpers(b, s, 0)
	s.truck(0).star = b.max_star   # 준비: 가장 빠른 단계 + 사이드 스텝 연속 배송 3줄 (가장 높은 등급), 시내 고정
	var step: Dictionary = s.truck(0).part("side_step")
	step["grade"] = Setting.max_grade(b)
	step["lines"] = ["chain", "chain", "chain"]
	Trip.set_route(b, s, 0, "city")
	await _frames(2)
	Engine.time_scale = 10.0
	var log0: int = town.payout_log.size()
	var parcels0: int = s.parcels_total
	var n := -1
	var shown := 0
	var lap_parcels := -1
	var chained := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 30000:
		await process_frame
		if n < 0 and s.truck(0).lap_cargo > 0:
			n = s.truck(0).lap_cargo   # 첫 바퀴 출발 때 정해짐
			chained = Array(s.truck(0).lap_chain).count(1)
		shown = town.payout_log.slice(log0).filter(func(e): return e[0] == 0).size()
		if n > 0 and shown >= n:
			lap_parcels = s.parcels_total - parcels0
			break
	Engine.time_scale = 0.0
	_report(Trip.route_id(s, 0) == "city" and n > 0 and chained > 0 and shown == n and lap_parcels == n,
			"⑦ 연속 배송 시내 첫 바퀴: '+돈' %d번 = 계산 배송 %d건 = lap_cargo %d (같이 배송된 곳 %d곳)" % [shown, lap_parcels, n, chained])
	await _close(m)


# ---------------- ⑧ 크기 ----------------

func _fit(b: Balance, en: bool) -> Array:
	var bad := []
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	_agency_with_helpers(b, s, 2)
	s.truck(0).star = 10
	var step: Dictionary = s.truck(0).part("side_step")
	step["grade"] = 3
	step["lines"] = STEP_LINES.duplicate()
	var tire: Dictionary = s.truck(0).part("tire")
	tire["grade"] = 3
	tire["lines"] = TIRE_LINES.duplicate()
	Trip.set_route(b, s, 0, "long")   # 준비: "다음 바퀴부터" 안내 줄이 보이게
	s.money = 0
	await Walk.open_building(self, m, "tuning")
	var p = m.panel
	var st = p.setting
	await Walk.open_setting(self, m)
	await _frames(2)
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		for part: String in ["side_step", "tire"]:
			var d: Dictionary = s.truck(0).part(part)
			for choosing in [false, true]:
				d["pending"] = { "grade": d["grade"], "lines": d["lines"].duplicate() } if choosing else null   # 준비
				_click(st.part_buttons[part].get_global_rect().get_center())
				await _frames(3)
				# U23 타이어는 휴게소 패스가 지워져 설명 줄이 없음 → 설명이 있을 때만 보여야 함
				var shown: bool = st._choose.is_visible_in_tree() if choosing else (st._lines.is_visible_in_tree() and (st._effect.text == "" or st._effect.is_visible_in_tree()))
				_fit_one(m, bad, "%s%s" % [part, " 고르는 화면" if choosing else ""], size, shown)
			d["pending"] = null
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		for pg in [o.Page.TRUCKS, o.Page.RANK]:
			await Walk.open_tab(self, m, "office", ["trucks", "rank", "books"][pg])
			await _frames(3)
			var shown: bool = o.route_incomes[2].is_visible_in_tree() and o.route_notes[0].is_visible_in_tree() if pg == o.Page.TRUCKS \
					else o.rank_rows[-1].is_visible_in_tree()
			_fit_one(m, bad, "사무실 %s" % ["트럭", "순위표"][pg], size, shown)
	if en:
		for i in 3:
			for id: String in ["auto", "city", "long"]:
				en_texts.append(o.route_buttons[i][id].text)
			en_texts.append(o.route_incomes[i].text)
		en_texts.append(o.route_notes[0].text)
	await _close(m)
	return bad


func _fit_one(m: Node, bad: Array, what: String, size: Vector2i, shown: bool) -> void:
	var pr: Rect2 = m.panel.get_global_rect()
	if not shown or m.canvas_scale < 3 or not m.canvas_rect.encloses(pr) or pr.intersects(m.back_button.get_global_rect()) \
			or pr.intersects(m.small_button.get_global_rect()) or pr.intersects(m.settings_button.get_global_rect()):
		bad.append("%s %dx%d %s%s" % [what, size.x, size.y, pr, "" if shown else " (보여야 할 줄이 안 보임)"])


# ---------------- ⑨ 옛 이름 ----------------

func _old_names() -> void:
	var found := []
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if not f.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string("res://scripts/ui/" + f)
		for word in ["route_choice(", "hourly_income_on("]:
			if text.contains(word):
				found.append("%s: %s" % [f, word])
	_report(found.is_empty(), "⑨ 화면 코드가 옛 이름 Trip.route_choice·hourly_income_on을 안 부름 %s" % [found])


# ---------------- 도우미 ----------------

## 준비: 창업 + 보조 트럭 n대 (돈은 계산 쪽 함수로 내고 그대로 둠)
func _agency_with_helpers(b: Balance, s: GameState, n: int) -> void:
	if Company.stage(s) == 0:
		s.money += Company.agency_price(b)
		Company.found(b, s)
	b.chapters[s.company_stage]["helpers"] = maxi(b.chapters[s.company_stage]["helpers"], n)   # 시험 준비: v11 C9 장별 보조 트럭 수 위로
	while Company.helper_count(s) < n:
		s.money += Company.helper_price(b, s)
		Company.buy_helper(b, s)


func _roll(m: Node, b: Balance, i: int) -> void:
	var s: GameState = m.state
	s.truck(i).lap_clock = Trip.lap_seconds(b, s, i)
	Trip.advance(s, b, i, 0.001, m.rng)


func _texts(box: Node) -> Array:
	return box.get_children().filter(func(c): return c.visible).map(func(c): return c.text)


## en 화면에 한글이나 번역 키가 그대로 보이나
func _untranslated(x: String) -> bool:
	for prefix in ["ROUTE_", "OFFICE_", "RANK_", "SETTING_", "TRUCK_", "NOTICE_", "RIVAL_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


## 저장 파일의 상태 (없으면 null)
func _saved_state(b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	return r["state"] if r["status"] == Save.Status.OK else null


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤, 급송 벨 끔, 할 일은 다 끝낸 걸로)
func _launch(b: Balance) -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	m.now_local_override = now
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	m.state.rush_enabled = false   # 벨이 난수·아이콘을 끼우지 않게
	m.state.quest_index = Quest.count(b)   # 할 일 알림이 돌발 상황 알림 사이에 안 끼게
	Engine.time_scale = 0.0
	await _frames(3)
	return m


func _close(m: Node) -> void:
	root.remove_child(m)
	m.queue_free()
	await process_frame


func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
