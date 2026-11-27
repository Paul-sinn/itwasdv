## v11 다듬기 2 U39 다음 강화 줄 + U40 강화 성공 표시 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 2"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 값은 계산 쪽 함수 그대로 비교 (Economy.enhance_cost + Enhance.insure_fee, Enhance.block_reason, Enhance.preview, Trip.hourly_net)
## ① 큰 운전 화면 배수 글자 바로 아래 "다음 강화 +0 → +1 · 9.5만원 중 N" + 막대 = 가진 돈 / (비용 + 보험료), 기름값 줄은 그 아래, 작은 창·마을·가게엔 없음
## ② 돈이 차면 "강화 가능!"·막대·글자 금색·깜빡 (움직임 줄이기면 색만), 스페어가 없어 막히면 "스페어 필요", 최고 단계면 줄 숨김 (기름값 줄이 그 자리로)
## ③ 줄 사람 클릭 → 정비소 [강화] 탭 (처음이면 사장 설명 묶음부터, 그다음엔 잡담 없이 메뉴 판) → [강화]까지 클릭 2번
## ④ 2호차 탭이면 2호차의 다음 강화 (글·비용), 줄 클릭 → 정비소 2호차
## ⑤ 강화 성공 → 운전 화면으로 돌아오면 트럭 위 "+0 → +1" + "시간당 +N원 (+N%)" (누르기 전 preview 값) + 치고 나감, 3초 뒤 사라짐.
##    가게에서 두 번 성공이면 "+0 → +2" (시간당은 더함), 실패(유지)는 "그대로 +N"만 (가속 없음), 퍼짐은 글자 없음, 움직임 줄이기면 글만
## ⑥ en 글에 한글·키 없음
## U41 고른 것 (1~7) + U42:
## ⑦ 기름값 줄은 다음 바퀴가 주유이거나 외상일 때만, 레벨 옆 점은 안내가 능력치 단계부터, [지도]는 갈 동네 2개 이상·할 일 지도 차례부터, 보관함은 첫 상자 뒤,
##    전화는 첫 전화·명함 뒤. 새로 열리면 처음 보일 때 한 번 톡 (unlock_pops), 켜자마자 열려 있던 것은 톡 없음
## ⑧ 안내 말풍선: 마을로 가기 단계는 첫 강화 돈이 될 때까지 없음 → 돈이 차면 "다음 강화" 줄을 가리킴 (GUIDE_NEXT), 세팅 단계여도 "강화 가능!"이면 강화가 먼저
## ⑨ U42 줄 클릭 → 정비소 판이 바로 (잡담 한 줄은 대화창에 그대로), [강화]까지 사람 클릭 2번, [뒤로] 한 번 → 운전 화면 (마을에서 걸어 들어오면 [뒤로] → 마을),
##    왼쪽 위 "+N"이 가장 크게 (배수 글자의 2배쯤), 돈이 그다음, 글 뒤 어두운 판이 왼쪽 위 글을 다 감쌈
## ⑩ U44 정비소 [강화] 판의 안내 말풍선은 [강화] 아래 (비용·시도·누른 횟수 줄을 안 가림), 큰 운전 화면 오른쪽 위 알림 = 어두운 판 (알파 0.75 이상)·글 14 이상,
##    알림이 떠 있을 때 보관함 아이콘이 새로 열려도 알림은 아이콘 왼쪽으로 비킴 (rec44 f_0025에서 가림)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_hook.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_hook.json"
const TEST_SETTINGS := "user://test_hook_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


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
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0   # 배송으로 돈이 바뀌지 않게 (강화 뜸·글자 시간은 진짜 초)

	await _line()
	_report("① 배수 글자 아래 '다음 강화 +0 → +1 · 비용 중 가진 돈' + 막대 = 돈 / (비용 + 보험료), 기름값 줄은 그 아래, 큰 운전 화면에만")
	await _states()
	_report("② 돈이 차면 '강화 가능!'·금색·깜빡 (움직임 줄이기면 색만), 스페어 없으면 '스페어 필요', 최고 단계면 숨김")
	await _click_line()
	_report("③ 줄 사람 클릭 → 정비소 [강화] (처음 사장 설명 → 다음부턴 바로 메뉴 판), [강화]까지 클릭 2번")
	await _unlock()
	_report("⑦ U41 기름값 줄·레벨 옆 점·[지도]·보관함·전화: 열릴 때만 보임 + 처음 보일 때 톡, 켜자마자 열린 것은 톡 없음")
	await _guide()
	_report("⑧ U41 안내: 마을로 가기는 강화 돈이 될 때까지 없음 → 다음 강화 줄을 가리킴, 세팅 단계여도 강화 가능이면 강화 먼저")
	await _u42()
	_report("⑨ U42 줄 → 판이 바로 (잡담 그대로)·[강화]까지 2번·[뒤로] 한 번 → 운전 화면 (마을로 들어오면 마을), '+N' 가장 크게·돈 그다음·어두운 판")
	await _u44()
	_report("⑩ U44 정비소 안내 말풍선은 [강화] 아래 (비용·시도 줄을 안 가림), 운전 화면 알림 = 어두운 판 0.75·글 14 이상")
	await _helper()
	_report("④ 2호차 탭이면 2호차의 다음 강화, 줄 클릭 → 정비소 2호차")
	await _hook()
	_report("⑤ 성공 → 운전 화면 트럭 위 '+2 → +3'·'시간당 +N원 (+N%)'·치고 나감·3초 뒤 사라짐, 두 번 성공 '+3 → +5', 실패 '그대로 +N', 퍼짐 없음, 움직임 줄이기면 글만")
	await _en()
	_report("⑥ en 글에 한글·키 없음")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 보는 트럭 i의 (비용 + 보험료) = 계산 쪽 값
