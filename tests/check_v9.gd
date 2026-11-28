## v9 U1·U2 화면 완료 기준 자동 확인 (U1 주간 방문: 예고 전화·요일 창·편지봉투·놓침 안내·[방문] 칸·전화번호부·명함 /
## U2 사이드 스텝·랩핑 5·순위표 라이벌 성장).
## 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣어서 확인한다. 이번 주 손님·고른 요일·명함 확률을 미리 넣는 것은 준비로만 하고,
## 확인하는 동작은 진짜 클릭이나 진짜 프레임(main이 Master.tick → Visitor.tick → take_events, Trip.advance → Visitor.on_time)으로 한다.
## ① 주간 전화: +10이 열리면 전화 아이콘 (작은 창 캔버스 오른쪽 위, 막대 없음). 급송 벨과 같이 오면 급송 먼저 (누르면 급송을 받고
##    아이콘은 주간 전화로 남음) → 누르면 큰 화면 튜닝숍 [방문] 칸 + 요일 창 (수요일이면 수~일만), [나중에]면 닫히고 전화는 남음 (마을에서 봄) →
##    일요일엔 [일]만 → 고르면 창 닫힘·전화 사라짐·저장·알림 "○요일에 뵙겠습니다" → 오늘을 골랐으니 바로 방문 (마을에 봉투)
## (v10a 창 틀: 건물은 작은 창 → 운전 → 마을 → 건물 클릭으로 감. 전화·봉투 아이콘은 작은 창·운전·마을에만 보여서 가게에서는 [뒤로] 마을에서 누름)
## ② 방문한 날 편지봉투 + 느낌표 → NPC 창: 명장·보험사·마술사·부품상 4명 (명장은 대사 + 오늘 보너스)
## ③ 놓침 안내 멘트 ko·en: 고른 날을 지나침(no_show) / 요일을 안 고르고 주가 끝남(no_call) → 그 NPC 이름이 든 멘트 한 번,
##    설정 "알림 끄기"여도 보임. 멘트는 이유마다 4개 이상 (ko·en, 이름 자리 %s)
## ④ [방문] 칸: 이번 주 손님·방문일 (못 만났으면 "못 만났어요"), 전화번호부 (명함 없음 → 놓친 주 켜 둔 시간에 명함 (v9b) → 알림 + 칸 이름 "!"),
##    [전화] 성공 (오늘 방문·NPC 창·저장) / 거절 (이미 다시 부름, 놓친 사람이 아님) → 거절 멘트 (ko·en 4개 이상, 이름 자리 %s)
## ⑤ (U2) 사이드 스텝: 창업 전 잠김 → 5번째 부품 [돌리기]·[새 것] → 저장, 상하차 줄·설명(= Trip.unload_left), 트럭 그림 등급별 발판·레이싱 이상 파워게이트
## ⑥ (U2) 랩핑 5개: 카드 5장, 새내기 = 튜토리얼 완료 업적 보상 → 알림 → [입히기] → 운전 화면 트럭
## ⑦ (U2) 순위표: 라이벌 성장(시험 안에서만 0.1) → 라이벌 줄 = Company.rival_sales: 창업 주 json ÷ 1.1^N → N주 뒤 json에서 멈춤 (U4), 그 뒤 ±rival_wobble 흔들림 (v9b)
## ⑧ ko·en: 큰 화면 3배 이상 5가지에서 요일 창 (버튼 7개)·명장 NPC 창·[방문] 칸 (가장 긴 때)이 캔버스 안, 놓침 안내·명함 알림이
##    큰 운전 화면 캔버스 안·전화 아이콘·위 버튼과 안 겹침 (작은 창은 알림 글자를 안 보임), en 글자에 한글·키 없음. U2: [세팅] 사이드 스텝 (보통·고르는 화면)·[랩핑] 카드 5장.
##    U3: 대리점 뒤 2호차 +0 [세팅] 고르는 화면이면 잠김 줄·지금 줄을 숨겨 캔버스 안·[작게]·[설정]과 안 겹침. U5: 고르기 전 화면도
## (⑨ 기존 확인은 run_tests + check_*.gd 전부)
## 현지 시각은 main.now_local_override로 고정 (2026-11-18 수요일 12:00부터). 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v9.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Wrap = preload("res://scripts/core/wrap.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const NpcDialog = preload("res://scripts/ui/npc_dialog.gd")
const VisitTab = preload("res://scripts/ui/visit_tab.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const UnloadBar = preload("res://scripts/ui/unload_bar.gd")
const TEST_SAVE := "user://test_v9.json"
const TEST_SETTINGS := "user://test_v9_settings.cfg"
const DAY := 86400
const FIT_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2600, 900)]   ## 큰 화면 3배 이상

