## v7b U1 완료 기준 자동 확인. 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣어서 본다.
## 돈·단계·보조 트럭·기사 레벨을 미리 넣는 것과 바퀴를 끝내는 것(_roll: 계산 쪽 Trip.advance)은 준비로만 하고,
## 확인하는 동작은 진짜 클릭이나 진짜 프레임(main이 모든 트럭을 Trip.advance)으로 한다.
## ① 사무실 [트럭]: 트럭마다 [자동] [시내] [장거리] (v9c: 처음은 자동 눌림, 더 버는 쪽 "· 추천" = Trip.best_route)
##    + "시간당 주택가 N원 · 장거리 M원" (= Trip.route_income. U4: 노선 이름은 화면에서 "주택가", UI_PLAN 5.6),
##    잠겼으면(Trip.can_long) 꺼짐 + "장거리는 엔진 +10부터", [장거리] 클릭 → Trip.set_route·저장 → "다음 바퀴부터 장거리",
##    바퀴가 바뀌면(Trip.route_id = long) 안내 사라짐, [주택가] → "다음 바퀴부터 주택가", 잠긴 트럭은 눌러도 그대로
## ② 큰 운전 화면 "장거리 배송 중 · N분 N초" (= Trip.lap_seconds_left), 두 대면 "2대 · 가장 빨리 돌아오는 시간", 장거리 바퀴가 없으면 숨김
##    + 장거리 "+금액"(전부 그 트럭 것)·팁 합 = 늘어난 돈, 경험치 = routes.long.xp_per_parcel × 배송 (물류센터 경험치 줄), 알림 "장거리 노선이 열렸어요" 한 번
## ③ 장거리 줄은 큰 운전 화면에서만 보임: 캔버스 안, 다른 글자·트럭 탭·[마을로 가기]와 안 겹침. 마을·가게·작은 창은 숨김 (값은 계속 바뀜)
## ④ 튜닝숍 [세팅] 터보: 창업 전·창업 뒤 +10 전 모두 "터보 · 대리점 + 엔진 +10에 열려요", +10 트럭은 켜짐 (v11 U23: 장거리 속도는 지워져
##    줄 = 전체 운임, "장거리 속도" 설명 줄은 안 나와야 함),
##    ko·en 큰 화면 5가지(3배 이상)에서 (창업 전, 3호차 +0, 터보, 터보 고르는 화면) 캔버스 안
## ⑤ 사무실 [트럭] 트럭 3대 + 안내 줄 ko·en 큰 화면 5가지에서 캔버스 안   ⑥ en 글자에 한글·키 없음
## U2 (기업 계약): ⑦ 평판이 기준에 닿으면 알림 "기업 계약 체결! 시간당 +N원" (계약마다 한 번), [장부] "· 그중 기업 계약 N원" = Company.today contract,
##    "기업 계약 N / 3 · 시간당 N원" = Contract.hourly, "다음 계약까지 회사 평판 N" = next_reputation − 평판, 다 맺으면 "모두 맺었어요"
##    ⑧ 돌아왔을 때 요약 "기업 계약 +N원" = apply_offline contract (계약 없으면 그 줄 없음), 작은 창에선 안 뜨고 큰 화면을 열면 캔버스 안 (ko·en)
##    ⑨ 새 퀘스트 3개 이름·설명 (큰 운전 화면 다음 할 일 줄, 물류센터)   ⑩ ko·en [장부] 큰 화면 5가지에서 캔버스 안
## 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v7b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Contract = preload("res://scripts/core/contract.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v7b.json"
const TEST_SETTINGS := "user://test_v7b_settings.cfg"
const FIT_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2200, 900)]
const LONG_NOTICE := "장거리 노선이 열렸어요"
const HOUR := 3600
const TURBO_LOCK := "터보 · 대리점 + 엔진 +10에 열려요"
const TURBO_OWN := "fare_all"   ## v11 U23 터보 전용 옵션 (C13: 장거리 속도 → 전체 운임)
const ECU_LOCK := "ECU · 엔진 +5에 열려요"   ## v9 U5: +0 트럭이면 ECU 이유도 잠김 줄 (버튼은 이름만)