func _cost(i: int) -> int:
	var s = m.state
	return Economy.enhance_cost(m.balance, s.truck(i).star, s) + Enhance.insure_fee(s, m.balance, i)


# ---------------- ① ----------------

func _line() -> void:
	var nl = m.town.next_line
	_check(not nl.is_visible_in_tree(), "작은 창에 다음 강화 줄이 보임")
	await _drive()
	m.state.money = 36000
	m.state.fuel_due = 13000
	await _frames(2)
	var cost := _cost(0)
	var want := "다음 강화 +0 → +1 · %s원 중 %s원" % [Fmt.money(cost), Fmt.money(36000)]
	var sp: Rect2 = m.town._speed_label.get_global_rect()
	var r: Rect2 = nl.get_global_rect()
	var fuel: Rect2 = m.town._fuel_label.get_global_rect()
	_check(nl.is_visible_in_tree() and nl.kind == "money" and nl.label.text == want and is_equal_approx(nl.bar.value, 36000.0 / cost) and nl.cost == cost,
			"줄 %s '%s' (기대 '%s') 막대 %.3f (기대 %.3f) 비용 %d (기대 %d)" % [nl.is_visible_in_tree(), nl.label.text, want, nl.bar.value, 36000.0 / cost, nl.cost, cost])
	_check(r.position.y >= sp.end.y and r.position.y - sp.end.y <= 8 and absf(r.position.x - sp.position.x) <= 1 and fuel.position.y >= r.end.y
			and m.canvas_rect.encloses(r) and nl.bar.get_global_rect().size.x >= Feel.NEXT_MIN_WIDTH,
			"자리: 배수 %s 줄 %s 막대 %s 기름값 %s" % [sp, r, nl.bar.get_global_rect(), fuel])
	await Walk.to_village(self, m)
	_check(not nl.is_visible_in_tree(), "마을에 다음 강화 줄이 보임")
	await _drive()


# ---------------- ② ----------------

func _states() -> void:
	var nl = m.town.next_line
	var s = m.state
	var t = s.truck(0)
	s.money = _cost(0)
	await _frames(2)
	var ready_ok: bool = nl.kind == "ready" and nl.label.text == "다음 강화 +0 → +1 · 강화 가능!" and is_equal_approx(nl.bar.value, 1.0) \
			and nl.label.get_theme_color("font_color") == Feel.COLOR_NEXT_READY and nl.pulsing()
	var c0: Color = nl._fill.bg_color
	await create_timer(Feel.NEXT_BLINK_SECONDS / 3.0, true, false, true).timeout
	await _frames(1)
	_check(ready_ok and c0 != nl._fill.bg_color, "돈 = 비용: '%s' 색 %s 깜빡 %s 막대 색 %s → %s" % [nl.label.text, nl.label.get_theme_color("font_color"), nl.pulsing(), c0, nl._fill.bg_color])
	Prefs.set_value("ui/reduce_motion", true)
	await _frames(2)
	_check(not nl.pulsing() and nl._fill.bg_color == Feel.COLOR_NEXT_READY, "움직임 줄이기인데 깜빡 %s 색 %s" % [nl.pulsing(), nl._fill.bg_color])
	Prefs.set_value("ui/reduce_motion", false)
	s.money = _cost(0) - 1
	await _frames(2)
	_check(nl.kind == "money" and nl._fill.bg_color == Feel.COLOR_NEXT_BAR, "1원 모자란데 %s %s" % [nl.kind, nl._fill.bg_color])
	# 스페어가 있어야 하는 단계 + 스페어 없음 → "스페어 필요" (돈은 넉넉)
	var spare_star := 0
	while not Enhance.needs_spare(m.balance, spare_star):
		spare_star += 1
	t.star = spare_star
	s.spares = 0
	s.premium_spares = 0
	s.money = 1000000000000
	await _frames(2)
	_check(Enhance.block_reason(s, m.balance, 0) == Enhance.Block.NO_SPARE and nl.kind == "spare"
			and nl.label.text == "다음 강화 +%d → +%d · 스페어 필요" % [spare_star, spare_star + 1], "스페어 없음: %s '%s'" % [nl.kind, nl.label.text])
	t.star = m.balance.max_star
	await _frames(2)
	var sp: Rect2 = m.town._speed_label.get_global_rect()
	_check(not nl.is_visible_in_tree() and absf(m.town._fuel_label.get_global_rect().position.y - sp.end.y) <= 1, "최고 단계: 줄 %s, 기름값 %s 배수 %s" % [
			nl.is_visible_in_tree(), m.town._fuel_label.get_global_rect(), sp])
	t.star = 0
	s.money = _cost(0) * 3
	await _frames(2)


