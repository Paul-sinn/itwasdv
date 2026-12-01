## v11 U90 도시 인도 러닝하는 사람 완료 기준 (docs/PROTOTYPE_V11.md "U90", 그림 A15 art/style/side/runner_*.png). 진짜 게임 화면(main.tscn), 옆 화면 (side_view).
## ① 도시 노선 (downtown)에서만: 시골·주택가·장거리면 안 나오고 있던 사람도 지움
## ② 빠르기: 자기 빠르기 = 시골 경운기와 같은 상수 (SIDE_PASSERS[SIDE_RUNNER_PACE] × SIDE_PASS_PX = passer_own("cultivator")), 인도가 흐른 만큼 같이 밀림,
##    우리 트럭이 서 있어도 (짐 싣는 중) 그 빠르기로 앞으로 감 (들러리)
## ③ 한 번에 한두 명, 넷 중 무작위 (같은 사람 둘 없음), 화면 빠르기 방향의 들어오는 끝 밖에서, 다 지나간 뒤 다음까지 SIDE_PASS_EVERY 사이
## ④ 그림: 발 = SIDE_RUNNER_FOOT_Y (인도 물건 밑동보다 앞 줄), 띠 칸을 넘김 (움직임 줄이기면 0번 칸 그대로), 앞 층 다음에 그림, 터널 입구 기둥 뒤로 가려지고 터널 안 그림이면 안 그림
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_runners.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_runners.json"
const TEST_SETTINGS := "user://test_runners_settings.cfg"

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
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(960, 540))
	m.state.rush_enabled = false
	m.state.rank_best = 1
	await _frames(3)
	await Walk.to_drive(self, m)
	await _routes()
	_report("① 도시 노선에서만 (시골·주택가·장거리면 안 나오고, 있던 사람도 지움)")
	await _speed()
	_report("② 자기 빠르기 = 경운기 상수 %.1f칸/초, 인도와 같이 밀림, 우리가 서 있어도 앞으로 감" % (Feel.SIDE_PASSERS[Feel.SIDE_RUNNER_PACE][0] * Feel.SIDE_PASS_PX))
	await _spawns()
	_report("③ 한두 명 (두 명 %d%%), 넷 중 무작위·같은 사람 없음, 들어오는 끝 밖에서, 다음까지 %.0f~%.0f초" % [roundi(Feel.SIDE_RUNNER_PAIR * 100.0), Feel.SIDE_PASS_EVERY.x, Feel.SIDE_PASS_EVERY.y])
	await _art()
	_report("④ 발 줄 %.0f, 칸 넘김 (움직임 줄이기면 0번), 앞 층 다음에 그림, 터널 안은 안 보임" % Feel.SIDE_RUNNER_FOOT_Y)
	Prefs.set_value("ui/reduce_motion", false)
	m.state.company_stage = GameState.SOLO
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _side():
	return m.town.side


## 노선 r로 (장 바꾸기: 시골 SOLO, 주택가 AGENCY, 도시 AGENCY + 1. 장거리는 의뢰 바퀴) 옆 화면을 처음부터
func _route(r: String) -> void:
	var s = m.state
	s.company_stage = { "town": GameState.SOLO, "city": GameState.AGENCY, "downtown": GameState.AGENCY + 1, "long": GameState.AGENCY }[r]
	s.truck(0).lap_route = "long" if r == "long" else ""
	s.truck(0).lap_cargo = 0
	_side().cut()
	await _frames(3)


func _routes() -> void:
	var side = _side()
	var bad := []
	for r: String in ["downtown", "town", "city", "long"]:
		if r == "long":   # 장거리 바퀴는 의뢰를 받아야 열려서 (게임 상태 대신) main을 멈추고 옆 화면에 장거리 노선을 바로 넣음
			m.set_process(false)
			side.cut()
			side.set_state("long", 1.0)
			await _frames(1)
		else:
			await _route(r)
		side.spawn_runners(2)   # 있던 사람 (다른 노선이면 다음 프레임에 지워져야 함)
		side._runner_wait = 0.01   # 다음 사람이 곧 나오게
		await _frames(3)
		var have: int = side.runners.size()
		print("    %s: 옆 화면 노선 %s, 러닝하는 사람 %d명" % [r, side.route_now, have])
		var want: bool = Feel.SIDE_RUNNER_ROUTES.has(r)
		if side.route_now != r or (have > 0) != want:
			bad.append("%s: 노선 %s, %d명" % [r, side.route_now, have])
	m.set_process(true)
	_check(bad.is_empty(), "%s" % [bad])


