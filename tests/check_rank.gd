## v11 U61 시골 순위 화면 + U62 순위 보상 화면 완료 기준 (docs/PROTOTYPE_V11.md 다듬기 11·12, _reports/core_v11_c34·c34b·c35 "화면"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 시골 순위 사무실·왼쪽 위 판·[창업] 잠김 글·시골 1위 축하는 check_chapter ①. 여기는 그 밖:
## ① C34b 시골 장거리 의뢰 (+10부터): 새 게임 시골 내 트럭 +10 → 벨 (전화 아이콘 막대) → [받기] → 운전 화면 의뢰 줄 (캔버스 안)·사무실 의뢰 줄 (시골에도 사무실)·
##    다음 바퀴 Trip.route_id "long" + 옆 화면 그 지역. 의뢰 중 물류센터 [창업] (시골 1위·돈 준비) → "의뢰가 실패합니다" 묻는 창 → [취소] 그대로 (개인 기사·의뢰 진행) →
##    다시 [창업] → [계속] → LongJob.fail("leave") (실패 알림) → 대리점 (2장), 의뢰 없음
## ② U62 순위 오름 연출 (rank_up 알림 → town.show_rank_up): 운전 화면 가운데 "N위 달성!" + 아래 "보너스 +$…" (Fmt.money, 캔버스 안), 돈 0이면 아래 줄 없음,
##    작은 창에서도, 가게면 오른쪽 위 알림 한 줄. 진짜 json (C36 0.57: rank_reward_hours 0.5·rank_reward_top_hours 2 = 사용자 결정 값) 진짜 계산 길:
##    rank_best = 지금 순위로 두고 힘을 채우면 한 번에 1위 → 한 번 뜬 "1위 달성!" + 보너스 = 오른 칸 rank_reward 합 = 늘어난 돈.
##    U87 덧 2: 같은 오름의 "○○ 추월! 1위"는 그 글을 안 덮고 끝난 뒤 뜸, 거꾸로 (추월 글 위에 순위 오름)면 순위 오름 글 뒤에 추월 글 다시
## ③ U62 사무실 [순위] 라이벌 줄 " · 넘으면 +$…" = Company.rank_reward (위 순위만, 내 줄·아래 줄 없음), 오른 뒤엔 없음, json 숫자 0이면 없음
## ④ U63 보고 7: 왼쪽 위 판 큰 "+N" = 보는 탈것 단계 (탈것 고르기로 바꾸면 따라감)
## ⑤ U63 보고 6: 닫힌 탈것 버튼 오른쪽 위 작은 금색 점 = 지금 탈것 말고 강화할 수 있는 탈것이 있음 (목록을 펼치면 숨김, 없으면 숨김)
## ⑥ en: 창업 잠김·시골 순위 제목·내 줄·순위 오름·넘으면 보너스 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_rank.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Company = preload("res://scripts/core/company.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_rank.json"
const TEST_SETTINGS := "user://test_rank_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const REWARD_HOURS := 0.5       ## 순위 보상 사용자 결정 (2026-11-28) = json 0.57 (계산 C36)
const REWARD_TOP_HOURS := 2.0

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
	m = await _launch()
	await _rural_long()
	_report("① 시골 +10 장거리 의뢰: 벨·[받기]·의뢰 줄·사무실 줄·장거리 바퀴, 의뢰 중 [창업] → 묻는 창 [취소] 그대로 / [계속] → 의뢰 실패 → 대리점")
	await _rank_up_show()
	_report("② 순위 오름: 운전 화면 'N위 달성!' + '보너스 +$…' (돈 0이면 없음), 작은 창에서도, 가게면 알림. 진짜 json (0.5·2시간) 진짜 길: 한 번에 1위 → 보너스 합 = 늘어난 돈")
	await _rank_rows()
	_report("③ 사무실 [순위] 라이벌 줄 '넘으면 +$…' = rank_reward (위 순위만), 오른 뒤엔 없음, json 0이면 없음")
	await _hud_star()
	_report("④ 왼쪽 위 판 큰 '+N' = 보는 탈것 단계")
	await _dot()
	_report("⑤ 닫힌 탈것 버튼 금색 점 = 다른 탈것을 강화할 수 있음 (펼치면·없으면 숨김)")
	await _en()
	_report("⑥ en 창업 잠김·시골 순위·내 줄·순위 오름·넘으면 보너스 글에 한글·키 없음")

	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	main.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	return main