var fails := PackedStringArray()
var checks := 0
var now := 0   ## 고정 현지 시각 (2026-11-18 수요일 12:00)
var en_texts := []   ## en 화면에서 모은 글자 (⑥)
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

	await _office_switch(b)
	await _long_line(b)
	await _long_money_xp(b)
	await _turbo_slot(b)
	await _u2(b)
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		var bad := await _office_fit(b, loc == "en")
		_report(bad.is_empty(), "⑤ %s 사무실 [트럭] 트럭 3대 (스위치 + 잠김·다음 바퀴 안내) 큰 화면 %d가지에서 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 %s" % [loc, FIT_SIZES.size(), bad])
	TranslationServer.set_locale("ko")
	var bad := en_texts.filter(func(x): return _untranslated(String(x)))
	_report(bad.is_empty() and en_texts.size() >= 15 and en_texts.has("The long-haul route is open"),
			"⑥ en 사무실 스위치·안내·장거리 구석 줄·알림·터보 잠김 글·장거리 속도 줄 %d개에 한글·키 없음 %s" % [en_texts.size(), bad])
	print("    en: %s" % [en_texts])

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


# ---------------- ① 사무실 [트럭] 스위치 ----------------

func _office_switch(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	_agency_with_helpers(b, s, 2)
	s.truck(1).star = 12   # 준비: 2호차만 장거리 열림 (대리점 + +10)
	await _frames(3)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "trucks")
	await _frames(2)
	var texts_ok: bool = o.route_buttons.size() == 3 and o.mine_line.is_visible_in_tree() \
			and o.mine_line.text == "내 트럭  +0 · 시간당 %s원" % Fmt.money(int(Trip.hourly_income(b, s, 0)))
	var shown := []
	for i in 3:
		for id in ["auto", "city", "long"]:
			var btn: Button = o.route_buttons[i][id]
			var name: String = {"auto": "자동", "city": "주택가", "long": "장거리"}[id]
			var want := name + " · 추천" if id == Trip.best_route(b, s, i) else name
			texts_ok = texts_ok and btn.is_visible_in_tree() and btn.text == want and btn.button_pressed == (id == "auto")
			shown.append(btn.text)
		var income := "시간당 주택가 %s원 · 장거리 %s원" % [Fmt.money(int(Trip.route_income(b, s, i, "city"))), Fmt.money(int(Trip.route_income(b, s, i, "long")))]
		texts_ok = texts_ok and o.route_incomes[i].is_visible_in_tree() and o.route_incomes[i].text == income
		shown.append(o.route_incomes[i].text)
	var lock_text: String = o.route_notes[0].text
	var lock_ok: bool = not Trip.can_long(b, s, 0) and not Trip.can_long(b, s, 2) and Trip.can_long(b, s, 1) \
			and o.route_buttons[0]["long"].disabled and o.route_buttons[2]["long"].disabled and not o.route_buttons[1]["long"].disabled \
			and lock_text == "장거리는 엔진 +%d부터" % b.routes["long"]["unlock_star"] and o.route_notes[0].is_visible_in_tree() \
			and o.route_notes[2].is_visible_in_tree() and not o.route_notes[1].visible
	_click(o.route_buttons[1]["long"].get_global_rect().get_center())
	await _frames(2)
	var next_text: String = o.route_notes[1].text
	var saved = _saved_state(b)
	var pick_ok: bool = Trip.route_mode(s, 1) == "long" and Trip.route_id(s, 1) == "city" and o.route_buttons[1]["long"].button_pressed \
			and not o.route_buttons[1]["auto"].button_pressed and o.route_notes[1].is_visible_in_tree() and next_text == "다음 바퀴부터 장거리" \
			and saved != null and Trip.route_mode(saved, 1) == "long"
	_click(o.route_buttons[2]["long"].get_global_rect().get_center())   # 잠김
	await _frames(2)
	var locked_click_ok: bool = Trip.route_mode(s, 2) == "auto" and o.route_buttons[2]["auto"].button_pressed and not o.route_buttons[2]["long"].button_pressed
	_roll(m, b, 1)   # 준비: 이번 바퀴를 끝냄 → 다음 바퀴가 장거리로 출발
	await _frames(2)
	var applied_ok: bool = Trip.route_id(s, 1) == "long" and not o.route_notes[1].visible
	_click(o.route_buttons[1]["city"].get_global_rect().get_center())
	await _frames(2)
	var back_text: String = o.route_notes[1].text
	var back_ok: bool = Trip.route_mode(s, 1) == "city" and Trip.route_id(s, 1) == "long" and o.route_buttons[1]["city"].button_pressed \
			and back_text == "다음 바퀴부터 주택가" and o.route_notes[1].is_visible_in_tree()
	_report(texts_ok and lock_ok and pick_ok and locked_click_ok and applied_ok and back_ok,
			"① 사무실 [트럭] 트럭 3대: '%s', 버튼·시간당 %s (= best_route·route_income, 자동 눌림) / 잠긴 트럭 [장거리] 꺼짐 + '%s', 눌러도 그대로 / [장거리] → set_route·저장, '%s', 다음 바퀴가 장거리면 안내 사라짐, [주택가] → '%s'" % [
			o.mine_line.text, shown, lock_text, next_text, back_text])
	await _close(m)