func _speed() -> void:
	var side = _side()
	await _route("downtown")
	var own: float = side.runner_own()
	var want: float = Feel.SIDE_PASSERS[Feel.SIDE_RUNNER_PACE][0] * Feel.SIDE_PASS_PX
	_check(is_equal_approx(own, want) and is_equal_approx(own, side.passer_own(Feel.SIDE_RUNNER_PACE)) and own > 0.0,
			"자기 빠르기 %.2f (기대 %.2f, 경운기 %.2f)" % [own, want, side.passer_own(Feel.SIDE_RUNNER_PACE)])
	# 계산만: 0.5초에 인도가 0칸 / 10칸 흐르면
	side.runners = [{ "name": Feel.SIDE_RUNNERS[0], "x": 200.0, "t0": 0.0 }]
	side._runner_px = side.travel * side._layer("front")[1]
	side._move_runners(0.5)
	var still: float = side.runners[0]["x"] - 200.0
	side.travel += 10.0 / side._layer("front")[1]
	side._move_runners(0.5)
	var flow: float = side.runners[0]["x"] - 200.0 - still
	side.travel -= 10.0 / side._layer("front")[1]
	print("    0.5초: 인도 그대로 %+.2f칸, 인도 10칸 흐름 %+.2f칸 (자기 %.2f칸/초)" % [still, flow, own])
	_check(absf(still - own * 0.5) < 0.001 and absf(flow - (own * 0.5 - 10.0)) < 0.001, "그대로 %.3f 흐름 %.3f" % [still, flow])
	# 진짜 게임: 짐 싣는 중 (땅이 섬) 화면에서도 앞으로
	var s = m.state
	var b = m.balance
	s.truck(0).lap_clock = 0.0
	side.cut()
	await _frames(3)
	var phase: String = Trip.phase(b, s, 0)
	side.spawn_runners(1)
	side.runners[0]["x"] = 150.0
	var x0: float = side.runners[0]["x"]
	var t0 := Time.get_ticks_msec()
	await _real(1.0)
	var secs := (Time.get_ticks_msec() - t0) / 1000.0
	var moved: float = side.runners[0]["x"] - x0 if not side.runners.is_empty() else 0.0
	print("    우리 트럭 %s (땅 %.1f칸/초): 화면 빠르기 %.2f칸/초, %.2f초에 %+.1f칸" % [phase, side.ground_px(), side.runner_speed(), secs, moved])
	_check(phase == "load" and side.ground_px() == 0.0 and is_equal_approx(side.runner_speed(), own) and moved > own * secs * 0.7 and moved < own * secs * 1.3,
			"섰을 때 %s 땅 %.2f 화면 %.2f 움직임 %.2f (%.2f초)" % [phase, side.ground_px(), side.runner_speed(), moved, secs])
	# 섰을 때 오른쪽 화면 밖 (달릴 때 들어오던 자리)에 있던 사람은 멀어지니 바로 지움 → 다음 사람이 막히지 않음 (rec90 stand에서 찾음)
	side.runners = [{ "name": Feel.SIDE_RUNNERS[1], "x": float(Feel.BIG_CANVAS.x) + 10.0, "t0": 0.0 }]
	side._runner_wait = 100.0   # 그사이 새 사람은 안 나오게
	await _frames(2)
	print("    섰을 때 오른쪽 화면 밖 사람: 남은 사람 %d명" % side.runners.size())
	_check(side.runners.is_empty(), "섰을 때 화면 밖에서 멀어지는 사람이 남음 %s" % [side.runners])