# ---------------- ① ----------------

func _rural_long() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	s.truck(0).star = int(b.routes["long"].get("unlock_star", 10))   # 준비: 시골 +10
	await _drive()
	_check(Company.chapter(s) == 1 and LongJob.unlocked(b, s), "시골 +%d인데 장거리가 안 열림 (장 %d)" % [s.truck(0).star, Company.chapter(s)])
	_check(Walk.ring_long(m), "벨이 안 울림")
	await _frames(3)
	_check(town.rush_button.is_visible_in_tree() and town.rush_button.bar, "시골 벨: 전화 아이콘 %s 막대 %s" % [town.rush_button.is_visible_in_tree(), town.rush_button.bar])
	LongJob.decline(s)   # 다시 울려 진짜 클릭으로 받음
	await _frames(2)
	_check(await Walk.take_long(self, m), "시골에서 [받기] 뒤 의뢰가 시작 안 됨")
	await _frames(3)
	var lr: Rect2 = town._long_label.get_global_rect()
	var place := Fmt.job_name(LongJob.job_id(s))
	_check(town._long_label.is_visible_in_tree() and town._long_label.text.begins_with("%s 의뢰 " % place) and m.canvas_rect.encloses(lr),
			"시골 의뢰 줄 '%s' %s %s" % [town._long_label.text, town._long_label.is_visible_in_tree(), lr])
	await Walk.open_tab(self, m, "office", "trucks")
	var o = m.panel.office
	_check(o.long_line.is_visible_in_tree() and o.long_line.text.begins_with("장거리 의뢰: %s 진행 중 · " % place), "시골 사무실 의뢰 줄 '%s'" % o.long_line.text)
	await _drive()
	s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0)   # 준비: 이번 바퀴를 끝냄 → 다음 바퀴 장거리
	Trip.advance(s, b, 0, 0.001, m.rng)
	await _frames(3)
	var key: String = Feel.SIDE_LONG_JOBS.get(LongJob.job_id(s), "long")
	_check(Trip.route_id(s, 0, b) == "long" and (town.side == null or town.side.route_now == key), "시골 장거리 바퀴: 노선 '%s' 옆 화면 '%s' (기대 '%s')" % [
			Trip.route_id(s, 0, b), town.side.route_now if town.side else "-", key])
	# 의뢰 중 [창업]
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: 시골 1위 (창업 조건)
	s.money = Company.agency_price(b) + 1000
	var a = m.ask
	await _press_found()
	var warn := "의뢰가 실패해 쌓인 돈 %s 전부를 못 받아요. 계속할까요?" % Fmt.money(LongJob.bonus_so_far(s))   # v11 U94 쌓인 돈
	var asked: bool = a.visible and a.reason == "found" and a._title.text == "장거리 의뢰 중" and a._text.text == warn \
			and m.canvas_rect.encloses(a.get_global_rect())
	_click(a.no_button.get_global_rect().get_center())
	await _frames(3)
	_check(asked and not a.visible and Company.chapter(s) == 1 and LongJob.active(s), "[창업] → 묻는 창 %s, [취소] 뒤 창 %s 장 %d 의뢰 %s" % [asked, a.visible, Company.chapter(s), LongJob.active(s)])
	var lost: int = LongJob.bonus_so_far(s)
	var log0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	await _press_found()
	_click(a.yes_button.get_global_rect().get_center())
	await _frames(4)
	var got: Array = (Array(m.town.notices_shown) + m.town._notice_queue).slice(log0)
	var want := "장거리 의뢰 실패: 쌓인 돈 %s 전부를 못 받았어요" % Fmt.money(lost)   # v11 U94
	_check(not a.visible and Company.chapter(s) == 2 and not LongJob.active(s) and got.has(want), "[계속] 뒤 창 %s 장 %d 의뢰 %s 알림 %s (기대 '%s')" % [
			a.visible, Company.chapter(s), LongJob.active(s), got, want])
	await _drive()


