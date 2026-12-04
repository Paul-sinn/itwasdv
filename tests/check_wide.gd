## v11 U112 넓은 작은 창 (docs/PROTOTYPE_V11.md "다듬기 25"). 진짜 게임 화면(main.tscn), 작은 창 캔버스 폭 480 / 960 / 1920.
## ① 창: 오른쪽·왼쪽 끝을 끌면 가로만 늘어남 (480 ~ 모니터 폭, 세로 270 그대로, 왼쪽 끝이면 오른쪽 끝 그대로), 늘린 폭은 설정에 저장 (다시 읽어도 그 폭),
##    캔버스·옆 화면 그림 폭 = 그 폭, 왼쪽 위 판은 왼쪽 끝·오른쪽 위 아이콘은 오른쪽 끝에 붙음
## ② 조각 이음: 달리는 동안 층마다 그린 조각이 화면 [0, 폭)을 빈틈 없이 덮음
## ③ 정차 자리: 짐 싣기 = 물류센터 셔터 앞 (±2칸), 뿌린 상자 = 문 (시골·주택가·도시 × 보통·뿌리기, 두 바퀴씩. check_align과 같은 방법)
## ④ 들러리 끝: 지나가는 차·러너가 나타나는 오른쪽 끝 = 화면 폭, 화면 안이면 안 지워지고 화면 밖이면 지워짐
## ⑤ 터널 차례 (시골 2번 마을 뒤): 입구 조각 오른쪽 끝 = 화면 오른쪽 끝에서 화면이 멈춤 → 넓으면 트럭만 약 SIDE_TUNNEL_RUN_SECONDS초에 구멍 (480은 지금처럼 땅대로)
##    → 어두워짐 → 안 장면 (안 조각이 화면 폭을 다 덮음) 약 SIDE_TUNNEL_INSIDE_SECONDS초 → 어두워짐 → 출구 조각이 화면 왼쪽 끝 → 트럭 제자리 → 다시 흐름
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_wide.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const TEST_SAVE := "user://test_wide.json"
const TEST_SETTINGS := "user://test_wide_settings.cfg"
const WIDTHS := [480, 960, 1920]
const STEP := 0.2   ## 바퀴 시계를 한 프레임에 넘기는 게임 초 (check_align과 같음)
const LAPS := 2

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
	root.size = Feel.SIDE_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.small_width_changed.connect(func(w): root.size = Vector2i(w, Feel.SIDE_SMALL_CANVAS.y) * m.screen.small_scale)
	m.screen.mode_changed.connect(func(mode): root.size = m.small_canvas() * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1440, 810))
	m.state.rush_enabled = false
	m.state.rank_best = 1
	Prefs.set_value("ui/guide", false)
	m.screen.enter_small()
	await _frames(3)
	await _window()
	_report("① 끝을 끌어 가로만 늘림 (480 ~ 모니터 폭, 세로 그대로), 설정에 저장, 캔버스·옆 화면 폭, 왼쪽 위 판·오른쪽 위 아이콘이 양 끝")
	Engine.time_scale = 0.0
	for w: int in WIDTHS:
		await _width(w)
		await _seams(w)
	_report("② 조각 이음: 층마다 그린 조각이 화면 [0, 폭)을 빈틈 없이 (480 / 960 / 1920)")
	var b = m.balance
	var s = m.state
	b.routes["long"]["unlock_star"] = b.max_star + 1   # 준비: 장거리 의뢰는 안 섞음
	s.parcels_total = maxi(s.parcels_total, 1)   # v11 C62 새 판 첫 바퀴 앞당김은 끔: 바퀴 시계를 0으로 되돌리면 한 바퀴를 한 프레임에 지난 것으로 읽음 (check_align과 같음)
	var dock_rows := []
	var tossed := [0, []]
	for w: int in WIDTHS:
		await _width(w)
		for stage in 3:   # 시골 → 주택가 → 도시
			s.company_stage = stage
			for k in range(1, stage + 2):
				s.chapter_firsts[k] = { "day": 0, "sales": 0.0, "rival": 0.0 }
			Company.set_truck_view_map(s, 0, ["rural", "suburb", "downtown"][stage])
			for mode: String in ["normal", "spray"]:
				await _laps("%d폭 %s %s" % [w, ["시골", "주택가", "도시"][stage], mode], mode, dock_rows, tossed)
	var bad: Array = dock_rows.filter(func(r): return not r[3])
	print("    짐 싣기 %d번, 셔터-트럭 가운데 차이 가장 큰 %.1f칸 / 뿌림 %d번" % [dock_rows.size(), dock_rows.reduce(func(a, r): return maxf(a, absf(r[2])), 0.0), tossed[0]])
	for r in bad.slice(0, 8):
		print("      셔터 아님: %s" % [r])
	_check(dock_rows.size() >= 24 and bad.is_empty(), "셔터 앞이 아님 %d번" % bad.size())
	_check(tossed[0] >= 20 and tossed[1].is_empty(), "뿌림 %d, 문 아닌 곳 %s" % [tossed[0], tossed[1].slice(0, 6)])
	_report("③ 짐 싣기 = 셔터 앞 (±2칸), 뿌린 상자 = 문 (폭 3 × 시골·주택가·도시 × 보통·뿌리기)")
	s.company_stage = 0
	Company.set_truck_view_map(s, 0, "rural")
	for w: int in WIDTHS:
		await _width(w)
		await _extras(w)
	_report("④ 지나가는 차·러너가 나타나는 오른쪽 끝 = 화면 폭, 화면 안이면 안 지워지고 밖이면 지워짐")
	for w: int in WIDTHS:
		await _width(w)
		await _tunnel(w)
	_report("⑤ 터널: 입구 조각 오른쪽 끝 = 화면 오른쪽 끝에서 멈춤 → (넓으면 약 %.0f초) 구멍 → 어두워짐 → 안 장면 (폭을 다 덮음) 약 %.0f초 → 출구 조각 왼쪽 끝 → 제자리 → 다시 흐름"
			% [Feel.SIDE_TUNNEL_RUN_SECONDS, Feel.SIDE_TUNNEL_INSIDE_SECONDS])
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _width(w: int) -> void:
	m.screen.set_small_width(w)
	await _frames(3)


