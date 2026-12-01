## v11 U81 옆 화면 움직임 확인 (화면 없이). 진짜 main을 띄우고 main._process·side._process를 1/60초씩 직접 돌림 (게임 시간 = 진짜 시간, 엔진 프레임은 멈춤).
## ① 주택가에서 보조 트럭을 산 뒤 보는 트럭을 보조 트럭으로 바꾸고 30초: 멈칫 (달리던 땅이 한 프레임 이상 멈췄다가 다시 감) 0번,
##    지나가는 차 화면 빠르기 범위 (앞을 보는 차는 땅보다 빨리 뒤로 안 감, 보조 트럭은 왼쪽으로), 우리가 달리는 동안 방향이 안 뒤집힘
## ② 물류센터·주유소 들어감·나감 (시골 +0·주택가 +0·시골 ×3 뿌리기, 주유 바퀴 포함): 한 걸음(1/60초) 땅 변화 ≤ 달릴 때 상한
##    (흐름 상한 배수 × SIDE_PASS_PX × (1 + SIDE_LEG_FIT)) / 60, 짐 싣기 끝에 트럭 옆 = 물류센터 (주유 바퀴는 짐 싣기가 주유 + 셔터로 옮겨 대기보다 길 때만:
##    v11 C44부터 엔진 출력이 높으면 싣기가 짧아 (+20 3.3초) 주유기 앞에서 바로 떠남)
## ③ 자전거·경운기: 몸 전체 덜컹 없음, ×1로 달릴 때 화면 −15칸/초보다 빨리 뒤로 (거의 멈춰 떨려 보이지 않게), 섰을 때 앞으로
## ④ 동네별 지나가는 차: 주택가·도시에 경운기 없음 (1000번 뽑기), 시골엔 있음
## ⑤ v11 U84 라이벌 트럭 자기 빠르기 = 달리는 땅 × 그 회사 매출 비율 (길 라이벌·넘은 회사 같은 식): 비율 0.5 / 0.9 / 1.5를 ×3 (땅 90칸/초)·×1에서
##    화면 빠르기 부호·크기 (0.5가 0.9보다 느리게 뒤로 가지 않음, 1.5는 앞으로, 우리와 차이 ≥ 화면 너비 ÷ SIDE_PASS_STAY, 땅보다 빨리 뒤로 안 감),
##    v11 U86 들러리: 우리가 서도 라이벌은 안 섬 (섰을 때 화면 빠르기 = 자기 빠르기 > 0 = 앞으로 감), 넘은 회사도 섰을 때 나와 앞으로 가고
##    "○○ 추월! N위" 글은 순위가 오른 때 (town.pend_overtake)
## ⑥ v11 U84 덧 2 주유 바퀴 (시골 +0·주택가 +0·시골 +20): "주유 중" 말풍선·"-N원" 글이 처음 뜨는 프레임에 트럭 가운데 ↔ 주유기 ≤ GAS_NEAR칸,
##    주유 바퀴 다음 바퀴 끝은 주유소가 아님 (fuel_every_laps ≥ 2)
## 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_side_motion.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const MAIN_SCENE := "res://scenes/main.tscn"
const Company = preload("res://scripts/core/company.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_side_motion.json"
const TEST_SETTINGS := "user://test_side_motion_settings.cfg"
const DT := 1.0 / 60.0
const GAS_NEAR := 2.0   ## ⑥ "주유 중"이 뜰 때 트럭 가운데 ↔ 주유기 (화면 칸)

var fails := PackedStringArray()
var checks := 0
var m: Node


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	m = await _launch()
	await _helper_view()
	await _docks()
	await _passer_look()
	_routes()
	_rival_ratio()
	_gas_lap()
	root.remove_child(m)
	m.queue_free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()] if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


func _launch() -> Node:
	Save.delete_file(TEST_SAVE)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)   # 진짜 설정 파일은 안 건드림
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Engine.time_scale = 1.0
	root.size = Vector2i(960, 540)
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	main.now_local_override = 1795000000
	root.add_child(main)
	await _frames(3)
	main.state.quest_index = Quest.count(main.balance)
	main.state.rush_enabled = false
	main.state.rank_best = 1
	Engine.time_scale = 0.0
	main.set_process(false)
	main.town.side.set_process(false)
	await _frames(2)
	return main