# ---------------- ③ ----------------

func _click_line() -> void:
	var nl = m.town.next_line
	var p = m.panel
	await _click_held(nl.get_global_rect().get_center())
	await _frames(3)
	_check(m.view == m.View.SHOP and p.building == "car_center" and p.current_tab() == "enhance" and p.truck == 0,
			"줄 클릭 → 화면 %s 가게 %s 탭 %s 트럭 %d" % [m.view, p.building, p.current_tab(), p.truck])
	_check(p.intro and p.skip_button.is_visible_in_tree(), "처음인데 사장 설명 묶음이 아님 (intro %s)" % p.intro)
	await _click_held(p.skip_button.get_global_rect().get_center())
	await _frames(2)
	_check(not p.intro and p.current_tab() == "enhance" and p.engine._enhance_button.is_visible_in_tree(), "[건너뛰기] 뒤 [강화]가 안 보임")
	await _drive()
	# 두 번째: 줄 클릭 한 번 → 잡담 없이 [강화] 탭 (메뉴 판이 튀어나오는 중) → [강화] 클릭 = 2번
	p.show_tab("shop")
	await _click_held(nl.get_global_rect().get_center())
	await _frames(2)
	if p._open_tween != null and p._open_tween.is_valid():
		p._open_tween.custom_step(1.0)
	await _frames(1)
	var btn: Button = p.engine._enhance_button
	_check(m.view == m.View.SHOP and not p.intro and p._talk_key.begins_with("SHOP_TALK_") and p.current_tab() == "enhance" and btn.is_visible_in_tree() and not btn.disabled,
			"두 번째 줄 클릭 → 잡담 중 %s 대화 '%s' 탭 %s [강화] %s/%s" % [p.intro, p._talk_key, p.current_tab(), btn.is_visible_in_tree(), btn.disabled])
	var star0: int = m.state.truck(0).star
	m.suspense_scale = 0.05
	_seed_for(Enhance.Result.SUCCESS, star0)
	await _click_held(btn.get_global_rect().get_center())
	await _until_done()
	_check(m.state.truck(0).star == star0 + 1, "[강화] 클릭 (2번째 클릭)으로 강화가 안 됨: +%d → +%d" % [star0, m.state.truck(0).star])
	m.town.clear_hook()
	await _drive()
	m.state.truck(0).star = 0


# ---------------- ⑦ U41 ----------------

