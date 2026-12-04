## v6b U1·U2 완료 기준 자동 확인. U1: 대형·VIP·급송 "+금액", 급송 전화 말풍선, [설정] 급송 끄기, 주간 배송 목표.
## U2: 명장 요일 고르기·[명장] 칸·예고/방문 알림·"+2!"·"N번 시도 가능"·띠의 튜닝숍 표시.
## v9: 명장 요일 고르기 → 주간 예고 전화 (전화 아이콘 → 요일 창, 고르면 못 바꿈), [명장] 칸 → [방문] 칸, 전날 예고 알림 없음 (보너스는 온 날 정해짐)
## v7-bal: [보험] 켜기·보험 쿠폰이 없어짐 (보험은 보험사 날 → check_v7bal.gd). 벨 300초·급송 50건·주간 6만 건·주간 보상 돈
## 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣어서 확인한다. 단계·벨 시계·주간 진행을 미리 넣는 것은 준비로만 하고,
## 확인하는 동작은 진짜 클릭이나 진짜 프레임(main이 Rush.tick → Trip.advance → take_events)으로 한다.
## ① 대형·VIP·급송 "+금액"의 색·글자가 보통과 다름
## ② 벨 → 전화 아이콘(v7-bal: 말풍선 대신)이 작은 창 캔버스 안, 아이콘 클릭 → 사라지고 구석 줄 "급송 N건 남음"(작은 창은 숨김, 큰 운전 화면에 보임), 건수가 줄다 0이면 사라짐
## ③ 안 받으면 벨 시간 뒤 사라짐 (아이콘 아래 남은 시간 막대가 줄어듦, 급송 0건)   ④ [설정]에서 끄면 저장되고 다시 켜도 꺼져 있음 (벨 안 울림)
## ⑤ 물류센터 [창고·할 일] 주간 목표 줄이 진행·보상 돈(지금 받으면)·달성을 보여 줌, 달성 알림 (돈·경험치), 주가 바뀌면 0   ⑥ en에 한글·키 없음
## ⑦ 창 크기: 작은 창 1배·2배에서 전화 아이콘이 캔버스 안·돈 줄과 안 겹침, 마을에서 아이콘이 처음 말풍선·건물과 안 겹침,
##    "급송 N건 남음"이 큰 운전·마을 화면 캔버스 안 (작은 창은 숨김), 큰 화면 3배 이상 5가지에서 물류센터 화면·[설정]이 캔버스 안
## U2 ① [방문] 칸 잠김 글 → +10 뒤 전화 아이콘 (첫 손님 명장)   ② 전화 → 요일 창(남은 요일만) → 클릭 → 저장, 고른 뒤 못 바꿈
##    ③ 방문 전엔 보너스 없음 → 방문 알림·[방문] 칸 "오늘 와 있어요"·보너스 줄
##    ④ 방문 중 강화 칸에 보너스 줄, 명장 날엔 보험사 수리 스위치 없음, 실제 빠지는 돈 = 비용
##    (⑤ 쿠폰 보험·⑥ [보험] 꺼짐은 v7-bal에서 지움)   ⑦ 2단계면 "+2!" (보험이 막은 퍼짐 글은 check_v7bal.gd)
##    ⑧ "지금 돈이면 N번 시도 가능" = 실제로 누른 횟수   ⑨ 방문 중 마을 튜닝숍 테두리 (캔버스 안)   ⑩ en, 창 크기 5가지 ([방문] 칸·요일 창)
## (v10a 창 틀: 건물은 작은 창 → 운전 → 마을 → 건물 클릭으로 감. 전화 아이콘은 작은 창·운전·마을에만 보여서 가게에서는 [뒤로] 마을에서 누름)
## 현지 시각은 main.now_local_override로 고정 (수요일 낮 12시: 확인 도중 주가 안 바뀌게. U2는 목·금요일로 옮겨 가며).
## 결과를 정해야 하는 강화(⑦)는 main의 난수 씨앗을 미리 골라 둔다 (같은 씨앗의 난수를 따로 뽑아 보고 고름). 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v6b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Master = preload("res://scripts/core/master.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Weekly = preload("res://scripts/core/weekly.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v6b.json"
const TEST_SETTINGS := "user://test_v6b_settings.cfg"
const DAY := 86400
const FIT_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2600, 900)]   ## 큰 화면 3배 이상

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

	# ① +18에서 급송을 받고 빨리 돌림: 급송·대형·VIP·보통 "+금액"의 글자·색
	var m := await _launch()
	var town = m.town
	m.state.truck(0).star = 18
	m.state.quest_index = Quest.count(b)
	await _ring(m)
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(2)
	var seen := {}   ## 종류 → [글자, 색]
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	var t0 := Time.get_ticks_msec()
	while seen.size() < 4 and Time.get_ticks_msec() - t0 < 60000:
		await process_frame
		for pay: Label in town.payouts():
			var kind := _kind_of(pay.text)
			if kind != "" and not seen.has(kind):
				seen[kind] = [pay.text, pay.get_theme_color("font_color")]
	Engine.time_scale = 0.0
	var colors := {}
	for k in seen:
		colors[seen[k][1]] = true
	# v11 C4: '+금액' = 기름값을 안 뺀 금액 → 기록(payout_log)에서 금액 − 기름값이 예전 급송 1건 돈인 줄의 금액
	var rush_net := int(Trip.parcel_pay(b, m.state, 0) * b.rush_pay_mult)
	var rush_rows: Array = town.payout_log.filter(func(r): return r[1] - r[2] == rush_net)
	var pay_ok: bool = seen.size() == 4 and colors.size() == 4 and seen["normal"][1] == Feel.COLOR_PAYOUT \
			and seen["large"][1] == Feel.COLOR_PAYOUT_LARGE and seen["vip"][1] == Feel.COLOR_PAYOUT_VIP and seen["rush"][1] == Feel.COLOR_PAYOUT_RUSH \
			and not rush_rows.is_empty() and seen["rush"][0] == "급송 +" + Fmt.money(rush_rows[0][1])
	_report(pay_ok, "① +18 '+금액': 보통 %s, 대형 %s, VIP %s, 급송 %s (색 %d가지)" % [
			seen.get("normal", ["없음"])[0], seen.get("large", ["없음"])[0], seen.get("vip", ["없음"])[0], seen.get("rush", ["없음"])[0], colors.size()])
	await _close(m)

	# ② 벨 → 전화 아이콘 (작은 창 캔버스 안) → 아이콘 클릭 → "급송 N건 남음" (작은 창은 숨김 → 큰 운전 화면에서 봄) → 줄어 0이면 사라짐
	Save.delete_file(TEST_SAVE)
	m = await _launch()
	town = m.town
	m.state.quest_index = Quest.count(b)
	await _ring(m)
	var ring_ok: bool = town.rush_button.is_visible_in_tree() and m.canvas_rect.encloses(town.rush_button.get_global_rect())
	_click(town.rush_button.get_global_rect().get_center())
	var saved = _saved_state(b)
	await _frames(2)
	var accept_ok: bool = not town.rush_button.visible and Rush.parcels_left(m.state) == b.rush_parcels \
			and not town._rush_left.is_visible_in_tree() and town._rush_left.text == "급송 %d건 남음" % b.rush_parcels \
			and saved != null and saved.rush_left == b.rush_parcels and not m.is_full()
	await Walk.to_drive(self, m)
	var left_rect: Rect2 = town._rush_left.get_global_rect()
	accept_ok = accept_ok and town._rush_left.is_visible_in_tree() and m.canvas_rect.encloses(left_rect)
	var first_text: String = town._rush_left.text
	var counts := []
	var count_ok := true
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	t0 = Time.get_ticks_msec()
	while Rush.parcels_left(m.state) > 0 and Time.get_ticks_msec() - t0 < 60000:
		await process_frame
		var left := Rush.parcels_left(m.state)
		if left > 0:
			count_ok = count_ok and town._rush_left.visible and town._rush_left.text == "급송 %d건 남음" % left
			if counts.is_empty() or counts.back() != left:
				counts.append(left)
	await _frames(2)
	Engine.time_scale = 0.0
	_report(ring_ok and accept_ok and count_ok and counts.size() > 2 and Rush.parcels_left(m.state) == 0 and not town._rush_left.visible,
			"② 벨 → 전화 아이콘 (작은 창 캔버스 안), 아이콘 클릭 → 아이콘 사라짐·'%s'(작은 창은 숨김, 큰 운전 화면 캔버스 안)·저장, 남은 건수 %s… → 0이면 사라짐" % [
			first_text, counts.slice(0, 5)])

	# ③ 안 받으면: 남은 시간 막대가 줄고, 벨 시간이 끝나면 전화 아이콘 사라짐, 급송 0건
	await _ring(m)
	var bar0: float = town.rush_button.ratio
	var ring0: float = m.state.rush_ring
	Engine.time_scale = Feel.CHEAT_TIME_SCALE   # 벨 300초 → 진짜 5초
	var bar_mid := -1.0
	var shown_while := true
	t0 = Time.get_ticks_msec()
	while Rush.is_ringing(m.state) and Time.get_ticks_msec() - t0 < 20000:
		await process_frame
		if Rush.is_ringing(m.state):
			shown_while = shown_while and town.rush_button.visible
			if bar_mid < 0.0 and m.state.rush_ring < b.rush_ring_seconds / 2.0:
				bar_mid = town.rush_button.ratio
	await _frames(2)
	Engine.time_scale = 0.0
	_report(ring0 > b.rush_ring_seconds - 1.0 and ring0 <= b.rush_ring_seconds and bar0 > 0.95 and bar_mid > 0.0 and bar_mid < 0.55 and shown_while and not Rush.is_ringing(m.state)
			and not town.rush_button.bar and Rush.parcels_left(m.state) == 0 and not town._rush_left.visible,   # v10c U2: 큰 화면은 전화번호부 아이콘으로 남음 (막대 없음)
			"③ 안 받으면: 벨 %s초 동안 전화 아이콘, 막대 %.2f → %.2f → 끝나면 사라짐, 급송 0건" % [Fmt.num(ring0), bar0, bar_mid])
	await _close(m)

	# ④ [설정] 급송 요청 전화 끄기 → 저장 → 다시 켜도 꺼짐, 벨 안 울림
	Save.delete_file(TEST_SAVE)
	m = await _launch()
	await Walk.to_drive(self, m)
	_click(m.settings_button.get_global_rect().get_center())
	await _frames(2)
	var st = m.settings
	var on_shown: bool = st.visible and st.rush_on_button.button_pressed and not st.rush_off_button.button_pressed
	_click(st.rush_off_button.get_global_rect().get_center())
	var saved_off = _saved_state(b)
	await _frames(2)
	var off_ok: bool = on_shown and not m.state.rush_enabled and st.rush_off_button.button_pressed and saved_off != null and not saved_off.rush_enabled
	await _close(m)
	m = await _launch()
	m.state.rush_next = 0.2   # 준비: 켜져 있으면 곧 울릴 시계
	Engine.time_scale = 1.0
	await _frames(30)
	await _wait(0.5)
	Engine.time_scale = 0.0
	var quiet: bool = not m.state.rush_enabled and not Rush.is_ringing(m.state) and not m.town.rush_button.visible
	await Walk.to_drive(self, m)
	_click(m.settings_button.get_global_rect().get_center())
	await _frames(2)
	_report(off_ok and quiet and m.settings.rush_off_button.button_pressed and not m.settings.rush_on_button.button_pressed,
			"④ [설정] '%s' [%s] → 꺼짐·저장, 다시 켜도 [%s] 눌림, 벨 안 울림" % [
			tr("SETTINGS_RUSH"), m.settings.rush_off_button.text, m.settings.rush_off_button.text])
	await _close(m)

	# ⑤ 주간 목표 줄: 진행 → 목표 1건 앞에서 배송 → 달성 알림·쿠폰 +1·"이번 주 달성!", 다음 주가 되면 0
	Save.delete_file(TEST_SAVE)
	m = await _launch()
	town = m.town
	m.state.quest_index = Quest.count(b)
	m.state.weekly_parcels = 12340   # 준비
	await Walk.open_building(self, m, "depot")
	var d = m.panel.driver
	await Walk.open_tab(self, m, "depot", "weekly")
	await _frames(2)
	var line0: String = d._weekly.text
	var reward := Weekly.reward_money(b, m.state)   # 지금 받으면 (하루치 내 돈. 단계가 그대로라 달성 때도 같음)
	var want0 := "이번 주 12,340 / %s건 → 지금 %s + 경험치 %s" % [Fmt.count(Weekly.target(b)), Fmt.money(reward), Fmt.count(b.weekly_xp)]
	m.state.weekly_parcels = Weekly.target(b) - 1   # 준비: 한 건 남음
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	await _until(func(): return Weekly.is_done(m.state), 30.0)
	Engine.time_scale = 0.0
	var want_notice := "주간 배송 목표 달성! +%s · 경험치 +%s" % [Fmt.money(reward), Fmt.count(b.weekly_xp)]
	await _until(func(): return town.notices_shown.any(func(x): return String(x).begins_with(want_notice)), 3.0)
	await _frames(2)
	var line1: String = d._weekly.text
	var done_ok: bool = reward > 0 and line1 == "이번 주 달성! (배송 %s건)" % Fmt.count(Weekly.progress(m.state)) \
			and d._weekly.is_visible_in_tree() and town.notices_shown.any(func(x): return String(x).begins_with(want_notice))
	m.now_local_override = now + 7 * DAY   # 다음 주
	await _frames(3)
	var line2: String = d._weekly.text
	_report(line0 == want0 and done_ok and line2.begins_with("이번 주 0 / ") and Weekly.progress(m.state) == 0,
			"⑤ 주간 목표 '%s' → 달성 알림 '%s', '%s' → 다음 주 '%s'" % [line0, want_notice, line1, line2])
	await _close(m)

	# ⑦ ko: 작은 창 1배·2배·마을 (벨 울릴 때 / 받은 뒤) + 큰 화면 5가지 (물류센터 [창고·할 일], [설정])
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))   # 처음 말풍선도 같이 떠 있게
	m = await _launch()
	var fit_ko: Array = await _check_fits(m, b)
	await _close(m)

	# ⑥ en: "+금액" 앞 글자, "급송 N건 남음", [설정] 한 줄, 주간 목표 줄·알림에 한글·키 없음  ⑦ en도 창 크기
	TranslationServer.set_locale("en")
	Save.delete_file(TEST_SAVE)
	m = await _launch()
	town = m.town
	m.state.quest_index = Quest.count(b)
	await _ring(m)
	var texts := []
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(2)
	texts.append(town._rush_left.text)
	for key in ["TOWN_PAY_LARGE", "TOWN_PAY_VIP", "TOWN_PAY_RUSH"]:
		texts.append(tr(key))
	texts.append(tr("NOTICE_WEEKLY") % [Fmt.money(123456789), "2,000"])
	texts.append(tr("DEPOT_WEEKLY_DONE") % "30,000")
	await Walk.open_building(self, m, "depot")
	await Walk.open_tab(self, m, "depot", "weekly")
	await _frames(2)
	texts.append(m.panel.driver._weekly.text)
	_click(m.settings_button.get_global_rect().get_center())
	await _frames(2)
	texts.append_array(_visible_texts(m.settings))
	var bad := texts.filter(func(x): return _untranslated(String(x)))
	_report(bad.is_empty(),
			"⑥ en 급송·대형·VIP·[설정]·주간 목표 글자 %d개에 한글·키 없음 %s" % [texts.size(), bad])
	print("    en: %s" % [texts])
	await _close(m)
	# ⑦ en: 새로 켜서 (위에서 건물을 눌러 처음 말풍선이 사라졌으므로)
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	m = await _launch()
	var fit_en: Array = await _check_fits(m, b)
	await _close(m)
	_report(fit_ko.is_empty() and fit_en.is_empty(),
			"⑦ ko·en 작은 창 %d가지: 전화 아이콘이 캔버스 안·돈 줄과 안 겹침, 마을: 아이콘이 처음 말풍선·건물·위 버튼과 안 겹침, '급송 N건 남음'은 작은 창 숨김·큰 운전·마을 화면 캔버스 안 / 큰 화면 %d가지: 물류센터 [창고·할 일]·[설정]이 캔버스 안, [뒤로]·[작게]·[설정] 버튼과 안 겹침 %s %s" % [
			Feel.SMALL_SCALES.size(), FIT_SIZES.size(), fit_ko, fit_en])

	await _u2(b)

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## "+금액" 글자 → 종류 ("normal" / "large" / "vip" / "rush"). 급송이면서 대형·VIP인 것은 ""(따로 안 셈)
func _kind_of(text: String) -> String:
	if text.begins_with("+"):
		return "normal"
	if text.begins_with("대형 +"):
		return "large"
	if text.begins_with("VIP +"):
		return "vip"
	if text.begins_with("급송 +"):
		return "rush"
	return ""


