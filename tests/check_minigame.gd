## v11 U17 미니게임 3개 완료 기준 (docs/PROTOTYPE_V11.md "미니게임 3개 > U17"). 진짜 게임 화면(main.tscn)에 진짜 클릭·끌기를 넣는다.
## ① 물류센터 [짐 싣기] 칸: 할 수 있으면 "지금 할 수 있어요" + [짐 싣기 시작] 켜짐
## ② 짐 싣기: 판 = Minigame.load_puzzle (짐칸 w×h, 조각들), 45초 막대, [그만]. 조각을 진짜 끌어 놓아 다 채우면 끝,
##    결과 글자 = Minigame.apply_load 값 ("다음 N바퀴 적재량 +M%"), 끝나면 쿨타임 (칸에 "약 N분 뒤 가능" = load_wait, 버튼 꺼짐)
## ③ 운전 화면 왼쪽 위에 적재량 보너스 남은 바퀴
## ④ 짐 싣기 [그만] (한 조각만) / 시간 끝 → 결과 = 그 놓은 대로의 load_score로 apply_load
## ⑤ 급송 전화를 받으면 [지름길 찾기] (안 눌러도 급송 건수 그대로). 집을 순서대로 눌러 잇기, "지금 길이 N · 가장 짧은 길이 M" = route_len·route_best,
##    [되돌리기], 다 이으면 결과 "급송 보상 ×N" = apply_route 값, 그 뒤 버튼 사라짐
## ⑥ 중고 부품상 날 대화에 [복권 긁기] → 카드 3장 뒷면 → 한 장 고르면 그 상 + 나머지 2장 공개 (글자 = scratch_cards 상), 상을 받음 (돈·스페어), 그 방문엔 다시 안 나옴
## ⑦ 세 화면 모두 안 하고(중간에) 닫으면 상태 그대로 (load_ready·route_ready·scratch_ready 그대로, 돈·스페어 그대로)
## ⑧ Esc: 미니게임 창이 열려 있으면 그 창부터 닫음 (화면은 그대로)
## ⑨ 2배·3배·5배 큰 화면에서 세 창이 캔버스 안
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_minigame.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Minigame = preload("res://scripts/core/minigame.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const MinigameDialog = preload("res://scripts/ui/minigame_dialog.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_minigame.json"
const TEST_SETTINGS := "user://test_minigame_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }
const NOW := 1795003200   ## 현지 2026-11-18 수요일 12:00 (check_v9와 같음)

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
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	m = await _launch()
	m.now_local_override = NOW

	await _load_tab()
	_report("① 물류센터 [짐 싣기] 칸: 할 수 있으면 '지금 할 수 있어요' + [짐 싣기 시작] 켜짐")
	await _load_full()
	_report("② 짐 싣기: 판 = load_puzzle, 45초 막대·[그만], 진짜 끌어 놓아 다 채움 → 결과 = apply_load 값, 끝나면 쿨타임 (남은 시간 = load_wait, 버튼 꺼짐)")
	await _buff_hud()
	_report("③ 운전 화면 왼쪽 위에 적재량 보너스 남은 바퀴")
	await _load_partial()
	_report("④ 짐 싣기 [그만]·시간 끝 → 결과 = 놓은 대로의 load_score로 apply_load")
	await _route()
	_report("⑤ 급송을 받으면 [지름길 찾기] (안 눌러도 급송 그대로), 집 잇기·길이·[되돌리기], 결과 = apply_route 값, 그 뒤 버튼 없음")
	await _scratch()
	_report("⑥ 부품상 대화 [복권 긁기] → 카드 3장 → 고른 상 + 나머지 공개 = scratch_cards, 상을 받음, 그 방문엔 다시 안 나옴")
	await _close_keeps()
	_report("⑦ 세 화면 모두 중간에 닫으면 상태 그대로 (할 수 있음·돈·스페어 그대로)")
	await _esc()
	_report("⑧ Esc: 미니게임 창부터 닫음 (화면 그대로)")
	await _fits()
	_report("⑨ 2배·3배·5배: 세 창이 캔버스 안")

	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	await _frames(3)
	return main


## 처음부터 (쿨타임·급송·방문을 지움). 디버그 치트와 같은 길
func _fresh() -> void:
	m.minigame.visible = false
	m._cheat_reset()
	await _frames(2)


## 지금 상태를 저장 묶음으로 복사 (apply_*가 무엇을 돌려줄지 미리 보려고)
func _copy() -> GameState:
	return Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(m.state, NOW))), m.balance)["state"]


