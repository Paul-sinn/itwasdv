## v11 U72 옆 화면 자리 맞춤 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 17 / U72"). 진짜 게임 화면(main.tscn), 게임 시간은 멈추고 바퀴 시계를 넘겨 진행.
## ① 짐 싣기 = 언제나 물류센터 셔터 앞: 동네 (시골·주택가·도시) × 보는 동네 (열린 것) × (보통·뿌리기 ×3 이상·60배속 = 한 프레임에 6초),
##    + 보조 트럭을 볼 때 + 장거리 의뢰 바퀴, 두 바퀴씩 (주유 바퀴 섞임). 짐 싣기 처음 옮겨 대기 (SIDE_DOCK_MOVE, 주유면 주유기 → 셔터) 뒤
##    트럭 옆 조각 = 물류센터 그림, 셔터 가운데 (dock_x) = 트럭 가운데 (±2칸). 바퀴 끝 도착 자리와 셔터 차이도 기록 (옮겨 댄 칸)
## ② 뿌린 상자는 언제나 문으로: 뿌리기 바퀴마다 side.tossed_to 가 그 그림의 doors_shown 안 (풀숲·빈 땅 0), 사이 구간에서는 안 뿌림,
##    "싣기 직후 첫 배송"·"싣기 직전 마지막 배송"을 따로 셈 (그 곳에서 문으로 뿌렸나 / 손 닿는 문이 없어 안 뿌렸나 — 풀숲은 0)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_align.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_align.json"
const TEST_SETTINGS := "user://test_align_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const STEP := 0.2        ## 보통·뿌리기: 한 프레임에 넘기는 바퀴 시계 (게임 초)
const STEP_FAST := 6.0   ## 60배속: 한 프레임 (진짜 0.1초 × 60)
const LAPS := 2

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var dock_rows := []      ## [설정, 바퀴, 도착-셔터 칸, 맞음]
var short_rows := []     ## v11 C44 싣기가 옮겨 대기보다 짧아 셔터까지 못 간 바퀴 [설정, 바퀴] (보고만)
var toss_rows := {}      ## 설정 → { tossed, bad, first, last, gap_tossed }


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
	var s = m.state
	var b = m.balance
	b.routes["long"]["unlock_star"] = b.max_star + 1   # 준비: 장거리 의뢰는 따로 (아래 장거리 설정에서만)
	for stage in 3:   # 시골 → 주택가 → 도시
		s.company_stage = stage
		for k in range(1, stage + 2):
			s.chapter_firsts[k] = { "day": 0, "sales": 0.0, "rival": 0.0 }
		for view: String in ["rural", "suburb", "downtown"]:
			if not Company.set_truck_view_map(s, 0, view):
				continue
			for mode: String in ["normal", "spray", "fast60"]:
				await _run_case("%s 장·%s 보기·%s" % [Company.chapter_id(b, s), view, mode], mode, 0)
	# 보조 트럭을 볼 때 (주택가)
	s.company_stage = 1
	s.money = 1000000000000
	if s.trucks.size() < 2:
		Company.buy_helper(b, s)
	Company.set_truck_view_map(s, 0, "suburb")
	await _frames(3)   # 운전 화면 트럭 수가 늘어난 뒤에 2호차를 고름
	await _run_case("주택가 장·2호차 보기·normal", "normal", 1)
	await _run_case("주택가 장·2호차 보기·spray", "spray", 1)
	# 장거리 의뢰 바퀴 (시골 +10 = C34b)
	s.company_stage = 0
	Company.set_truck_view_map(s, 0, "rural")
	b.routes["long"]["unlock_star"] = 10
	s.truck(0).star = 10
	if Walk.ring_long(m) and LongJob.accept(s, b):
		s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0)
		Trip.advance(s, b, 0, 0.001, m.rng)   # 다음 바퀴부터 장거리
		await _run_case("장거리 의뢰 (%s)·normal" % LongJob.job_id(s), "normal", 0, true)
	else:
		_check(false, "준비: 장거리 의뢰를 못 받음")
	var bad_dock: Array = dock_rows.filter(func(r): return not r[3])
	print("    짐 싣기 %d번, 셔터-트럭 가운데 차이 가장 큰 %.1f칸, 싣기가 옮겨 대기보다 짧아 안 잰 바퀴 %d번 %s" % [dock_rows.size(), dock_rows.reduce(func(a, r): return maxf(a, absf(r[2])), 0.0),
			short_rows.size(), short_rows.slice(0, 6)])
	_check(dock_rows.size() >= 30 and bad_dock.is_empty(), "셔터 앞이 아님 %s" % [bad_dock.slice(0, 8)])
	_report("① 짐 싣기 = 언제나 물류센터 셔터 앞 (동네 3 × 보기 × 보통·뿌리기·60배속 + 2호차 + 장거리, 주유 바퀴 섞임, 옮겨 대기 뒤 ±2칸)")
	var all_tossed := 0
	var bad_toss := []
	var first := [0, 0]
	var last := [0, 0]
	for k: String in toss_rows:
		var r: Dictionary = toss_rows[k]
		all_tossed += r["tossed"]
		bad_toss.append_array(r["bad"].map(func(x): return k + ": " + x))
		first[0] += r["first"][0]
		first[1] += r["first"][1]
		last[0] += r["last"][0]
		last[1] += r["last"][1]
		print("    %s: 뿌림 %d, 싣기 직후 첫 배송 문 %d / 안 뿌림 %d, 싣기 직전 마지막 문 %d / 안 뿌림 %d" % [k, r["tossed"], r["first"][0], r["first"][1], r["last"][0], r["last"][1]])
	_check(all_tossed >= 40 and bad_toss.is_empty() and first[0] + first[1] > 0 and last[0] + last[1] > 0,
			"뿌림 %d, 문 아닌 곳 %s, 싣기 직후 %s 직전 %s" % [all_tossed, bad_toss.slice(0, 8), first, last])
	_report("② 뿌린 상자는 언제나 문으로 (풀숲·빈 땅 0, 사이 구간 안 뿌림), 싣기 직후 첫 배송·직전 마지막 배송도 (문 %d·%d번, 문이 없어 안 뿌림 %d·%d번)" % [first[0], last[0], first[1], last[1]])

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.state.parcels_total = 1   # v11 C62 새 판 첫 바퀴 앞당김 (싣기 건너뜀)은 끔: 이 확인은 바퀴 시계를 0부터 넘기는데, 앞당긴 시계를 0으로 되돌리면 옆 화면이 한 바퀴를 한 프레임에 지난 것으로 읽음 (진짜 게임은 시계를 안 되돌림)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	main.state.rush_enabled = false
	main.state.rank_best = 1   # 순위 보상 알림이 안 끼게
	await _frames(3)
	Engine.time_scale = 0.0
	await Walk.to_drive(self, main)
	return main