## secs초 동안 1/60초씩: [보는 트럭 하는 일, 땅, 지나가는 차 종류 (없으면 ""), 화면 빠르기, 보조 트럭인가, 땅 빠르기 ground_px, 뿌림, 짐 싣기 때 트럭 옆 물류센터]
func _step(secs: float) -> Array:
	var side = m.town.side
	var out := []
	for i in roundi(secs / DT):
		m._process(DT)
		side._process(DT)
		var p: Dictionary = side.passer
		var row: Array = side._layer("row")
		var w: float = side._piece_w(row)
		out.append([side.phase, side.travel, "" if p.is_empty() else p["kind"], 0.0 if p.is_empty() else p["v"], false if p.is_empty() else p["helper"],
				side.ground_px(), side.spray, side.depots.has(floori((floorf(side.travel * row[1]) + side.door_x()) / w)), side.travel - side._dock_t, side._gas_now.duplicate(),
				[side.travel, floori((floorf(side.travel * row[1]) + side.door_x()) / w), side.depots.keys(), side.gases.keys(), side._gas, side._depot_t, side._dock_t, side.fuel_next],
				side.gas_done_at() if side._gas_now.size() > 5 and side._gas_now[3] else 0.0, side.skips_shown.size() + (1 if side.inside_look() else 0) * 1000])   # [12] U89 덧 4 건너뜀·안 그림 (화면이 덮임)
	return out


## 한 걸음 땅 변화 상한 = 달릴 때 가장 빠른 계획 (흐름 상한 배수 × SIDE_PASS_PX × (1 + SIDE_LEG_FIT)) 한 프레임 몫
func _cap_step() -> float:
	return Feel.ROAD_FLOW_CAP * Feel.SIDE_PASS_PX * (1.0 + Feel.SIDE_LEG_FIT) * DT + 0.01


## ① 주택가 + 보조 트럭 → 보조 트럭 보기 30초
func _helper_view() -> void:
	var b = m.balance
	var s = m.state
	s.money = b.agency_price
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: 시골 1위 (창업 조건)
	Company.found(b, s)
	s.money = 1e12
	await _frames(1)
	m._on_helper_buy_pressed()
	m._process(DT)
	m._pick_vehicle(1)
	_step(b.load_seconds * b.routes["city"]["stops_mult"] + 5.0)   # 보조 트럭 (+0) 첫 짐 싣기 (주택가 = 싣기 × 집 수 배, v11 C46 60초)를 지나 달리기 시작
	var fr := _step(30.0)
	var halts := 0      # 달리던 땅이 멈춘 프레임 묶음 수 (짐 싣기 빼고)
	var moving := false
	var flips := 0
	var last_sign := 0.0
	var vmin := INF
	var vmax := -INF
	var bad := []
	for i in range(1, fr.size()):
		var dx: float = fr[i][1] - fr[i - 1][1]
		if fr[i][0] != "load":
			if moving and dx < 0.05:
				halts += 1
			moving = dx >= 0.05
		else:
			moving = false
		if fr[i][2] != "" and fr[i][2] == fr[i - 1][2]:
			var v: float = fr[i][3]
			vmin = minf(vmin, v)
			vmax = maxf(vmax, v)
			if not fr[i][4] and v < -fr[i][5] - 0.01:
				bad.append("%s 화면 %.1f < −땅 %.1f" % [fr[i][2], v, fr[i][5]])
			if fr[i][4] and v + fr[i][5] > 0.01:
				bad.append("보조 트럭이 앞으로 %.1f" % v)
			if fr[i][0] != "load" and fr[i - 1][0] != "load":
				if last_sign != 0.0 and signf(v) != last_sign:
					flips += 1
				last_sign = signf(v)
		else:
			last_sign = 0.0
	var drive := fr.filter(func(f): return f[0] != "load").size()
	_report(m.town.view_truck == 1 and s.trucks.size() == 2 and drive > 600 and halts == 0 and flips == 0 and bad.is_empty() and fr.any(func(f): return f[6]),
			"① 주택가 보조 트럭 보기 30초: 멈칫 %d번 (달린 프레임 %d), 지나가는 차 화면 빠르기 %.1f ~ %.1f칸/초, 달리는 동안 방향 뒤집힘 %d번, 짧은 구간 뿌림 %s %s" % [
			halts, drive, vmin, vmax, flips, fr.any(func(f): return f[6]), bad.slice(0, 3)])
	m._pick_vehicle(0)