## 물류센터 [창업] 두 번 (한 번 더 누르면 창업)
func _press_found() -> void:
	await Walk.open_tab(self, m, "depot", "upgrade")
	var d = m.panel.driver
	await _frames(2)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(2)
	_click(d.found_button.get_global_rect().get_center())
	await _frames(3)


# ---------------- ② ----------------

func _rank_up_show() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	await _drive()
	# 알림을 넣어 보여 주는 모양: 돈 있음 / 0 / 작은 창 / 가게
	var shapes := []
	for c: Array in [[4, 12345, "drive"], [3, 0, "drive"], [2, 6789, "small"], [5, 4321, "shop"]]:
		if c[2] == "small":
			await Walk.to_small(self, m)
		elif c[2] == "shop":
			await Walk.open_tab(self, m, "car_center", "enhance")
		else:
			await _drive()
		await _real(Feel.TIER_SECONDS + 0.1)   # 앞 글이 사라진 뒤 (안 합쳐지게)
		var log0: int = town.notices_shown.size() + town._notice_queue.size()
		s.add_event({ "type": "rank_up", "chapter": Company.chapter(s), "rank": c[0], "money": c[1] })
		await _frames(3)
		var head := "%d위 달성!" % c[0]
		var sub := "보너스 +%s" % Fmt.money(c[1]) if c[1] > 0 else ""
		var notes: Array = (Array(town.notices_shown) + town._notice_queue).slice(log0)
		var shown: bool = town.tier_label.is_visible_in_tree() and town.tier_label.text == head and town.tier_sub.is_visible_in_tree() == (sub != "") \
				and (sub == "" or town.tier_sub.text == sub) and m.canvas_rect.encloses(town.tier_label.get_global_rect()) \
				and (sub == "" or (m.canvas_rect.encloses(town.tier_sub.get_global_rect()) and town.tier_sub.get_global_rect().position.y >= town.tier_label.get_global_rect().end.y - 0.5))
		if c[2] == "shop":
			_check(not town.tier_label.is_visible_in_tree() and notes.has(head + " " + sub), "가게: 큰 글 %s 알림 %s (기대 '%s %s')" % [town.tier_label.is_visible_in_tree(), notes, head, sub])
		else:
			_check(shown, "%s: 큰 글 '%s' %s 아래 줄 '%s' %s (기대 '%s' / '%s') %s %s" % [c[2], town.tier_label.text, town.tier_label.is_visible_in_tree(), town.tier_sub.text,
					town.tier_sub.is_visible_in_tree(), head, sub, town.tier_label.get_global_rect(), town.tier_sub.get_global_rect()])
		shapes.append([c[2], town.ranks_shown[-1] if not town.ranks_shown.is_empty() else ""])
	print("    모양: %s" % [shapes])
	# 진짜 json 계산 길 (2장 주택가, 힘을 처음으로 → 지금 순위를 rank_best로 → 힘을 채우면 한 번에 1위)
	_check(is_equal_approx(b.rank_reward_hours, REWARD_HOURS) and is_equal_approx(b.rank_reward_top_hours, REWARD_TOP_HOURS),
			"json 순위 보상 %s시간·1위 %s시간 (사용자 결정 %s·%s)" % [b.rank_reward_hours, b.rank_reward_top_hours, REWARD_HOURS, REWARD_TOP_HOURS])
	await _drive()
	_weak()
	await _frames(3)
	var r0 := Company.rank(b, s)
	s.rank_best = r0
	var want := 0
	for r in range(1, r0):
		want += Company.rank_reward(b, s, r)
	await _real(Feel.TIER_SECONDS + 0.1)
	var shown0: int = town.ranks_shown.size()
	var pass0: int = town.passes_shown.size()
	var money0: int = s.money
	_max()
	for i in 10:
		await _frames(2)
		if town.ranks_shown.size() > shown0:
			break
	await _frames(2)
	var line := "1위 달성!\n보너스 +%s" % Fmt.money(want)
	print("    진짜 길: %d위 → %d위, 보너스 합 %s, 띄운 것 %s, 돈 %s → %s" % [r0, Company.rank(b, s), Fmt.money(want), town.ranks_shown.slice(shown0), Fmt.money(money0), Fmt.money(s.money)])
	_check(r0 > 1 and want > 0 and Company.rank(b, s) == 1 and s.rank_best == 1 and town.ranks_shown.size() > shown0 and town.ranks_shown[-1] == line
			and town.tier_label.text == "1위 달성!" and town.tier_sub.text == "보너스 +%s" % Fmt.money(want) and s.money - money0 >= want,
			"진짜 길: %d위 → %d위 (rank_best %d), 마지막 '%s' (기대 '%s'), 큰 글 '%s'·'%s', 돈 +%d (보너스 %d)" % [r0, Company.rank(b, s), s.rank_best,
			town.ranks_shown[-1] if not town.ranks_shown.is_empty() else "", line, town.tier_label.text, town.tier_sub.text, s.money - money0, want])
	if m.ending.visible:   # 주택가 1위 작은 축하
		_click(m.ending.close_button.get_global_rect().get_center())
		await _frames(2)
	await Walk.to_drive(self, m)
	# U87 덧 2: 같은 오름의 "○○ 추월! 1위" (main은 알림 → 순위 순서)는 위 글을 안 덮고, 그 글이 끝난 뒤 뜸
	var names := Company.rival_names(b, s)
	var pass_want := tr("DRIVE_OVERTAKE") % [tr(names[names.size() - 1]), 1]
	_check(town.passes_shown.size() == pass0 and town._pass_pend == pass_want, "추월 글이 순위 오름 글 뒤로: 그때까지 띄운 것 %s, 기다리는 것 '%s' (기대 '%s')" % [
			town.passes_shown.slice(pass0), town._pass_pend, pass_want])
	await _real(Feel.TIER_SECONDS + 0.2)
	_check(town.passes_shown.slice(pass0) == [pass_want] and town.tier_label.is_visible_in_tree() and town.tier_label.text == pass_want and town.tier_sub.text == "",
			"순위 오름 글이 끝난 뒤 추월 글: 띄운 것 %s 큰 글 '%s' %s 아래 줄 '%s'" % [town.passes_shown.slice(pass0), town.tier_label.text, town.tier_label.is_visible_in_tree(), town.tier_sub.text])
	# 거꾸로 (추월 글이 떠 있는데 순위 오름 알림): 순위 오름 글이 덮고, 추월 글은 그 뒤에 다시
	await _real(Feel.TIER_SECONDS + 0.1)
	pass0 = town.passes_shown.size()
	town._on_overtook("x", 2)
	town.show_rank_up(2, 0)
	await _frames(1)
	var back_want := tr("DRIVE_OVERTAKE") % ["x", 2]
	_check(town.tier_label.text == tr("RANK_UP") % 2 and town._pass_pend == back_want, "거꾸로: 큰 글 '%s' 기다리는 것 '%s'" % [town.tier_label.text, town._pass_pend])
	await _real(Feel.TIER_SECONDS + 0.2)
	_check(town.passes_shown.slice(pass0) == [back_want, back_want] and town.tier_label.text == back_want,
			"거꾸로: 순위 오름 글 뒤 추월 글 다시 %s 큰 글 '%s'" % [town.passes_shown.slice(pass0), town.tier_label.text])