func _open_load_tab() -> void:
	await Walk.open_tab(self, m, "depot", "load")
	await _frames(2)


func _start_load() -> void:
	await _open_load_tab()
	_click(m.panel.driver.load_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ① ② ----------------

func _load_tab() -> void:
	await _open_load_tab()
	var d = m.panel.driver
	_check(m.panel.tab_buttons.has("load") and m.panel.tab_buttons["load"].text == "짐 싣기" and m.panel.tab_buttons["load"].is_visible_in_tree(),
			"[짐 싣기] 탭이 없음")
	_check(Minigame.load_ready(m.state, m.balance), "새 게임인데 load_ready가 거짓")
	_check(d.load_button.is_visible_in_tree() and not d.load_button.disabled, "[짐 싣기 시작] 꺼짐")
	_check(d._load_wait.text == "지금 할 수 있어요", "남은 시간 줄 '%s'" % d._load_wait.text)


func _load_full() -> void:
	await _start_load()
	var g = m.minigame
	var p: Dictionary = g.puzzle
	_check(g.visible and g.mode == "load", "퍼즐 창이 안 뜸")
	_check(int(p.get("w", 0)) > 0 and not p.get("pieces", []).is_empty(), "판이 비었음 %s" % p)
	_check(g._bar.visible and is_equal_approx(g._bar.max_value, Feel.MINIGAME_LOAD_SECONDS) and g.stop_button.visible, "45초 막대·[그만]이 없음")
	var sol := _solve(p)
	_check(sol.size() == p.get("pieces", []).size(), "판을 다 채우는 답이 없음 %s" % p)
	var expect := Minigame.apply_load(_copy(), m.balance, 1.0)
	for i: int in sol:
		if g.done:
			break
		await _drag(g.piece_grab_point(i), g.cell_point(sol[i] + p["pieces"][i][0]))
	_check(g.placed == sol, "끌어 놓은 자리 %s (답 %s)" % [g.placed, sol])
	_check(is_equal_approx(Minigame.load_score(p, g.placed), 1.0), "다 채웠는데 점수 %s" % Minigame.load_score(p, g.placed))
	var want: String = "다음 %d바퀴 적재량 +%s" % [expect["laps"], Fmt.percent(expect["bonus"])]
	_check(g.done and g._result.text == want, "결과 '%s' (기대 '%s')" % [g._result.text, want])
	print("    짐칸 %d×%d · 조각 %d개 · 결과 '%s'" % [p["w"], p["h"], p["pieces"].size(), g._result.text])
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)
	var d = m.panel.driver
	_check(not g.visible, "[닫기]로 안 닫힘")
	_check(not Minigame.load_ready(m.state, m.balance) and d.load_button.disabled, "끝났는데 쿨타임이 아님")
	var wait_want := Fmt.wait_text(Minigame.load_wait(m.state, m.balance))
	_check(d._load_wait.text == wait_want and Minigame.load_wait(m.state, m.balance) > 0.0, "남은 시간 '%s' (기대 '%s')" % [d._load_wait.text, wait_want])
	print("    쿨타임: '%s'" % d._load_wait.text)


## 판을 딱 채우는 자리 (돌리기 없음): 빈 칸 중 맨 위·왼쪽을 덮는 조각을 차례로 넣어 보기
func _solve(p: Dictionary) -> Dictionary:
	var out := {}
	if p.get("pieces", []).is_empty():
		return out
	_fill(p, {}, out)
	return out