func _unlock() -> void:
	var s = m.state
	var b = m.balance
	var town = m.town
	await _drive()
	# 1 기름값 줄
	s.fuel_due = 5000
	s.fuel_debt = 0
	s.fuel_laps = 0
	await _frames(2)
	var hide_fuel: bool = Trip.laps_to_fuel(b, s) != 1 and not town._fuel_label.is_visible_in_tree()
	s.fuel_laps = b.fuel_every_laps - 1
	await _frames(2)
	var show_lap: bool = Trip.laps_to_fuel(b, s) == 1 and town._fuel_label.is_visible_in_tree() and town._fuel_label.text.contains("5,000")
	s.fuel_laps = 0
	s.fuel_debt = 2000
	await _frames(2)
	_check(hide_fuel and show_lap and town._fuel_label.is_visible_in_tree(), "기름값 줄: 주유 아닌 바퀴 숨김 %s, 주유 바퀴 %s, 외상 %s" % [hide_fuel, show_lap, town._fuel_label.is_visible_in_tree()])
	s.fuel_debt = 0
	s.fuel_due = 0
	# 처음 상태: 지도 (할 일이 지도 차례 아님, 개인 기사, 연 적 없음)·보관함·전화 닫힘, 안내는 세팅 단계 (점 없음)
	s.quest_index = 0
	s.map_opened = false
	s.company_stage = 0
	s.boxes = []
	s.boxes_opened = 0
	s.box_first = 0
	s.visit_cards = []
	s.visit_weekday = -1
	s.visit_status = ""
	s.long_jobs = 0
	s.master_unlocked = false   # 주간 예고 전화가 안 울리게 (② 최고 단계에서 명장이 열림)
	await _frames(2)   # 지난 프레임의 예고 전화 표시가 꺼진 뒤에 "본 적 없음"으로
	m.phone_seen = false
	s.parcels_total = 1
	s.truck(0).star = 1
	s.setting_rolls = 0
	s.ability_points = 3
	await _frames(3)
	var icons_off: bool = not m.map_button.is_visible_in_tree() and not town.box_button.is_visible_in_tree() and not town.rush_button.is_visible_in_tree() \
			and not town.point_dot.is_visible_in_tree() and m.guide_step() == "setting"
	_check(icons_off, "처음: 지도 %s 보관함 %s 전화 %s (벨 %s 예고 %s 명함 %s 본 적 %s) 점 %s 안내 '%s'" % [m.map_button.is_visible_in_tree(), town.box_button.is_visible_in_tree(),
			town.rush_button.is_visible_in_tree(), town._ringing, town._calling, town._book_alert, m.phone_seen, town.point_dot.is_visible_in_tree(), m.guide_step()])
	m.unlock_pops.clear()
	# 하나씩 열기 → 보이고 톡
	s.quest_index = 0
	while s.quest_index < b.quests.size() and b.quests[s.quest_index]["id"] != "map_open":
		s.quest_index += 1
	await _frames(3)
	_check(m.map_button.is_visible_in_tree() and m.unlock_pops.has("map") and m.map_button.scale.x > 1.0, "할 일 지도 차례: [지도] %s 톡 %s %s" % [m.map_button.is_visible_in_tree(), m.unlock_pops, m.map_button.scale])
	s.quest_index = 0
	s.company_stage = GameState.AGENCY
	await _frames(2)
	_check(m.map_button.is_visible_in_tree(), "대리점 (동네 2개)인데 [지도]가 안 보임")
	s.company_stage = 0
	s.boxes.append("brown")
	await _frames(3)
	_check(town.box_button.is_visible_in_tree() and m.unlock_pops.has("box"), "첫 상자: 보관함 %s 톡 %s" % [town.box_button.is_visible_in_tree(), m.unlock_pops])
	s.boxes = []
	s.boxes_opened = 1
	await _frames(2)
	_check(town.box_button.is_visible_in_tree(), "상자를 다 열었는데 보관함 아이콘이 사라짐")
	s.visit_cards = ["insurer"]
	await _frames(3)
	_check(town.rush_button.is_visible_in_tree() and m.unlock_pops.has("phone"), "첫 명함: 전화 %s 톡 %s" % [town.rush_button.is_visible_in_tree(), m.unlock_pops])
	s.setting_rolls = 1
	await _frames(3)
	_check(m.guide_step() == "ability" and town.point_dot.is_visible_in_tree() and m.unlock_pops.has("dot"), "안내 능력치 단계: 점 %s 톡 %s ('%s')" % [
			town.point_dot.is_visible_in_tree(), m.unlock_pops, m.guide_step()])
	# 켜자마자 열려 있던 것 = 톡 없음 (지난 프레임 기록이 없는 첫 프레임)
	var n: int = m.unlock_pops.size()
	m.unlocks = {}
	s.company_stage = GameState.AGENCY
	await _frames(3)
	_check(m.unlock_pops.size() == n, "첫 프레임에 열려 있던 것이 톡 %s" % [m.unlock_pops.slice(n)])
	s.company_stage = 0
	s.ability_points = 0
	# 움직임 줄이기면 그냥 보임 (톡 없음. 보관함은 상자가 늘 때 커지는 U27 연출이 따로 있어 [지도]로 봄)
	Prefs.set_value("ui/reduce_motion", true)
	await create_timer(Feel.STAR_POP_DURATION + 0.1, true, false, true).timeout
	n = m.unlock_pops.size()
	s.quest_index = 0
	while s.quest_index < m.balance.quests.size() and m.balance.quests[s.quest_index]["id"] != "map_open":
		s.quest_index += 1
	await _frames(3)
	_check(m.map_button.is_visible_in_tree() and m.unlock_pops.size() == n + 1 and m.map_button.scale == Vector2.ONE, "움직임 줄이기: [지도] %s 톡 %s 크기 %s" % [
			m.map_button.is_visible_in_tree(), m.unlock_pops.slice(n), m.map_button.scale])
	Prefs.set_value("ui/reduce_motion", false)
	s.quest_index = 0