# ---------------- ② 큰 운전 화면 "장거리 배송 중" 줄 ----------------

func _long_line(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	var town = m.town
	var line: Label = town._long_label
	_agency_with_helpers(b, s, 2)
	s.quest_index = Quest.count(b)   # 할 일 보상이 안 끼게
	s.truck(1).star = 12
	s.truck(2).star = 12
	await Walk.to_drive(self, m)
	await _frames(2)
	var none_ok: bool = m.view == m.View.DRIVE and not line.visible   # 아직 모두 시내
	Trip.set_route(b, s, 1, "long")   # 준비: 스위치 (클릭은 ①)
	_roll(m, b, 1)
	s.truck(1).lap_clock = Trip.lap_seconds(b, s, 1) * 0.5   # 준비: 장거리 바퀴 가운데
	await _frames(2)
	var left := ceili(Trip.lap_seconds_left(b, s, 1))
	var one_text: String = line.text
	var one_ok: bool = none_ok and Trip.route_id(s, 1) == "long" and line.is_visible_in_tree() \
			and one_text == "장거리 배송 중 · %d분 %d초" % [left / 60, left % 60] and m.canvas_rect.encloses(line.get_global_rect())
	_report(one_ok, "② 큰 운전 화면 2호차 장거리 바퀴: '%s' (남은 %d초 = Trip.lap_seconds_left), 캔버스 안 / 장거리 바퀴가 없으면 없음" % [one_text, left])

	# 두 대: 3호차도 장거리 (남은 시간이 더 짧게) → "2대 · 가장 빨리 돌아오는 시간"
	Trip.set_route(b, s, 2, "long")
	_roll(m, b, 2)
	s.truck(2).lap_clock = Trip.lap_seconds(b, s, 2) * 0.8
	await _frames(2)
	var soon := ceili(minf(Trip.lap_seconds_left(b, s, 1), Trip.lap_seconds_left(b, s, 2)))
	var two_text: String = line.text
	var both_ok: bool = two_text == "장거리 배송 중 2대 · %d분 %d초" % [soon / 60, soon % 60] and line.is_visible_in_tree()
	_report(both_ok, "② 두 대 나가 있음: '%s' (가장 빨리 돌아오는 %d초)" % [two_text, soon])

	# ③ 자리: 큰 운전 화면은 캔버스 안·다른 글자·트럭 탭·[마을로 가기]와 안 겹침 (2대 나감). 마을·가게·작은 창은 숨김 (값은 계속 바뀜)
	var bad := []
	var lr: Rect2 = line.get_global_rect()
	var others := [["왼쪽 위 줄", town._hud.get_global_rect()], ["시간당", town._hourly_label.get_global_rect()],
			["배수", town._speed_label.get_global_rect()], ["다음 할 일", town._quest_label.get_global_rect()],
			["트럭 탭", town._tab_row.get_global_rect()], ["[마을로 가기]", m.to_village_button.get_global_rect()]]
	if not line.is_visible_in_tree() or not m.canvas_rect.encloses(lr):
		bad.append("운전 화면 장거리 줄 %s 캔버스 %s 밖이거나 안 보임" % [lr, m.canvas_rect])
	for x in others:
		if lr.intersects(x[1]):
			bad.append("장거리 줄 %s ↔ %s %s" % [lr, x[0], x[1]])
	await Walk.to_village(self, m)
	if m.view != m.View.VILLAGE or line.is_visible_in_tree():
		bad.append("마을 화면에 장거리 줄이 보임")
	await Walk.open_building(self, m, "depot")
	if m.view != m.View.SHOP or line.is_visible_in_tree():
		bad.append("가게 화면에 장거리 줄이 보임")
	await Walk.to_small(self, m)
	s.truck(1).lap_clock = Trip.lap_seconds(b, s, 1) * 0.9   # 준비: 남은 시간이 바뀜 → 작은 창에서도 글자 값은 바뀌나
	await _frames(2)
	soon = ceili(minf(Trip.lap_seconds_left(b, s, 1), Trip.lap_seconds_left(b, s, 2)))
	if m.screen.mode != ScreenMode.Mode.SMALL or line.is_visible_in_tree() or line.text != "장거리 배송 중 2대 · %d분 %d초" % [soon / 60, soon % 60]:
		bad.append("작은 창 장거리 줄: 보임 %s, '%s'" % [line.is_visible_in_tree(), line.text])
	_report(bad.is_empty(), "③ 장거리 줄: 큰 운전 화면에서만 보임 (캔버스 안, 왼쪽 위 줄·시간당·배수·다음 할 일·트럭 탭·[마을로 가기]와 안 겹침), 마을·가게·작은 창은 숨김·값은 계속 바뀜 %s" % [bad])

	# 바퀴 끝: 둘 다 시내로 → 장거리 바퀴가 없으면 줄 숨김
	await Walk.to_drive(self, m)
	for i in [1, 2]:
		Trip.set_route(b, s, i, "city")
		_roll(m, b, i)
	await _frames(2)
	var hidden_ok: bool = m.view == m.View.DRIVE and Trip.route_id(s, 1) == "city" and Trip.route_id(s, 2) == "city" and not line.visible
	_report(hidden_ok, "② 바퀴 끝: 장거리 바퀴가 없으면 큰 운전 화면에서도 '장거리 배송 중' 숨김")
	await _close(m)


## ② 장거리 "+금액"·경험치·알림: 내 트럭 한 대 (만렙이라 경험치 = 회사 평판으로, 물류센터 줄에 그대로 보임)
func _long_money_xp(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	var town = m.town
	_agency_with_helpers(b, s, 0)
	s.quest_index = Quest.count(b)
	s.driver_level = Driver.max_level(b)   # 준비: 경험치가 레벨업 없이 평판으로 그대로 쌓임
	s.driver_xp = 0
	s.reputation = 0
	s.truck(0).star = 10   # 준비: 장거리 열림 → 다음 프레임에 계산 쪽 알림
	await _frames(3)
	var noticed_once: bool = _count_notice(town, LONG_NOTICE) == 1 and s.long_unlocked
	Trip.set_route(b, s, 0, "long")
	_roll(m, b, 0)
	s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0) * 0.5
	await _frames(1)
	var money0: int = s.money
	var rep0: int = s.reputation
	var tips0: int = m.tips_total
	var log0: int = town.payout_log.size()
	var parcels0: int = m.parcels_total
	Engine.time_scale = 1.0
	await _frames(2)
	Engine.time_scale = 0.0
	await _frames(2)
	var entries: Array = town.payout_log.slice(log0)   # v9b: "+금액"은 서는 곳마다 하나 (한 곳 상자 5개 몫) → 경험치는 배송 건수로
	var parcels: int = m.parcels_total - parcels0
	var shown: int = m.tips_total - tips0
	var mine_ok := entries.size() > 0
	for e: Array in entries:
		shown += e[1]
		mine_ok = mine_ok and e[0] == 0
	var xp_each: int = b.routes["long"]["xp_per_parcel"]
	var money_ok: bool = s.money - money0 == shown
	var xp_ok: bool = parcels >= entries.size() and s.reputation - rep0 == xp_each * parcels
	await Walk.open_tab(self, m, "depot", "driver")   # v10c U2: 레벨·경험치는 [기사] 탭
	var d = m.panel.driver
	var xp_text: String = d._xp.text
	xp_ok = xp_ok and d._xp.is_visible_in_tree() and xp_text == "만렙이라 경험치는 회사 평판으로: %d" % s.reputation
	for i in 30:   # 알림은 한 번만 (프레임이 더 돌아도)
		await process_frame
	noticed_once = noticed_once and _count_notice(town, LONG_NOTICE) == 1
	_report(noticed_once and mine_ok and money_ok and xp_ok,
			"② 장거리 내 트럭: 알림 '%s' 한 번 / 배송 %d건 '+금액' %d개 (전부 내 트럭 것), '+금액'·팁 합 %s원 = 늘어난 돈 %s원 / 경험치 %d × %d건 = 평판 +%d, 물류센터 '%s'" % [
			LONG_NOTICE, parcels, entries.size(), Fmt.money(shown), Fmt.money(s.money - money0), xp_each, parcels, s.reputation - rep0, xp_text])
	await _close(m)


# ---------------- ④ 튜닝숍 [세팅] 터보 ----------------

func _turbo_slot(b: Balance) -> void:
	var fit := {}
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		Save.delete_file(TEST_SAVE)
		var m := await _launch(b)
		var s: GameState = m.state
		var p = m.panel
		var st = p.setting
		var bad := []
		# 창업 전: 타이어·터보 잠김 줄 두 개, ECU 잠김 버튼 글 (+0)
		await Walk.open_building(self, m, "tuning")
		await Walk.open_setting(self, m)
		await _frames(2)
		var note: String = st._lock_note.text
		var turbo: Button = st.part_buttons.get("turbo")
		var solo_ok: bool = turbo != null and turbo.disabled and turbo.is_visible_in_tree() and st.part_buttons.size() == 5   # v9: 사이드 스텝까지 5개
		if loc == "ko":
			solo_ok = solo_ok and turbo.text == "터보" and note == "타이어·휠, 사이드 스텝 · 대리점을 차리면 열려요\n" + ECU_LOCK + "\n" + TURBO_LOCK
		else:
			en_texts.append_array(note.split("\n"))
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			_fit(m, bad, "창업 전 +0 [세팅]", size, st._lock_note.is_visible_in_tree() and turbo.is_visible_in_tree())
		# 창업 뒤: 3호차 +0 (ECU 잠김 버튼 글 + 터보 줄) / 내 트럭 +10 (터보 열림 + 장거리 속도 설명 + 고르는 화면)
		_agency_with_helpers(b, s, 2)
		s.money = 0
		s.truck(0).star = 10
		var tp: Dictionary = s.truck(0).part("turbo")
		tp["grade"] = 3
		tp["lines"] = [TURBO_OWN, TURBO_OWN, "junk_cupholder"]
		await _frames(2)
		await Walk.open_setting(self, m)
		await _frames(2)
		_click(p.truck_buttons[2].get_global_rect().get_center())
		await _frames(2)
		var helper_text: String = turbo.text
		var helper_note: String = st._lock_note.text
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			_fit(m, bad, "3호차 +0 [세팅] (ECU·터보 잠김 줄)", size, turbo.is_visible_in_tree() and turbo.disabled and st.part_buttons["ecu"].disabled \
					and st._lock_note.is_visible_in_tree())
		_click(p.truck_buttons[0].get_global_rect().get_center())
		await _frames(2)
		_click(turbo.get_global_rect().get_center())
		await _frames(2)
		var effect: String = st._effect.text
		var lines := []
		for l: Label in st._lines.get_children():
			if l.visible:
				lines.append(l.text)
		var open_ok: bool = not turbo.disabled and st.selected == "turbo" and not st._lock_note.visible and not effect.contains("장거리") and not effect.contains("Long-haul")
		if loc == "ko":
			open_ok = open_ok and helper_text == "터보" and helper_note == ECU_LOCK + "\n" + TURBO_LOCK \
					and st._grade.text.begins_with("터보 · ") and lines[0].begins_with("전체 운임 +")
			_report(solo_ok and open_ok, "④ 터보: 창업 전 부품 4개, [터보] 꺼짐 + '%s' / 창업 뒤 3호차 +0 버튼 '%s' + '%s' / 내 트럭 +10 [터보] 켜짐 → '%s', 줄 %s, 설명 '%s'" % [
					note.replace("\n", " / "), helper_text, helper_note, st._grade.text, lines, effect.replace("\n", " / ")])
		else:
			en_texts.append_array([helper_note, effect] + lines)
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			_fit(m, bad, "내 트럭 +10 [세팅] 터보", size, st.selected == "turbo")
		tp["pending"] = { "grade": 4, "lines": [TURBO_OWN, "junk_cupholder", TURBO_OWN] }
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			_fit(m, bad, "터보 고르는 화면", size, st._choose.is_visible_in_tree())
		fit[loc] = bad
		await _close(m)
	TranslationServer.set_locale("ko")
	_report(fit["ko"].is_empty() and fit["en"].is_empty(),
			"④ ko·en 부품 4개 [세팅] (창업 전 잠김 두 줄, 3호차 +0 잠김, 터보 설명, 터보 고르는 화면) 큰 화면 %d가지에서 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 %s %s" % [
			FIT_SIZES.size(), fit["ko"], fit["en"]])


# ---------------- U2: 기업 계약 ----------------

func _u2(b: Balance) -> void:
	# ⑦ 체결 알림 · [장부]
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	var town = m.town
	_agency_with_helpers(b, s, 0)
	s.quest_index = Quest.count(b)
	s.driver_level = Driver.max_level(b)
	s.truck(0).star = 10   # 시간당 매출이 있게 (계약 금액 = 그 순간 매출 × 비율)
	s.reputation = b.contract_reputation[0]   # 준비: 첫 계약 기준에 닿음
	await _frames(3)
	var first := _contract_notice(b, s, 0)
	var signed_ok: bool = Contract.count(s) == 1 and _count_notice(town, first) == 1
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	await _wait(1.0)   # 게임 1분쯤: 계약 수입이 쌓임
	Engine.time_scale = 0.0
	await _frames(1)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "books")
	await _frames(2)
	var d := Company.today(s)
	var need: int = Contract.next_reputation(b, s) - s.reputation
	var books := [o._sales.text, o._contract.text, o._contracts.text, o._contract_next.text]
	var books_ok: bool = d["contract"] > 0 and d["sales"] > d["contract"] and o._contract_next.is_visible_in_tree() and books == [
			"매출 %s원" % Fmt.money(d["sales"]), "· 그중 기업 계약 %s원" % Fmt.money(d["contract"]),
			"기업 계약 1 / %d · 시간당 %s원" % [b.contract_reputation.size(), Fmt.money(int(Contract.hourly(b, s)))],
			"다음 계약까지 회사 평판 %s" % Fmt.count(need)]
	s.reputation = b.contract_reputation[-1]   # 준비: 마지막 기준 → 프레임마다 하나씩 나머지 계약
	await _frames(4)
	var signed := []
	var notices := 0
	for k in Contract.count(s):
		signed.append(_contract_notice(b, s, k))
		notices += _count_notice(town, signed[k])
	var all_text: String = o._contract_next.text
	var all_ok: bool = Contract.count(s) == 3 and notices == 3 and all_text == "기업 계약을 모두 맺었어요" and o._contracts.text.begins_with("기업 계약 3 / 3 · ")
	_report(signed_ok and books_ok and all_ok,
			"⑦ 기업 계약: 평판이 기준에 닿으면 알림 %s (계약마다 한 번) / [장부] %s = Company.today·Contract.hourly·next_reputation / 다 맺으면 '%s'" % [
			signed, books, all_text])
	await _close(m)

	# ⑧ 돌아왔을 때 요약: 계약 있음 (가장 긴 요약: 보조 트럭 2대 + 노하우 + 계약) ko·en / 계약 없음 → 그 줄 없음
	var away := []
	var bad := []
	for c in [["ko", true], ["en", true], ["ko", false]]:
		TranslationServer.set_locale(c[0])
		var st := GameState.new_game()
		_agency_with_helpers(b, st, 2)
		st.truck(0).star = 10
		st.abilities["knowhow"] = 3   # 노하우 경험치 줄도 나오게
		st.ability_points = 3
		st.quest_index = Quest.count(b)
		st.rush_enabled = false
		if c[1]:
			st.contracts = [floori(Company.hourly_sales(b, st) * b.contract_shares[0])]   # 준비: 계약 1개
		Save.write_file(TEST_SAVE, st, int(Time.get_unix_time_from_system()) - 3 * HOUR)
		m = await _launch(b)
		var r: Dictionary = m.offline_report
		var hidden_small: bool = not m.popup.visible   # 작은 창에선 안 뜨고 큰 화면을 처음 열 때
		Walk.tap_small(self, m)
		await _frames(3)
		var note: String = m.popup.note_text()
		var lines := note.split("\n")
		var fits: bool = hidden_small and m.is_full() and m.popup.visible and m.canvas_rect.encloses(m.popup.get_global_rect())
		if not fits:
			bad.append("%s 요약 %s 작은 창에 뜸(%s)이거나 큰 화면 캔버스 %s 밖" % [c[0], m.popup.get_global_rect(), not hidden_small, m.canvas_rect])
		if c[0] == "en":
			en_texts.append_array(lines)
		elif c[1]:
			away = lines
			var line := "기업 계약 +%s원" % Fmt.money(r.get("contract", -1))
			var at := lines.find(line)
			if r.get("contract", 0) <= 0 or at < 0 or not lines[at + 1].begins_with("직원 몫"):
				bad.append("요약에 '%s' 없음 (세금 줄 앞): %s" % [line, lines])
		elif note.contains("기업 계약") or r.get("contract", -1) != 0:
			bad.append("계약 없는데 요약에 계약 줄: %s" % [lines])
		await _close(m)
	TranslationServer.set_locale("ko")
	_report(bad.is_empty(), "⑧ 돌아왔을 때 요약 (3시간): %s, 계약 줄 = apply_offline contract (세금 줄 앞), 계약 없으면 없음, ko·en 작은 창에선 안 뜨고 큰 화면 캔버스 안 %s" % [away, bad])

	# ⑨ 새 퀘스트 3개: 큰 운전 화면 다음 할 일 줄 + 물류센터 이름·설명 (ko·en)
	var quests := []
	bad = []
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		Save.delete_file(TEST_SAVE)
		m = await _launch(b)
		await Walk.to_drive(self, m)
		for id in ["long_first", "turbo_first", "contract_first"]:
			var at := -1
			for i in b.quests.size():
				if b.quests[i]["id"] == id:
					at = i
			m.state.quest_index = at   # 준비: 그 퀘스트 차례 (새 게임이라 진행 0)
			await _frames(2)
			var line: String = m.town._quest_label.text
			if loc == "ko":
				var want: String = { "long_first": "첫 장거리", "turbo_first": "첫 터보", "contract_first": "첫 기업 계약" }[id]
				if at < 0 or line != "다음 할 일: %s 0/1" % want or not m.town._quest_label.is_visible_in_tree():
					bad.append("%s 줄 '%s'" % [id, line])
				quests.append(line)
			else:
				en_texts.append(line)
		await Walk.open_building(self, m, "depot")
		var dt = m.panel.driver
		await Walk.open_tab(self, m, "depot", "quest")
		await _frames(2)
		var desc := [dt._quest_name.text, dt._quest_desc.text]
		if loc == "ko":
			if desc != ["첫 기업 계약", "회사 평판을 모아 기업 계약 1개 맺기"] or not dt._quest_desc.is_visible_in_tree():
				bad.append("물류센터 %s" % [desc])
			quests.append(desc)
		else:
			en_texts.append_array(desc)
		await _close(m)
	TranslationServer.set_locale("ko")
	_report(bad.is_empty(), "⑨ 새 퀘스트: %s %s" % [quests, bad])

	# ⑩ ko·en [장부] (계약 1 / 3 + 다음 계약 줄) 큰 화면 5가지
	var fit := {}
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		Save.delete_file(TEST_SAVE)
		m = await _launch(b)
		s = m.state
		_agency_with_helpers(b, s, 2)
		s.driver_level = Driver.max_level(b)
		s.truck(0).star = 10
		s.reputation = b.contract_reputation[0]
		await _frames(3)
		await Walk.open_building(self, m, "office")
		o = m.panel.office
		fit[loc] = []
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			await Walk.open_tab(self, m, "office", "books")
			await _frames(3)
			_fit(m, fit[loc], "사무실 [장부]", size, Contract.count(s) == 1 and o._contract_next.is_visible_in_tree() and o.tax_rows[-1].is_visible_in_tree())
		if loc == "en":
			en_texts.append_array([o._contract.text, o._contracts.text, o._contract_next.text])
			en_texts.append_array(m.town.notices_shown + m.town._notice_queue)
		await _close(m)
	TranslationServer.set_locale("ko")
	_report(fit["ko"].is_empty() and fit["en"].is_empty(), "⑩ ko·en 사무실 [장부] (기업 계약 줄 3개 + 세율표) 큰 화면 %d가지에서 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 %s %s" % [
			FIT_SIZES.size(), fit["ko"], fit["en"]])