## ② 물류센터·주유소 들어감·나감: 바퀴 처음부터 바퀴 끝 짐 싣기 + 떠나서 3초까지 한 걸음 땅 변화
func _docks() -> void:
	var b = m.balance
	var s = m.state
	var rows := []
	var bad := []
	var cap := _cap_step()
	for c: Array in [["town", 0, false], ["town", 0, true], ["city", 0, true], ["town", 20, true]]:   # [장, 단계, 주유 바퀴]
		s.company_stage = GameState.SOLO if c[0] == "town" else GameState.AGENCY
		var tk = s.truck(0)
		tk.star = c[1]
		tk.lap_chain = PackedByteArray()
		tk.lap_delay = 0.0
		s.fuel_laps = b.fuel_every_laps - 1 if c[2] else 0
		s.fuel_due = 100 if c[2] else 0
		tk.lap_clock = 0.0
		while Trip.phase(b, s, 0) == "load":   # 짐 싣기 끝 = 이번 바퀴 처음부터 (물류센터·주유소를 바퀴 끝에 놓음)
			tk.lap_clock += 0.1
		m._pick_vehicle(0)
		m.town.side.cut()
		var fr := _step(Trip.lap_seconds(b, s, 0) + 3.0)   # 한 바퀴 + 바퀴 끝 짐 싣기 + 떠나서 3초
		var worst := 0.0
		var loads := 0
		var at_dock := false
		var gas_done := 0.0   # 주유 바퀴: 주유 + 셔터로 옮겨 대기가 끝나는 짐 싣기 초
		for i in range(1, fr.size()):
			if fr[i][12] == fr[i - 1][12] and fr[i][12] < 1000:   # U89 덧 4 터널 안 그림이 덮은 동안·출구로 건너뛴 프레임은 빼고 (안 보임)
				worst = maxf(worst, absf(fr[i][1] - fr[i - 1][1]))
			if fr[i][0] == "load":
				loads += 1
				gas_done = maxf(gas_done, fr[i][11])
				if i + 1 < fr.size() and fr[i + 1][0] != "load":
					at_dock = fr[i][7]   # 짐 싣기 마지막 프레임 = 옮겨 대기 뒤
					if not at_dock:
						print("    %s 짐 싣기 끝: 옮겨 대기 %s, [땅, 조각, 물류센터, 주유소, 주유, 주유기, 셔터, 다음 주유] %s" % [c, fr[i][9], fr[i][10]])
		var short: bool = loads * DT < gas_done   # 싣기가 주유 + 옮겨 대기보다 짧음 → 셔터까지 못 감 (그 자리에서 다음 바퀴)
		rows.append("%s +%d%s: 한 걸음 가장 큰 %.2f칸 (상한 %.2f), 싣기 %d프레임, 끝에 셔터 앞 %s%s" % [c[0], c[1], " 주유" if c[2] else "", worst, cap, loads, at_dock,
				" (싣기 %.1f초 < 주유·옮겨 대기 %.1f초)" % [loads * DT, gas_done] if short else ""])
		if worst > cap or loads == 0 or not (at_dock or short):
			bad.append(rows[-1])
	s.company_stage = GameState.SOLO
	s.truck(0).star = 0
	_report(bad.is_empty(), "② 물류센터·주유소 들어감·나감: 한 걸음(1/60초) 땅 변화 ≤ 달릴 때 상한, 짐 싣기 끝에 셔터 앞 %s %s" % [rows, bad])


## ③ 자전거·경운기: 덜컹 없음, ×1 달릴 때 뚜렷이 뒤로, 섰을 때 앞으로
func _passer_look() -> void:
	var side = m.town.side
	var rows := []
	var ok := true
	for kind: String in Feel.SIDE_SELF_PASSERS:
		side.set_state("town", 1.0, 0.3, 20, "drive")
		var run: float = side.passer_speed(kind)
		side.set_state("town", 1.0, 1.0, 20, "stop")
		var stand: float = side.passer_speed(kind)
		side.spawn_passer(kind)
		side.passer["x"] = 200.0
		var bob := false
		for i in 20:
			side._t += 0.05
			side.queue_redraw()
			await _frames(1)
			bob = bob or side.fx_shown.any(func(f): return f[0] == "bob")
		rows.append("%s ×1 달림 %.1f / 섬 %.1f칸/초, 덜컹 %s" % [kind, run, stand, bob])
		ok = ok and run < -15.0 and stand > 0.0 and not bob
	side.passer = {}
	_report(ok, "③ 자전거·경운기: 몸 덜컹 없음, ×1로 달릴 때 −15칸/초보다 빨리 뒤로, 섰을 때 앞으로 %s" % [rows])