# ---------------- ⑧ U41 안내 ----------------

func _guide() -> void:
	var s = m.state
	var t = s.truck(0)
	var g = m.guide
	# 6: 마을로 가기 단계 (강화 전, 마을 안 봄) → 돈이 모자라면 말풍선 없음, 차면 다음 강화 줄
	t.star = 0
	m.guide_village = false
	s.parcels_total = 1
	s.money = _cost(0) / 2
	await _frames(3)
	_check(m.guide_step() == "village" and not g.visible, "마을로 가기 단계 돈 모자람: '%s' 말풍선 %s %s" % [m.guide_step(), g.visible, g.target])
	s.money = _cost(0)
	await _frames(3)
	var nl: Rect2 = m.town.next_line.get_global_rect()
	_check(g.visible and g.step == "enhance" and g.target == nl and g.label.text == "강화할 돈이 모였어요! 눌러서 강화해 보세요", "돈이 참: 단계 '%s' 자리 %s (줄 %s) '%s'" % [g.step, g.target, nl, g.label.text])
	# 7: 세팅 단계 + 강화 가능 → 강화가 먼저, 모자라면 세팅 ([마을로 가기])
	t.star = 1
	s.setting_rolls = 0
	s.money = _cost(0)
	await _frames(3)
	_check(m.guide_step() == "setting" and g.step == "enhance" and g.target == m.town.next_line.get_global_rect(), "세팅 단계 + 강화 가능: '%s' %s" % [g.step, g.target])
	s.money = 0
	await _frames(3)
	_check(g.step == "setting" and g.target == m.to_village_button.get_global_rect(), "세팅 단계 돈 없음: '%s' %s" % [g.step, g.target])
	s.setting_rolls = 1
	s.money = _cost(0) * 3
	t.star = 0


# ---------------- ⑨ U42 ----------------

func _u42() -> void:
	var p = m.panel
	var town = m.town
	await _drive()
	# 왼쪽 위 글 크기·판
	var star_h: float = town._star_label.get_theme_font_size("font_size")
	var money_h: float = town._money_label.get_theme_font_size("font_size")
	var speed_h: float = town._speed_label.get_theme_font_size("font_size")
	var plate: Rect2 = town.hud_plate.get_global_rect()
	var inside: bool = [town._hud, town._hourly_label, town._speed_label, town.next_line].all(func(c): return not c.visible or plate.encloses(c.get_global_rect()))
	_check(star_h >= speed_h * 1.8 and money_h > speed_h and star_h > money_h and town.hud_plate.is_visible_in_tree() and inside,
			"글 크기 +N %s 돈 %s 배수 %s, 판 %s 감쌈 %s" % [star_h, money_h, speed_h, plate, inside])
	# 줄 → 판이 바로, 잡담 그대로 → [강화] → [뒤로] 한 번 → 운전 화면
	var clicks := 0
	await _click_held(town.next_line.get_global_rect().get_center())
	clicks += 1
	await _frames(2)
	_check(m.view == m.View.SHOP and p.visible and not p.intro and p._talk_key.begins_with("SHOP_TALK_") and p.current_tab() == "enhance",
			"줄 클릭: 판 %s 잡담 중 %s 대화 '%s' 탭 %s" % [p.visible, p.intro, p._talk_key, p.current_tab()])
	if p._open_tween != null and p._open_tween.is_valid():
		p._open_tween.custom_step(1.0)
	await _frames(1)
	var star0: int = m.state.truck(0).star
	m.suspense_scale = 0.05
	_seed_for(Enhance.Result.SUCCESS, star0)
	await _click_held(p.engine._enhance_button.get_global_rect().get_center())
	clicks += 1
	await _until_done()
	_check(clicks == 2 and m.state.truck(0).star == star0 + 1, "[강화]까지 클릭 %d번, +%d → +%d" % [clicks, star0, m.state.truck(0).star])
	await create_timer(Feel.DESTROY_SHAKE_DURATION, true, false, true).timeout
	await _click_held(m.back_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.view == m.View.DRIVE, "[뒤로] 한 번 → 화면 %s (운전 화면이어야 함)" % m.view)
	town.clear_hook()
	town._hook_left = 0.0
	# 마을에서 걸어 들어오면 [뒤로] → 마을 (지금처럼)
	await Walk.open_building(self, m, "car_center")
	await _click_held(m.back_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.view == m.View.VILLAGE, "마을에서 들어온 정비소 [뒤로] → 화면 %s (마을이어야 함)" % m.view)
	await _drive()
	m.state.truck(0).star = 0


