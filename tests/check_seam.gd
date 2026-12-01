## v11 U74 옆 화면 배경 이음 완료 기준 (docs/PROTOTYPE_V11.md "U74 옆 화면 배경 이음"). 진짜 게임 화면(main.tscn)의 옆 화면.
## ① 바다 비침 없음: 시골 노선을 1번 → 2번 → 3번(어촌) → 1번 마을로 달리고, 시골 → 해안(장거리 의뢰 지역 c1)으로 넘어가며 매 프레임 먼 층 기록 —
##    바다 그림(Feel.SIDE_SEA_ART)이 낀 바꾸기에서 산·먼 마을 층은 앞 그림과 뒤 그림이 함께 보이는 프레임 0 (앞 것이 진 뒤 뒤 것이 떠오름),
##    바다가 안 낀 바꾸기는 예전처럼 겹쳐 녹임 (비율 = 사이 구간 진행)
## ② 툭 끊김 없음: 시골·주택가·도시 주유 바퀴를 바퀴 시계 0.1초씩 (게임 시간 멈춤) 끝까지 + 짐 싣기 (주유기 → 물류센터) —
##    한 걸음 땅 거리 변화가 ROAD_JUMP칸 안 (서 있는 동안 배경이 순간 바뀌지 않음, U72 전엔 주유기로 순간 이동), 먼 층 겹침 비율 변화도 FADE_JUMP 안
## ③ v11 U76 어촌 바다 배 (Feel.SIDE_SEA_BOATS): 어촌(v3_sea)을 지나는 동안 배가 바다 조각과 같이 흐름 (조각 왼쪽 + 190), 바다 그림 안 열린 바다
##    (수평선 배·섬 줄 아래 = 그림 위 16줄 아래, 바다 아래 끝 위), SIDE_BOAT_BOB_SECONDS마다 1칸 오르내림 (두 자리 다 보임), 움직임 줄이기면 한 자리
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_seam.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_seam.json"
const TEST_SETTINGS := "user://test_seam_settings.cfg"
const ROAD_JUMP := 50.0   ## 한 걸음 (0.1초) 땅 거리 변화 한도 (달림 ×1 약 3칸, 옮겨 대기 = 거리 ÷ SIDE_DOCK_SPEED 가장 빠를 때 약 45칸. U72 전 주유기 순간 이동은 150칸 넘음)
const FADE_JUMP := 0.1    ## 한 걸음 먼 층 겹침 비율 변화 한도

var m: Node
var side
var checks := 0
var fails := 0
var _now: PackedStringArray = []


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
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
	Engine.time_scale = 0.0
	await Walk.to_drive(self, m)
	side = m.town.side
	await _sea()
	_report("① 바다가 낀 바꾸기 (어촌 들고 남·해안으로)에서 산·먼 마을 층 앞·뒤 그림이 함께 보이는 프레임 0, 바다 없는 바꾸기는 겹쳐 녹임")
	await _no_jump()
	_report("② 시골·주택가·도시 주유 바퀴 + 짐 싣기 동안 한 걸음 땅 거리 변화 %s칸 안·먼 층 비율 변화 %s 안 (서 있는 동안 순간 바뀜 없음)" % [ROAD_JUMP, FADE_JUMP])
	await _boat()
	_report("③ 어촌 바다 배: 바다 조각과 같이 흐름, 열린 바다 안 (수평선 배·섬 아래), 1칸 오르내림, 움직임 줄이기면 멈춤")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 옆 화면을 직접 (main 멈춤): 땅을 cruise로 흘려 마을들을 지나며 먼 층 기록