# ---------------- ③ ----------------

func _rank_rows() -> void:
	var b = m.balance
	var s = m.state
	var o = m.panel.office
	_weak()
	await _frames(3)
	var r0 := Company.rank(b, s)
	s.rank_best = r0   # 이 장에서 처음 순위 (1위는 ②에서 했지만 보상 칸을 보려고 다시 아래로)
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	var bad := []
	var rewards := []
	for row in o.rank_rows.size():
		var l: Label = o.rank_rows[row]
		if not l.is_visible_in_tree():
			continue
		var rw := Company.rank_reward(b, s, row + 1)
		var has: bool = l.text.contains(" · 넘으면 +")
		rewards.append([row + 1, rw])
		if (row + 1 < r0) != (rw > 0) or has != (rw > 0) or (rw > 0 and not l.text.ends_with(" · 넘으면 +%s" % Fmt.money(rw))):
			bad.append("%d위 '%s' (보상 %s)" % [row + 1, l.text, Fmt.money(rw)])
	print("    %d위일 때 넘으면 보상: %s" % [r0, rewards])
	_check(r0 > 2 and bad.is_empty(), "넘으면 줄 (지금 %d위) %s" % [r0, bad])
	s.rank_best = 2   # 오른 뒤: 2위까지 받음 → 1위 줄만
	await _frames(2)
	var with_text: Array = o.rank_rows.filter(func(l): return l.is_visible_in_tree() and l.text.contains("넘으면")).map(func(l): return l.text)
	_check(with_text.size() == 1 and with_text[0].begins_with("1. "), "2위까지 오른 뒤 넘으면 줄 %s" % [with_text])
	b.rank_reward_hours = 0.0   # json 숫자 전 (0)
	b.rank_reward_top_hours = 0.0
	s.rank_best = r0
	await _frames(2)
	_check(not o.rank_rows.any(func(l): return l.is_visible_in_tree() and l.text.contains("넘으면")), "json 0인데 넘으면 줄이 보임")
	b.rank_reward_hours = REWARD_HOURS
	b.rank_reward_top_hours = REWARD_TOP_HOURS
	await _drive()