## 준비: 벨 시계를 거의 다 돌려 두고 진짜 프레임으로 벨이 울릴 때까지 (그 뒤 게임 시간 멈춤)
func _ring(m: Node) -> void:
	m.state.rush_next = 0.2
	Engine.time_scale = 1.0
	await _until(func(): return Rush.is_ringing(m.state) and m.town.rush_button.visible, 5.0)
	Engine.time_scale = 0.0
	await _frames(2)


## v11 U107 ③ 벨이 처음 울리는 동안 전화 아이콘이 돌며 흔들림 → 한 번 흔들리는 동안 (진짜 시간) 실제로 그려진 범위 (돈 네 꼭짓점)를 합친 네모
## (get_global_rect는 돈 Control의 그린 범위가 아님: 한 순간만 재면 흔들림 때에 따라 겹침을 놓치거나 잘못 잡음)
func _drawn_box(c: Control) -> Rect2:
	var box := Rect2()
	var end := Time.get_ticks_msec() + int(1000.0 / Feel.PHONE_WIGGLE_HZ) + 50
	while true:
		var xf := c.get_global_transform()
		for p: Vector2 in [Vector2.ZERO, Vector2(c.size.x, 0), c.size, Vector2(0, c.size.y)]:
			box = Rect2(xf * p, Vector2.ZERO) if box.size == Vector2.ZERO and box.position == Vector2.ZERO else box.expand(xf * p)
		if Time.get_ticks_msec() >= end:
			return box
		await process_frame
	return box