var fails := PackedStringArray()
var checks := 0
var now := 0   ## 2026-11-18 수요일 12:00 (현지)
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")
var _main_script: Script   ## MISSED_KEYS를 읽으려고 (main.gd 상수)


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
	_main_script = load("res://scripts/ui/main.gd")
	var b := Balance.load_file()

	await _call(b)
	await _letters(b)
	for locale in ["ko", "en"]:
		await _missed(b, locale)
	await _visit_tab(b)
	await _fits(b)
	await _side_step(b)
	await _wraps(b)
	await _rivals(b)
	await _fits_u2(b)

	Engine.time_scale = 1.0
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## ①
func _call(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var town = m.town
	var phone = town.rush_button
	var dc = m.call_dialog
	var p = m.panel
	var none_before: bool = not phone.visible
	m.state.truck(0).star = b.master_unlock_star   # 준비: +10 (Master.tick이 열고 이번 주 손님을 굴림)
	await _frames(3)
	var bad_small := []
	for k: int in Feel.SMALL_SCALES:
		m.screen.set_small_scale(k)   # 오른쪽 클릭 메뉴 [작은 창 N배]가 부르는 함수
		await _frames(3)
		if not _top_right(m, phone) or phone.bar or root.size != Feel.SMALL_CANVAS * k:
			bad_small.append("%d배 전화 %s 막대 %s" % [k, phone.get_global_rect(), phone.bar])
	m.screen.set_small_scale(1)
	await _frames(2)
	_report(none_before and m.state.master_unlocked and Visitor.week_who(m.state) == "master" and Visitor.call_pending(m.state)
			and bad_small.is_empty() and not dc.visible and not m.is_full(),
			"① +10 전 전화 없음 → 열리면 주간 전화 (첫 손님 명장), 작은 창 %d가지 캔버스 오른쪽 위·막대 없음 %s" % [Feel.SMALL_SCALES.size(), bad_small])

	# 급송 벨이 같이 오면 급송 먼저: 막대가 보이고, 누르면 급송을 받음 (큰 화면 안 됨) → 아이콘은 주간 전화로 남음 (막대 없음)
	m.state.rush_enabled = true
	await _ring(m)
	var ring_bar: bool = phone.visible and phone.bar
	_click(phone.get_global_rect().get_center())
	await _frames(2)
	var rush_first: bool = ring_bar and not Rush.is_ringing(m.state) and Rush.parcels_left(m.state) > 0 and not m.is_full() and not dc.visible \
			and phone.is_visible_in_tree() and not phone.bar and Visitor.call_pending(m.state)
	m.state.rush_enabled = false
	_report(rush_first, "① 급송 벨 + 주간 전화 → 급송 먼저 (막대 → 누르면 급송 %d건, 작은 창 그대로) → 아이콘은 주간 전화로 남음 (막대 없음)" % Rush.parcels_left(m.state))

	# 주간 전화 → 큰 화면 전화번호부 창 + 요일 창 (수요일: 수~일) → [나중에] → 닫힘, 전화는 남음 (v10c U2: 튜닝숍 [방문] 칸 → 전화번호부 창)
	_click(phone.get_global_rect().get_center())
	await _frames(3)
	var wed_days := _shown_days(dc)
	var title: String = dc._title.text
	var ask: String = dc._ask.text
	var open_ok: bool = m.is_full() and dc.visible and _in_window(m, dc) and m.phone.visible \
			and wed_days == [2, 3, 4, 5, 6] and title == "전화가 왔어요" and ask == "이번 주에 명장님이 방문할 예정이에요. 무슨 요일이 좋아요?"
	_click(dc.later_button.get_global_rect().get_center())
	await _frames(2)
	var later_ok: bool = not dc.visible and phone.is_visible_in_tree() and Visitor.visit_day(m.state) == -1
	_report(open_ok and later_ok, "① 전화 → 큰 화면 [방문] 칸 + 요일 창 '%s' / '%s' 수요일 버튼 %s → [나중에] → 닫힘, 전화는 남음 (마을)" % [title, ask, wed_days])

	# 일요일: [일]만 → 고르면 창 닫힘·전화 사라짐·저장·알림 → 오늘이라 바로 방문 (마을에 봉투)
	m.now_local_override = now + 4 * DAY
	await _frames(2)
	_click(phone.get_global_rect().get_center())
	await _frames(3)
	var sun_days := _shown_days(dc)
	_click(dc.day_buttons[6].get_global_rect().get_center())
	var saved = _saved_state(b)
	await _frames(3)   # v10c U2: 전화 아이콘은 마을 그대로 (가게를 안 엶)
	var picked: bool = not dc.visible and m.is_full() and not town._calling and not phone.bar and Visitor.visit_day(m.state) == 6 and saved != null and saved.visit_weekday == 6 \
			and _noticed(town, "명장님: 일요일에 뵙겠습니다")
	var visit_now: bool = Visitor.today(m.state) == "master" and town.letter_button.is_visible_in_tree() and town.letter_button.alert \
			and _noticed(town, "오늘 명장이 와 있어요!\n" + Fmt.master_lines(b.master_bonuses, Visitor.master_bonuses_on(m.state, b)))   # v11 U56 셋 다
	_report(sun_days == [6] and picked and visit_now,
			"① 일요일 요일 창 버튼 %s → [일] → 창 닫힘·전화 사라짐·저장·알림 '명장님: 일요일에 뵙겠습니다' → 오늘이라 바로 방문 (마을에 봉투 + 느낌표, 방문 알림)" % [sun_days])
	await _close(m)


## ② 4명: 주마다 이번 주 손님을 그 NPC로 (준비) → 작은 창 진짜 전화 → 오늘 고름 → [뒤로] 마을 봉투 → NPC 창
func _letters(b: Balance) -> void:
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var town = m.town
	var d = m.npc_dialog
	var got := []
	var bad := []
	var week := 0
	for id: String in Visitor.IDS:
		m.now_local_override = now + week * 7 * DAY
		week += 1
		await _pending(m, id)
		_click(town.rush_button.get_global_rect().get_center())
		await _frames(3)
		_click(m.call_dialog.day_buttons[Master.weekday(m.now_local())].get_global_rect().get_center())
		await _frames(3)
		_click(m.back_button.get_global_rect().get_center())   # 봉투는 마을에서 (가게엔 아이콘 없음)
		await _frames(2)
		var letter = town.letter_button
		var alert: bool = letter.is_visible_in_tree() and letter.alert
		_click(letter.get_global_rect().get_center())
		await _frames(3)
		var effect: String = d._effect.text
		var ok: bool = alert and d.is_visible_in_tree() and d.who == id and d._name.text == tr(NpcDialog.NAMES[id]) \
				and d._line.text == tr(NpcDialog.HELLOS[id]) and effect != "" and _in_window(m, d) and not letter.alert
		if id == "master":
			ok = ok and Visitor.master_bonuses_on(m.state, b).size() == 3 and effect == "오늘 효과:\n" + Fmt.master_lines(b.master_bonuses, Visitor.master_bonuses_on(m.state, b))
		if not ok:
			bad.append("%s 봉투 %s 창 %s '%s'" % [id, alert, d.who, effect])
		got.append("%s: %s" % [d._name.text, effect])
		_click((d.no_button if d.no_button.is_visible_in_tree() else d.close_button).get_global_rect().get_center())
		await _frames(2)
		_click(m.small_button.get_global_rect().get_center())
		await _frames(2)
	_report(bad.is_empty(), "② 전화로 오늘을 고른 날 봉투 + 느낌표 → NPC 창 4명 %s %s" % [got, bad])
	await _close(m)


## ③ 놓침 안내 (locale): 알림 끄기 → no_show (화요일을 골랐는데 수요일에 켬) / no_call (요일을 안 고르고 다음 주 월요일에 켬)
func _missed(b: Balance, locale: String) -> void:
	TranslationServer.set_locale(locale)
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var town = m.town
	Prefs.set_value("ui/notices", false)   # 준비: 설정 "알림 끄기" (설정 화면 클릭은 check_v8b.gd)
	var base: int = _all_notices(town).size()   # 켤 때 뜬 알림 (할 일을 다 끝낸 준비라 업적 "튜토리얼 완료" 등)은 빼고 셈
	town.notify("check_v9 test")   # 보통 알림은 안 뜸 (끈 게 맞는지)
	var off_ok: bool = _all_notices(town).size() == base

	m.state.master_unlocked = true
	m.state.visit_week = Master.week_index(now)   # 준비: 이번 주 마술사, 화요일을 골랐음 (그날 안 켬)
	m.state.visit_who = "magician"
	m.state.visit_weekday = 1
	m.state.visit_status = ""
	await _frames(3)
	var show_got := _all_notices(town).slice(base)
	var show_want := _missed_texts("no_show", "magician")

	m.state.visit_week = Master.week_index(now)   # 준비: 이번 주 보험사, 요일을 안 고름
	m.state.visit_who = "insurer"
	m.state.visit_weekday = -1
	m.state.visit_status = ""
	m.now_local_override = now + 5 * DAY   # 다음 주 월요일
	await _frames(3)
	var call_got := _all_notices(town).slice(base + show_got.size())
	var call_want := _missed_texts("no_call", "insurer")
	Prefs.set_value("ui/notices", true)

	var keys_bad := []
	for reason: String in ["no_show", "no_call"]:
		var keys: Array = _main_script.get_script_constant_map()["MISSED_KEYS"][reason]
		if keys.size() < 4:
			keys_bad.append("%s %d개" % [reason, keys.size()])
		for key: String in keys:
			keys_bad.append_array(_line_problems(key))
	var ok: bool = off_ok and show_got.size() == 1 and show_want.has(show_got[0]) and call_got.size() == 1 and call_want.has(call_got[0]) \
			and Visitor.missed(m.state) == "" and keys_bad.is_empty()
	_report(ok, "③ %s 알림 끄기여도 놓침 안내 한 번씩: no_show '%s' / no_call '%s', 이유마다 멘트 4개 이상 (이름 자리 있음, en 한글 없음) %s" % [
			locale, " ".join(show_got).replace("\n", " "), " ".join(call_got).replace("\n", " "), keys_bad])
	await _close(m)


## ④ [방문] 칸: 놓친 주 (마술사, 화요일을 골랐는데 수요일) → 배송에서 명함 → 알림 + "!" → 전화번호부 [전화] 성공 → 다시 [전화]·다른 NPC 거절
func _visit_tab(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var town = m.town
	var p = m.panel
	var vt = m.phone.visit
	var s = m.state
	await Walk.open_phone(self, m)
	await _frames(2)
	s.master_unlocked = true
	s.visit_week = Master.week_index(now)   # 준비: 이번 주 마술사, 화요일을 골랐음 (그날 안 켬) → 수요일에 켜면 놓침
	s.visit_who = "magician"
	s.visit_weekday = 1
	s.visit_status = ""
	await _frames(3)
	var who_text: String = vt._who.text
	var day_text: String = vt._day.text
	var empty_ok: bool = vt._book_empty.is_visible_in_tree() and vt._book_empty.text == "아직 명함이 없어요" and vt.call_buttons.is_empty() \
			and vt._book_title.text == "전화번호부" and vt._rule.is_visible_in_tree() and vt._rule.text.begins_with("명장 보너스:")
	_report(Visitor.missed(s) == "magician" and who_text == "이번 주 손님: 마술사" and day_text == "방문일: 화요일 · 못 만났어요" and empty_ok,
			"④ [방문] 칸 '%s' / '%s', 전화번호부 '%s', 명장 보너스 설명 %d줄" % [who_text, day_text, vt._book_empty.text, vt._rule.text.count("\n") + 1])

	# 놓친 주에 켜 둔 시간 → 명함 (준비: 하루 확률을 1로, v9b Visitor.on_time) → 알림 + 전화 아이콘 "!" (v10c U2) → 전화번호부를 열면 "!" 꺼짐, 마술사 + [전화]
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	var drop: float = m.balance.visitor_card_per_day
	m.balance.visitor_card_per_day = 1.0
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	var dropped: bool = await _until(func(): return Visitor.cards(s).has("magician"), 30.0)
	Engine.time_scale = 0.0
	m.balance.visitor_card_per_day = drop
	await _frames(2)
	var tab_alert: bool = town.rush_button.alert
	var card_notice: bool = _noticed(town, "명함을 받았어요: 마술사\n전화 아이콘 → 전화번호부에서 다시 부를 수 있어요")
	await Walk.open_phone(self, m)
	await _frames(3)
	var book_ok: bool = vt.call_buttons.has("magician") and vt.call_buttons["magician"].is_visible_in_tree() and vt.call_buttons["magician"].text == "전화" \
			and vt._card_names["magician"].text == "마술사" and not vt._book_empty.visible
	_report(dropped and card_notice and tab_alert and not town.rush_button.alert and book_ok,
			"④ 놓친 주 켜 둔 시간 → 명함 %s, 알림, 전화 아이콘 '!' %s → 전화번호부를 열면 꺼짐 %s, '마술사' [전화]" % [Visitor.cards(s), tab_alert, not town.rush_button.alert])

	# [전화] 성공 → 오늘 방문 (NPC 창·봉투·저장) → 다시 [전화] 거절 / 놓친 사람이 아닌 명함 (준비) [전화] 거절
	_click(vt.call_buttons["magician"].get_global_rect().get_center())
	var saved = _saved_state(b)
	await _frames(3)
	var d = m.npc_dialog
	var recall_ok: bool = Visitor.today(s) == "magician" and d.is_visible_in_tree() and d.who == "magician" \
			and saved != null and saved.visit_status == Visitor.VISITED and not vt._reply.visible
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	recall_ok = recall_ok and town.letter_button.is_visible_in_tree() and not m.phone.visible   # 봉투는 운전·마을 화면, [전화]가 되면 전화번호부는 닫힘
	await Walk.open_phone(self, m)
	recall_ok = recall_ok and vt.is_visible_in_tree()
	_click(vt.call_buttons["magician"].get_global_rect().get_center())
	await _frames(2)
	var again: String = vt._reply.text
	var again_ok: bool = vt._reply.is_visible_in_tree() and _refuse_texts("magician").has(again) and not d.visible
	s.visit_cards.append("insurer")   # 준비: 보험사 명함도 있음 (이번 주 놓친 사람은 마술사)
	await _frames(2)
	_click(vt.call_buttons["insurer"].get_global_rect().get_center())
	await _frames(2)
	var other: String = vt._reply.text
	var other_ok: bool = vt._reply.is_visible_in_tree() and _refuse_texts("insurer").has(other) and Visitor.today(s) == "magician"
	var keys_bad := []
	if VisitTab.REFUSE_KEYS.size() < 4:
		keys_bad.append("거절 멘트 %d개" % VisitTab.REFUSE_KEYS.size())
	for locale in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		for key: String in VisitTab.REFUSE_KEYS:
			keys_bad.append_array(_line_problems(key))
	TranslationServer.set_locale("ko")
	_report(recall_ok and again_ok and other_ok and keys_bad.is_empty(),
			"④ [전화] 마술사 → 오늘 방문·NPC 창·저장·마을 봉투, 다시 [전화] → '%s', 보험사 [전화] → '%s' (거절 멘트 ko·en %d개) %s" % [
			again, other, VisitTab.REFUSE_KEYS.size(), keys_bad])
	await _close(m)


## ⑧ ko·en 창 크기
func _fits(b: Balance) -> void:
	var bad := {}
	var en_texts := []
	for locale in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		bad[locale] = []
		Save.delete_file(TEST_SAVE)
		var m := await _launch(b)
		var town = m.town
		var p = m.panel
		var s = m.state
		# 큰 운전 화면: 같은 주 월요일 전화가 와 있음 (전화 아이콘) → 놓침 안내 8개·명함 알림이 캔버스 안·아이콘·위 버튼과 안 겹침
		# (작은 창은 알림 글자를 안 보임 → 알림이 보이는 큰 운전 화면에서 잼)
		m.now_local_override = now - 2 * DAY
		await _pending(m, "dealer")
		var lines := []
		for reason: String in ["no_show", "no_call"]:
			for id: String in Visitor.IDS:
				lines.append_array(_missed_texts(reason, id))
		for id: String in Visitor.IDS:
			lines.append(tr("NOTICE_CARD") % tr(NpcDialog.NAMES[id]))
		await Walk.to_drive(self, m)
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			for text: String in lines:
				_show_notice(town, text)
				var nr: Rect2 = town._notice.get_global_rect()
				if not town.rush_button.is_visible_in_tree() or not m.canvas_rect.encloses(nr) or nr.intersects(town.rush_button.get_global_rect()) \
						or nr.intersects(m.settings_button.get_global_rect()) or nr.intersects(m.small_button.get_global_rect()):
					bad[locale].append("운전 화면 %s 알림 %s '%s'" % [size, nr, text.get_slice("\n", 0)])
					break
		town._notice.visible = false
		root.size = Vector2i(1600, 900)
		await _frames(2)
		en_texts.append_array(lines)
		# 큰 화면 5가지: 요일 창 (버튼 7개, 이름이 긴 부품상), [방문] 칸 (보너스 설명 + 명함 4장 + 거절 멘트), 명장 NPC 창
		s.visit_cards = Visitor.IDS.duplicate()   # 준비: 명함 4장
		_click(town.rush_button.get_global_rect().get_center())
		await _frames(3)
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			var view: Rect2 = m.canvas_rect
			var dc = m.call_dialog
			if not dc.visible:
				_click(m.back_button.get_global_rect().get_center())   # 전화 아이콘은 마을에서 (가게엔 없음)
				await _frames(2)
				_click(town.rush_button.get_global_rect().get_center())
				await _frames(3)
			var buttons: int = dc.day_buttons.filter(func(x): return x.is_visible_in_tree()).size()
			if not dc.visible or buttons != 7 or not view.encloses(dc.get_global_rect()):
				bad[locale].append("요일 창 %s %s 버튼 %d" % [size, dc.get_global_rect(), buttons])
			en_texts.append_array(_visible_texts(dc))
			_click(dc.later_button.get_global_rect().get_center())
			await _frames(2)
			await Walk.open_phone(self, m)
			await _frames(2)
			_click(m.phone.visit.call_buttons["dealer"].get_global_rect().get_center())   # 놓친 주가 아님 → 거절 멘트
			await _frames(3)
			var vr: Rect2 = p.get_global_rect()
			if not m.phone.visit._reply.is_visible_in_tree() or not m.phone.visit._rule.is_visible_in_tree() or m.canvas_scale < 3 or not view.encloses(vr) \
					or vr.intersects(m.back_button.get_global_rect()) or vr.intersects(m.settings_button.get_global_rect()) or vr.intersects(m.small_button.get_global_rect()):
				bad[locale].append("[방문] 칸 %s %s" % [size, vr])
			en_texts.append_array(_visible_texts(m.phone.visit))
		# 명장이 온 날 NPC 창 (다음 주 월요일 명장 → 마을 전화 → 오늘 고름 → 마을 봉투)
		root.size = Vector2i(1600, 900)
		m.now_local_override = now + 5 * DAY
		await _pending(m, "master")
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
		_click(town.rush_button.get_global_rect().get_center())
		await _frames(3)
		_click(m.call_dialog.day_buttons[0].get_global_rect().get_center())
		await _frames(3)
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
		_click(town.letter_button.get_global_rect().get_center())
		await _frames(3)
		var d = m.npc_dialog
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			if not d.visible or d.who != "master" or not _in_window(m, d):
				bad[locale].append("명장 NPC 창 %s %s" % [size, d.get_global_rect()])
		en_texts.append_array(_visible_texts(d))
		en_texts.append_array(_visible_texts(m.phone.visit))
		en_texts.append_array(town.notices_shown)
		en_texts.append_array(town._notice_queue)
		root.size = Vector2i(1600, 900)
		await _frames(2)
		if locale == "en":
			var untranslated := en_texts.filter(func(x): return _untranslated(String(x)))
			_report(untranslated.is_empty() and en_texts.size() > 30, "⑧ en 요일 창·[방문] 칸·NPC 창·놓침 안내·명함·답장 알림 글자 %d개에 한글·키 없음 %s" % [
					en_texts.size(), untranslated])
			print("    en: %s" % [en_texts])
		en_texts.clear()
		await _close(m)
	TranslationServer.set_locale("ko")
	_report(bad["ko"].is_empty() and bad["en"].is_empty(),
			"⑧ ko·en 큰 화면 %d가지: 놓침 안내 8개 × NPC 4명·명함 알림이 운전 화면 캔버스 안·전화 아이콘·위 버튼과 안 겹침, 요일 창 (버튼 7개)·[방문] 칸 (보너스 설명·명함 4장·거절 멘트)·명장 NPC 창이 캔버스 안 %s %s" % [
			FIT_SIZES.size(), bad["ko"], bad["en"]])


## ⑤ 사이드 스텝: 창업 전 잠김 (타이어와 한 줄 잠김 글, 트럭 그림 없음) → 창업 → 5번째 부품 버튼 → [돌리기]·[새 것] 진짜 클릭 → 저장,
##    상하차 속도 줄·설명 (= Trip.unload_left), 트럭 그림: 등급 5가지 도형이 서로 다르고 양쪽 방향 몸통 안, 레이싱 이상만 파워게이트,
##    작은 창·큰 화면 트럭(뒷모습, truck.step)이 그 등급 (보조 트럭도)
func _side_step(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s = m.state
	var p = m.panel
	var town = m.town
	var st = p.setting
	await Walk.open_building(self, m, "tuning")
	await Walk.open_setting(self, m)
	await _frames(2)
	var btn: Button = st.part_buttons.get("side_step")
	var lock_text: String = st._lock_note.text
	var locked_ok: bool = btn != null and btn.disabled and btn.text == "사이드 스텝" and st.part_buttons.keys().find("side_step") == 4 \
			and lock_text.begins_with("타이어·휠, 사이드 스텝 · 대리점을 차리면 열려요") and town.trucks[0].step == -1
	s.money += Company.agency_price(b)   # 준비: 창업 (창업 클릭은 check_v7a)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(b, s)
	s.money = 1000000000000
	await _frames(2)
	_click(btn.get_global_rect().get_center())
	await _frames(2)
	var stock: String = st._grade.text
	var open_ok: bool = not btn.disabled and st.selected == "side_step" and stock == "사이드 스텝 · 순정" and st._chances.text.contains("상하차 속도") \
			and town.trucks[0].step == 0
	m.suspense_scale = 0.01
	_click(st.roll_button.get_global_rect().get_center())
	await _until(func(): return not m.rolling, 5.0)
	await _frames(1)
	var part: Dictionary = s.truck(0).part("side_step")
	var rolled: bool = part["pending"] != null
	_click(st.new_box.get_global_rect().get_center())
	var saved = _saved_state(b)
	await _frames(2)
	var take_ok: bool = rolled and part["pending"] == null and saved != null and saved.truck(0).part("side_step")["lines"] == part["lines"] \
			and town.trucks[0].step == part["grade"]
	_report(locked_ok and open_ok and take_ok, "⑤ 창업 전 '%s'(꺼짐) · '%s', 그림 없음 → 창업 → 5번째 부품 '%s' → [돌리기]·[새 것] → %s 저장, 트럭 그림 등급 %d" % [
			btn.text, lock_text.get_slice("\n", 0), stock, part["lines"], town.trucks[0].step])

	# 준비: 레이싱 + 상하차 두 줄 → 줄·설명이 계산 값, 작은 창·큰 화면 트럭이 레이싱 (보조 트럭은 순정)
	part["grade"] = 3
	part["lines"] = ["unload_speed", "unload_speed", "speed"]
	s.money += Company.helper_price(b, s)
	Company.buy_helper(b, s)
	await _frames(3)
	var want_note := UnloadBar.line(b, s, 0)   # U24 설명 = 상하차 줄임 합계 줄 (Trip.unload_cut)
	var unload_lines := _visible_texts(st._lines).filter(func(x): return String(x).begins_with("상하차 속도 +"))
	var note_ok: bool = st.unload.is_visible_in_tree() and st.unload.text.text == want_note and want_note.contains(Fmt.percent(Trip.unload_cut(b, s, 0))) 			and unload_lines.size() == 2 and Trip.unload_left(b, s, 0) < 1.0
	var big_step: int = town.trucks[0].step
	_click(m.small_button.get_global_rect().get_center())
	await _frames(3)
	var trucks_ok: bool = big_step == 3 and town.trucks[0].step == 3 and town.trucks.size() == 2 and town.trucks[1].step == 0
	_report(note_ok and trucks_ok, "⑤ 레이싱 상하차 2줄 %s, 설명 '%s', 트럭 그림: 큰 화면 %d · 작은 창 %d (보조 트럭 %d)" % [
			unload_lines, want_note, big_step, town.trucks[0].step, town.trucks[1].step])

	# 도형: 등급 −1(없음) ~ 최고, 양쪽 방향
	var body := Rect2(0, 0, Feel.TRUCK_SIZE.x, Truck.body_height()).grow(0.01)
	var sigs := {}
	var shape_bad := []
	var gates := []
	for g in range(-1, Setting.max_grade(b) + 1):
		for face in [1, -1]:
			for sh: Array in Truck.step_shapes(face, g):
				for pt: Vector2 in sh[0]:
					if not body.has_point(pt):
						shape_bad.append("등급 %d 방향 %d 점 %s" % [g, face, pt])
		var shapes := Truck.step_shapes(1, g)
		sigs[str(shapes)] = true
		# 파워게이트 = 짐칸 높이까지 올라오는 기둥 (발판은 짐칸 바닥 아래에만)
		gates.append(shapes.any(func(sh): return Array(sh[0]).any(func(pt): return pt.y < Feel.TRUCK_SIZE.y)))
		if (g >= Feel.POWERGATE_GRADE) != gates[-1] or (g < 0) != shapes.is_empty():
			shape_bad.append("등급 %d 파워게이트 %s 도형 %d개" % [g, gates[-1], shapes.size()])
	_report(shape_bad.is_empty() and sigs.size() == Setting.max_grade(b) + 2,
			"⑤ 트럭 그림 사이드 스텝: 등급 %d가지 + 없음이 서로 다름, 양쪽 방향 몸통 %s 안, 파워게이트 %s (레이싱 이상) %s" % [
			Setting.max_grade(b) + 1, body.size, gates, shape_bad])
	await _close(m)


## ⑥ 랩핑 5개: [랩핑] 카드 5장 (새내기 = "업적 '이제 진짜 기사' 달성하면 받아요", 버튼 없음) → 튜토리얼 할 일을 넘기면 업적 알림 + 랩핑 →
##    [입히기] → 운전 화면 트럭이 새내기 무늬·저장
func _wraps(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b, false)
	var s = m.state
	var p = m.panel
	var town = m.town
	await Walk.open_building(self, m, "tuning")
	await Walk.open_building(self, m, "wrap")
	await _frames(2)
	var w = p.wrap
	var card_names := []
	for id: String in Wrap.ids(b):
		card_names.append(w.names[id].text)
	var before_note: String = w.notes["rookie"].text
	var cards_ok: bool = Wrap.ids(b).size() == 6 and w.buttons.size() == 6 and Wrap.ids(b).has("rookie") and w.names["rookie"].text == "새내기" \
			and w.previews["rookie"].is_visible_in_tree() and before_note == "업적 '이제 진짜 기사' 달성하면 받아요" and not w.buttons["rookie"].is_visible_in_tree()
	s.quest_index = Quest.index_of(b, _tutorial_quest(b)) + 1   # 준비: 튜토리얼 완료로 정한 할 일까지 끝냄 (업적 확인은 진짜 프레임)
	await _frames(3)
	var notice := "업적 달성: 이제 진짜 기사\n랩핑 '새내기' 받음"
	var got: bool = await _until(func(): return _noticed(town, notice), 3.0)
	var wear: Button = w.buttons["rookie"]
	var wear_ok: bool = wear.is_visible_in_tree() and wear.text == "입히기"
	_click(wear.get_global_rect().get_center())
	var saved = _saved_state(b)
	await _frames(2)
	_report(cards_ok and got and wear_ok and s.truck(0).wrap == "rookie" and town.trucks[0].wrap == "rookie" and saved != null and saved.truck(0).wrap == "rookie"
			and w.notes["rookie"].text == "입는 중",
			"⑥ [랩핑] 카드 %d장 %s, 새내기 '%s' → 할 일 넘김 → 알림 '%s' → [입히기] → 운전 화면 트럭 '%s'·저장" % [
			w.buttons.size(), card_names, before_note, notice.replace("\n", " / "), town.trucks[0].wrap])
	await _close(m)


## 튜토리얼 완료 업적이 보는 할 일 id (json 업적 tutorial_done의 quest. C3에서 바뀔 수 있어 json에서 읽음)
func _tutorial_quest(b: Balance) -> String:
	for a: Dictionary in b.achievements:
		if a["id"] == "tutorial_done":
			return a["quest"]
	return ""


## ⑦ 순위표: 라이벌 성장(시험 안에서만 0.1, N = json rival_growth_weeks) → [순위표] 라이벌 줄 = Company.rival_sales:
##    창업 주 = json ÷ 1.1^N, 매주 자라서 N주 뒤 = json 매출에서 멈춤 (v9 C4), 그 뒤로는 json × (1 ± rival_wobble 사이) (v9b)
func _rivals(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch(b)
	var s = m.state
	var mb: Balance = m.balance
	mb.rival_growth = 0.1   # 시험 안에서만 (json 값은 계산 담당)
	var n: int = mb.rival_growth_weeks
	s.money += Company.agency_price(mb)   # 준비: 창업 (창업 주 = 지금 주)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(mb, s)
	await _frames(2)
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	var bad := []
	var tops := []   ## 주마다 가장 큰 라이벌 매출 (보고용)
	for wk in [0, n, n + 2]:
		m.now_local_override = now + wk * 7 * DAY   # 꺼둔 주가 아니라 켠 채로 주가 바뀜
		await _frames(3)
		var got := Company.rival_sales(mb, s)
		var ok: bool = got.size() == mb.chapters[1]["rivals"].size() and s.weekly_week - s.chapter_week == wk
		for k in got.size():   # 기대값은 식으로 따로 셈. 다 자란 뒤(v9b)는 json × (1 ± rival_wobble 사이) (흔들림·순위는 check_v9b ④)
			if wk < n:
				ok = ok and is_equal_approx(got[k], mb.chapters[1]["rivals"][k] / pow(1.1, n - wk))
			else:
				var w := absf(got[k] / mb.chapters[1]["rivals"][k] - 1.0)
				ok = ok and w >= mb.rival_wobble[0] - 1e-9 and w <= mb.rival_wobble[1] + 1e-9
		var rows := _rival_rows_bad(o, got, Company.rival_trucks(mb, s), Company.rival_names(mb, s))
		if not ok or not rows.is_empty():
			bad.append("%d주 뒤 %s %s" % [wk, got, rows])
		tops.append(Fmt.money(int(got[-1])))
	_report(n > 0 and bad.is_empty() and o.is_visible_in_tree(),
			"⑦ 성장 0.1·%d주: 순위표 라이벌 = 창업 주 json ÷ 1.1^%d → %d주 뒤 json 매출에서 멈춤 (v9b: 그 뒤 ±%s~%s 흔들림) → %d주 뒤도 (가장 큰 라이벌 %s) %s" % [
			n, n, n, Fmt.percent(mb.rival_wobble[0]), Fmt.percent(mb.rival_wobble[1]), n + 2, " → ".join(tops), bad])
	await _close(m)


## 순위표 줄에 라이벌마다 "이름 · 트럭 N대 · 시간당 금액원"이 있나 (없는 것 목록. v9c 트럭 수 = Company.rival_trucks)
func _rival_rows_bad(o: Node, sales, trucks: Array, names: Array) -> Array:   # U20 names = Company.rival_names
	var rows: Array = o.rank_rows.map(func(l): return l.text.split(" · 넘으면 +")[0].split(" · pass for +")[0])   # v11 U62 넘으면 보너스 꼬리는 check_rank
	var bad := []
	for k in sales.size():
		var want := "%s · 트럭 %d대 · 시간당 %s" % [tr(names[k]), trucks[k], Fmt.money(int(sales[k]))]
		if not rows.any(func(x): return String(x).ends_with(want)):
			bad.append(want)
	return bad


## ⑧ U2 화면 ko·en 큰 화면 5가지: [세팅] 사이드 스텝 고르는 화면 (가장 긴 때: 상하차 설명 + 3줄씩, v11 U63 탈것 고르기는 위쪽), [랩핑] 카드 5장이
##    캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침. en 글자에 한글·키 없음. U3·U5: 2호차 +0 (ECU·터보 잠김) 보통 (잠김 줄 보임) / 고르는 화면 (잠김 줄·지금 줄 숨김) 둘 다 겹침 판정
func _fits_u2(b: Balance) -> void:
	var bad := {}
	var bad_helper := { "ko": [], "en": [] }   ## U3: 2호차 +0 [세팅]
	var en_texts := []
	for locale in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		bad[locale] = []
		Save.delete_file(TEST_SAVE)
		var m := await _launch(b)
		var s = m.state
		var p = m.panel
		var town = m.town
		s.money += Company.agency_price(b)   # 준비: 엔진 +10에 창업 (부품 5개가 다 열림) + 보조 트럭 1대, 사이드 스텝 레이싱
		s.truck(0).star = 10
		s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
		Company.found(b, s)
		s.money += Company.helper_price(b, s)
		Company.buy_helper(b, s)
		var part: Dictionary = s.truck(0).part("side_step")
		part["grade"] = 3
		part["lines"] = ["unload_speed", "unload_speed", "fuel_cut"]
		var helper: Dictionary = s.truck(1).part("side_step")   # U3: 2호차 +0 (ECU 잠김 버튼이 길어 부품 버튼 두 줄 + 터보 잠김 줄)
		helper["grade"] = 3
		helper["lines"] = part["lines"].duplicate()
		s.money = 0
		await Walk.open_building(self, m, "tuning")
		await Walk.open_setting(self, m)
		await _frames(2)
		_click(p.setting.part_buttons["side_step"].get_global_rect().get_center())
		await _frames(2)
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			for what in ["세팅", "세팅 고르는 화면", "랩핑"]:
				part["pending"] = { "grade": 4, "lines": ["unload_speed", "speed", "fuel_cut"] } if what == "세팅 고르는 화면" else null   # 준비
				if what == "랩핑":
					await Walk.open_building(self, m, "wrap")
				else:
					await Walk.open_setting(self, m)
				await _frames(3)
				var shown: bool
				match what:
					"세팅": shown = p.setting.unload.is_visible_in_tree()   # 상하차 줄임 합계 줄 (U24)
					"세팅 고르는 화면": shown = p.setting._choose.is_visible_in_tree()
					_: shown = p.wrap.buttons.size() == Wrap.ids(b).size() and p.wrap.is_visible_in_tree()   # v11 C26: 6장
				var pr: Rect2 = p.get_global_rect()
				if not shown or m.canvas_scale < 3 or not m.canvas_rect.encloses(pr) or pr.intersects(m.back_button.get_global_rect()) \
						or pr.intersects(m.small_button.get_global_rect()) or pr.intersects(m.settings_button.get_global_rect()):
					bad[locale].append("%s %s %s" % [what, size, pr])
				if locale == "en":
					en_texts.append_array(_visible_texts(p))
			# U3: 2호차 +0 (U2 질문 1: 고르는 화면이 1280x720에서 [작게]·[설정]과 겹쳤음) → 고르는 화면이면 잠김 줄·지금 줄을 숨겨 창 안·안 겹침.
			# U5: 고르기 전(보통)도 창 안·안 겹침 (잠긴 부품 버튼은 이름만 → 부품 버튼 한 줄, 이유는 잠김 줄)
			for choosing in [false, true]:
				helper["pending"] = { "grade": 4, "lines": ["unload_speed", "speed", "fuel_cut"] } if choosing else null   # 준비
				await Walk.open_setting(self, m)
				await _frames(2)
				await Walk.pick_vehicle(self, m, 1)
				_click(p.setting.part_buttons["side_step"].get_global_rect().get_center())
				await _frames(3)
				var st = p.setting
				var state_ok: bool = st.truck == 1 and st.selected == "side_step" and st.part_buttons["ecu"].disabled and st.part_buttons["ecu"].text == st.part_name("ecu") \
						and st._lock_note.text.split("\n").size() == 2 \
						and st._choose.is_visible_in_tree() == choosing and st._lock_note.is_visible_in_tree() != choosing and st._lines.is_visible_in_tree() != choosing
				var hr: Rect2 = p.get_global_rect()
				var fits: bool = m.canvas_rect.encloses(hr) and not hr.intersects(m.back_button.get_global_rect()) \
						and not hr.intersects(m.small_button.get_global_rect()) and not hr.intersects(m.settings_button.get_global_rect())
				var where := "%s %s %s, [설정] %s" % ["고르는 화면" if choosing else "보통", size, hr, m.settings_button.get_global_rect()]
				if not state_ok or not fits:
					bad_helper[locale].append("%s 잠김 줄 %s 지금 줄 %s" % [where, st._lock_note.is_visible_in_tree(), st._lines.is_visible_in_tree()])
				if locale == "en":
					en_texts.append_array(_visible_texts(p))
			await Walk.pick_vehicle(self, m, 0)
		root.size = Vector2i(1600, 900)
		await _frames(2)
		await _close(m)
	TranslationServer.set_locale("ko")
	var untranslated := en_texts.filter(func(x): return _untranslated(String(x)))
	_report(untranslated.is_empty() and en_texts.has("Side step") and en_texts.has("Rookie"),
			"⑧ en [세팅] 사이드 스텝·[랩핑] 글자 %d개에 한글·키 없음 %s" % [en_texts.size(), untranslated])
	_report(bad["ko"].is_empty() and bad["en"].is_empty(),
			"⑧ ko·en 큰 화면 %d가지: [세팅] 사이드 스텝 (2호차, 상하차 설명 / 고르는 화면)·[랩핑] 카드 5장이 캔버스 안, [뒤로]·[작게]·[설정]과 안 겹침 %s %s" % [
			FIT_SIZES.size(), bad["ko"], bad["en"]])
	_report(bad_helper["ko"].is_empty() and bad_helper["en"].is_empty(),
			"⑧ (U3·U5) ko·en 큰 화면 %d가지: 대리점 뒤 2호차 +0 [세팅] 사이드 스텝 (돈 모자람) 고르기 전 = [ECU] 이름만 + 잠김 줄 2줄 (ECU·터보) 보임 / 고르는 화면 = 잠김 줄·지금 줄 숨김, 둘 다 캔버스 안·[뒤로]·[작게]·[설정]과 안 겹침 %s %s" % [
			FIT_SIZES.size(), bad_helper["ko"], bad_helper["en"]])


## 준비: 이번 주(main.now_local) 손님 = id, 전화를 아직 안 받음 → 진짜 프레임
func _pending(m: Node, id: String) -> void:
	var s = m.state
	var t: int = m.now_local()
	s.master_unlocked = true
	await _frames(2)   # 새 주면 Visitor.tick이 먼저 굴림 (그 뒤 덮어씀)
	s.visit_week = Master.week_index(t)
	s.visit_who = id
	s.visit_weekday = -1
	s.visit_status = ""
	await _frames(2)


## 알림 하나를 지금 띄운 것처럼 (자리 재기용. 차례·시간은 town.notify가 맡음)
func _show_notice(town: Node, text: String) -> void:
	town._notice.text = text
	town._notice.visible = true
	town._place_notice()


## 놓침 안내 멘트가 될 수 있는 글자들 (지금 언어)
func _missed_texts(reason: String, id: String) -> Array:
	var out := []
	for key: String in _main_script.get_script_constant_map()["MISSED_KEYS"][reason]:
		out.append(tr(key) % tr(NpcDialog.NAMES[id]))
	return out


## 거절 멘트가 될 수 있는 글자들 (지금 언어)
func _refuse_texts(id: String) -> Array:
	return VisitTab.REFUSE_KEYS.map(func(key): return tr(key) % tr(NpcDialog.NAMES[id]))


## 멘트 키 하나 (지금 언어): 번역됨, 이름 자리 %s가 하나, 이름이 들어감, en이면 한글 없음
func _line_problems(key: String) -> Array:
	var text := tr(key)
	var name := tr(NpcDialog.NAMES["dealer"])
	var locale := TranslationServer.get_locale()
	if text == key or text.count("%s") != 1 or not (text % name).contains(name) or (locale == "en" and _hangul.search(text) != null):
		return ["%s %s '%s'" % [locale, key, text]]
	return []


func _all_notices(town: Node) -> Array:
	return town.notices_shown + town._notice_queue


func _shown_days(dc: Node) -> Array:
	var out := []
	for d in 7:
		if dc.day_buttons[d].is_visible_in_tree():
			out.append(d)
	return out


## 아이콘이 작은 창 캔버스 오른쪽 위(오른쪽 1/4, 위 1/4)이고 캔버스 안인가
func _top_right(m: Node, icon: Control) -> bool:
	var r: Rect2 = icon.get_global_rect()
	var area: Rect2 = m.canvas_rect
	return icon.is_visible_in_tree() and area.encloses(r) \
			and r.position.x > area.position.x + area.size.x * 0.75 and r.end.y < area.position.y + area.size.y * 0.25


## 창(설정·요일·NPC)이 캔버스 안인가 (큰 화면은 정수배 캔버스 밖이 검은 여백)
func _in_window(m: Node, c: Control) -> bool:
	return m.canvas_rect.encloses(c.get_global_rect())


## 동네 알림에 text가 떴거나 차례를 기다리나
func _noticed(town: Node, text: String) -> bool:
	return town.notices_shown.has(text) or town._notice_queue.has(text)


## 준비: 벨 시계를 거의 다 돌려 두고 진짜 프레임으로 벨이 울릴 때까지 (그 뒤 게임 시간 멈춤)
func _ring(m: Node) -> void:
	m.state.rush_next = 0.2
	Engine.time_scale = 1.0
	await _until(func(): return Rush.is_ringing(m.state) and m.town.rush_button.visible and m.town.rush_button.bar, 5.0)
	Engine.time_scale = 0.0
	await _frames(2)


## 저장 파일의 상태 (없으면 null)
func _saved_state(b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	return r["state"] if r["status"] == Save.Status.OK else null


func _untranslated(x: String) -> bool:
	for prefix in ["NPC_", "VISIT_", "CALL_", "MASTER_", "GARAGE_", "NOTICE_", "DAY_"]:
		if x.begins_with(prefix):
			return true
	return _hangul.search(x) != null


## node 아래 보이는 Label·Button 글자 전부
func _visible_texts(node: Node) -> Array:
	var out := []
	for n in node.find_children("*", "", true, false):
		if (n is Label or n is Button) and n.is_visible_in_tree() and n.text != "":
			out.append(n.text)
	return out


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤, 할 일 다 끝냄·급송 벨 끔: 알림·난수가 덜 끼게).
## quests_done = false면 할 일을 처음부터 (튜토리얼 완료 업적·새내기 랩핑을 아직 안 받음). 화면 없는 실행은 창 크기를 대신 바꿈
func _launch(b: Balance, quests_done := true) -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	m.now_local_override = now
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	m.screen.small_scale_changed.connect(func(_k): if m.screen.mode == ScreenMode.Mode.SMALL: root.size = Feel.SMALL_CANVAS * m.screen.small_scale)
	if quests_done:
		m.state.quest_index = Quest.count(b)
	m.state.rush_enabled = false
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


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
