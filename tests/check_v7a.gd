## v7a U1 완료 기준 자동 확인 (v10a 창 틀): 대리점 창업 줄, 가게 트럭 고르기 (v11 U63 위쪽 탈것 고르기), 타이어·휠, 보조 트럭, 꺼둔 동안 직원 몫·세금 줄.
## 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣어서 확인한다. 돈·단계·보조 트럭을 미리 넣는 것은 준비로만 하고,
## 확인하는 동작은 진짜 클릭이나 진짜 프레임(main이 모든 트럭을 Trip.advance)으로 한다.
## ① 창업 줄: 돈이 모자라면 [창업] 꺼짐 + 모자란 금액, 두 번 눌러야 창업 (3초 지나면 다시 처음부터), 창업 뒤 "대리점 (주택가)"·알림·저장
## ② 트럭 1대면 탭 없음, 2대면 탭 2개, 탭을 누르면 그 트럭의 단계·세팅이 보이고 [강화]·[돌리기]가 그 트럭에 들어감
## ③ 타이어·휠: 창업 전 꺼짐 + "대리점을 차리면 열려요", 창업 뒤 [돌리기]로 돌려짐
## ④ 트럭 수만큼 town.trucks (짐칸 색 다름), 운전 장면엔 보는 트럭 하나만: 작은 창은 늘 내 트럭, 큰 운전 화면 위쪽 탈것 고르기 (v11 U63)로 바꿈.
##    보조 트럭 "+금액" 기록 = 이벤트 pay (번 돈 − 직원 몫 − 세금), "+금액"·팁 합 = 늘어난 돈
## ⑤ 꺼둔 동안 요약: 대리점이면 "직원 몫 −N원 · 세금 −N원" (= Trip.apply_offline 결과), 개인 기사면 그 줄 없음,
##    작은 창에서는 안 뜨고 큰 화면을 처음 열 때 캔버스 안
## ⑥ en: 위 글자들에 한글·키 없음
## ⑦ 창 크기: 큰 화면 3배 이상 5가지에서 물류센터 [창고·할 일](창업 전·뒤), 탈것 고르기 + [엔진 강화](가장 길 때)·[세팅](고르는 화면)이
##    캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 / 작은 창 1배·2배: 트럭 3대 중 내 트럭만 그려지고, "+금액" 10개(트럭 섞임) 중 내 트럭 것만 창 안에 뜸
## U2 (사무실): ① 창업 전 사무실 건물 없음, 뒤에는 마을·큰 화면 건물 줄에 있고 클릭하면 사무실 화면, 큰 화면 5가지에서 다른 건물·아이콘·말풍선·구석 줄과 안 겹침
##    ② [트럭] 사기 → 돈 −값·트럭 +1·저장, 다 사면 잠김 이유 (U20 Company.helper_lock)   ③ [순위표] 내 줄 = Company.rank, "다음 순위까지" = next_gap, 잠긴 줄 3개
##    ④ [장부] 숫자 = Company.today, 세율표 5줄·지금 단계 강조   ⑤ 구석 줄 "N위" (큰 운전 화면, 작은 창은 숨김)   ⑥ 1위 알림 한 번   ⑦ en, 창 크기
## U3: "N원 모자람 · 약 N분 뒤" = Economy.seconds_to_afford(값, 돈, Company.hourly_net) (대리점 트럭 3대: 강화·세팅·창고·카센터)
## 현지 시각은 main.now_local_override로 고정 (2026-11-18 수요일 낮 12시). 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v7a.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Economy = preload("res://scripts/core/economy.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Village = preload("res://scripts/ui/village.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v7a.json"
const TEST_SETTINGS := "user://test_v7a_settings.cfg"
const HOUR := 3600
const FIT_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2000, 1200)]   ## 큰 화면 3배 이상 (2배는 check_v10a [참고])
const FULL_SIZE := Vector2i(1600, 900)