func _fill(p: Dictionary, taken: Dictionary, out: Dictionary) -> bool:
	var empty := Vector2i(-1, -1)
	for y in int(p["h"]):
		for x in int(p["w"]):
			if empty.x < 0 and not taken.has(Vector2i(x, y)):
				empty = Vector2i(x, y)
	if empty.x < 0:
		return out.size() == p["pieces"].size()
	for i in p["pieces"].size():
		if out.has(i):
			continue
		var cells: Array = p["pieces"][i]
		var first: Vector2i = cells[0]
		for c: Vector2i in cells:
			if c.y < first.y or (c.y == first.y and c.x < first.x):
				first = c
		var at := empty - first
		var ok := true
		for c: Vector2i in cells:
			var q := at + c
			ok = ok and q.x >= 0 and q.y >= 0 and q.x < int(p["w"]) and q.y < int(p["h"]) and not taken.has(q)
		if not ok:
			continue
		for c: Vector2i in cells:
			taken[at + c] = true
		out[i] = at
		if _fill(p, taken, out):
			return true
		for c: Vector2i in cells:
			taken.erase(at + c)
		out.erase(i)
	return false


# ---------------- ③ ----------------

func _buff_hud() -> void:
	await _to_drive()
	await _frames(2)
	var town = m.town
	_check(town._buff_label.is_visible_in_tree(), "운전 화면에 보너스 줄이 없음")
	var want: String = "적재량 +%s · %d바퀴 남음" % [Fmt.percent(m.state.load_bonus), m.state.load_laps]
	_check(town._buff_label.text == want and m.state.load_laps > 0, "보너스 줄 '%s' (기대 '%s')" % [town._buff_label.text, want])
	var hud: Rect2 = town._hud.get_global_rect()
	_check(town._buff_label.global_position.y >= hud.position.y and town._buff_label.global_position.x <= m.canvas_rect.position.x + m.canvas_rect.size.x * 0.25,
			"보너스 줄이 왼쪽 위가 아님 %s" % town._buff_label.global_position)
	print("    운전 화면: '%s'" % town._buff_label.text)


# ---------------- ④ ----------------

func _load_partial() -> void:
	# [그만]: 한 조각만 놓고
	await _fresh()
	await _start_load()
	var g = m.minigame
	var p: Dictionary = g.puzzle
	var sol := _solve(p)
	var first: int = sol.keys()[0] if not sol.is_empty() else 0
	if not sol.is_empty():
		await _drag(g.piece_grab_point(first), g.cell_point(sol[first] + p["pieces"][first][0]))
	var score := Minigame.load_score(p, g.placed)
	var expect := Minigame.apply_load(_copy(), m.balance, score)
	_click(g.stop_button.get_global_rect().get_center())
	await _frames(2)
	_check(g.done and g._result.text == _load_text(expect), "[그만] 결과 '%s' (점수 %s → %s)" % [g._result.text, score, expect])
	_check(g.placed.size() == 1, "한 조각만 놓았는데 %s" % g.placed)
	_check(not Minigame.load_ready(m.state, m.balance), "[그만] 뒤 쿨타임이 아님")
	print("    [그만] 한 조각: 점수 %s → '%s'" % [Fmt.num(score), g._result.text])
	# 시간 끝: 아무것도 안 놓고 45초
	await _fresh()
	await _start_load()
	expect = Minigame.apply_load(_copy(), m.balance, 0.0)
	Engine.time_scale = 30.0
	await _until(func(): return g.done, 10.0)
	Engine.time_scale = 1.0
	_check(g.done and g._result.text == _load_text(expect), "시간 끝 결과 '%s' (기대 %s)" % [g._result.text, expect])
	_check(g.time_left <= 0.0 and g._bar.value == 0.0, "시간이 안 끝났는데 끝남 (남은 %s)" % g.time_left)
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)


func _load_text(r: Dictionary) -> String:
	return "다음 %d바퀴 적재량 +%s" % [r["laps"], Fmt.percent(r["bonus"])] if r.get("bonus", 0.0) > 0.0 else "이번엔 보너스가 없어요"


# ---------------- ⑤ ----------------