## ⑦: 작은 창 1배·2배 (벨: 전화 아이콘) + 마을 (아이콘 ↔ 처음 말풍선·건물) + 받은 뒤 "급송 N건 남음" (작은 창 숨김, 큰 운전·마을 화면)
##    + 큰 화면 5가지 (물류센터 [창고·할 일], [설정]). 문제 목록
func _check_fits(m: Node, b: Balance) -> Array:
	var town = m.town
	var bad := []
	m.state.quest_index = 0   # 할 일 줄이 보이게
	m.state.weekly_parcels = 12345
	m.state.rush_left = 0     # 받아 둔 급송이 남아 있으면 다음 벨이 안 울림
	await _ring(m)
	for k: int in Feel.SMALL_SCALES:
		m.screen.set_small_scale(k)   # 오른쪽 클릭 메뉴 [작은 창 N배]가 부르는 함수
		await _frames(3)
		var r: Rect2 = await _drawn_box(town.rush_button)
		if not town.rush_button.is_visible_in_tree() or root.size != Feel.SMALL_CANVAS * k or not m.canvas_rect.encloses(r):
			bad.append("작은 창 %d배 전화 아이콘 %s 캔버스 %s 밖" % [k, r, m.canvas_rect])
		for o in [["돈 줄", town._hud.get_global_rect()], ["배수", town._speed_label.get_global_rect()]]:
			if r.intersects(o[1]):
				bad.append("작은 창 %d배 전화 아이콘 ↔ %s" % [k, o[0]])
	m.screen.set_small_scale(1)
	await _frames(2)
	# 마을: 전화 아이콘이 캔버스 안, 처음 말풍선·건물·위 버튼과 안 겹침
	await Walk.to_village(self, m)
	var vr: Rect2 = await _drawn_box(town.rush_button)
	if not m.village.hint.is_visible_in_tree():
		bad.append("마을 처음 말풍선이 안 떠 있음 (확인 준비)")
	if not town.rush_button.is_visible_in_tree() or not m.canvas_rect.encloses(vr):
		bad.append("마을 전화 아이콘 %s 캔버스 밖" % vr)
	var others: Array = [["처음 말풍선", m.village.hint.get_global_rect()], ["[설정]", m.settings_button.get_global_rect()], ["[작게]", m.small_button.get_global_rect()]]
	for id: String in m.village.building_rects():
		others.append([id, m.village.building_rects()[id]])
	for o in others:
		if vr.intersects(o[1]):
			bad.append("마을 전화 아이콘 ↔ %s" % o[0])
	await Walk.to_small(self, m)
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(2)
	if town._rush_left.is_visible_in_tree() or Rush.parcels_left(m.state) == 0:
		bad.append("받았는데 급송이 0건이거나 작은 창에 '급송 N건 남음'이 보임 (작은 창은 돈만)")
	for where in ["운전", "마을"]:
		if where == "운전":
			await Walk.to_drive(self, m)
		else:
			await Walk.to_village(self, m)
		var lr: Rect2 = town._rush_left.get_global_rect()
		if not town._rush_left.is_visible_in_tree() or not m.canvas_rect.encloses(town._hud.get_global_rect()) or lr.intersects(m.back_button.get_global_rect()):
			bad.append("%s 화면 '급송 N건 남음' %s 캔버스 밖이거나 [뒤로]와 겹침" % [where, lr])
	# 큰 화면: 물류센터 [창고·할 일] (주간 목표 줄), [설정] (급송 줄)
	await Walk.open_building(self, m, "depot")
	var d = m.panel.driver
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		await Walk.open_tab(self, m, "depot", "weekly")
		await _frames(3)
		var pr: Rect2 = m.panel.get_global_rect()
		if not d._weekly.is_visible_in_tree() or m.canvas_scale < 3 or not m.canvas_rect.encloses(pr) or pr.intersects(m.back_button.get_global_rect()) \
				or pr.intersects(m.small_button.get_global_rect()) or pr.intersects(m.settings_button.get_global_rect()):
			bad.append("물류센터 %dx%d %s" % [size.x, size.y, pr])
		_click(m.settings_button.get_global_rect().get_center())
		await _frames(3)
		var sr: Rect2 = m.settings.get_global_rect()
		if not m.settings.visible or not m.canvas_rect.encloses(sr):
			bad.append("[설정] %dx%d %s" % [size.x, size.y, sr])
		_click(m.settings.close_button.get_global_rect().get_center())
		await _frames(2)
	root.size = Vector2i(1600, 900)
	await _frames(2)
	return bad