## 계약 k 체결 알림 글 (계산 쪽 이벤트 hourly = floor(hourly_of))
func _contract_notice(b: Balance, s: GameState, k: int) -> String:
	if k >= Contract.count(s):
		return "(계약 %d 없음)" % k
	return "기업 계약 체결! 시간당 +%s원" % Fmt.money(floori(Contract.hourly_of(b, s, k)))


# ---------------- ⑤ 사무실 [트럭] 창 크기 ----------------

## 문제 목록. en이면 보이는 글자를 en_texts에 모음
func _office_fit(b: Balance, en: bool) -> Array:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s: GameState = m.state
	_agency_with_helpers(b, s, 2)
	s.money = 0
	s.truck(1).star = 12
	Trip.set_route(b, s, 1, "long")   # 준비: 2호차 "다음 바퀴부터", 나머지 잠김 안내 (안내 줄이 다 보일 때)
	await _frames(2)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	var bad := []
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		await Walk.open_tab(self, m, "office", "trucks")
		await _frames(3)
		_fit(m, bad, "사무실 [트럭]", size, o.route_notes.size() == 3 and o.route_notes[0].is_visible_in_tree() and o.route_notes[1].is_visible_in_tree() \
				and o.route_notes[2].is_visible_in_tree() and o._buy_note.is_visible_in_tree())
	if en:
		en_texts.append(o.mine_line.text)
		for i in 3:
			en_texts.append_array([o.route_buttons[i]["auto"].text, o.route_buttons[i]["city"].text, o.route_buttons[i]["long"].text,
					o.route_incomes[i].text, o.route_notes[i].text])
		# 장거리 줄 (2호차 장거리로 나감, 큰 운전 화면), 알림
		_roll(m, b, 1)
		s.truck(1).lap_clock = Trip.lap_seconds(b, s, 1) * 0.5
		await Walk.to_small(self, m)
		await Walk.to_drive(self, m)
		await _frames(2)
		en_texts.append(m.town._long_label.text if m.town._long_label.is_visible_in_tree() else "(장거리 줄 안 보임)")
		en_texts.append_array(m.town.notices_shown + m.town._notice_queue)   # 알림은 하나씩 차례로 뜸
	await _close(m)
	return bad