func _ring() -> void:
	m.state.rush_enabled = true
	m.state.rush_left = 0
	m.state.rush_ring = m.balance.rush_ring_seconds
	await _frames(2)


func _route() -> void:
	await _fresh()
	await _to_drive()
	await _ring()
	_check(not m.route_button.visible, "급송 받기 전에 [지름길 찾기]가 보임")
	_click(m.town.rush_button.get_global_rect().get_center())   # 급송 [받기]
	await _frames(2)
	var parcels := Rush.parcels_left(m.state)
	_check(parcels == m.balance.rush_parcels and Minigame.route_ready(m.state), "급송을 받았는데 %d건·route_ready %s" % [parcels, Minigame.route_ready(m.state)])
	_check(m.route_button.is_visible_in_tree(), "급송을 받았는데 [지름길 찾기]가 없음")
	_check(m.canvas_rect.encloses(m.route_button.get_global_rect()) and not m.route_button.get_global_rect().intersects(m.to_village_button.get_global_rect()),
			"[지름길 찾기]가 캔버스 밖이거나 [마을로 가기]와 겹침")
	await _frames(10)
	_check(Rush.parcels_left(m.state) <= parcels and Rush.parcels_left(m.state) > 0, "안 눌러도 급송이 그대로가 아님")
	_click(m.route_button.get_global_rect().get_center())
	await _frames(2)
	var g = m.minigame
	var p: Dictionary = g.puzzle
	var points: Array = p.get("points", [])
	_check(g.visible and g.mode == "route" and not points.is_empty(), "지름길 창이 안 뜸 %s" % p)
	_check(g._info.text == _len_text(p, []), "길이 줄 '%s' (기대 '%s')" % [g._info.text, _len_text(p, [])])
	var best := _best_order(p)
	# 엉뚱한 집 둘 → [되돌리기] 두 번 → 가장 짧은 순서대로
	if points.size() >= 2:
		_click(g.route_point(best[1]))
		_click(g.route_point(best[0]))
		await _frames(1)
		_check(g.order == [best[1], best[0]] and g._info.text == _len_text(p, g.order), "두 집 뒤 '%s' 순서 %s" % [g._info.text, g.order])
		_click(g.undo_button.get_global_rect().get_center())
		await _frames(1)
		_check(g.order == [best[1]] and g._info.text == _len_text(p, g.order), "[되돌리기] 뒤 '%s' 순서 %s" % [g._info.text, g.order])
		_click(g.undo_button.get_global_rect().get_center())
		await _frames(1)
	var expect := Minigame.apply_route(_copy(), m.balance, p, best)
	for i: int in best:
		_click(g.route_point(i))
		await _frames(1)
	_check(g.order == best and Minigame.route_len(p, best) == Minigame.route_best(p), "가장 짧은 순서 %s (누른 것 %s)" % [best, g.order])
	var want := "급송 보상 ×%s" % Fmt.num(expect)
	_check(g.done and g._result.text == want and expect > 1.0, "결과 '%s' (기대 '%s')" % [g._result.text, want])
	print("    집 %d곳 · 가장 짧은 길이 %d · '%s' · '%s'" % [points.size(), Minigame.route_best(p), g._info.text, g._result.text])
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not Minigame.route_ready(m.state) and not m.route_button.visible, "다 한 뒤에도 [지름길 찾기]가 남음")


func _len_text(p: Dictionary, order: Array) -> String:
	return "지금 길이 %d · 가장 짧은 길이 %d" % [Minigame.route_len(p, order), Minigame.route_best(p)]


## route_len이 가장 짧은 순서 (집 수가 적어 전부 따져 봄)
func _best_order(p: Dictionary) -> Array:
	var best := []
	var best_len := -1
	for perm in _perms(range(p.get("points", []).size())):
		var l := Minigame.route_len(p, perm)
		if best_len < 0 or l < best_len:
			best_len = l
			best = perm
	return best


func _perms(a: Array) -> Array:
	if a.size() <= 1:
		return [a]
	var out := []
	for i in a.size():
		var rest := a.duplicate()
		rest.remove_at(i)
		for r: Array in _perms(rest):
			out.append([a[i]] + r)
	return out