func _sea() -> void:
	m.set_process(false)
	var bad := []
	var seen_sea := 0
	var seen_blend := 0
	for c: Array in [["town", 0, 12000.0], ["coast", -1, 6000.0]]:
		side.cut()
		side.set_state("town", 1.0, 0.5, 20, "drive")
		side.travel = side.travel_at(0)
		side.plan = []
		if c[0] == "coast":   # 시골을 달리다 해안 지역으로 (장거리 의뢰 바퀴)
			side.set_state("coast", 1.0, 0.5, 20, "drive")
		side.cruise = 300.0
		var t0: float = side.travel
		while side.travel < t0 + c[2]:
			side._process(0.1)
			side.queue_redraw()
			await process_frame
			for f: Array in side.fades_shown:
				if f[0] not in ["mountain", "far"] or f[1] == f[2]:
					continue
				var sea: bool = Feel.SIDE_SEA_ART.has(f[1]) or Feel.SIDE_SEA_ART.has(f[2]) or _sea_pair(side.fades_shown)
				if sea:
					seen_sea += 1
					if f[4][0] > 0.0 and f[4][1] > 0.0:
						bad.append("%s 땅 %.0f %s: %s %.2f + %s %.2f" % [c[0], side.travel, f[0], f[1], f[4][0], f[2], f[4][1]])
				else:
					seen_blend += 1
					if absf(f[4][1] - f[3]) > 0.001 or f[4][0] != 1.0:
						bad.append("%s 바다 없는 바꾸기 %s 비율 %s 투명도 %s" % [c[0], f[0], f[3], f[4]])
	side.cruise = 0.0
	m.set_process(true)
	print("    바다 낀 바꾸기 프레임 %d, 바다 없는 겹쳐 녹이기 %d" % [seen_sea, seen_blend])
	_check(seen_sea >= 20 and seen_blend >= 20 and bad.is_empty(), "비침 %s" % [bad.slice(0, 6)])


## 그 프레임 산 층 바꾸기에 바다가 끼었나 (먼 마을 층도 같이 따름)
func _sea_pair(fades: Array) -> bool:
	for f: Array in fades:
		if f[0] == "mountain" and f[1] != f[2]:
			return Feel.SIDE_SEA_ART.has(f[1]) != Feel.SIDE_SEA_ART.has(f[2])
	return false


## v11 U76: 땅을 흘려 어촌에 들어가 다 보이는 배 (투명도 1)를 모음
func _boat() -> void:
	m.set_process(false)
	side.cut()
	side.set_state("town", 1.0, 0.5, 20, "drive")
	side.travel = side.travel_at(0)
	side.plan = []
	side.cruise = 300.0
	var seen := []
	var steps := 0
	while seen.size() < 40 and steps < 3000:
		side._process(0.1)
		side.queue_redraw()
		await process_frame
		steps += 1
		for b: Array in side.boats_shown:
			if b[3] == 1.0:
				seen.append(b)
	side.cruise = 0.0
	var still := []
	Prefs.set_value("ui/reduce_motion", true)
	for i in 30:
		side._process(0.1)
		side.queue_redraw()
		await process_frame
		for b: Array in side.boats_shown:
			still.append(b[1].position.y)
	Prefs.set_value("ui/reduce_motion", false)
	m.set_process(true)
	var sea_top := float(side.man["files"]["v3_sea"]["y"])
	var sea_bottom: float = sea_top + side.man["files"]["v3_sea"]["h"]
	var bad := []
	var ys := {}
	for b: Array in seen:
		var r: Rect2 = b[1]
		ys[r.position.y] = true
		if absf(r.position.x - b[2] - Feel.SIDE_SEA_BOATS["v3_sea"][0][1]) > 0.01 or r.position.x - b[2] < 0.0 or r.end.x - b[2] > 480.0 				or r.position.y < sea_top + 16.0 or r.end.y > sea_bottom:
			bad.append("배 %s (조각 왼쪽 %.0f, 바다 y %.0f~%.0f)" % [r, b[2], sea_top, sea_bottom])
	var stills := {}
	for y in still:
		stills[y] = true
	print("    배 %d프레임 y %s, 움직임 줄이기 y %s (%d번)" % [seen.size(), ys.keys(), stills.keys(), still.size()])
	_check(seen.size() >= 40 and bad.is_empty() and ys.size() == 2 and absf(ys.keys().max() - ys.keys().min() - Feel.SIDE_BOAT_BOB_PX) < 0.01
			and still.size() > 0 and stills.size() == 1, "배 %d프레임 %s, 오르내림 %s, 움직임 줄이기 %s" % [seen.size(), bad.slice(0, 4), ys.keys(), stills.keys()])