func _window() -> void:
	var sc = m.screen
	var town = m.town
	for w: int in WIDTHS:
		sc.set_small_width(w)
		await _frames(3)
		var cv: Vector2i = m.small_canvas()
		var right: float = town._icons_right_top().x
		var end: float = m.canvas_rect.end.x
		var saved: int = ScreenMode.load_small_width()
		print("    폭 %d: 캔버스 %s, 그림 %s, 옆 화면 %s, 창 안 캔버스 %s, 왼쪽 위 판 x %.0f, 오른쪽 위 아이콘 오른쪽 %.0f (캔버스 끝 %.0f), 저장 %d"
				% [w, cv, m.stage.size, town.side_stage.size, m.canvas_rect, town._hud.position.x, right, end, saved])
		_check(cv == Vector2i(w, 270) and m.stage.size == cv and town.side_stage.size == cv and town.side.view_w == w and town.side_show.rect().size == Vector2(cv)
				and Rect2i(m.canvas_rect) == Rect2i(Vector2i.ZERO, cv) and town._hud.position.x < 20.0 and right <= end and right >= end - 40.0
				and saved == (w if w > 480 else 0), "폭 %d: 캔버스 %s 그림 %s 옆 %s 판 %.0f 아이콘 %.0f/%.0f 저장 %d" % [w, cv, m.stage.size, town.side_stage.size, town._hud.position.x, right, end, saved])
	# 한도: 모니터 폭 (화면 없으면 Feel.HEADLESS_USABLE) ÷ 배수, 480 아래로는 안 줄어듦
	sc.set_small_width(5000)
	var hi: int = sc.small_size().x
	sc.set_small_width(100)
	var lo: int = sc.small_size().x
	_check(hi == Feel.HEADLESS_USABLE.x and lo == 480, "한도 %d ~ %d (기대 %d ~ 480)" % [lo, hi, Feel.HEADLESS_USABLE.x])
	# 끝을 끌기 (화면 좌표): 오른쪽 끝 +300 → 780, 왼쪽 끝 −200 → 980 (오른쪽 끝 그대로는 진짜 창에서만: 화면 없으면 창 자리를 안 옮김)
	var r: Rect2i = sc._small_rect()
	var at := Vector2i(r.end.x - 2, r.position.y + 100)
	var mid := Vector2i(r.get_center())
	var sides := [sc.resize_side(at), sc.resize_side(Vector2i(r.position.x + 2, at.y)), sc.resize_side(mid)]
	sc.small_press(at)
	sc.small_motion(at + Vector2i(150, 0))
	var during: int = sc.small_size().x
	var went_full: bool = sc.small_release(at + Vector2i(300, 0))
	var after_right: int = sc.small_size().x
	r = sc._small_rect()
	at = Vector2i(r.position.x + 1, r.position.y + 100)
	sc.small_press(at)
	sc.small_release(at - Vector2i(200, 0))
	var after_left: int = sc.small_size().x
	await _frames(2)
	print("    끝 판정 [오른쪽, 왼쪽, 가운데] %s, 오른쪽 끌기 중 %d → %d (큰 화면 %s), 왼쪽 끌기 → %d, 세로 %d, 저장 %d"
			% [sides, during, after_right, went_full, after_left, sc.small_size().y, ScreenMode.load_small_width()])
	_check(sides == [1, -1, 0] and during == 630 and after_right == 780 and not went_full and after_left == 980 and sc.small_size().y == 270
			and ScreenMode.load_small_width() == 980 and m.stage.size == Vector2i(980, 270), "끌기 %s %d %d %s %d" % [sides, during, after_right, went_full, after_left])
	sc.set_small_width(0)
	await _frames(2)
	_check(ScreenMode.load_small_width() == 0 and m.small_canvas() == Feel.SIDE_SMALL_CANVAS, "되돌림 %d %s" % [ScreenMode.load_small_width(), m.small_canvas()])