## ④ 동네별: 주택가·도시 경운기 없음, 시골 있음
func _routes() -> void:
	var side = m.town.side
	var seen := {}
	for r: String in ["town", "city", "downtown"]:
		side.route_now = r
		var kinds := {}
		for i in 1000:
			kinds[side.pick_passer()[0]] = true
		seen[r] = kinds.keys()
	side.route_now = "town"
	_report(seen["town"].has("cultivator") and not seen["city"].has("cultivator") and not seen["downtown"].has("cultivator") and seen["city"].has("bicycle"),
			"④ 동네별 지나가는 차 (1000번): %s" % [seen])


## ⑥ 주유 바퀴: "주유 중"이 뜨는 프레임에 주유기 앞, 다음 바퀴는 주유소 없음
func _gas_lap() -> void:
	var b = m.balance
	var s = m.state
	var side = m.town.side
	var rows := []
	var bad := []
	for c: Array in [["town", 0], ["city", 0], ["town", 20]]:
		s.company_stage = GameState.SOLO if c[0] == "town" else GameState.AGENCY
		var tk = s.truck(0)
		tk.star = c[1]
		tk.lap_chain = PackedByteArray()
		tk.lap_delay = 0.0
		s.fuel_laps = b.fuel_every_laps - 1
		s.fuel_due = 100
		tk.lap_clock = 0.0
		while Trip.phase(b, s, 0) == "load":
			tk.lap_clock += 0.1
		if b.fuel_every_laps < 2:   # v11 U92 한 바퀴 3배: 바퀴 끝 복귀 길 (마지막 서는 곳 뒤)부터 (처음부터면 +0 시골 한 바퀴 360초 = 2만 프레임이 넘어 시간 초과). 이번 바퀴 배송은 다 한 것으로
			var cc: float = Trip.lap_seconds(b, s, 0) - 0.01
			tk.lap_clock = cc
			while cc > 0.0 and Trip.phase(b, s, 0) == "drive":
				cc -= 0.05
				tk.lap_clock = cc
			tk.lap_clock = cc + 0.06
			tk.lap_cargo = Trip.lap_cargo(b, s, 0)
			tk.lap_delivered = tk.lap_cargo
		m._pick_vehicle(0)
		side.cut()
		var n0: int = m.town.fuel_shown.size()
		var seen := -1.0   # "주유 중"·"-N원"이 처음 뜬 프레임의 트럭 가운데 ↔ 주유기 칸
		var at := ""
		var next_gas := false   # 주유 바퀴 다음 바퀴 끝이 주유소
		var left := false
		for i in roundi((Trip.lap_seconds(b, s, 0) * 2.0 + 3.0) / DT):
			m._process(DT)
			side._process(DT)
			var v: float = side._layer("row")[1]
			var shown: bool = m.town._bubble.visible and m.town._bubble.text == tr("DRIVE_FUEL_BUBBLE") and m.town._fuel_text == ""   # "-N원"은 말풍선이 뜨는 프레임에 같이
			if shown and seen < 0.0:
				var pump: float = side._gas_now[1] if side._gas_now.size() > 3 and side._gas_now[3] else INF
				seen = absf(side.travel - pump) * v
				at = "%s 바퀴 시계 %.2f" % [side.phase, tk.lap_clock]
			if seen >= 0.0 and side.phase != "load":
				left = true
				if b.fuel_every_laps < 2:   # 매 바퀴 주유면 "다음 바퀴는 주유소 없음"은 안 봄 → 떠나면 끝
					break
			if left and side.phase == "load":   # 다음 바퀴 끝에 닿음
				break
			if left:
				next_gas = next_gas or side._gas
		rows.append("%s +%d: 주유 글 때 주유기까지 %.1f칸 (%s), 다음 바퀴 주유소 %s" % [c[0], c[1], seen, at, next_gas])
		var fuels: int = m.town.fuel_shown.size() - n0   # v11 U92 C46 매 바퀴 주유면 다음 바퀴 끝 주유 글도 뜰 수 있음
		if seen < 0.0 or seen > GAS_NEAR or (next_gas and b.fuel_every_laps >= 2) or fuels < 1 or fuels > (1 if b.fuel_every_laps >= 2 else 2):
			bad.append(rows[-1])
	s.company_stage = GameState.SOLO
	s.truck(0).star = 0
	s.fuel_laps = 0
	s.fuel_due = 0
	_report(bad.is_empty(), "⑥ 주유 바퀴: \"주유 중\"·\"-N원\"이 뜨는 프레임에 트럭 가운데 ↔ 주유기 ≤ %.0f칸, 다음 바퀴는 주유소 없음 %s %s" % [GAS_NEAR, rows, bad])