# ---------------- U2: 명장·보험 ----------------

func _u2(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	var thu := now + DAY       # 고른 방문일 (목요일)
	var fri := now + 2 * DAY   # 방문일 아님
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	var m := await _launch_u2(b)
	var p = m.panel
	var town = m.town
	var vt = m.phone.visit
	var call = m.call_dialog
	var phone = town.rush_button
	var t = m.state.truck(0)
	t.star = b.master_unlock_star - 1
	m.state.money = Economy.enhance_cost(b, t.star, m.state) * 100

	# ① [방문] 칸 잠김 글 → 강화 버튼을 눌러 +10 → 주간 예고 전화 (마을 전화 아이콘, 첫 손님 = 명장). 창은 아직 안 뜸
	m.phone_seen = true   # v11 U41 큰 화면 전화 아이콘은 첫 전화·명함 뒤부터 → 급송 전화를 받아 본 것으로 (잠긴 [방문] 칸을 열어 보려고)
	await Walk.open_phone(self, m)
	await _frames(2)
	var locked_text: String = vt._locked.text
	var locked_ok: bool = vt._locked.is_visible_in_tree() and not vt._open_box.visible and not town._calling \
			and locked_text == "엔진 +%d을 달성하면 매주 손님이 찾아와요" % b.master_unlock_star
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	var presses := 0
	while t.star < b.master_unlock_star and presses < 40:
		await _press_enhance(m)
		presses += 1
	await _frames(3)
	var hidden_in_shop: bool = not phone.is_visible_in_tree()   # 가게 화면엔 아이콘 없음 → [뒤로] 마을에서 봄
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	var call_ok: bool = t.star == b.master_unlock_star and m.state.master_unlocked and Visitor.week_who(m.state) == "master" \
			and Visitor.call_pending(m.state) and hidden_in_shop and m.view == m.View.VILLAGE and phone.is_visible_in_tree() and not call.visible
	_report(locked_ok and call_ok, "① [방문] 칸 잠김 '%s' → [강화] %d번 눌러 +%d → [뒤로] 마을 전화 아이콘 (이번 주 손님 '%s'), 요일 창은 아직 안 뜸" % [
			locked_text, presses, t.star, Visitor.week_who(m.state)])

	# ② 전화 아이콘 → 요일 창 (수요일이라 수~일만) → [목] → 저장·창 닫힘·전화 사라짐, [방문] 칸 "방문일: 목요일". 고른 뒤 못 바꿈
	_click(phone.get_global_rect().get_center())
	await _frames(3)
	var shown_days := []
	for d in 7:
		if call.day_buttons[d].is_visible_in_tree():
			shown_days.append(d)
	var ask: String = call._ask.text
	var window_ok: bool = call.visible and ask == "이번 주에 명장님이 방문할 예정이에요. 무슨 요일이 좋아요?" and shown_days == [2, 3, 4, 5, 6] \
			and m.phone.visible and m.canvas_rect.encloses(call.get_global_rect())
	_click(call.day_buttons[3].get_global_rect().get_center())
	var saved1 = _saved_state(b)
	await _frames(2)
	var day_text: String = vt._day.text
	var first_ok: bool = not call.visible and Visitor.visit_day(m.state) == 3 and saved1 != null and saved1.visit_weekday == 3 \
			and day_text == "방문일: 목요일" and not town._calling and vt._open_box.is_visible_in_tree() \
			and _noticed(town, "명장님: 목요일에 뵙겠습니다")
	var locked_day: bool = not Visitor.pick_day(m.state, 4, now) and Visitor.visit_day(m.state) == 3   # 고른 뒤엔 계산 쪽도 안 받음
	_report(window_ok and first_ok and locked_day, "② 전화 아이콘 → 요일 창 '%s' 버튼 %s → [목] → '%s'·저장·창 닫힘·전화 사라짐, 다른 요일로 못 바꿈" % [
			ask, shown_days, day_text])

	# ③ 수요일: 보너스는 아직 없음 (명장이 온 날 정해짐) → 목요일: 방문 알림 (그 보너스), "오늘 명장님이 와 있어요!", 보너스 줄
	await _frames(1)
	var before_visit: bool = not vt._today.visible and not vt._bonus.visible and Visitor.master_bonuses_on(m.state, b).is_empty()
	m.now_local_override = thu
	await _frames(2)
	var on: Array = Visitor.master_bonuses_on(m.state, b)   # v11 U56 명장 날 셋 다
	var bonus_text := Fmt.master_lines(b.master_bonuses, on)
	var want_today := "오늘 명장이 와 있어요!\n" + bonus_text
	var got_today: bool = await _until(func(): return _noticed(town, want_today), 3.0)
	await _frames(1)
	_report(got_today and on == b.master_bonus_ids and before_visit and vt._today.is_visible_in_tree() and vt._today.text == "오늘 명장님이 와 있어요!"
			and vt._bonus.text == "이번 방문 보너스:\n" + bonus_text,
			"③ 수요일엔 보너스 없음 → 목요일 알림 '%s', [방문] 칸 '%s' / '%s'" % [want_today, vt._today.text, vt._bonus.text])

	# ④ 목요일(방문 중) +18: 보너스 줄, 명장 날엔 수리 스위치 없음 (퍼질 확률 그대로) → [강화] 빠진 돈 = 비용
	await Walk.open_tab(self, m, "car_center", "enhance")
	t.star = 18
	m.state.spares = 1
	var cost := Economy.enhance_cost(b, 18, m.state)
	m.state.money = cost * 10
	await _frames(2)
	var line: String = p.engine._master_line.text
	var c: Dictionary = Enhance.chances_for(b, m.state, 0)
	var visit_ok: bool = p.engine._cost.text == "비용 %s" % Fmt.money(cost) and not p.engine.repair_button.is_visible_in_tree() and p.engine._danger.text.begins_with("퍼질 확률") \
			and p.engine._chances_all.text == tr("GARAGE_CHANCES") % [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])] \
			and c["destroy"] > 0.0 and not p.engine._enhance_button.disabled
	var fail_from: float = c["success"] + c["destroy"]
	m.rng.seed = _seed_for(func(r1: float, _r2: float): return r1 >= fail_from)   # 실패(유지)가 뜨는 씨앗 (단계·스페어 그대로)
	var money0: int = m.state.money
	await _press_enhance(m)
	var paid: int = money0 - m.state.money
	_report(line == "명장 방문 중: " + Fmt.master_lines(b.master_bonuses, on, true) and visit_ok and paid == cost and t.star == 18,
			"④ 방문 중 '%s', 수리 스위치 없음 · '%s' · '%s', [강화] 빠진 돈 %s = 비용" % [
			line, p.engine._cost.text, p.engine._danger.text, Fmt.money(paid)])

	# ⑦ 목요일(방문 중, v11 C32 셋 다라 "한 단계 더"도 켜짐) + 성공하고 한 번 더 뜨는 씨앗 → "+2!  +18 → +20"
	t.star = 18
	m.state.spares = 1
	m.state.money = cost * 5
	await _frames(2)
	var c1: Dictionary = Enhance.chances_for(b, m.state, 0)
	var win: float = c1["success"]
	var extra: float = b.master_bonuses["double_step"]
	m.rng.seed = _seed_for(func(r1: float, r2: float): return r1 < win and r2 < extra)
	await _press_enhance(m)
	var double_text: String = p._result.text
	_report(Visitor.master_bonuses_on(m.state, b).has("double_step") and double_text == "+2!  +18 → +20" and t.star == 20,
			"⑦ 방문 중 '2단계' 보너스 → '%s'" % double_text)

	# ⑧ 목요일 방문 중 +18: Economy.tries = 누를 수 있는 만큼 누른 횟수 (v11 U99 "지금 돈이면 N번 시도 가능" 글은 정비소 [?]에서 뺌)
	t.star = 18
	m.state.spares = 1
	await _frames(2)
	cost = Economy.enhance_cost(b, 18, m.state)
	m.state.money = cost * 3 + 1
	await _frames(2)
	var n := Economy.tries(m.state, b, 0)
	var pressed := 0
	while not p.engine._enhance_button.disabled and pressed < 10:
		await _press_enhance(m)
		pressed += 1
		t.star = 18   # 준비: 단계·스페어를 되돌림 (글은 "지금 단계 비용으로 N번")
		m.state.spares = 1
		await _frames(2)
	_report(n == 3 and pressed == n and m.state.money == 1,
			"⑧ Economy.tries %d, 실제로 %d번 누르고 막힘" % [n, pressed])

	# ⑨ 큰 화면 5가지 마을: 방문 중이면 정비소 테두리가 캔버스 안 (v10c U2: 명장은 정비소), 방문일이 아니면 없음 (테두리는 마을 화면에만)
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	var village = m.village
	var mark_bad := []
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		var r: Rect2 = village.building_rects()["car_center"]
		var mark := r.grow(Feel.MASTER_MARK_WIDTH / 2.0 * village.zoom)
		if m.view != m.View.VILLAGE or not village.is_visible_in_tree() or village.guest != "master" or not m.canvas_rect.encloses(mark):
			mark_bad.append("%dx%d 테두리 %s" % [size.x, size.y, mark])
	root.size = Vector2i(1600, 900)
	m.now_local_override = fri
	await _frames(2)
	var off_day: bool = village.guest == ""
	m.now_local_override = thu
	await _frames(2)
	_report(mark_bad.is_empty() and off_day and village.guest == "master",
			"⑨ 방문 중 마을 화면 %d가지: 정비소 테두리가 캔버스 안, 금요일엔 없음 %s" % [FIT_SIZES.size(), mark_bad])

	# ⑩ ko 큰 화면 5가지 (강화 칸 가장 긴 때, [방문] 칸 (전화번호부 + 거절 멘트까지), 요일 창)
	var fit_ko: Array = await _check_fits_u2(m, b)
	await _close(m)

	# ⑩ en: 잠김 글·전화 요일 창·[방문] 칸·알림·강화 칸·결과 글·보너스·요일 이름에 한글·키 없음 + 창 크기 5가지
	TranslationServer.set_locale("en")
	Save.delete_file(TEST_SAVE)
	m = await _launch_u2(b)
	p = m.panel
	town = m.town
	vt = m.phone.visit
	call = m.call_dialog
	t = m.state.truck(0)
	var texts := []
	await Walk.open_phone(self, m)
	await _frames(2)
	texts.append_array(_visible_texts(vt))
	t.star = b.master_unlock_star   # 준비: +10 (Master.tick이 열고 주간 전화)
	await _frames(3)
	_click(m.back_button.get_global_rect().get_center())   # 전화 아이콘은 마을에서
	await _frames(2)
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(3)
	texts.append_array(_visible_texts(call))
	var en_call: bool = call.visible
	_click(call.day_buttons[3].get_global_rect().get_center())
	await _frames(2)
	texts.append_array(_visible_texts(vt))
	m.now_local_override = thu
	await _frames(3)
	texts.append_array(_visible_texts(vt))
	texts.append_array(town.notices_shown)
	texts.append_array(town._notice_queue)
	await Walk.open_tab(self, m, "car_center", "enhance")
	t.star = 18
	m.state.money = Economy.enhance_cost(b, 18, m.state) * 10
	await _frames(2)
	texts.append_array(_visible_texts(p))
	m.now_local_override = fri
	await _frames(2)
	texts.append_array(_visible_texts(p))
	for key in ["VISIT_LOCKED", "VISIT_DAY_NONE", "CALL_TITLE", "CALL_NOTE", "CALL_LATER"]:
		texts.append(tr(key))
	texts.append(tr("RESULT_INSURED") % [Fmt.money(123456789), 18])
	texts.append(tr("RESULT_DOUBLE") % [18, 20])
	for id: String in b.master_bonus_ids:
		texts.append(Fmt.master_bonus(b.master_bonuses, id))
	for d in 7:
		texts.append(Fmt.day_name(d))
		texts.append(Fmt.day_name(d, true))
	var bad := texts.filter(func(x): return _untranslated(String(x)))
	_report(bad.is_empty() and en_call and m.phone.visit._book_title.text == "Phone book",
			"⑩ en [방문]·전화 요일 창·알림·강화 칸·결과·보너스 %d개·요일 글자 %d개에 한글·키 없음 %s" % [b.master_bonus_ids.size(), texts.size(), bad])
	print("    en: %s" % [texts])
	m.now_local_override = thu
	var fit_en: Array = await _check_fits_u2(m, b)
	await _close(m)
	TranslationServer.set_locale("ko")
	_report(fit_ko.is_empty() and fit_en.is_empty(),
			"⑩ ko·en 큰 화면 %d가지: 튜닝숍 [엔진 강화] (방문 줄·퍼짐·스페어 없음·결과), [방문] 칸 (오늘 와 있음·보너스 / 보너스 설명 셋, 전화번호부 4명 + 거절 멘트), 요일 창(버튼 7개, 마을 전화 아이콘)이 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 %s %s" % [
			FIT_SIZES.size(), fit_ko, fit_en])