func _spawns() -> void:
	var side = _side()
	await _route("downtown")
	var bad := []
	var counts := { 1: 0, 2: 0 }
	var seen := {}
	for i in 200:
		side.runners = []
		side._runner_wait = 0.001
		side._move_runners(0.01)
		var names: Array = side.runners.map(func(r): return r["name"])
		if not counts.has(names.size()) or names.any(func(n): return not Feel.SIDE_RUNNERS.has(n)) or names.size() != names.duplicate().reduce(func(a, n): return a if a.has(n) else a + [n], []).size():
			bad.append("%d번째 %s" % [i, names])
			continue
		counts[names.size()] += 1
		for n: String in names:
			seen[n] = true
	# 들어오는 끝: 화면 빠르기 왼쪽 (땅이 흐름) = 오른쪽 끝 밖, 오른쪽 (섬) = 왼쪽 끝 밖, 둘째는 더 바깥
	var sides := []
	for v: float in [-30.0, 6.0]:
		side.look = "drive" if v < 0.0 else "stop"
		side._ours = 1.0 if v < 0.0 else 0.0
		side.spawn_runners(2)
		var xs: Array = side.runners.map(func(r): return r["x"])
		sides.append([side.runner_speed(), xs])
		var right: bool = side.runner_speed() <= 0.0
		if (right and not (xs[0] >= Feel.BIG_CANVAS.x and xs[1] > xs[0])) or (not right and not (xs[0] + side._runner_art(side.runners[0]["name"])[1].x <= 0.0 and xs[1] < xs[0])):
			bad.append("들어오는 자리 %s" % [sides[-1]])
	# 다 지나간 뒤 다음까지 기다리는 초
	side.runners = []
	side._runner_wait = -1.0
	side._move_runners(0.0001)
	var wait: float = side._runner_wait
	print("    200번: 한 명 %d·두 명 %d, 나온 사람 %s, 들어오는 자리 %s, 다음까지 %.1f초" % [counts[1], counts[2], seen.keys(), sides, wait])
	var share: float = counts[2] / 200.0
	_check(bad.is_empty() and seen.size() == Feel.SIDE_RUNNERS.size() and absf(share - Feel.SIDE_RUNNER_PAIR) < 0.12
			and wait >= Feel.SIDE_PASS_EVERY.x - 0.001 and wait <= Feel.SIDE_PASS_EVERY.y, "%s 두 명 비율 %.2f 사람 %s 기다림 %.2f" % [bad.slice(0, 3), share, seen.keys(), wait])