## ⑤ 라이벌 트럭 빠르기 = 그 회사 매출 비율
func _rival_ratio() -> void:
	var side = m.town.side
	var keep: Dictionary = side.road_rival
	var gap: float = Feel.BIG_CANVAS.x / Feel.SIDE_PASS_STAY
	var rows := []
	var bad := []
	for mult: float in [3.0, 1.0]:
		var drive: float = minf(mult, Feel.ROAD_FLOW_CAP) * Feel.SIDE_PASS_PX
		var v := {}
		for r: float in [0.5, 0.9, 1.5]:
			side.set_state("town", mult, 0.3, 20, "drive")
			side.road_rival = { "name": "x", "logo": -1, "ratio": r }
			var own: float = drive * r
			if absf(own - drive) < gap:
				own = drive + (gap if own >= drive else -gap)
			var want: float = maxf(own, 0.0) - drive
			v[r] = side.passer_speed("rival_truck")
			var as_pass: float = side.passer_speed("rival_truck", false, { "name": "y", "logo": -1, "rank": 3, "ratio": r })
			side.set_state("town", mult, 1.0, 20, "stop")
			var stand: float = side.passer_speed("rival_truck")
			rows.append("×%s 비율 %s: 달림 %.1f / 섬 %.1f칸/초" % [mult, r, v[r], stand])   # ×3은 U10 뿌리기라 서는 곳에서도 달림
			if absf(v[r] - want) > 0.01 or absf(as_pass - v[r]) > 0.01 or v[r] < -drive - 0.01 or (mult < Feel.SIDE_SPRAY_MULT and not (stand > 0.0 and absf(stand - (want + drive)) < 0.01)) or (r != 0.9 and mult == 3.0 and absf(v[r] - drive * (r - 1.0)) > 0.01):
				bad.append("×%s 비율 %s: %.1f (기대 %.1f) 넘은 회사 %.1f 섬 %.1f" % [mult, r, v[r], want, as_pass, stand])
		if not (v[0.5] <= v[0.9] and v[0.9] < 0.0 and v[1.5] > 0.0 and absf(v[0.9]) >= minf(gap, drive) - 0.01):
			bad.append("×%s 부호·크기 %s" % [mult, v])
	# 넘은 회사: 우리가 서 있어도 나와서 자기 빠르기로 앞으로 감 (들러리), "추월!" 글은 순위가 오른 때
	var o := { "name": "y", "logo": -1, "rank": 3, "ratio": 0.95 }
	side.passer = {}
	side.overtake = o
	side.set_state("town", 1.0, 1.0, 20, "stop")
	side._pass_wait = 0.01
	side._move_passer(0.1)
	var x0: float = side.passer.get("x", INF)
	side._move_passer(0.5)
	var forward: bool = side.passer.get("pass", {}) == o and side.passer["v"] > 0.0 and side.passer["x"] > x0 and side.kick_left == 0.0
	var p0: int = m.town.passes_shown.size()
	m.town.pend_overtake(o)
	var text_now: bool = m.town.passes_shown.slice(p0) == [tr("DRIVE_OVERTAKE") % ["y", 3]]
	m.town._overtake = {}
	side.passer = {}
	side.overtake = {}
	side.road_rival = keep
	if not (forward and text_now):
		bad.append("넘은 회사: 섰을 때 나와 앞으로 %s, 순위가 오른 때 글 %s" % [forward, text_now])
	print("    %s" % [rows])
	_report(bad.is_empty(), "⑤ 라이벌 트럭 빠르기 = 달리는 땅 × 그 회사 매출 비율 (0.5 / 0.9 / 1.5, 머무는 시간 상한 %.0f초 = 차이 ≥ %.1f칸/초) %s" % [Feel.SIDE_PASS_STAY, gap, bad])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