# ---------------- ⑩ U44 ----------------

func _u44() -> void:
	var p = m.panel
	var g = m.guide
	var town = m.town
	var s = m.state
	# ㉠ 마을로 가기 단계 + 강화 가능 → 안내는 강화. 줄 → 정비소 [강화] 판: 말풍선은 [강화] 아래, 글을 안 가림
	s.truck(0).star = 0
	m.guide_village = false
	s.money = _cost(0) * 3
	await _drive()
	await _click_held(town.next_line.get_global_rect().get_center())
	await _frames(2)
	if p._open_tween != null and p._open_tween.is_valid():
		p._open_tween.custom_step(1.0)
	await _frames(2)
	var e = p.engine
	var btn: Rect2 = e._enhance_button.get_global_rect()
	var bubble: Rect2 = g.label.get_global_rect()
	var covered := []
	for c: Label in [e._income, e._chances, e._cost, e._insure, e._tries, e._wait, e._stats]:
		if c.is_visible_in_tree() and c.get_global_rect().intersects(bubble):
			covered.append(c.text)
	_check(m.view == m.View.SHOP and g.visible and g.step == "enhance" and g.target.is_equal_approx(btn) and bubble.position.y > btn.end.y and covered.is_empty()
			and m.canvas_rect.encloses(bubble), "정비소 [강화] 말풍선 %s 단계 '%s' 자리 %s ([강화] %s) 가린 글 %s" % [bubble, g.step, g.target, btn, covered])
	await _click_held(m.back_button.get_global_rect().get_center())
	await _frames(2)
	# ㉡ 큰 운전 화면 오른쪽 위 알림: 어두운 판, 글 14 이상 (캔버스 칸 × 글자 배수). 보관함 아이콘은 아직 안 열린 채로 띄움
	var boxes_was: int = s.boxes_opened
	var first_was: int = s.box_first
	s.boxes_opened = 0
	s.box_first = 0
	await _frames(2)
	var hidden_before: bool = not town.box_button.is_visible_in_tree()
	town._notice_queue.clear()   # 앞에서 밀린 알림 (강화 성공 등)을 비움: 다음 알림이 뜨며 자리를 다시 잡으면 가림을 못 봄
	town._notice_make.clear()
	if town._busy():
		(town._notice.get_meta(&"tween") as Tween).kill()
	town.notify("알림 확인용 한 줄", true)
	await _frames(2)
	var bg := town._notice.get_theme_stylebox("normal") as StyleBoxFlat
	var font: int = town._notice.get_theme_font_size("font_size")
	_check(m.view == m.View.DRIVE and town._notice.is_visible_in_tree() and bg != null and bg.bg_color.a >= 0.75 and bg.bg_color.get_luminance() < 0.2
			and font >= roundi(14 * town.text_scale) and m.canvas_rect.encloses(town._notice.get_global_rect()),
			"운전 화면 알림 %s: 판 %s 글 %d (14 × %s 이상)" % [town._notice.get_global_rect(), bg.bg_color if bg != null else null, font, town.text_scale])
	# 알림이 떠 있는 동안 보관함 아이콘이 새로 열림 → 알림이 그 왼쪽으로 비킴
	s.boxes_opened = 1
	await _frames(2)
	await create_timer(Feel.STAR_POP_DURATION + 0.1, true, false, true).timeout   # 톡이 끝난 뒤 자리를 잼
	var nr: Rect2 = town._notice.get_global_rect()
	var br: Rect2 = town.box_button.get_global_rect()
	_check(hidden_before and town.box_button.is_visible_in_tree() and town._notice.is_visible_in_tree() and not nr.intersects(br) and nr.end.x <= br.position.x,
			"알림 중 보관함 아이콘이 열림: 전엔 숨김 %s, 알림 %s 아이콘 %s" % [hidden_before, nr, br])
	s.boxes_opened = boxes_was
	s.box_first = first_was
	town._notice_queue.clear()
	m.guide_village = true


# ---------------- ④ ----------------