# ---------------- ⑥ ----------------

## 오늘 중고 부품상이 와 있게 (이번 주 부품상, 오늘 요일을 고름 → 다음 tick에서 방문)
func _dealer_today() -> void:
	var s: GameState = m.state
	s.master_unlocked = true
	await _frames(2)
	s.visit_week = Master.week_index(NOW)
	s.visit_who = "dealer"
	s.visit_weekday = -1
	s.visit_status = ""
	Visitor.pick_day(s, Visitor.pick_days(s, NOW)[0], NOW)
	await _frames(3)


func _scratch() -> void:
	await _fresh()
	await _to_drive()
	await _dealer_today()
	_check(Visitor.today(m.state) == "dealer" and Minigame.scratch_ready(m.state, m.balance), "부품상 날인데 scratch_ready 거짓 (오늘 %s)" % Visitor.today(m.state))
	_click(m.town.letter_button.get_global_rect().get_center())
	await _frames(2)
	var nd = m.npc_dialog
	_check(nd.visible and nd.scratch_button.is_visible_in_tree() and nd.scratch_button.text == "복권 긁기", "부품상 대화에 [복권 긁기]가 없음")
	_click(nd.scratch_button.get_global_rect().get_center())
	await _frames(2)
	var g = m.minigame
	_check(g.visible and g.mode == "scratch" and not nd.visible, "복권 창이 안 뜨거나 대화 창이 남음")
	_check(g.cards.size() == 3, "카드 %d장" % g.cards.size())
	for c: Button in g.card_buttons:
		_check(c.is_visible_in_tree() and c.text == "?" and not c.disabled, "고르기 전 카드 '%s'" % c.text)
	Engine.time_scale = 0.0   # 돈이 배송으로 안 오르게 (상만 셈)
	var money: int = m.state.money
	var spares: int = m.state.spares
	var pick := 1
	var cards: Array = g.cards.duplicate(true)
	_click(g.card_buttons[pick].get_global_rect().get_center())
	await _frames(2)
	for i in 3:
		_check(g.card_buttons[i].text == MinigameDialog.prize_text(cards[i]) and g.card_buttons[i].disabled, "카드 %d '%s' (상 %s)" % [i, g.card_buttons[i].text, cards[i]])
	var prize: Dictionary = cards[pick]
	_check(g._result.text == "%s 받았어요!" % MinigameDialog.prize_text(prize), "결과 '%s'" % g._result.text)
	var got_money: int = m.state.money - money
	var got_spares: int = m.state.spares - spares
	match prize.get("kind", ""):
		"money": _check(got_money == int(prize["amount"]) and got_spares == 0, "돈 +%d (상 %s)" % [got_money, prize])
		"spare": _check(got_spares == int(prize["amount"]) and got_money == 0, "스페어 +%d (상 %s)" % [got_spares, prize])
		_: _check(false, "모르는 상 %s" % prize)
	Engine.time_scale = 1.0
	print("    카드 %s · 고른 것 '%s'" % [g.card_buttons.map(func(c): return c.text), g._result.text])
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)
	_click(m.town.letter_button.get_global_rect().get_center())
	await _frames(2)
	_check(not Minigame.scratch_ready(m.state, m.balance) and nd.visible and not nd.scratch_button.visible, "긁은 뒤에도 [복권 긁기]가 남음")
	_click(nd.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ⑦ ⑧ ----------------

func _close_keeps() -> void:
	await _fresh()
	Engine.time_scale = 0.0
	var money: int = m.state.money
	# 짐 싣기: 한 조각 놓고 [닫기]
	await _start_load()
	var g = m.minigame
	var sol := _solve(g.puzzle)
	if not sol.is_empty():
		var i: int = sol.keys()[0]
		await _drag(g.piece_grab_point(i), g.cell_point(sol[i] + g.puzzle["pieces"][i][0]))
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not g.visible and Minigame.load_ready(m.state, m.balance) and not m.panel.driver.load_button.disabled, "짐 싣기를 중간에 닫았는데 쿨타임")
	# 지름길: 집 하나 누르고 [닫기]
	await _to_drive()
	await _ring()
	_click(m.town.rush_button.get_global_rect().get_center())
	await _frames(2)
	_click(m.route_button.get_global_rect().get_center())
	await _frames(2)
	if not g.puzzle.get("points", []).is_empty():
		_click(g.route_point(0))
		await _frames(1)
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not g.visible and Minigame.route_ready(m.state) and m.route_button.is_visible_in_tree(), "지름길을 중간에 닫았는데 다시 못 함")
	# 복권: 카드를 안 고르고 [닫기]
	await _dealer_today()
	var spares: int = m.state.spares
	money = m.state.money
	_click(m.town.letter_button.get_global_rect().get_center())
	await _frames(2)
	_click(m.npc_dialog.scratch_button.get_global_rect().get_center())
	await _frames(2)
	_click(g.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not g.visible and Minigame.scratch_ready(m.state, m.balance) and m.state.money == money and m.state.spares == spares,
			"복권을 안 고르고 닫았는데 상태가 바뀜 (돈 %d→%d, 스페어 %d→%d)" % [money, m.state.money, spares, m.state.spares])
	Engine.time_scale = 1.0