# ---------------- 도우미 ----------------

## 준비: 트럭 i의 이번 바퀴를 끝내고 스위치 노선으로 다음 바퀴 출발 (계산 쪽 진행만. 돈·배송은 그대로 들어감)
func _roll(m: Node, b: Balance, i: int) -> void:
	var s: GameState = m.state
	s.truck(i).lap_clock = Trip.lap_seconds(b, s, i)
	Trip.advance(s, b, i, 0.001, m.rng)


## 큰 화면 한 칸이 캔버스 안이고 [뒤로]·[작게]·[설정]과 안 겹치나. shown = 그 칸에서 꼭 보여야 하는 것들이 보이나
func _fit(m: Node, bad: Array, what: String, size: Vector2i, shown: bool) -> void:
	var pr: Rect2 = m.panel.get_global_rect()
	if not shown or not m.canvas_rect.encloses(pr) or pr.intersects(m.back_button.get_global_rect()) \
			or pr.intersects(m.small_button.get_global_rect()) or pr.intersects(m.settings_button.get_global_rect()):
		bad.append("%s %dx%d %s%s" % [what, size.x, size.y, pr, "" if shown else " (보여야 할 줄이 안 보임)"])


## 준비: 창업 + 보조 트럭 n대 (돈은 계산 쪽 함수로 내고 그대로 둠)
func _agency_with_helpers(b: Balance, s: GameState, n: int) -> void:
	if Company.stage(s) == 0:
		s.money += Company.agency_price(b)
		Company.found(b, s)
	b.chapters[s.company_stage]["helpers"] = maxi(b.chapters[s.company_stage]["helpers"], n)   # 시험 준비: v11 C9 장별 보조 트럭 수 위로
	while Company.helper_count(s) < n:
		s.money += Company.helper_price(b, s)
		Company.buy_helper(b, s)


## 동네 알림에 text가 뜬 수 + 차례를 기다리는 수
func _count_notice(town: Node, text: String) -> int:
	return town.notices_shown.count(text) + town._notice_queue.count(text)


## en 화면에 한글이나 번역 키가 그대로 보이나
func _untranslated(x: String) -> bool:
	for prefix in ["ROUTE_", "OFFICE_", "TOWN_", "SETTING_", "TRUCK_", "NOTICE_", "BOOKS_", "RETURN_", "QUEST_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


## 저장 파일의 상태 (없으면 null)
func _saved_state(b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	return r["state"] if r["status"] == Save.Status.OK else null


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤, 급송 벨 끔)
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


## 진짜 시간 seconds 동안 기다림 (게임 시간이 멈춰 있어도)
func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