func _helper() -> void:
	var s = m.state
	s.money = 1000000000000
	s.company_stage = GameState.AGENCY   # 보조 트럭은 대리점부터 (창업은 준비로만)
	_check(Company.buy_helper(m.balance, s), "2호차를 못 들임")
	if s.trucks.size() < 2:
		return
	s.truck(1).star = 5
	s.money = 100000
	await _frames(3)
	await _click_held(m.town.truck_tabs[1].get_global_rect().get_center())
	await _frames(3)
	var nl = m.town.next_line
	var cost := _cost(1)
	var want := "다음 강화 +5 → +6 · %s원 중 %s원" % [Fmt.money(cost), Fmt.money(100000)]
	_check(m.town.view_truck == 1 and nl.label.text == want and nl.cost == cost and is_equal_approx(nl.bar.value, minf(1.0, 100000.0 / cost)),
			"2호차 탭: 보는 트럭 %d '%s' (기대 '%s')" % [m.town.view_truck, nl.label.text, want])
	await _click_held(nl.get_global_rect().get_center())
	await _frames(3)
	_check(m.view == m.View.SHOP and m.panel.truck == 1 and m.panel.current_tab() == "enhance", "2호차 줄 클릭 → 가게 트럭 %d 탭 %s" % [m.panel.truck, m.panel.current_tab()])
	await _drive()
	await _click_held(m.town.truck_tabs[0].get_global_rect().get_center())
	await _frames(3)


# ---------------- ⑤ ----------------

func _hook() -> void:
	var s = m.state
	var t = s.truck(0)
	var town = m.town
	t.star = 2
	s.money = 1000000000000
	await _frames(2)
	# 성공 한 번
	var gain: float = Enhance.preview(s, m.balance, 0)["income_gain"]
	var won := roundi(Trip.hourly_net(m.balance, s, 0) * gain)
	await _enhance(Enhance.Result.SUCCESS)
	_check(not town._hook_top.is_visible_in_tree(), "가게에서 트럭 위 글자가 보임")
	Engine.time_scale = 1.0   # 글자 시간은 진짜 초 (time_scale 0이면 town이 delta 0을 받음)
	await _drive()
	var top: Label = town._hook_top
	var sub: Label = town._hook_sub
	var want_sub := "시간당 +%s원 (+%.1f%%)" % [Fmt.money(won), gain * 100.0]
	var tr_: Rect2 = town._truck_rect()
	var truck_top: Vector2 = town.to_view(tr_.position)
	var truck_mid: float = town.to_view(tr_.get_center()).x
	_check(top.is_visible_in_tree() and top.text == "+2 → +3" and sub.is_visible_in_tree() and sub.text == want_sub and top.get_theme_color("font_color") == Feel.COLOR_STAR,
			"성공 뒤 글자 %s '%s' / %s '%s' (기대 '%s')" % [top.is_visible_in_tree(), top.text, sub.is_visible_in_tree(), sub.text, want_sub])
	_check(sub.get_global_rect().end.y <= truck_top.y and top.get_global_rect().end.y <= sub.get_global_rect().position.y + 1
			and absf(top.get_global_rect().get_center().x - truck_mid) <= 2 and m.canvas_rect.encloses(top.get_global_rect()),
			"자리: 위 %s 아래 %s 트럭 위 %s 가운데 %.0f" % [top.get_global_rect(), sub.get_global_rect(), truck_top, truck_mid])
	_check(town.side == null or town.side.kick_left > 0.0, "치고 나감이 없음 (kick %s)" % [town.side.kick_left if town.side else -1])
	await _frames(3)
	_check(town.side == null or town.side.fx_shown.any(func(f): return f[0] == "kick" and f[1] > 0.0), "치고 나가는 그림이 없음 %s" % [town.side.fx_shown if town.side else []])
	await create_timer(Feel.HOOK_SECONDS - 0.5, true, false, true).timeout
	_check(top.is_visible_in_tree(), "3초 전에 사라짐")
	await create_timer(0.8, true, false, true).timeout
	await _frames(1)
	_check(not top.is_visible_in_tree() and not sub.is_visible_in_tree(), "3초 뒤에도 남음")
	Engine.time_scale = 0.0
	# 가게에서 두 번 성공 → "+3 → +5", 시간당은 더함
	var g1: float = Enhance.preview(s, m.balance, 0)["income_gain"]
	var h1 := Trip.hourly_net(m.balance, s, 0)
	await _enhance(Enhance.Result.SUCCESS)
	var g2: float = Enhance.preview(s, m.balance, 0)["income_gain"]
	var h2 := Trip.hourly_net(m.balance, s, 0)
	await _enhance(Enhance.Result.SUCCESS, false)
	await _drive()
	var want2 := "+3 → +5 / 시간당 +%s원 (+%.1f%%)" % [Fmt.money(roundi(h1 * g1) + roundi(h2 * g2)), ((1.0 + g1) * (1.0 + g2) - 1.0) * 100.0]
	_check(town.hooks_shown.back() == want2, "두 번 성공 '%s' (기대 '%s')" % [town.hooks_shown.back(), want2])
	town._hook_left = 0.0
	# 실패(유지) → "그대로 +5"만, 가속 없음
	town.side.kick_left = 0.0 if town.side else 0.0
	await _enhance(Enhance.Result.FAIL)
	await _drive()
	_check(town.hooks_shown.back() == "그대로 +5" and top.is_visible_in_tree() and not sub.is_visible_in_tree() and top.get_theme_color("font_color") == Feel.COLOR_HOOK_KEEP
			and (town.side == null or town.side.kick_left == 0.0), "실패 '%s' 아래 줄 %s 가속 %s" % [town.hooks_shown.back(), sub.is_visible_in_tree(), town.side.kick_left if town.side else 0.0])
	town._hook_left = 0.0
	# 퍼짐 → 글자 없음
	var n: int = town.hooks_shown.size()
	var spare_star := 0
	while not Enhance.needs_spare(m.balance, spare_star):
		spare_star += 1
	t.star = spare_star
	s.spares = 5
	await _enhance(Enhance.Result.DESTROY)
	await _drive()
	_check(town.hooks_shown.size() == n and not top.is_visible_in_tree(), "퍼졌는데 글자 %s" % [town.hooks_shown.slice(n)])
	# 움직임 줄이기 → 글만
	t.star = 2
	Prefs.set_value("ui/reduce_motion", true)
	await _enhance(Enhance.Result.SUCCESS)
	await _drive()
	_check(town.hooks_shown.back().begins_with("+2 → +3") and top.is_visible_in_tree() and (town.side == null or town.side.kick_left == 0.0),
			"움직임 줄이기: '%s' 가속 %s" % [town.hooks_shown.back(), town.side.kick_left if town.side else 0.0])
	Prefs.set_value("ui/reduce_motion", false)
	town._hook_left = 0.0
	town._apply_visibility()