## 조각 이음: 바퀴 시계를 넘기며 30프레임, 층마다 그린 조각 (pieces_shown)이 [0, 폭)을 빈틈 없이
func _seams(w: int) -> void:
	var t = m.state.truck(0)
	var side = m.town.side
	var bad := []
	var lap: float = Trip.lap_seconds(m.balance, m.state, 0)
	for i in 30:
		t.lap_clock = fmod(i * 1.3 + 0.1, lap)
		await _frames(1)
		var by := {}
		for pc: Array in side.pieces_shown:
			if not by.has(pc[0]):
				by[pc[0]] = []
			by[pc[0]].append(Vector2(pc[3].position.x, pc[3].position.x + side._piece_w(side._layer(pc[0]))))
		for name: String in by:
			var spans: Array = by[name]
			spans.sort_custom(func(a, b): return a.x < b.x)
			var reach: float = spans[0].x
			var gap := reach > 0.5
			for sp: Vector2 in spans:
				gap = gap or sp.x > reach + 0.5
				reach = maxf(reach, sp.y)
			if gap or reach < w - 0.5:
				bad.append("%s %d프레임 %s" % [name, i, spans])
	print("    폭 %d: 층 %d개 × 30프레임, 빈틈 %d %s" % [w, side.layers_shown.size(), bad.size(), bad.slice(0, 2)])
	_check(bad.is_empty() and side.layers_shown.size() >= 5, "폭 %d 빈틈 %s" % [w, bad.slice(0, 3)])


## 한 설정 두 바퀴 (check_align._run_case 줄임): 짐 싣기 = 셔터 앞, 뿌린 곳 = 문
func _laps(name: String, mode: String, dock_rows: Array, tossed: Array) -> void:
	var b = m.balance
	var s = m.state
	var side = m.town.side
	var tk = s.truck(0)
	tk.star = 0
	if mode == "spray":
		while Trip.speed_mult(b, s, 0) < Feel.SIDE_SPRAY_MULT and tk.star < b.max_star:
			tk.star += 1
	tk.lap_delay = 0.0
	tk.lap_clock = 0.0
	await _frames(3)
	for lap in LAPS:
		var lap_s := Trip.lap_seconds(b, s, 0)
		var c := 0.0
		while c < lap_s - 0.01:
			c = minf(c + STEP, lap_s - 0.01)
			var dc: float = c - tk.lap_clock
			tk.lap_clock = c
			var t0: int = side.tossed_to.size()
			await _frames(1)
			side._process(dc)   # 다듬기 26: 옆 화면에도 그만큼 시간 (게임 시간 0이면 선 동안 흐르기 보충이 없어, 흐름 상한을 지키는 넓은 화면이 바퀴마다 뒤처짐. 1배속 진짜 진행에선 딱 맞음)
			for to: Vector2 in side.tossed_to.slice(t0):
				tossed[0] += 1
				if not side.doors_shown.any(func(d): return d.distance_to(to) < 1.0):
					tossed[1].append("%s %.1f초 %s" % [name, c, to])
		tk.lap_clock = 0.0
		await _frames(2)
		tk.lap_clock = _moved_by(side)
		if Trip.phase(b, s, 0) == "load":
			await _frames(2)
			var at: float = side.door_x()
			var under: Array = side.pieces_shown.filter(func(pc): return pc[0] == "row" and pc[3].position.x <= at and pc[3].end.x > at)
			var center: float = side.truck_rect().get_center().x
			var ok: bool = under.size() == 1 and SideView.piece_kind(under[0][2]) == "depot"
			var off: float = (under[0][3].position.x + side.dock_x(under[0][2]) - center) if ok else 999.0
			dock_rows.append(["%s %d바퀴" % [name, lap + 1], under.map(func(pc): return pc[2]), off, ok and absf(off) <= 2.0])
		tk.lap_clock = 0.0
		await _frames(1)