## main이 진짜로 (바퀴 시계만 넘김): 주유 바퀴 끝 + 짐 싣기
func _no_jump() -> void:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var bad := []
	var rows := []
	for stage in 3:
		s.company_stage = stage
		for k in range(1, stage + 2):
			s.chapter_firsts[k] = { "day": 0, "sales": 0.0, "rival": 0.0 }
		tk.lap_clock = 0.0
		s.fuel_laps = b.fuel_every_laps - 1   # 이번 바퀴 끝 = 주유
		side.cut()
		await _frames(3)
		var lap: float = Trip.lap_seconds(b, s, 0)
		var c := 0.0
		var t_prev: float = side.travel
		var f_prev := _fades(side)
		var biggest := 0.0
		var load_moves := 0.0
		var phase_was := ""
		var steps := []
		var was_inside := false
		for i in roundi(lap / 0.1) + roundi((Feel.SIDE_GAS_SECONDS + Feel.SIDE_GAS_MOVE + 1.0) / 0.1):
			c += 0.1
			if c >= lap - 0.01 and phase_was != "wrap":   # 바퀴 끝 → 다음 바퀴 처음 (주유·짐 싣기)
				tk.lap_clock = lap - 0.01
				await _frames(1)
				t_prev = side.travel
				f_prev = _fades(side)
				tk.lap_cargo = Trip.lap_cargo(b, s, 0)
				tk.lap_delivered = tk.lap_cargo
				m._advance_truck(0, 0.02)
				phase_was = "wrap"
				c = 0.02
			tk.lap_clock = c
			await _frames(1)
			# U89 덧 4 터널 안 그림이 화면을 덮은 프레임 (그 사이 땅·먼 층은 안 보임). 이 확인은 게임 시간을 멈추고 바퀴 시계만 옮겨서 옆 화면 시계 (_t)가 안 가
			# 어두워짐·안 장면이 안 시작함 → 트럭 앞이 터널 기둥 사이 (in_tunnel)인 동안도 덮인 것으로 (진짜 게임에서는 그동안 어두워짐·안 그림. 카메라가 입구 → 출구로 바뀌는 곳)
			var covered: bool = side.inside_look() or side.in_tunnel() or was_inside
			was_inside = side.inside_look() or side.in_tunnel()
			var d := 0.0 if covered else absf(side.travel - t_prev)
			biggest = maxf(biggest, d)
			if Trip.phase(b, s, 0) == "load":
				load_moves += d
			if d > ROAD_JUMP:
				bad.append("%d장 %.1f초 (%s): 땅 %.1f → %.1f" % [stage + 1, c, Trip.phase(b, s, 0), t_prev, side.travel])
			var fnow := _fades(side)
			for k: String in fnow:   # 앞·뒤 그림이 다른 (보이게 바뀌는) 층만
				if not covered and f_prev.has(k) and f_prev[k][0] == fnow[k][0] and f_prev[k][2] and fnow[k][2] and absf(fnow[k][1] - f_prev[k][1]) > FADE_JUMP:
					bad.append("%d장 %.1f초 먼 층 %s 비율 %.2f → %.2f" % [stage + 1, c, k, f_prev[k][1], fnow[k][1]])
			t_prev = side.travel
			f_prev = fnow
		rows.append("%d장 (%s): 가장 큰 한 걸음 %.1f칸, 짐 싣기 동안 움직인 칸 %.0f" % [stage + 1, Trip.route_id(s, 0, b), biggest, load_moves])
	print("    %s" % [rows])
	_check(bad.is_empty(), "%s" % [bad.slice(0, 8)])


## 먼 층 이름 → [앞 그림, 비율, 앞·뒤 그림이 다름]
func _fades(sv) -> Dictionary:
	var out := {}
	for f: Array in sv.fades_shown:
		out[f[0]] = [f[1], f[3], f[1] != f[2]]
	return out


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