## 한 설정: 트럭 v를 보며 LAPS바퀴. mode = normal (+0) / spray (×SIDE_SPRAY_MULT 이상) / fast60 (+0, 한 프레임 STEP_FAST초)
func _run_case(name: String, mode: String, v: int, keep_star := false) -> void:
	var b = m.balance
	var s = m.state
	var side = m.town.side
	var tk = s.truck(v)
	m._pick_vehicle(v)
	_check(m.town.view_truck == v, "%s: 보는 트럭 %d (기대 %d)" % [name, m.town.view_truck, v])
	if not keep_star:
		tk.star = 0
		if mode == "spray":
			while Trip.speed_mult(b, s, v) < Feel.SIDE_SPRAY_MULT and tk.star < b.max_star:
				tk.star += 1
	tk.lap_delay = 0.0
	tk.lap_clock = 0.0
	await _frames(3)
	var step := STEP_FAST if mode == "fast60" else STEP
	var row := { "tossed": 0, "bad": [], "first": [0, 0], "last": [0, 0] }
	var after_load := false   # 짐 싣기를 막 끝냄 → 다음 뿌리기 = 싣기 직후 첫 배송
	var last_toss := ""       # 이번 바퀴 마지막 뿌리기 결과 ("door" / "none")
	for lap in LAPS:
		var lap_s := Trip.lap_seconds(b, s, v)
		var c := 0.0
		var measured := false
		var was := Trip.phase(b, s, v)
		while c < lap_s - 0.01:
			c = minf(c + step, lap_s - 0.01)
			tk.lap_clock = c
			var t0: int = side.tossed_to.size()
			var since0: float = side._toss_since
			await _frames(1)
			var ph := Trip.phase(b, s, v)
			var new: Array = side.tossed_to.slice(t0)
			for to: Vector2 in new:   # 뿌린 곳 = 그 그림의 문
				row["tossed"] += 1
				if not side.doors_shown.any(func(d): return d.distance_to(to) < 1.0):
					row["bad"].append("%.1f초 %s (문 %s)" % [c, to, side.doors_shown])
			var dropped: bool = since0 >= 0.0 and side._toss_since < 0.0 and new.is_empty()   # 손 닿는 문이 끝내 없어 안 뿌림
			if not new.is_empty() or dropped:
				last_toss = "door" if not new.is_empty() else "none"
				if after_load:
					row["first"][0 if not new.is_empty() else 1] += 1
					after_load = false
			if ph == "load" and not measured and tk.lap_clock >= _moved_by(side):
				_dock(name, lap, side)
				measured = true
			if was == "load" and ph != "load":
				after_load = true
			was = ph
		# 바퀴 끝 → 다음 바퀴 처음 (싣는 중): 셔터 맞춤은 옮겨 대기 뒤에 잼
		if last_toss != "":
			row["last"][0 if last_toss == "door" else 1] += 1
			last_toss = ""
		tk.lap_clock = 0.0
		await _frames(2)
		tk.lap_clock = _moved_by(side)
		if Trip.phase(b, s, v) == "load":
			await _frames(2)
			_dock(name, lap, side)
		else:   # v11 C44: 엔진 출력이 높으면 싣기가 짧아 (뿌리기 단계 3초쯤) 주유 + 옮겨 대기가 다 안 들어감 → 그 자리에서 다음 바퀴 (check_side_motion ②).
			short_rows.append("%s %d바퀴" % [name, lap + 1])   # 옆 화면에 달리기 시계를 안 보임 (보이고 0으로 되돌리면 바퀴가 바뀐 것으로 읽어 한 바퀴 건너뜀)
		tk.lap_clock = 0.0
		after_load = true
		await _frames(1)
	if mode == "spray":
		toss_rows[name] = row


