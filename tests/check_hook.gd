## v11 다듬기 2 U39 다음 강화 줄 + U40 강화 성공 표시 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 2"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 값은 계산 쪽 함수 그대로 비교 (Economy.enhance_cost + Enhance.insure_fee, Enhance.block_reason, Enhance.preview, Trip.hourly_net)
## ① 큰 운전 화면 배수 글자 바로 아래 "다음 강화 +0 → +1 · 9.5만원 중 N" + 막대 = 가진 돈 / (비용 + 보험료), 기름값 줄은 그 아래, 작은 창·마을·가게엔 없음
## ② 돈이 차면 "강화 가능!"·막대·글자 금색·깜빡 (움직임 줄이기면 색만), 스페어가 없어 막히면 "스페어 필요", 최고 단계면 줄 숨김 (기름값 줄이 그 자리로)
## ③ 줄 사람 클릭 → 정비소 [강화] 탭 (처음이면 사장 설명 묶음부터, 그다음엔 잡담 없이 메뉴 판) → [강화]까지 클릭 2번
## ④ 2호차 탭이면 2호차의 다음 강화 (글·비용), 줄 클릭 → 정비소 2호차
## ⑤ 강화 성공 → 운전 화면으로 돌아오면 트럭 위 "+0 → +1" + "시간당 +N원 (+N%)" (누르기 전 preview 값) + 치고 나감, 3초 뒤 사라짐.
##    가게에서 두 번 성공이면 "+0 → +2" (시간당은 더함), 실패(유지)는 "그대로 +N"만 (가속 없음), 퍼짐은 글자 없음, 움직임 줄이기면 글만
## ⑥ en 글에 한글·키 없음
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
	_check(m.view == m.View.SHOP and not p.intro and p.current_tab() == "enhance" and btn.is_visible_in_tree() and not btn.disabled,
			"두 번째 줄 클릭 → 잡담 %s 탭 %s [강화] %s/%s" % [p.intro, p.current_tab(), btn.is_visible_in_tree(), btn.disabled])
	var star0: int = m.state.truck(0).star
	m.suspense_scale = 0.05
	_seed_for(Enhance.Result.SUCCESS, star0)
	await _click_held(btn.get_global_rect().get_center())
	await _until_done()
	_check(m.state.truck(0).star == star0 + 1, "[강화] 클릭 (2번째 클릭)으로 강화가 안 됨: +%d → +%d" % [star0, m.state.truck(0).star])
	m.town.clear_hook()
	await _drive()
	m.state.truck(0).star = 0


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
		nl.show_next(k, 3, 214000, 120000)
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