## v11 U81 옮겨 대기가 끝나는 바퀴 시계 + 0.2초 (check_align과 같음)
func _moved_by(side) -> float:
	var g: Array = side._gas_now
	if g.size() < 6:
		return Feel.SIDE_GAS_SECONDS + Feel.SIDE_GAS_MOVE + 0.2
	return (side.gas_done_at() if g[3] else g[4]) + 0.2


## 들러리: 지나가는 차 (우리보다 느린 라이벌 = 오른쪽 끝에서 나옴)·러너가 나타나는 끝, 화면 안·밖에서 지워지나
func _extras(w: int) -> void:
	var side = m.town.side
	var t = m.state.truck(0)
	t.star = 20   # 우리가 빨라 지나가는 차가 화면 오른쪽 끝에서 들어옴
	t.lap_clock = 0.0
	while Trip.phase(m.balance, m.state, 0) != "drive":
		t.lap_clock += 0.5
	await _frames(2)
	var row := []
	for kind: String in ["bicycle", "cultivator"]:
		side.passer = {}
		side.spawn_passer(kind)
		var x0: float = side.passer.get("x", -1.0)
		var v: float = side.passer.get("v", 0.0)
		side.passer["x"] = w - 30.0
		await _frames(1)
		var kept: bool = not side.passer.is_empty()
		if kept:
			side.passer["x"] = w + 5.0   # 화면 오른쪽 밖
		await _frames(1)
		var gone: bool = side.passer.is_empty()
		row.append([kind, x0, v, kept, gone])
		_check((v > 0.0 or is_equal_approx(x0, w)) and kept and gone, "폭 %d %s: 나온 x %.0f (빠르기 %.0f), 화면 안 남음 %s, 밖 지워짐 %s" % [w, kind, x0, v, kept, gone])
		side.passer = {}
	m.state.company_stage = 2   # 러너는 도시 노선에서만 (Feel.SIDE_RUNNER_ROUTES)
	Company.set_truck_view_map(m.state, 0, "downtown")
	await _frames(3)
	side.spawn_runners(1)
	var rx: float = side.runners[0]["x"] if not side.runners.is_empty() else -1.0
	var rspeed: float = side.runner_speed()
	if not side.runners.is_empty():
		side.runners[0]["x"] = w - 40.0
	await _frames(1)
	var r_kept: bool = not side.runners.is_empty()
	print("    폭 %d: 지나가는 차 [종류, 나온 x, 빠르기, 화면 안 남음, 밖에서 지워짐] %s / 러너 나온 x %.0f (빠르기 %.0f), 화면 안 남음 %s" % [w, row, rx, rspeed, r_kept])
	_check((rspeed > 0.0 or rx >= w) and r_kept, "폭 %d 러너 x %.0f 남음 %s" % [w, rx, r_kept])
	side.runners = []
	t.star = 0
	m.state.company_stage = 0
	Company.set_truck_view_map(m.state, 0, "rural")
	await _frames(3)