func _esc() -> void:
	await _open_load_tab()
	_click(m.panel.driver.load_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.minigame.visible, "짐 싣기 창이 안 뜸")
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(not m.minigame.visible and m.view == m.View.SHOP, "Esc 뒤 창 %s·화면 %s" % [m.minigame.visible, m.view])
	_check(Minigame.load_ready(m.state, m.balance), "Esc로 닫았는데 쿨타임")


# ---------------- ⑨ ----------------

func _fits() -> void:
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		await _open_load_tab()
		_click(m.panel.driver.load_button.get_global_rect().get_center())
		await _frames(3)
		_fit_one("%d배 짐 싣기" % k)
		m.minigame.visible = false
		m.minigame.open_route(Minigame.route_puzzle(m.balance, 7))
		m._fit(m.minigame)
		await _frames(3)
		_fit_one("%d배 지름길" % k)
		m.minigame.open_scratch([{ "kind": "money", "amount": 123456789 }, { "kind": "spare", "amount": 1 }, { "kind": "money", "amount": 1000 }])
		m.minigame.reveal(0, { "kind": "money", "amount": 123456789 })
		m._fit(m.minigame)
		await _frames(3)
		_fit_one("%d배 복권" % k)
		m.minigame.visible = false
	root.size = BIG_SIZE
	await _frames(3)


func _fit_one(what: String) -> void:
	var r: Rect2 = m.minigame.get_global_rect()
	_check(m.minigame.visible and m.canvas_rect.encloses(r), "%s 창 %s가 캔버스 %s 밖" % [what, r, m.canvas_rect])


# ---------------- 도우미 ----------------

func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


## 큰 운전 화면까지 (가게 → 마을 → 운전, 작은 창이면 누르기)
func _to_drive() -> void:
	for i in 3:
		if m.is_full() and m.view == m.View.DRIVE:
			return
		if m.is_full() and m.view == m.View.VILLAGE:
			_click(m.back_button.get_global_rect().get_center())
			await _frames(2)
		else:
			await Walk.to_drive(self, m)


## 진짜 끌기: 누름 → 움직임 → 뗌
func _drag(from: Vector2, to: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = from
	down.global_position = from
	root.push_input(down)
	await _frames(1)
	for t in [0.5, 1.0]:
		var mv := InputEventMouseMotion.new()
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		mv.position = from.lerp(to, t)
		mv.global_position = mv.position
		root.push_input(mv)
		await _frames(1)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = to
	up.global_position = to
	root.push_input(up)
	await _frames(1)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _until(cond: Callable, max_seconds: float) -> void:
	var t := 0.0
	while not cond.call() and t < max_seconds:
		await process_frame
		t += get_root().get_process_delta_time() / maxf(Engine.time_scale, 0.001)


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