# ---------------- ④ ----------------

func _hud_star() -> void:
	var b = m.balance
	var s = m.state
	s.money = 1000000000000
	if s.trucks.size() < 2:
		_check(Company.buy_helper(b, s), "준비: 2호차를 못 들임")
	s.truck(0).star = 12
	s.truck(1).star = 5
	await _drive()
	m._pick_vehicle(0)
	await _frames(3)
	var mine: String = m.town._star_label.text
	await Walk.pick_vehicle(self, m, 1)
	await _frames(2)
	var helper: String = m.town._star_label.text
	await Walk.pick_vehicle(self, m, 0)
	await _frames(2)
	_check(mine == "+12" and helper == "+5" and m.town._star_label.text == "+12", "큰 +N: 내 트럭 '%s' → 2호차 '%s' → 내 트럭 '%s'" % [mine, helper, m.town._star_label.text])


# ---------------- ⑤ ----------------

func _dot() -> void:
	var b = m.balance
	var s = m.state
	var p = m.picker
	await _drive()
	m._pick_vehicle(0)
	s.truck(0).star = 12
	s.truck(1).star = 0
	s.money = Economy.enhance_cost(b, 0, s) + Enhance.insure_fee(s, b, 1) + 10   # 2호차 (+0)만 강화 가능
	await _frames(3)
	var ready := [Enhance.block_reason(s, b, 0) == Enhance.Block.NONE, Enhance.block_reason(s, b, 1) == Enhance.Block.NONE]
	var on: bool = p.dot.is_visible_in_tree()
	var dr: Rect2 = p.dot.get_global_rect()
	var inside: bool = p.button.get_global_rect().encloses(dr) and dr.size.x >= 2.0
	Walk.click(self, p.button.get_global_rect().get_center())
	await _frames(2)
	var open_hidden: bool = p.list.visible and not p.dot.is_visible_in_tree()
	Walk.click(self, p.rows[1].get_global_rect().get_center())   # 2호차 (강화 가능)를 봄 → 다른 탈것(+12)은 못 함
	await _frames(3)
	var self_hidden: bool = m.town.view_truck == 1 and not p.dot.is_visible_in_tree()
	_check(ready == [false, true] and on and inside and open_hidden and self_hidden,
			"강화 가능 %s: 점 %s %s (버튼 %s 안 %s), 펼치면 숨김 %s, 2호차를 보면 숨김 %s" % [ready, on, dr, p.button.get_global_rect(), inside, open_hidden, self_hidden])
	m._pick_vehicle(0)
	await _frames(2)