var fails := PackedStringArray()
var checks := 0
var now := 0   ## 고정 현지 시각 (2026-11-18 수요일 12:00)
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")   # 아래에서 한국어 글자를 비교함 (OS 언어와 상관없이)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	now = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 18, "hour": 12, "minute": 0, "second": 0 })
	var b := Balance.load_file()
	var price := Company.agency_price(b)

	# ① 창업 줄: 돈 모자람 → 꺼짐 + 모자란 금액 / 돈 있음 → 한 번 누르면 "한 번 더", 3초 지나면 처음으로, 두 번 → 창업
	var m := await _launch(b)
	var p = m.panel
	var d = p.driver
	m.state.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: 시골 1위 (v11 C34 창업 조건. 1위 전 잠김 글은 check_chapter ①)
	m.state.money = price - 1000
	await Walk.open_building(self, m, "depot")
	await Walk.open_tab(self, m, "depot", "upgrade")
	await _frames(2)
	var short_text: String = d._agency.text
	_click(d.found_button.get_global_rect().get_center())
	await _frames(2)
	var short_ok: bool = d._agency.is_visible_in_tree() and d.found_button.is_visible_in_tree() and d.found_button.disabled \
			and short_text == "대리점 창업 %s · %s 모자람" % [Fmt.money(price), Fmt.money(1000)] \
			and Company.stage(m.state) == 0
	m.state.money = price + 12345   # 준비: 돈이 모임
	await _frames(2)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(2)
	var armed_text: String = d.found_button.text
	var armed_ok: bool = not d.found_button.disabled and d.is_found_armed() and armed_text == "한 번 더 누르면 창업" and Company.stage(m.state) == 0
	await _wait(Feel.AGENCY_FOUND_ARM_SECONDS + 0.3)   # 시간이 지나면 처음으로 (한 번 눌러서는 창업 안 됨)
	await _frames(2)
	var expired_ok: bool = not d.is_found_armed() and d.found_button.text == "창업"
	_click(d.found_button.get_global_rect().get_center())
	await _frames(2)
	expired_ok = expired_ok and Company.stage(m.state) == 0
	_click(d.found_button.get_global_rect().get_center())
	await _frames(3)
	var saved = _saved_state(b)
	var founded_ok: bool = Company.stage(m.state) == 1 and m.state.money == 12345 and d._agency.text == "대리점 (주택가)" \
			and not d.found_button.is_visible_in_tree() and _noticed(m.town, "대리점을 차렸어요! 보조 트럭·타이어·휠이 열렸어요") \
			and saved != null and saved.company_stage == 1 and saved.money == 12345
	_report(short_ok and armed_ok and expired_ok and founded_ok,
			"① 창업 줄: 모자라면 '%s' [창업] 꺼짐 → 돈이 되면 한 번 누름 '%s', %.0f초 지나면 '창업'으로, 두 번 → 대리점·돈 −%s, '%s', 알림, 저장(단계 %s)" % [
			short_text, armed_text, Feel.AGENCY_FOUND_ARM_SECONDS, Fmt.money(price), d._agency.text, saved.company_stage if saved != null else "없음"])

	# ② 트럭 고르기 (v11 U63 위쪽 탈것 고르기): 1대면 없음 → 보조 트럭 1대 (준비) → 줄 2개 → [2호차] 누르면 그 트럭 단계·세팅, [강화]·[돌리기]가 그 트럭에
	await Walk.open_building(self, m, "tuning")
	await _frames(2)
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	var one_ok: bool = not m.picker.button.is_visible_in_tree()
	m.state.money = Company.helper_price(b, m.state)
	Company.buy_helper(b, m.state)   # 준비 (사는 화면은 U2)
	var t0 = m.state.truck(0)
	var t1 = m.state.truck(1)
	t0.star = 7
	t1.star = 3
	t0.part("cargo_box")["grade"] = 2
	t0.part("cargo_box")["lines"] = ["speed", "speed"]
	m.state.money = 50000000
	await _frames(3)
	var tabs := Walk.vehicle_names(m)
	var two_ok: bool = m.picker.button.is_visible_in_tree() and tabs == ["내 트럭 +7", "2호차 +3"] and m.picker.current == 0 and m.picker.button.text == "내 트럭 +7" \
			and p.engine._title.text == "엔진 +7"
	await Walk.pick_vehicle(self, m, 1)
	var title1: String = p.engine._title.text
	var hourly_ok: bool = p.engine._income.text.begins_with("시간당 %s" % Fmt.money(roundi(Trip.hourly_net(b, m.state, 1))))   # v11 U45·U49
	var money0: int = m.state.money
	var cost1 := Economy.enhance_cost(b, 3, m.state)
	m.suspense_scale = 0.01
	_click(p.engine._enhance_button.get_global_rect().get_center())
	await _until(func(): return not m.enhancing, 5.0)
	await _frames(2)
	var pressed1: int = t1.success_count + t1.fail_count + t1.destroy_count
	var pressed0: int = t0.success_count + t0.fail_count + t0.destroy_count
	var enhance_ok: bool = title1 == "엔진 +3" and pressed1 == 1 and pressed0 == 0 and t0.star == 7 and m.state.money == money0 - cost1
	await Walk.open_setting(self, m)
	await _frames(2)
	var st = p.setting
	var grade1_text: String = st._grade.text
	_click(st.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(1)
	_click(st.roll_button.get_global_rect().get_center())
	await _until(func(): return not m.rolling, 5.0)
	await _frames(2)
	var roll_ok: bool = st.truck == 1 and grade1_text == "적재함 · %s" % st.grade_name(0) and t1.part("cargo_box")["pending"] != null \
			and t0.part("cargo_box")["pending"] == null and st._choose.is_visible_in_tree()
	await Walk.pick_vehicle(self, m, 0)
	var back_ok: bool = st._grade.text == "적재함 · %s" % st.grade_name(2) and not st._choose.visible
	_report(one_ok and two_ok and hourly_ok and enhance_ok and roll_ok and back_ok,
			"② 트럭 1대: 탈것 고르기 없음 / 2대: 줄 %s, [2호차] → '%s'·시간당 그 트럭, [강화] → 2호차만 누른 횟수 1 (내 트럭 0, +7 그대로)·돈 −%s, [세팅] '%s' [돌리기] → 2호차만 고르는 화면, [내 트럭] → '%s'" % [
			tabs, title1, Fmt.money(cost1), grade1_text, st._grade.text])
	await _close(m)

	# ③ 타이어·휠: 창업 전 꺼짐 + 잠김 글 → 창업(준비) 뒤 켜지고 [돌리기]로 돌려짐
	Save.delete_file(TEST_SAVE)
	m = await _launch(b)
	p = m.panel
	st = p.setting
	m.state.money = price + 50000000
	await Walk.open_building(self, m, "tuning")
	await Walk.open_setting(self, m)
	await _frames(2)
	var tire: Button = st.part_buttons["tire"]
	var lock_text: String = st._lock_note.text
	var locked_ok: bool = tire.disabled and tire.text == "타이어·휠" and st._lock_note.is_visible_in_tree() \
			and lock_text == "타이어·휠, 사이드 스텝 · 대리점을 차리면 열려요\nECU · 엔진 +5에 열려요\n터보 · 대리점 + 엔진 +10에 열려요"   # v7b: 터보 줄도, v9: 사이드 스텝은 타이어와 한 줄, U5: +0이라 ECU 줄도
	m.state.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(b, m.state)   # 준비 (창업 클릭은 ①)
	await _frames(2)
	var open_ok: bool = not tire.disabled and st._lock_note.text == "ECU · 엔진 +5에 열려요\n터보 · 대리점 + 엔진 +10에 열려요"   # 타이어·사이드 스텝 줄만 사라짐
	_click(tire.get_global_rect().get_center())
	await _frames(1)
	var tire_grade: String = st._grade.text
	_click(st.roll_button.get_global_rect().get_center())
	await _until(func(): return not m.rolling, 5.0)
	await _frames(2)
	var tp = m.state.truck(0).part("tire")
	var rolled_ok: bool = st.selected == "tire" and tire_grade.begins_with("타이어·휠 · ") and tp["pending"] != null \
			and _saved_state(b) != null and _saved_state(b).truck(0).part("tire")["pending"] != null
	_report(locked_ok and open_ok and rolled_ok,
			"③ 타이어·휠: 창업 전 버튼 '%s' 꺼짐 + '%s' / 창업 뒤 켜짐, '%s' [돌리기] → 고르는 화면 (새 등급 %s), 저장" % [
			tire.text, lock_text, tire_grade, st.grade_name(tp["pending"]["grade"]) if tp["pending"] != null else "없음"])
	await _close(m)

	# ④ 트럭 3대 (준비: 창업 + 보조 트럭 2대) → town.trucks 3대, 작은 창은 내 트럭만 그림, 큰 운전 화면 위쪽 탈것 고르기 줄 3개 (v11 U63) → [3호차]를 고르면 그 트럭만.
	#    빨리 돌려서 보조 트럭 "+금액" = 떼고 난 금액. [작게] → 다시 내 트럭
	Save.delete_file(TEST_SAVE)
	m = await _launch(b)
	var town = m.town
	_agency_with_helpers(b, m.state, 2)
	m.state.quest_index = Quest.count(b)   # 할 일 보상 돈이 안 끼게
	m.state.rush_enabled = false
	await _frames(3)
	var drawn_small: Array = _drawn(town)
	var colors := {}
	for tk in town.trucks:
		colors[tk.box_color] = true
	await Walk.to_drive(self, m)
	var tab_names := Walk.vehicle_names(m)
	await Walk.pick_vehicle(self, m, 2)
	var drawn_tab: Array = _drawn(town)
	var drawn_ok: bool = town.trucks.size() == 3 and m.state.trucks.size() == 3 and drawn_small == [0] and m.view == m.View.DRIVE \
			and tab_names == ["내 트럭 +%d" % m.state.truck(0).star, "2호차 +%d" % m.state.truck(1).star, "3호차 +%d" % m.state.truck(2).star] and town.view_truck == 2 and m.picker.current == 2 and drawn_tab == [2]   # v11 U36 줄에 단계, U63 탈것 고르기
	var money_before: int = m.state.money - m.state.fuel_due   # v11 C4: 돈 − 쌓인 기름값 = 예전 식 돈 (주유·외상과 상관없이)
	var tips_before: int = m.tips_total
	var log_before: int = town.payout_log.size()
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	await _wait(6.0)
	Engine.time_scale = 0.0
	await _frames(1)
	await Walk.to_small(self, m)
	var drawn_back: Array = _drawn(town)
	drawn_ok = drawn_ok and town.view_truck == 0 and drawn_back == [0]
	var got := 0
	var per_truck := [0, 0, 0]
	var helper_ok := true
	var helper_amounts := {}
	for e: Array in town.payout_log.slice(log_before):
		got += e[1] - e[2]   # v11 C4: '+금액' − 그 안의 기름값 = 예전 식 내 돈
		per_truck[e[0]] += 1
		if e[0] > 0:   # 보조 트럭 +0: 보통 배송만 (대형·VIP는 +15부터), 팁 없음 (능력치는 내 트럭만)
			var gross := Trip.parcel_pay(b, m.state, e[0])
			var net: int = Trip._split(b, m.state, e[0], gross)[2]
			helper_ok = helper_ok and e[1] - e[2] == net and net < gross and e[2] > 0
			helper_amounts[e[1]] = true
	var money_ok: bool = m.state.money - m.state.fuel_due - money_before == got + (m.tips_total - tips_before)
	_report(drawn_ok and colors.size() == 3 and helper_ok and money_ok and per_truck[1] > 0 and per_truck[2] > 0,
			"④ 트럭 %d대 (짐칸 색 %d가지), 그려진 트럭: 작은 창 %s / 큰 운전 화면 탭 %s → [3호차] %s / [작게] 뒤 %s, '+금액' 트럭별 %s건, 보조 트럭 '+금액' %s = 번 돈 %s − 직원 몫 − 세금, '+금액'·팁 합 %s = 늘어난 돈 %s" % [
			town.trucks.size(), colors.size(), drawn_small, tab_names, drawn_tab, drawn_back, per_truck, helper_amounts.keys(), Fmt.money(Trip.parcel_pay(b, m.state, 1)),
			Fmt.money(got + m.tips_total - tips_before), Fmt.money(m.state.money - m.state.fuel_due - money_before)])
	await _close(m)

	# ⑤ 꺼둔 동안 요약: 대리점(보조 트럭 2대, 노하우 경험치 줄도 있는 가장 긴 때) → 직원 몫·세금 줄 / 개인 기사 → 그 줄 없음
	var away_lines := []
	var fails_before := fails.size()
	for agency in [true, false]:
		var s := GameState.new_game()
		if agency:
			_agency_with_helpers(b, s, 2)
		s.abilities["knowhow"] = 3   # 노하우 경험치 줄도 나오게 (가장 긴 요약)
		s.ability_points = 3
		s.quest_index = Quest.count(b)
		Save.write_file(TEST_SAVE, s, int(Time.get_unix_time_from_system()) - 20 * HOUR)
		m = await _launch(b, false)
		await _open_big(m)
		var r: Dictionary = m.offline_report
		var note: String = m.popup.note_text()
		var line := "직원 몫 −%s · 세금 −%s" % [Fmt.money(r.get("staff", -1)), Fmt.money(r.get("tax", -1))]
		var fits: bool = m.popup.visible and m.canvas_rect.encloses(m.popup.get_global_rect())
		if agency:
			away_lines.append(note.split("\n"))
			_check(fits and note.contains(line) and r["staff"] > 0 and r["tax"] > 0 and r["xp"] > 0, "대리점 요약 '%s' (기대 '%s')" % [note, line])
		else:
			_check(fits and not note.contains("직원 몫") and not note.contains("세금"), "개인 기사 요약에 직원 몫·세금 줄: '%s'" % note)
		await _close(m)
	_report(fails.size() == fails_before,
			"⑤ 꺼둔 동안 요약: 대리점(보조 트럭 2대) '%s' = apply_offline staff·tax, 작은 창에선 안 뜨고 큰 화면을 열 때 캔버스 안 / 개인 기사는 그 줄 없음" % [away_lines])

	# ⑥ en: 창업 줄(모자람·한 번 더·창업 뒤), 탈것 고르기 (U63), 타이어 잠김 글, 창업 알림, 꺼둔 동안 줄
	TranslationServer.set_locale("en")
	Save.delete_file(TEST_SAVE)
	m = await _launch(b)
	p = m.panel
	d = p.driver
	var texts := []
	m.state.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: 시골 1위 (v11 C34 창업 조건)
	m.state.money = price - 1000
	await Walk.open_building(self, m, "depot")
	await Walk.open_tab(self, m, "depot", "upgrade")
	await _frames(2)
	texts.append(d._agency.text)
	m.state.money = price + 50000000
	await _frames(2)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(2)
	texts.append(d.found_button.text)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(3)
	texts.append(d._agency.text)
	texts.append_array(m.town.notices_shown + m.town._notice_queue)
	m.state.company_stage = 0   # 준비: 잠김 글을 보려고 잠깐 개인 기사로
	await Walk.open_building(self, m, "tuning")
	await _frames(2)
	await Walk.open_setting(self, m)
	await _frames(2)
	texts.append(p.setting._lock_note.text)
	texts.append(p.setting.part_buttons["tire"].text)
	m.state.company_stage = 1
	_agency_with_helpers(b, m.state, 2)   # v9 C3: 보조 트럭 값이 json에서 올라서 돈을 값만큼 채우고 삼
	await _frames(3)
	texts.append_array(m.picker.cells.map(func(c): return " ".join(c.map(func(l): return l.text)).strip_edges()))   # U63 줄 (이름·단계·시간당·강화 가능)
	texts.append_array(m.picker.cells.map(func(c): return c[0].text))   # 이름 칸 ("Truck 2")
	texts.append(m.picker.button.text)
	await _close(m)
	var s_en := GameState.new_game()
	_agency_with_helpers(b, s_en, 1)
	Save.write_file(TEST_SAVE, s_en, int(Time.get_unix_time_from_system()) - 3 * HOUR)
	m = await _launch(b, false)
	await _open_big(m)
	var en_note: String = m.popup.note_text()
	texts.append_array(en_note.split("\n"))
	await _close(m)
	var bad := texts.filter(func(x): return _untranslated(String(x)))
	_report(bad.is_empty() and texts.has("Agency (Residential)") and texts.has("Truck 2") and texts.has("Truck 3") and en_note.contains("Staff share"),
			"⑥ en 창업 줄·탈것 고르기·타이어 잠김·알림·꺼둔 동안 줄 %d개에 한글·키 없음 %s" % [texts.size(), bad])
	print("    en: %s" % [texts])

	# ⑦ 창 크기: ko·en
	var fit := {}
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		Save.delete_file(TEST_SAVE)
		m = await _launch(b)
		fit[loc] = await _check_fits(m, b)
		await _close(m)
	TranslationServer.set_locale("ko")
	_report(fit["ko"].is_empty() and fit["en"].is_empty(),
			"⑦ ko·en 큰 화면 %d가지: 물류센터 [창고·할 일](창업 전 모자람·뒤), 탈것 고르기 + [엔진 강화](명장 방문·퍼짐·스페어 없음·결과 두 줄)·[세팅](고르는 화면)이 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 / 작은 창 1배·2배: 트럭 3대 중 내 트럭만 캔버스 안에 그려지고 '+금액' 10개 중 내 트럭 것만 창 안 %s %s" % [
			FIT_SIZES.size(), fit["ko"], fit["en"]])

	await _u2(b)
	await _u3(b)

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## ⑦: 큰 화면 5가지 (물류센터 창업 전·뒤, 탈것 고르기 + [엔진 강화]·[세팅]) + 작은 창 1배·2배 (트럭 3대). 문제 목록
func _check_fits(m: Node, b: Balance) -> Array:
	var p = m.panel
	var d = p.driver
	var town = m.town
	var s: GameState = m.state
	var bad := []
	s.quest_index = 0
	s.money = Company.agency_price(b) / 3   # 창업 줄 모자란 금액, 창고·야간팀도 모자람 (가장 길 때)
	await Walk.open_building(self, m, "depot")
	for phase in ["창업 전", "창업 뒤"]:
		if phase == "창업 뒤":
			_agency_with_helpers(b, s, 2)
			s.money = 0
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			await Walk.open_tab(self, m, "depot", "upgrade")
			await _frames(3)
			_fit(m, bad, "물류센터 %s" % phase, size, d._agency.is_visible_in_tree())   # v10c U2: 주간 목표는 다른 탭
	# 튜닝숍: 3호차 +18 스페어 없음, 명장 방문 중, 결과 두 줄 / [세팅] 3호차 타이어 고르는 화면 (가장 긴 줄)
	s.truck(0).star = b.master_unlock_star
	await _frames(2)
	s.visit_weekday = Master.weekday(now)   # 준비: +10으로 열린 주 손님(명장)이 오늘 오게 (v9 주간 방문: 고른 요일 = 오늘)
	await _frames(1)
	var t2 = s.truck(2)
	t2.star = 18
	s.spares = 0
	s.money = Economy.enhance_cost(b, 18, s) * 3
	var tp: Dictionary = t2.part("tire")
	tp["grade"] = 3
	tp["lines"] = ["junk_scent", "junk_radio", "maint_cut"]
	tp["pending"] = { "grade": 4, "lines": ["junk_scent", "junk_radio", "junk_cupholder"] }
	await Walk.open_building(self, m, "tuning")
	await _frames(2)
	await Walk.pick_vehicle(self, m, 2)
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		await Walk.open_tab(self, m, "car_center", "enhance")
		p.show_result(tr("RESULT_DESTROY"), Feel.COLOR_DANGER, Feel.DESTROY_TEXT_SIZE, tr("RESULT_DESTROY_NOTE") % [b.broken_drop_to, 0] + "
" + tr("RESULT_CLIMB_BACK") % [18, "123시간 45분"])   # 준비: 결과 두 줄 (v11 U107 + 다시 오르는 시간 줄)
		await _frames(3)
		_fit(m, bad, "강화 칸", size, m.picker.button.is_visible_in_tree() and p.engine.detail_lines().has(p.engine._master_line.text) and Visitor.master_bonuses_on(s, b).size() == 3 and p.engine._danger_note.visible \
				and p.engine._wait.visible and p.engine.to_car_button.visible and p.engine._title.text == tr("GARAGE_TITLE") % 18)
		await Walk.open_setting(self, m)
		await _frames(1)
		_click(p.setting.part_buttons["tire"].get_global_rect().get_center())
		await _frames(3)
		_fit(m, bad, "세팅 칸", size, m.picker.button.is_visible_in_tree() and p.setting._choose.is_visible_in_tree())
	# 작은 창 1배·2배: 트럭 3대 중 내 트럭만 캔버스 안에 그려짐, "+금액" 10개(트럭 0·1·2 섞임) 중 내 트럭 것만 창 안에 뜸
	await Walk.to_small(self, m)
	for k in Feel.SMALL_SCALES:
		m.screen.set_small_scale(k)   # 준비: 메뉴의 작은 창 1배·2배 (메뉴는 화면 없는 실행에 없음)
		root.size = Feel.SMALL_CANVAS * k
		await _frames(3)
		var body: Rect2 = town.truck.body_rect()
		var body_win := Rect2(town.to_view(body.position), body.size * town.zoom)
		if town.trucks.size() != 3 or _drawn(town) != [0] or not m.canvas_rect.encloses(body_win):
			bad.append("작은 창 %d배: 트럭 %d대, 그려진 트럭 %s, 내 트럭 %s (캔버스 %s)" % [k, town.trucks.size(), _drawn(town), body_win, m.canvas_rect])
		var before: int = town.payouts().size()
		for i in 10:
			town.show_payout(1875 * (i + 1), ["normal", "large", "vip"][i % 3], i % 2 == 0, i % 3)
		await _frames(1)
		var floating: Array = town.payouts()
		if floating.size() - before != 4:   # i % 3 == 0 → 0, 3, 6, 9
			bad.append("작은 창 %d배: 내 트럭 '+금액' 4개여야 하는데 %d개" % [k, floating.size() - before])
		for l: Label in floating:
			var r := l.get_global_rect()
			if not m.canvas_rect.encloses(r) or r.position.y - float(l.get_meta(&"rise")) < m.canvas_rect.position.y - 0.5:
				bad.append("작은 창 %d배: '%s' 글자가 창 밖 %s" % [k, l.text, r])
	m.screen.set_small_scale(1)
	root.size = Feel.SMALL_CANVAS
	await _frames(2)
	return bad


## 큰 화면 한 칸이 캔버스(정수배 3배 이상) 안이고 [뒤로]·[작게]·[설정]과 안 겹치나. shown = 그 칸에서 꼭 보여야 하는 것들이 보이나
func _fit(m: Node, bad: Array, what: String, size: Vector2i, shown: bool) -> void:
	var pr: Rect2 = m.panel.get_global_rect()
	if not shown or m.canvas_scale < 3 or not m.canvas_rect.encloses(pr) or pr.intersects(m.back_button.get_global_rect()) \
			or pr.intersects(m.small_button.get_global_rect()) or pr.intersects(m.settings_button.get_global_rect()) 			or (m.picker.visible and pr.intersects(m.picker.button.get_global_rect())):   # v11 U63 위쪽 탈것 고르기
		bad.append("%s %dx%d %s%s" % [what, size.x, size.y, pr, "" if shown else " (보여야 할 줄이 안 보임)"])


## 준비: 창업 + 보조 트럭 n대 (돈은 계산 쪽 함수로 내고 그대로 둠)
func _agency_with_helpers(b: Balance, s: GameState, n: int) -> void:
	if Company.stage(s) == 0:
		s.money += Company.agency_price(b)
		s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
		Company.found(b, s)
	b.chapters[s.company_stage]["helpers"] = maxi(b.chapters[s.company_stage]["helpers"], n)   # 시험 준비: v11 C9 장별 보조 트럭 수 위로
	while Company.helper_count(s) < n:
		s.money += Company.helper_price(b, s)
		Company.buy_helper(b, s)


## 동네 알림에 text가 떴거나 차례를 기다리나
func _noticed(town: Node, text: String) -> bool:
	return town.notices_shown.has(text) or town._notice_queue.has(text)


## en 화면에 한글이나 번역 키가 그대로 보이나
func _untranslated(x: String) -> bool:
	for prefix in ["AGENCY_", "TRUCK_", "SETTING_", "NOTICE_", "RETURN_", "DEPOT_", "QUEST_", "GARAGE_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


## 저장 파일의 상태 (없으면 null)
func _saved_state(b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	return r["state"] if r["status"] == Save.Status.OK else null


## 운전 장면에 그려진 트럭 번호들 (보는 트럭 하나만이어야 함)
func _drawn(town: Node) -> Array:
	var out := []
	for i in town.trucks.size():
		if town.trucks[i].visible:
			out.append(i)
	return out


## 작은 창에서는 복귀 팝업이 안 뜸 → 짧게 눌러 큰 화면을 엶 (미뤄 둔 팝업이 이때 뜸)
func _open_big(m: Node) -> void:
	_check(not m.popup.visible, "작은 창에 복귀 팝업이 뜸")
	Walk.tap_small(self, m)
	await _frames(3)


## 큰 운전 화면으로 (가게·마을이면 작은 창을 거쳐서: 작은 창으로 가면 다음 큰 화면은 운전부터)
func _to_drive(m: Node) -> void:
	await Walk.to_small(self, m)
	await Walk.to_drive(self, m)


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤). fresh = 새 게임이라 급송 벨을 끔 (저장을 읽어 켤 때는 false)
func _launch(b: Balance, fresh := true) -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	m.now_local_override = now
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else FULL_SIZE)
	if fresh:
		m.state.rush_enabled = false   # 벨이 난수·말풍선을 끼우지 않게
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


## cond가 참이 될 때까지 프레임을 돌림 (진짜 시간 seconds까지). 됐으면 true
func _until(cond: Callable, seconds: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call():
		if Time.get_ticks_msec() - t0 > seconds * 1000.0:
			return false
		await process_frame
	return true


## 진짜 시간 seconds 동안 기다림 (게임 시간이 멈춰 있어도)
func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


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


# ---------------- U2: 사무실 건물·사무실 화면·구석 줄 "시내 N위"·1위 알림 ----------------

func _u2(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	var m := await _launch(b)
	var town = m.town
	var vil = m.village
	var p = m.panel
	var o = p.office
	m.state.quest_index = Quest.count(b)   # 할 일 보상 돈이 안 끼게

	# ① v11 U61: 창업 전에도 마을에 사무실 (시골 순위 C34), 구석 줄 "N위" → 사무실 자리 클릭 → 사무실 가게
	await Walk.to_village(self, m)
	var spot: Vector2 = vil.view_rect(Feel.VILLAGE_SPOTS[Village.OFFICE]).get_center()
	var none_ok: bool = vil.building_rects().has(Village.OFFICE) and vil._signs[Village.OFFICE].visible and vil.building_at(spot) == Village.OFFICE \
			and town._rank_label.is_visible_in_tree() and town._rank_label.text == "%d위" % Company.rank(b, m.state)
	_click(spot)
	await _frames(3)
	await Walk.skip_talk(self, m)   # U9 잡담 → 메뉴 판
	none_ok = none_ok and m.view == m.View.SHOP and p.building == Village.OFFICE and p.office.is_visible_in_tree()
	_agency_with_helpers(b, m.state, 0)   # 준비: 창업 (창업 클릭은 U1 ①)
	await _frames(3)
	await Walk.to_village(self, m)
	var r_office: Rect2 = vil.building_rects().get(Village.OFFICE, Rect2())
	var shown_ok: bool = vil._signs[Village.OFFICE].is_visible_in_tree() and vil._signs[Village.OFFICE].text == "사무실" \
			and r_office.has_area() and m.canvas_rect.encloses(r_office)
	_click(spot)
	await _frames(3)
	await Walk.skip_talk(self, m)
	var open_ok: bool = m.view == m.View.SHOP and p.building == Village.OFFICE and o.is_visible_in_tree() and p._npc_name.text == "사무실 실장"
	await Walk.open_building(self, m, "tuning")
	await _frames(2)
	await Walk.open_building(self, m, Village.OFFICE)
	await _frames(2)
	open_ok = open_ok and p.building == Village.OFFICE and p.tab_buttons["trucks"].is_visible_in_tree() \
			and o.is_visible_in_tree() and not p.driver.visible
	var overlap: Array = await _office_overlaps(m)
	_report(none_ok and shown_ok and open_ok and overlap.is_empty(),
			"U2 ① 창업 전에도 마을에 사무실·구석 줄 순위 (v11 U61 시골 순위), 누르면 사무실 / 창업 뒤: 마을에 '사무실' (캔버스 안), 마을 클릭 → 사무실 가게 (다른 가게에 갔다 와도), 큰 화면 %d가지에서 다른 건물·전화 아이콘·처음 말풍선·구석 줄·[작게]·[설정]과 안 겹침 %s" % [
			FIT_SIZES.size(), overlap])

	# ② [트럭] 칸: 모자라면 꺼짐 + 모자란 금액 → 사기 → 돈 −값·트럭 +1·저장·운전 장면 트럭 → 다 사면 "더 살 수 없어요"
	await Walk.open_building(self, m, Village.OFFICE)
	await Walk.open_tab(self, m, "office", "trucks")
	for x: Balance in [b, m.balance]:   # 시험 준비: 2장에서 2대까지 (v11 C9 장별 제한 전 흐름 그대로)
		x.chapters[1]["helpers"] = 2
	var price1 := Company.helper_price(b, m.state)
	m.state.money = price1 - 1
	await _frames(2)
	var empty_text: String = o._no_helper.text
	var short_note: String = o._buy_note.text
	var buy_text: String = o.buy_button.text
	_click(o.buy_button.get_global_rect().get_center())
	await _frames(2)
	var short_ok: bool = o.buy_button.disabled and o._no_helper.is_visible_in_tree() and empty_text == "아직 보조 트럭이 없어요" \
			and short_note == "%s 모자람 · %s" % [Fmt.money(1), _wait_for(b, m.state, price1)] and buy_text == "보조 트럭 사기 (%s)" % Fmt.money(price1) and m.state.trucks.size() == 1
	m.state.money = price1 + 777
	await _frames(2)
	_click(o.buy_button.get_global_rect().get_center())
	await _frames(3)
	var saved = _saved_state(b)
	var line1: String = o.truck_lines[0].text if o.truck_lines.size() > 0 else ""
	var buy1_ok: bool = m.state.trucks.size() == 2 and m.state.money == 777 and saved != null and saved.trucks.size() == 2 and saved.money == 777 \
			and town.trucks.size() == 2 and not o._no_helper.visible \
			and line1 == "2호차  +0 · 시간당 %s" % Fmt.money(int(Trip.hourly_income(b, m.state, 1)))
	var price2 := Company.helper_price(b, m.state)
	m.state.money = price2
	await _frames(2)
	_click(o.buy_button.get_global_rect().get_center())
	await _frames(3)
	saved = _saved_state(b)
	var full_ok: bool = m.state.trucks.size() == 3 and m.state.money == 0 and saved != null and saved.trucks.size() == 3 and town.trucks.size() == 3 \
			and not o.buy_button.visible and o._buy_note.is_visible_in_tree() and o._buy_note.text == tr(Company.helper_lock(b, m.state)) \
			and o.truck_lines[1].text.begins_with("3호차  +0")
	_report(short_ok and buy1_ok and full_ok,
			"U2 ② [트럭]: '%s', 모자라면 [%s] 꺼짐 + '%s' / 사기 → 돈 −%s·트럭 2대·저장·운전 장면 트럭 2대, '%s' / 한 대 더 (−%s) → 3대, 버튼 없어지고 '%s'" % [
			empty_text, buy_text, short_note, Fmt.money(price1), line1, Fmt.money(price2), o._buy_note.text])

	# ③ [순위표]: 잠긴 줄 3개, 내 줄 = Company.rank, "다음 순위까지" = next_gap, 라이벌은 매출이 큰 순서. 시작(꼴찌 쪽)과 중간 두 경우
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	var locked: Array = o.locked_rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text)   # v11 U61 주택가 줄은 시골에서만
	var ranks_seen := []
	var rank_ok: bool = locked == ["세계 순위표 · 잠김", "전국 순위표 · 잠김", "도시 순위표 · 잠김"] and o.locked_rows[0].is_visible_in_tree()
	for target in ["start", "middle"]:
		if target == "middle":   # 준비: 시작과 다른 중간 순위가 되는 단계 (라이벌 숫자에 따라 +0 세 대가 이미 중간일 수도 있어서)
			_set_stars_for_rank(b, m.state, func(r): return r > 2 and r < b.chapters[1]["rivals"].size() and r != ranks_seen[0][0])
		await _frames(2)
		var rank := Company.rank(b, m.state)
		var row := _row_with(o.rank_rows, "우리 대리점")
		var amounts := []
		for l: Label in o.rank_rows:
			amounts.append(l.text)
		ranks_seen.append([rank, row + 1, o._rank_next.text])
		var shown: Array = o.rank_rows.filter(func(l): return l.is_visible_in_tree())   # v11 U61 시골(10곳)에서 먼저 만든 줄은 숨음
		rank_ok = rank_ok and shown.size() == b.chapters[1]["rivals"].size() + 1 and row == rank - 1 \
				and o.rank_rows[row].get_theme_color("font_color") == Feel.COLOR_STAR \
				and o.rank_rows[row].text == "%d. 우리 대리점 · 시간당 %s" % [rank, Fmt.money(int(Company.hourly_sales(b, m.state)))] \
				and o._rank_next.text == "다음 순위까지 시간당 %s" % Fmt.money(ceili(Company.next_gap(b, m.state))) \
				and _rivals_in_order(shown, Company.rival_sales(b, m.state), Company.rival_trucks(b, m.state), row, Company.rival_names(b, m.state))
	_report(rank_ok and ranks_seen[0][0] != ranks_seen[1][0],
			"U2 ③ [순위표]: 잠긴 줄 %s, 내 줄 위치·Company.rank·다음 순위까지 %s, 라이벌 %d곳은 매출 큰 순서 (이름 balance 순서·금액 Company.rival_sales)" % [locked, ranks_seen, b.chapters[1]["rivals"].size()])

	# ④ [장부]: 게임 시간을 돌린 뒤 숫자 = Company.today, 세율표 5줄·지금 단계(대리점) 강조
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	await _wait(3.0)
	Engine.time_scale = 0.0
	await _frames(1)
	await Walk.open_tab(self, m, "office", "books")
	await _frames(2)
	var d := Company.today(m.state)
	var books := [o._sales.text, o._staff.text, o._tax.text, o._profit.text]
	var taxes: Array = o.tax_rows.map(func(l): return l.text)
	var lit := []
	for i in o.tax_rows.size():
		if o.tax_rows[i].get_theme_color("font_color") == Feel.COLOR_STAR:
			lit.append(i)
	var books_ok: bool = d["staff"] > 0 and d["tax"] > 0 and d["profit"] == d["sales"] - d["staff"] - d["tax"] and books == [
			"매출 %s" % Fmt.money(d["sales"]), "직원 몫 −%s" % Fmt.money(d["staff"]), "세금 −%s" % Fmt.money(d["tax"]),
			"순이익 %s" % Fmt.money(d["profit"])] \
			and taxes == ["개인 기사 · 0%", "대리점 · 3%", "지역 택배사 · 5%", "전국 택배사 · 7%", "글로벌 · 10%"] and lit == [1]
	_report(books_ok, "U2 ④ [장부]: %s = Company.today, 세율표 %s, 강조 줄 %s (대리점)" % [books, taxes, lit])

	# ⑤ 구석 줄 "N위" (v10b Q35-13: 지역 이름 뺌) = Company.rank: 큰 운전 화면에 캔버스 안, 작은 창은 돈만 보여서 숨김 (창업 전 없음은 ①)
	await _to_drive(m)
	var rl: Rect2 = town._rank_label.get_global_rect()
	var drive_ok: bool = town._rank_label.is_visible_in_tree() and town._rank_label.text == "%d위" % Company.rank(b, m.state) \
			and m.canvas_rect.encloses(rl) and m.canvas_rect.encloses(town._hud.get_global_rect())
	await Walk.to_small(self, m)
	_report(drive_ok and not town._rank_label.is_visible_in_tree() and town._rank_label.text == "%d위" % Company.rank(b, m.state),
			"U2 ⑤ 구석 줄 '%s' = Company.rank %d, 큰 운전 화면 캔버스 안 %s / 작은 창은 숨김" % [town._rank_label.text, Company.rank(b, m.state), rl])

	# ⑥ 1위: 매출이 라이벌을 다 넘으면(준비: 트럭 3대 전부 최대) 알림 한 번, 순위표 맨 위 내 줄 1위 색, 껐다 켜도 다시 안 뜸
	var first_text := "주택가 1위! 사무실에서 [도시 진출]을 누를 수 있어요"   # U20: 2장 1위
	_max_out(b, m.state)
	await _frames(3)
	Engine.time_scale = 1.0
	await _wait(0.5)
	Engine.time_scale = 0.0
	var count1 := _count_notice(town, first_text)
	await Walk.open_building(self, m, Village.OFFICE)
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	var top_ok: bool = _row_with(o.rank_rows, "우리 대리점") == 0 and o.rank_rows[0].get_theme_color("font_color") == Feel.COLOR_RANK_FIRST \
			and o._rank_next.text == "주택가 1위! [도시 진출]로 도시에 갈 수 있어요" and town._rank_label.text == "1위"
	var top_next: String = o._rank_next.text
	var top_hud: String = town._rank_label.text
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)   # 창을 닫을 때처럼 (main이 저장)
	saved = _saved_state(b)
	var saved_first: bool = saved != null and saved.rank_first_done
	await _close(m)
	m = await _launch(b, false)
	Engine.time_scale = 1.0
	await _wait(0.5)
	Engine.time_scale = 0.0
	var count2 := _count_notice(m.town, first_text)
	_report(count1 == 1 and top_ok and saved_first and count2 == 0 and Company.rank(b, m.state) == 1,
			"U2 ⑥ 처음 1위 → 알림 '%s' %d번, 순위표 맨 위 내 줄 1위 색·'%s', 구석 줄 '%s', 저장 / 다시 켜면 알림 %d번" % [
			first_text, count1, top_next, top_hud, count2])
	await _close(m)

	# ⑦ en 글자 + 창 크기 (ko·en 큰 화면 5가지 × 세 칸, 작은 화면 3가지)
	var fit := {}
	var texts := []
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		Save.delete_file(TEST_SAVE)
		m = await _launch(b)
		m.state.quest_index = Quest.count(b)
		_agency_with_helpers(b, m.state, 1)
		m.state.money = 0
		await _frames(3)
		await Walk.open_building(self, m, Village.OFFICE)
		fit[loc] = await _check_fits_u2(m, b)
		if loc == "en":   # 큰 화면 사무실을 다시 열고 세 칸 글자
			await Walk.open_building(self, m, Village.OFFICE)
			o = m.panel.office
			for pg in [o.Page.TRUCKS, o.Page.RANK, o.Page.BOOKS]:
				await Walk.open_tab(self, m, "office", ["trucks", "rank", "books"][pg])
				await _frames(2)
				texts.append_array(_visible_texts(o))
			texts.append_array([m.panel._npc_name.text, m.panel._talk.text, m.panel._tab_name.text,
					m.village._signs[Village.OFFICE].text, m.town._rank_label.text])
			_max_out(b, m.state)
			Engine.time_scale = 1.0
			await _wait(0.3)
			Engine.time_scale = 0.0
			texts.append_array(m.town.notices_shown + m.town._notice_queue)
			await Walk.open_tab(self, m, "office", "rank")
			await _frames(2)
			texts.append(o._rank_next.text)
		await _close(m)
	var top_en := String(TranslationServer.translate(b.chapters[1]["rival_names"][-1]))   # 1위 라이벌 이름 (U20: 화면은 2장 라이벌 이름 키, 아직 en)
	TranslationServer.set_locale("ko")
	var bad := texts.filter(func(x): return _untranslated(String(x)) or String(x).contains("RIVAL_") or String(x).contains("STAGE_") \
			or String(x).contains("OFFICE_") or String(x).contains("RANK_") or String(x).contains("BOOKS_") or String(x).contains("TAX_"))
	_report(bad.is_empty() and texts.has("Office") and texts.any(func(x): return String(x).contains(top_en)) and texts.size() > 30,
			"U2 ⑦ en 사무실 세 칸·건물·구석 줄·1위 알림 글자 %d개에 한글·키 없음 %s" % [texts.size(), bad])
	print("    en: %s" % [texts])
	_report(fit["ko"].is_empty() and fit["en"].is_empty(),
			"U2 ⑦ ko·en 큰 화면 %d가지: 사무실 [트럭]·[순위표]·[장부]가 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 / 큰 운전 화면: '시내 N위'·탈것 고르기 (3대)가 캔버스 안 %s %s" % [
			FIT_SIZES.size(), fit["ko"], fit["en"]])


## U2 ①: 큰 화면 5가지 마을에서 사무실(빛남·간판 포함)이 캔버스 안이고 다른 건물·전화 아이콘·처음 말풍선·구석 줄·[작게]·[설정]과 안 겹치나. 문제 목록
func _office_overlaps(m: Node) -> Array:
	var town = m.town
	var vil = m.village
	var bad := []
	await Walk.to_village(self, m)
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		town.set_rush(true, 1.0, 0)   # 준비: 급송 전화 아이콘·처음 말풍선을 띄운 채로 (자리만 봄. 다음 프레임에 main이 되돌림)
		vil.set_hint(true)
		var sign: Label = vil._signs[Village.OFFICE]
		var glow: float = Feel.BUILDING_GLOW_PX * vil.zoom
		var r: Rect2 = vil.building_rects()[Village.OFFICE].grow(glow).merge(sign.get_global_rect())
		var others := [["전화 아이콘", town.rush_button.get_global_rect()], ["처음 말풍선", vil.hint.get_global_rect()],
				["구석 줄", town._hud.get_global_rect()], ["[작게]", m.small_button.get_global_rect()], ["[설정]", m.settings_button.get_global_rect()]]
		for id: String in Village.BUILDINGS:
			others.append([id, vil.building_rects()[id].grow(glow)])
		if not town.rush_button.is_visible_in_tree() or not m.canvas_rect.encloses(r):
			bad.append("%dx%d 사무실 %s 캔버스 %s 밖 (전화 아이콘 보임 %s)" % [size.x, size.y, r, m.canvas_rect, town.rush_button.is_visible_in_tree()])
		for o in others:
			if r.intersects(o[1]):
				bad.append("%dx%d 사무실 ↔ %s" % [size.x, size.y, o[0]])
	town.set_rush(false, 0.0, 0)
	vil.set_hint(false)
	root.size = FULL_SIZE
	await _frames(2)
	return bad


## U2 ⑦: 큰 화면 5가지 × 사무실 세 칸 + 큰 운전 화면 5가지 ("시내 N위"·탈것 고르기 3대). 문제 목록
func _check_fits_u2(m: Node, b: Balance) -> Array:
	var p = m.panel
	var o = p.office
	var town = m.town
	var bad := []
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		for pg in [o.Page.TRUCKS, o.Page.RANK, o.Page.BOOKS]:
			await Walk.open_tab(self, m, "office", ["trucks", "rank", "books"][pg])
			await _frames(3)
			var shown: bool = o._buy_note.is_visible_in_tree() if pg == o.Page.TRUCKS else (o.rank_rows.size() == b.chapters[1]["rivals"].size() + 1 \
					and o.rank_rows[-1].is_visible_in_tree() and o.locked_rows[0].is_visible_in_tree() if pg == o.Page.RANK \
					else o.tax_rows.size() == 5 and o.tax_rows[-1].is_visible_in_tree())
			_fit(m, bad, "사무실 %s" % ["트럭", "순위표", "장부"][pg], size, shown)
	_agency_with_helpers(b, m.state, 2)
	m.state.money = 0
	await _to_drive(m)
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		var rl: Rect2 = town._rank_label.get_global_rect()
		var tabs: Rect2 = m.picker.button.get_global_rect()   # v11 U63 탈것 고르기 버튼
		if not town._rank_label.is_visible_in_tree() or not m.canvas_rect.encloses(rl) or not m.canvas_rect.encloses(town._hud.get_global_rect()) \
				or m.picker.count() != 3 or not m.picker.button.is_visible_in_tree() or not m.canvas_rect.encloses(tabs):
			bad.append("%dx%d 운전 화면 구석 줄 %s·탈것 고르기 %s 캔버스 %s 밖" % [size.x, size.y, rl, tabs, m.canvas_rect])
	root.size = FULL_SIZE
	await _frames(2)
	return bad


## 준비: 모든 트럭 단계를 0부터 올려 cond(순위)를 처음 만족하는 단계로 (순위는 Company.rank로만 봄)
func _set_stars_for_rank(b: Balance, s: GameState, cond: Callable) -> void:
	for boosted in [false, true]:   # v9 C4: 라이벌이 커져서 단계만으로 안 되면 부품·능력치도 최대로 두고 단계를 다시 훑음
		if boosted:
			_max_out(b, s)
			for i in s.trucks.size():   # 사이드 스텝 상하차는 한 번에 몇 배라 빼야 단계를 올리며 중간 순위를 지나감
				s.truck(i).part("side_step")["lines"] = []
		for star in b.max_star + 1:
			for i in s.trucks.size():
				s.truck(i).star = star
			if cond.call(Company.rank(b, s)):
				return
	push_error("조건에 맞는 순위가 되는 단계가 없음")


## 준비: 트럭 전부 최대 단계 + 부품 전부 최고 등급 + 내 트럭 매출 능력치(상하차·친절·협상) 최대 (시내 1위가 되게.
## json 0.19: 3대 +30 전부 최대 ≈ 4,125만은 1위 라이벌 4,830만보다 낮아서 능력치까지 ≈ 5,518만 (1위보다 +14%). 노선은 시내 그대로.
## json 0.23 (v9 C4): 1위 라이벌 6,240만 > 능력치까지 ≈ 5,566만이라 사이드 스텝은 상하차 줄 (사이드 스텝 최대 = 상하차 3줄))
func _max_out(b: Balance, s: GameState) -> void:
	for id in ["unload", "kind", "nego"]:
		s.ability_points += Ability.max_points(b, id) - Ability.points(s, id)
		s.abilities[id] = Ability.max_points(b, id)
	for i in s.trucks.size():
		s.truck(i).star = b.max_star
		for part: String in Setting.part_ids(b):
			var pt: Dictionary = s.truck(i).part(part)
			pt["grade"] = Setting.max_grade(b)
			var line: String = { "cargo_box": "cargo", "side_step": "unload_speed" }.get(part, "speed")
			pt["lines"] = []
			for k in Setting.line_count(b, Setting.max_grade(b)):
				pt["lines"].append(line)
	if Company.rank(b, s) != 1:
		push_error("전부 최대여도 시내 1위가 아님 (순위 %d, 시간당 매출 %d < 1위 라이벌 %d)" % [Company.rank(b, s), Company.hourly_sales(b, s), Company.rival_sales(b, s)[-1]])


## 글자에 text가 들어간 첫 줄 번호 (없으면 −1)
func _row_with(rows: Array, text: String) -> int:
	for i in rows.size():
		if rows[i].text.contains(text):
			return i
	return -1


## 내 줄을 뺀 순위 줄이 라이벌 이름·매출을 큰 순서로 보여 주나 (balance rivals는 오름차순)
func _rivals_in_order(rows: Array, sales: PackedFloat64Array, trucks: Array, mine: int, names: Array) -> bool:   # U20 names = Company.rival_names   # sales = Company.rival_sales (v9: 창업 뒤 자라는 값), trucks = Company.rival_trucks (v9c)
	var rival := sales.size() - 1
	for row in rows.size():
		if row == mine:
			continue
		if rows[row].text.split(" · 넘으면 +")[0] != "%d. %s · 트럭 %d대 · 시간당 %s" % [row + 1, tr(names[rival]), trucks[rival], Fmt.money(int(sales[rival]))]:   # v11 U62 보너스 글은 check_rank
			return false
		rival -= 1
	return rival == -1


## 동네 알림에 text가 몇 번 떴나 (떠 있던 것 + 차례를 기다리는 것)
func _count_notice(town: Node, text: String) -> int:
	return town.notices_shown.count(text) + town._notice_queue.count(text)


## node 아래 보이는 Label·Button 글자 전부
func _visible_texts(node: Node) -> Array:
	var out := []
	for n in node.find_children("*", "", true, false):
		if (n is Label or n is Button) and n.is_visible_in_tree() and n.text != "":
			out.append(n.text)
	return out


# ---------------- U3: "약 N분 뒤"는 모든 트럭 시간당 내 돈 ----------------

## 대리점 트럭 3대, 돈 1,000원: 강화 칸·세팅 칸·물류센터 창고·카센터의 "약 N분 뒤"가 Company.hourly_net 기준인가 (진짜 클릭으로 칸을 열어 봄)
func _u3(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var p = m.panel
	var s: GameState = m.state
	s.quest_index = Quest.count(b)
	_agency_with_helpers(b, s, 2)
	s.truck(0).star = 5
	s.money = 1000
	await _frames(2)
	await Walk.open_building(self, m, "tuning")
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	var cost := Economy.enhance_cost(b, 5, s)
	var got := { "강화": p.engine._wait.text }
	var want := { "강화": tr("GARAGE_SHORT_WAIT") % _wait_for(b, s, cost) }
	await Walk.open_setting(self, m)
	await _frames(1)
	_click(p.setting.part_buttons["cargo_box"].get_global_rect().get_center())
	await _frames(2)
	var rc := Setting.roll_cost(b, s.truck(0).part("cargo_box")["grade"], s)
	got["세팅"] = p.setting._wait.text
	want["세팅"] = tr("SETTING_SHORT") % [Fmt.money(rc - 1000), _wait_for(b, s, rc)]
	await Walk.open_building(self, m, "depot")
	await _frames(2)
	await Walk.open_tab(self, m, "depot", "upgrade")
	await _frames(2)
	var wp := Depot.price(b, s, "warehouse")
	got["창고"] = p.driver._waits["warehouse"].text
	want["창고"] = tr("DEPOT_SHORT") % [Fmt.money(wp - 1000), _wait_for(b, s, wp)]
	await Walk.open_tab(self, m, "car_center", "store")
	var sp := Economy.spare_price(b)
	got["카센터"] = p.engine._car_wait.text
	want["카센터"] = tr("CAR_SHORT") % [Fmt.money(sp - 1000), _wait_for(b, s, sp)]
	var net := Company.hourly_net(b, s)
	_report(got == want and net != Trip.hourly_income(b, s, 0),
			"U3 대리점 트럭 3대: '약 N분 뒤' = seconds_to_afford(값, 돈, Company.hourly_net %s/시간) (내 트럭 번 돈 %s/시간 아님): %s" % [
			Fmt.money(int(net)), Fmt.money(int(Trip.hourly_income(b, s, 0))), got])
	await _close(m)


## "약 N분 뒤 가능": 돈 money에서 price를 모을 때까지 (모든 트럭 시간당 내 돈 기준)
func _wait_for(b: Balance, s: GameState, price: int) -> String:
	return Fmt.wait_text(Economy.seconds_to_afford(price, s.money, Company.hourly_net(b, s)))