## v11 U81 옮겨 대기가 끝나는 바퀴 시계 + 0.2초 (옮겨 대는 초는 거리 ÷ 흐름 상한이라 거리마다 다름: side._gas_now [도착, 주유기, 셔터, 주유, 주유기까지 초, 셔터까지 초])
func _moved_by(side) -> float:
	var g: Array = side._gas_now
	if g.size() < 6:
		return Feel.SIDE_GAS_SECONDS + Feel.SIDE_GAS_MOVE + 0.2
	return (side.gas_done_at() if g[3] else g[4]) + 0.2   # v11 U84 덧 2 주유는 주유기 앞에 선 뒤부터


## 짐 싣는 중: 트럭 옆 조각이 물류센터 그림이고 셔터 가운데 = 트럭 가운데 (±2칸)
func _dock(name: String, lap: int, side) -> void:
	var at: float = side.door_x()
	var under: Array = side.pieces_shown.filter(func(pc): return pc[0] == "row" and pc[3].position.x <= at and pc[3].end.x > at)
	var center: float = side.truck_rect().get_center().x
	var ok := under.size() == 1 and SideView.piece_kind(under[0][2]) == "depot"
	var off: float = (under[0][3].position.x + side.dock_x(under[0][2]) - center) if ok else 999.0
	dock_rows.append(["%s %d바퀴" % [name, lap + 1], under.map(func(pc): return pc[2]), off, ok and absf(off) <= 2.0])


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