func _art() -> void:
	var side = _side()
	await _route("downtown")
	Prefs.set_value("ui/reduce_motion", false)
	side.cruise = 1.0e-6   # 땅을 붙잡아 둠 (녹화 도우미): 사람 자리만 봄
	side.spawn_runners(1)
	side.runners[0]["x"] = 220.0
	side.log = []
	await _frames(2)
	var ops: Array = side.log
	side.log = null
	var shown: Array = side.runners_shown.duplicate(true)
	var name: String = side.runners[0]["name"]
	var t = side.tex(name)
	var art := t != null
	var r: Rect2 = shown[0][2] if not shown.is_empty() else Rect2()
	# 앞 층 다음에 그림 (log 차례: 앞 층 조각 그림 뒤에 사람)
	var front_tex := {}
	for nm: String in ["d1_front_1", "d1_front_2"]:
		if side.tex(nm) != null:
			front_tex[side.tex(nm)] = true
	var last_front := -1
	var me := -1
	for i in ops.size():
		if ops[i][0] in ["tex", "tex_part"] and front_tex.has(ops[i][1]):
			last_front = i
		if art and ops[i][0] == "tex_part" and ops[i][1] == t:
			me = i
	# 칸 넘김: 0.4초 뒤 다른 칸 / 움직임 줄이기면 0번
	var f0: int = shown[0][1] if not shown.is_empty() else -1
	await _real(0.4)
	var f1: int = side.runners_shown[0][1] if not side.runners_shown.is_empty() else -1
	Prefs.set_value("ui/reduce_motion", true)
	await _frames(2)
	var f_still: int = side.runners_shown[0][1] if not side.runners_shown.is_empty() else -1
	Prefs.set_value("ui/reduce_motion", false)
	print("    %s: 그림 %s 자리 %s (발 %.0f), 칸 %d → %d, 움직임 줄이기 %d, 앞 층 마지막 %d < 사람 %d" % [name, art, r, r.end.y - 1.0, f0, f1, f_still, last_front, me])
	_check(art and absf(r.end.y - 1.0 - Feel.SIDE_RUNNER_FOOT_Y) < 0.01 and r.size == Vector2(floorf(t.get_width() / float(Feel.SIDE_RUNNER_FRAMES)), t.get_height()),
			"그림 %s 자리 %s" % [art, r])
	_check(f0 >= 0 and f1 >= 0 and f1 != f0 and f_still == 0, "칸 %d → %d, 움직임 줄이기 %d" % [f0, f1, f_still])
	_check(last_front >= 0 and me > last_front, "그리는 차례: 앞 층 %d, 사람 %d" % [last_front, me])
	# 터널 (U89 덧 둥근 입구): 바깥에서는 입구 기둥 뒤로 들어가 안 보이고 (기둥 왼쪽까지만 그림), 화면이 터널 안 그림이면 안 그림.
	# U89 덧 3 도시 마을 이음엔 터널이 없음 → 도시에서 장거리로 바뀌는 이음 (터널)으로: main을 잠깐 멈추고 구간을 넣음 (사람은 도시 인도 그대로)
	m.set_process(false)
	side.segs = [[0, "downtown", -1], [40, "long", side.section(39)[0]]]
	side._no_tunnel.clear()
	var k0 := -1
	for k in range(0, 200):
		var sc: Array = side.section(k)
		if sc[1] and sc[7] and sc[2] == 0:
			k0 = k
			break
	var hidden := false
	var gone := false
	if k0 >= 0:
		var tn: Array = side.tunnel_at(k0)
		var w: float = side._piece_w(side._layer("row"))
		var looks := []
		for at: float in [k0 * w + 100.0, k0 * w + w]:   # 바깥 입구 (트럭 앞은 기둥 앞) / 안 (트럭 앞이 기둥 뒤)
			side.travel = at / side._layer("row")[1]
			side.plan = []
			side._tunnel_known = false   # 그 자리 안·바깥 그림 바로 (어두워짐 없이)
			side._dim_at = -100.0
			side._runner_px = side.travel * side._layer("front")[1]   # 땅을 크게 옮긴 것은 인도 흐름으로 안 셈
			side.runners = [{ "name": name, "x": (tn[6] - k0 * w) - 10.0, "t0": 0.0 }]   # 입구 기둥 왼쪽보다 10칸 앞 (몸이 기둥에 걸침). U89 덧 4 카메라는 입구 조각 왼쪽에 멈춤
			side.log = []
			await _frames(2)
			var tops: Array = side.log.filter(func(o): return o[0] == "tex_part" and o[1] == t)
			side.log = null
			looks.append([side.inside_look(), tops.map(func(o): return o[2])])
		var pillar: float = tn[6] - k0 * w   # U89 덧 4 화면 속 입구 기둥 = 카메라 (입구 조각 왼쪽) 기준
		hidden = not looks[0][0] and not looks[0][1].is_empty() and looks[0][1].all(func(r): return r.end.x <= pillar + 0.5)
		gone = looks[1][0] and looks[1][1].is_empty()
		print("    터널 %d: 바깥 입구 기둥 x %.0f, 그린 칸 %s / 안 그림 %s, 그린 칸 %s" % [k0, pillar, looks[0][1], looks[1][0], looks[1][1]])
	_check(k0 >= 0 and hidden and gone, "터널 %d: 기둥 뒤로 가려짐 %s, 안에서 안 그림 %s" % [k0, hidden, gone])
	m.set_process(true)
	side.cut()
	side.cruise = 0.0
	side.runners = []


func _real(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout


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
		for w in _now:
			print("      - " + w)
	_now.clear()