## ⑩ 큰 화면 5가지: 강화 칸이 가장 긴 때 (방문 줄 + 퍼짐 + 스페어 없음 + [카센터로] + 결과 두 줄), [방문] 칸 두 가지
## (목요일 명장이 와 있음 + 보너스 / 같은 주 월요일 전화를 아직 안 받음 + 보너스 설명 셋, 둘 다 전화번호부 4명 + [전화] 거절 멘트),
## 요일 창 (월요일 전화 아이콘 → 버튼 7개). 문제 목록 (보험료 줄·[고급 스페어 쓰기]가 붙은 강화 칸은 check_v7bal.gd)
func _check_fits_u2(m: Node, b: Balance) -> Array:
	var p = m.panel
	var town = m.town
	var s = m.state
	var bad := []
	var t = s.truck(0)
	s.visit_cards = Visitor.IDS.duplicate()   # 준비: 명함 4장 (전화번호부가 가장 길 때)
	await Walk.open_building(self, m, "tuning")
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		var view: Rect2 = m.canvas_rect
		await Walk.open_tab(self, m, "car_center", "enhance")
		t.star = 18
		s.spares = 0
		s.money = Economy.enhance_cost(b, 18, s) * 3
		p.show_result(tr("RESULT_DESTROY"), Feel.COLOR_DANGER, Feel.DESTROY_TEXT_SIZE, tr("RESULT_DESTROY_NOTE") % [b.broken_drop_to, 0] + "
" + tr("RESULT_CLIMB_BACK") % [18, "123시간 45분"])   # 준비: 결과 두 줄 (v11 U107 + 다시 오르는 시간 줄)
		await _frames(3)
		var pr: Rect2 = p.get_global_rect()
		var shown: bool = p.engine._danger_note.visible and p.engine._wait.visible and p.engine.to_car_button.visible   # 퍼짐 설명 + 스페어 없음 이유 줄 + [카센터로]
		if not p.engine.detail_lines().has(p.engine._master_line.text) or not shown or m.canvas_scale < 3 or not view.encloses(pr) or pr.intersects(m.back_button.get_global_rect()) \
				or pr.intersects(m.small_button.get_global_rect()) or pr.intersects(m.settings_button.get_global_rect()):
			bad.append("강화 칸 %dx%d %s" % [size.x, size.y, pr])
		var refused: bool = await _refused_visit(m)
		_fit_visit(m, bad, view, "목요일", refused)
	# 같은 주 월요일, 전화를 아직 안 받음 + 보너스 없음 (준비. 끝나면 목요일 방문으로 되돌림)
	var thu: int = m.now_local_override
	m.now_local_override = thu - 3 * DAY
	s.visit_status = ""
	s.visit_weekday = -1
	for size: Vector2i in FIT_SIZES:
		root.size = size
		await _frames(3)
		var view: Rect2 = m.canvas_rect
		var refused: bool = await _refused_visit(m)
		_fit_visit(m, bad, view, "월요일", refused and m.phone.visit._rule.is_visible_in_tree())
		_click(m.back_button.get_global_rect().get_center())   # 전화 아이콘은 마을에서 (가게엔 없음)
		await _frames(2)
		_click(town.rush_button.get_global_rect().get_center())   # 진짜 전화 아이콘 → 전화번호부 + 요일 창
		await _frames(3)
		var dc = m.call_dialog
		var dr: Rect2 = dc.get_global_rect()
		var buttons: int = dc.day_buttons.filter(func(x): return x.is_visible_in_tree()).size()
		if not dc.visible or buttons != 7 or not view.encloses(dr):
			bad.append("요일 창 %dx%d %s 버튼 %d" % [size.x, size.y, dr, buttons])
		_click(dc.later_button.get_global_rect().get_center())
		await _frames(2)
		if dc.visible or not town._calling:
			bad.append("요일 창 %dx%d [나중에]로 안 닫힘 (또는 전화가 사라짐)" % [size.x, size.y])
	s.visit_status = Visitor.VISITED
	s.visit_weekday = 3
	m.now_local_override = thu
	root.size = Vector2i(1600, 900)
	await _frames(2)
	return bad


## [방문] 칸 → 전화번호부 부품상 [전화] (이번 주 놓친 손님이 아님 → 거절 멘트). 멘트가 보이고 칸이 그대로면 true
func _refused_visit(m: Node) -> bool:
	var p = m.panel
	await Walk.open_phone(self, m)
	await _frames(3)
	_click(m.phone.visit.call_buttons["dealer"].get_global_rect().get_center())
	await _frames(3)
	return m.phone.visit.is_visible_in_tree() and m.phone.visit._reply.is_visible_in_tree()


## [방문] 칸이 캔버스(view) 안이고 [뒤로]·[설정]·[작게]와 안 겹치나. 문제는 bad에
func _fit_visit(m: Node, bad: Array, view: Rect2, what: String, shown: bool) -> void:
	var vr: Rect2 = m.phone.get_global_rect()   # v10c U2: 전화번호부 창
	if not shown or not view.encloses(vr) or vr.intersects(m.back_button.get_global_rect()) or vr.intersects(m.settings_button.get_global_rect()) \
			or vr.intersects(m.small_button.get_global_rect()):
		bad.append("[방문] 칸 %s %dx%d %s" % [what, view.size.x, view.size.y, vr])


## U2용으로 띄움: 급송 벨을 끔 (벨이 난수를 쓰지 않게), 할 일은 다 끝냄 (보상 돈이 안 끼게), 뜸은 짧게
func _launch_u2(b: Balance) -> Node:
	var m := await _launch()
	m.state.rush_enabled = false
	m.state.quest_index = Quest.count(b)
	m.suspense_scale = 0.01
	return m


## 차고 [강화] 진짜 클릭 → 결과가 나올 때까지
func _press_enhance(m: Node) -> void:
	_click(m.panel.engine._enhance_button.get_global_rect().get_center())
	await _until(func(): return not m.enhancing, 5.0)
	await _frames(1)


## 난수 씨앗 고르기: 그 씨앗으로 뽑은 첫 두 난수 (Enhance.random01)가 cond(r1, r2)를 만족하는 첫 씨앗
func _seed_for(cond: Callable) -> int:
	var probe := RandomNumberGenerator.new()
	for seed in range(1, 200000):
		probe.seed = seed
		var r1 := Enhance.random01(probe)
		var r2 := Enhance.random01(probe)
		if cond.call(r1, r2):
			return seed
	push_error("씨앗을 못 찾음")
	return 0


## 동네 알림에 text가 떴거나 차례를 기다리나
func _noticed(town: Node, text: String) -> bool:
	return town.notices_shown.has(text) or town._notice_queue.has(text)


## en 화면에 한글이나 번역 키가 그대로 보이나
func _untranslated(x: String) -> bool:
	for prefix in ["TOWN_", "SETTINGS_", "DEPOT_", "NOTICE_", "MASTER_", "GARAGE_", "DAY_", "RESULT_", "VISIT_", "CALL_"]:
		if x.begins_with(prefix):
			return true
	return _hangul.search(x) != null


## 저장 파일의 상태 (없으면 null)
func _saved_state(b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	return r["state"] if r["status"] == Save.Status.OK else null


## node 아래 보이는 Label·Button 글자 전부
func _visible_texts(node: Node) -> Array:
	var out := []
	for n in node.find_children("*", "", true, false):
		if (n is Label or n is Button) and n.is_visible_in_tree() and n.text != "":
			out.append(n.text)
	return out


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤). 화면 없는 실행은 창 크기가 안 바뀌어서 대신 바꿈
func _launch() -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	m.now_local_override = now
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	m.screen.small_scale_changed.connect(func(_k): if m.screen.mode == ScreenMode.Mode.SMALL: root.size = Feel.SMALL_CANVAS * m.screen.small_scale)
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


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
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