## 정비소 [강화]를 want 결과 씨앗으로 진짜 클릭 (가게로 가는 건 다음 강화 줄 클릭. again = 이미 가게)
func _enhance(want: int, go := true) -> void:
	var p = m.panel
	if go:
		await _click_held(m.town.next_line.get_global_rect().get_center())
		await _frames(2)
		if p._open_tween != null and p._open_tween.is_valid():
			p._open_tween.custom_step(1.0)
		await _frames(1)
	m.suspense_scale = 0.05
	_seed_for(want, m.state.truck(0).star)
	await _click_held(p.engine._enhance_button.get_global_rect().get_center())
	await _until_done()
	await create_timer(Feel.DESTROY_SHAKE_DURATION, true, false, true).timeout   # 흔들림이 끝나야 버튼 자리가 맞음


# ---------------- ⑥ ----------------

func _en() -> void:
	TranslationServer.set_locale("en")
	var nl = m.town.next_line
	var texts := []
	for k in ["money", "ready", "spare"]:
		nl.show_next(k, 3, Economy.enhance_cost(m.balance, 3, m.state), 120000)
		texts.append(nl.label.text)
	m.town.pend_hook(0, 3, 4, 42000, 0.043)
	m.town._show_hook()
	texts.append(m.town._hook_top.text)
	texts.append(m.town._hook_sub.text)
	m.town.pend_hook(0, 4, 4, 0, 0.0)
	m.town._show_hook()
	texts.append(m.town._hook_top.text)
	m.town._hook_left = 0.0
	print("    en: %s" % [texts])
	_check(texts.all(func(x): return x != "" and not _hangul.search(x) and not x.begins_with("DRIVE_")), "en %s" % [texts])
	TranslationServer.set_locale("ko")


# ---------------- 도우미 ----------------

func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(2)


func _seed_for(want: int, star: int) -> void:
	var probe := RandomNumberGenerator.new()
	for k in 100000:
		probe.seed = k
		if Enhance.roll(m.balance, star, probe) == want:
			m.rng.seed = k
			return


func _until_done() -> void:
	var waited := 0
	while m.enhancing and waited < 600:
		await process_frame
		waited += 1


## 사람 클릭: 옮김 → 누름 → 몇 프레임 뒤 뗌
func _click_held(pos: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	root.push_input(mm)
	await _frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)
		if pressed:
			await _frames(6)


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
	_now = []