## 터널: 시골 2번 마을 뒤 터널 입구가 화면 오른쪽 밖에서 들어오게 놓고 진짜 시간으로 (side.cruise = 녹화 도우미 일정 빠르기)
func _tunnel(w: int) -> void:
	var side = m.town.side
	side.cut()
	await _frames(2)
	var row: Array = side._layer("row")
	var v: float = row[1]
	var pw: float = side._piece_w(row)
	var k0 := floori(side.travel_at(1, true) * v / pw)
	var tn: Array = side.tunnel_at(k0)
	if tn.is_empty() or tn[0] != k0:
		_check(false, "폭 %d 준비: 2번 마을 뒤 터널 없음 (조각 %d)" % [w, k0])
		return
	var stop_x: float = k0 * pw + pw - w   # 화면이 멈출 땅 (입구 조각 오른쪽 끝 = 화면 오른쪽 끝)
	side.travel = (stop_x - 150.0) / v
	side.plan = []
	side.cruise = 90.0 / v
	var runs0: int = side.runs_shown.size()
	var dims0: int = side.dims_shown.size()
	Engine.time_scale = 1.0
	var stopped_end := -1.0     # 멈춘 동안 입구 조각 오른쪽 끝 (캔버스 x)
	var inside_cover := true
	var inside_seen := false
	var exit_left := false
	var resumed := false
	var cam0 := -1.0
	var end := Time.get_ticks_msec() + int((Feel.SIDE_TUNNEL_INSIDE_SECONDS + 20.0) * 1000.0)
	while Time.get_ticks_msec() < end and not resumed:
		await process_frame
		var cam: float = side.view_travel() * v
		if absf(cam - stop_x) < 0.5 and not side.inside_look():
			for pc: Array in side.pieces_shown:
				if pc[0] == "row" and pc[1] == k0:
					stopped_end = pc[3].position.x + pw
		if side.inside_look():
			inside_seen = true
			var reach := 0.0
			for x: Array in side.tunnels_shown.filter(func(q): return q[0] == "inside" and q[2] == Feel.SIDE_TUNNEL["inside"]):
				if x[3].position.x <= reach + 0.5:
					reach = maxf(reach, x[3].end.x)
			inside_cover = inside_cover and reach >= w - 0.5
		elif side.dims_shown.size() >= dims0 + 2:   # 나온 뒤
			for pc: Array in side.pieces_shown:
				if pc[0] == "row" and pc[1] == k0 + tn[1] - 1 and absf(pc[3].position.x) < 0.5:
					exit_left = true
			if exit_left and side.truck_shift() == 0.0 and side.dim_alpha() == 0.0:
				if cam0 < 0.0:
					cam0 = cam
				elif cam > cam0 + 20.0:
					resumed = true
	side.cruise = 0.0
	Engine.time_scale = 0.0
	var runs: Array = side.runs_shown.slice(runs0)
	var dims: Array = side.dims_shown.slice(dims0)
	var run_s: float = runs[0][2] - runs[0][1] if not runs.is_empty() and runs[0][2] >= 0.0 else -1.0
	var in_s: float = dims[1][1] - dims[0][1] if dims.size() >= 2 else -1.0
	var hole_to_dim: float = dims[0][1] - runs[0][2] if not runs.is_empty() and not dims.is_empty() else 0.0
	print("    폭 %d: 터널 조각 %d, 멈춘 입구 조각 오른쪽 끝 %.0f, 달리기 %s (%.2f초), 어두워짐 %s (안 장면 %.1f초, 구멍→어두워짐 %.2f초), 안 조각이 폭을 덮음 %s, 출구 조각 왼쪽 끝 %s, 다시 흐름 %s"
			% [w, k0, stopped_end, runs, run_s, dims.map(func(d): return [d[0], snappedf(d[1], 0.01)]), in_s, hole_to_dim, inside_cover and inside_seen, exit_left, resumed])
	var run_ok: bool = (runs.is_empty() if w <= 480 else (runs.size() == 1 and absf(run_s - Feel.SIDE_TUNNEL_RUN_SECONDS) <= 0.3 and absf(hole_to_dim) <= 0.1))
	_check(absf(stopped_end - w) <= 0.5 and run_ok and dims.size() >= 2 and dims[0][0] and not dims[1][0] and absf(in_s - Feel.SIDE_TUNNEL_INSIDE_SECONDS) <= 1.0
			and inside_seen and inside_cover and exit_left and resumed, "폭 %d 터널 차례가 다름 (위 줄)" % w)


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