# ---------------- ⑥ ----------------

func _en() -> void:
	var b = m.balance
	TranslationServer.set_locale("en")
	var texts := []
	var s := GameState.new_game()   # 시골 글 (지금 게임은 2장)
	s.truck(0).star = 0
	texts.append(tr("AGENCY_NEED_RANK1") % Company.rank(b, s))
	texts.append(tr("RANK_HEAD_RURAL"))
	texts.append(tr("RANK_ME_SOLO"))
	texts.append(tr("RANK_TOP_RURAL"))
	texts.append(tr("NOTICE_CHAPTER_FIRST_1"))
	texts.append(tr("ENDING_TITLE_1"))
	texts.append(tr("ENDING_SUB_1"))
	texts.append(tr("TOWN_QUEST_RANK1") % [tr("QUEST_FOUND_AGENCY"), 7])
	texts.append(tr("MAP_NEED_RANK1") % [tr("CHAPTER_SUBURB"), tr("CHAPTER_RURAL"), 7])
	await _drive()
	await _real(Feel.TIER_SECONDS + 0.1)   # 앞 연출이 사라진 뒤 (안 합쳐지게)
	m.town.show_rank_up(3, 12345)
	await _frames(2)
	texts.append_array([m.town.tier_label.text, m.town.tier_sub.text])
	m.state.rank_best = Company.rank(b, m.state)   # 위 줄에 "넘으면" 글이 나오게
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	texts.append_array(m.panel.office.rank_rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text))
	print("    en: %s" % [texts])
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	_check(texts.all(func(x): return x != "" and not _hangul.search(x) and not key.search(x)) and texts.has("Reached #3!") and texts.has("Bonus +%s" % Fmt.money(12345))
			and texts.any(func(x): return x.contains("pass for +")), "en %s" % [texts])
	TranslationServer.set_locale("ko")
	await _drive()


# ---------------- 도우미 ----------------

## 준비: 힘을 새 게임처럼 (단계 0·부품 순정·능력치 0)
func _weak() -> void:
	var b = m.balance
	var s = m.state
	for id in ["unload", "kind", "nego"]:
		s.abilities[id] = 0
	for i in s.trucks.size():
		s.truck(i).star = 0
		for part: String in Setting.part_ids(b):
			s.truck(i).part(part)["grade"] = 0
			s.truck(i).part(part)["lines"] = []


## 준비: 모든 트럭 최대 (check_chapter _win과 같음) → 다음 배송에 계산 쪽이 순위·보상 판정
func _max() -> void:
	var b = m.balance
	var s = m.state
	for id in ["unload", "kind", "nego"]:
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
	Trip.advance(s, b, 0, 0.001, m.rng)   # 배송 판정 한 번 (게임 시간은 멈춰 있음)


## 큰 운전 화면으로 (가게 → 마을 → 운전)
func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(1)


func _real(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout


func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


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
