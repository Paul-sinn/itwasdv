## v11 U79 얇은 길 시험판 완료 기준 (docs/PROTOTYPE_V11.md "A10 결정 / U79"). 진짜 게임 화면(main.tscn)의 옆 화면, 같은 땅 자리를 인자 없이 / 얇은 길로 그려 견줌.
## ① 시골·주택가: 길 그림 = 얇은 길 (road_thin·s1_road_thin, 위 끝 205), 집 줄·바탕 조각·문·낱개(고양이·주민 등)가 정확히 SIDE_THIN_DROP(20) 아래,
##    도로 무늬(A7) 0장, 우리 트럭·앞 풀 층은 그대로, 지나가는 차 바퀴 줄 = 우리 바퀴 − 3 (인자 없으면 먼 차선 191)
## ② 사이 구간: 담 끝·초록 표지판(판 자리)도 20 아래 (집 줄과 같이)
## ③ 도시·장거리: 인자가 있어도 조각·무늬·문·지나가는 차 줄이 인자 없을 때와 한 칸도 다르지 않음
## ④ 인자를 안 주면 (기본) 얇은 길이 꺼져 있음 (thin_road = false, 그린 그림에 얇은 길 없음)
## ⑤ 지나가는 차 (자전거·경운기·라이벌): 얇은 길에서 바퀴 바닥 = 우리 바퀴 − SIDE_THIN_PASS_UP, 우리 트럭보다 먼저 그림 (뒤 겹)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_thin_road.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_thin_road.json"
const TEST_SETTINGS := "user://test_thin_road_settings.cfg"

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
	m.set_process(false)
	var arg: bool = side.thin_road
	await _thin_routes()
	_report("① 시골·주택가: 얇은 길 그림 (위 끝 205), 집 줄·바탕·문·낱개 20 아래, 도로 무늬 0, 트럭·앞 풀 그대로, 지나가는 차 줄 = 우리 바퀴 − 3")
	await _gap()
	_report("② 사이 구간 담 끝·표지판도 20 아래")
	await _same_routes()
	_report("③ 도시·장거리: 인자가 있어도 한 칸도 안 바뀜")
	_check(not arg and not Feel.SIDE_THIN_ARG in OS.get_cmdline_args() and not Feel.SIDE_THIN_ARG in OS.get_cmdline_user_args(), "인자 없이 켰는데 thin_road %s" % arg)
	_report("④ 인자를 안 주면 얇은 길이 꺼져 있음 (기본)")
	await _passers()
	_report("⑤ 지나가는 차 3종: 얇은 길 바퀴 줄 = 우리 바퀴 − %d, 우리 트럭 뒤" % Feel.SIDE_THIN_PASS_UP)
	side.thin_road = arg
	m.set_process(true)
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 노선 route, 마을 v (gap = 그 뒤 사이 구간)를 thin으로 한 장 그려 기록
func _shot(route: String, thin: bool, v := 0, gap := false) -> Dictionary:
	side.thin_road = thin
	side.passer = {}
	side.cut()
	side.set_state(route, 1.0, 0.5, 20, "drive")
	var at: float = side.travel_at(v, gap) - (200.0 if gap else 0.0)
	side.travel = at
	side.plan = []
	side.set_state(route, 1.0, 0.5, 20, "drive")   # 물류센터 자리를 이 땅에서 다시 정함 (앞 장면과 상관없이 같게)
	side.travel = at
	side.queue_redraw()
	await process_frame
	return { "pieces": side.pieces_shown.duplicate(true), "doors": side.doors_shown.duplicate(), "marks": side.marks_shown.size(),
		"props": side.props_shown.map(func(p): return [p[0], p[1].position - p[2]]), "caps": side.caps_shown.map(func(c): return [c[0], c[1]]),
		"sign": side.sign_board, "truck": side.truck_rect(), "pass": side.pass_wheel_y(), "fades": side.fades_shown.duplicate(true), "drawn": side.drawn.keys() }


func _thin_routes() -> void:
	for c: Array in [["town", 0], ["town", 1], ["town", 2], ["city", 0]]:
		var a: Dictionary = await _shot(c[0], false, c[1])
		var b: Dictionary = await _shot(c[0], true, c[1])
		var bad := []
		var road_img: String = Feel.SIDE_THIN_ROADS[Feel.SIDE_VILLAGES[Feel.SIDE_ROUTE_VILLAGES[c[0]]["villages"][c[1]]][7]]
		for i in b["pieces"].size():
			var pa: Array = a["pieces"][i]
			var pb: Array = b["pieces"][i]
			var want: Rect2 = pa[3]
			match pb[0]:
				"mid", "row":
					want.position.y += Feel.SIDE_THIN_DROP
					if pb[2] != pa[2]:
						bad.append("%s %d 그림 %s → %s" % [pb[0], pb[1], pa[2], pb[2]])
				"road":
					want = Rect2(want.position.x, Feel.SIDE_THIN_ROAD_Y, want.size.x, 14.0)
					if pb[2] != road_img:
						bad.append("길 그림 %s" % pb[2])
			if pb[3] != want:
				bad.append("%s %d %s: %s (기대 %s)" % [pb[0], pb[1], pb[2], pb[3], want])
		var doors_ok: bool = b["doors"].size() == a["doors"].size() and range(a["doors"].size()).all(func(i): return b["doors"][i] == a["doors"][i] + Vector2(0, Feel.SIDE_THIN_DROP))
		var props_ok: bool = b["props"].size() == a["props"].size() and range(a["props"].size()).all(func(i): return b["props"][i][1] == a["props"][i][1] + Vector2(0, Feel.SIDE_THIN_DROP))
		var front_same: bool = a["pieces"].filter(func(p): return p[0] == "front") == b["pieces"].filter(func(p): return p[0] == "front")
		print("    %s 마을 %d: 조각 %d, 문 %d, 낱개 %d, 무늬 %d → %d, 지나가는 차 줄 %.0f → %.0f, 길 %s" % [c[0], c[1] + 1, b["pieces"].size(), b["doors"].size(), b["props"].size(),
				a["marks"], b["marks"], a["pass"], b["pass"], road_img])
		_check(bad.is_empty() and doors_ok and props_ok and front_same and a["marks"] > 0 and b["marks"] == 0 and b["truck"] == a["truck"]
				and b["pass"] == side.road["wheel_y_own"] - Feel.SIDE_THIN_PASS_UP and a["pass"] == side.road["wheel_y_pass"] - Feel.SIDE_PASS_LIFT
				and b["drawn"].has(side.dir + road_img + ".png") and not a["drawn"].any(func(n): return String(n).contains("_thin")),
				"%s %d: %s 문 %s 낱개 %s 앞 풀 %s 무늬 %d/%d 줄 %s/%s" % [c[0], c[1], bad.slice(0, 4), doors_ok, props_ok, front_same, a["marks"], b["marks"], a["pass"], b["pass"]])


func _gap() -> void:
	var seen_caps := 0
	var seen_signs := 0
	for c: Array in [["town", 0], ["town", 1], ["town", 2], ["city", 0]]:
		var a: Dictionary = await _shot(c[0], false, c[1], true)
		var b: Dictionary = await _shot(c[0], true, c[1], true)
		var caps_ok: bool = b["caps"].size() == a["caps"].size() and range(a["caps"].size()).all(func(i): return b["caps"][i][1] == Rect2(a["caps"][i][1].position + Vector2(0, Feel.SIDE_THIN_DROP), a["caps"][i][1].size))
		var sign_ok: bool = b["sign"] == Rect2(a["sign"].position + Vector2(0, Feel.SIDE_THIN_DROP), a["sign"].size) 				or (not a["sign"].has_area() and not b["sign"].has_area() and side.section(floori(side.travel_at(c[1], true) * side._layer("row")[1] / 480.0))[7])   # v11 U89 터널 이음엔 표지판 없음
		seen_caps += b["caps"].size()
		seen_signs += int(b["sign"].has_area())
		print("    %s 마을 %d 뒤 사이 구간: 담 끝 %s → %s, 표지판 %s → %s" % [c[0], c[1] + 1, a["caps"].map(func(x): return x[1].end.y), b["caps"].map(func(x): return x[1].end.y), a["sign"], b["sign"]])
		_check(caps_ok and sign_ok, "%s %d 담 끝 %s/%s 표지판 %s/%s" % [c[0], c[1], a["caps"], b["caps"], a["sign"], b["sign"]])
	_check(seen_caps >= 2 and seen_signs >= 3, "담 끝 %d개, 표지판 %d개만 봄" % [seen_caps, seen_signs])


func _same_routes() -> void:
	for c: Array in [["downtown", 0, false], ["downtown", 0, true], ["long", 0, false], ["coast", 0, false], ["snow", 0, false]]:
		var a: Dictionary = await _shot(c[0], false, c[1], c[2])
		var b: Dictionary = await _shot(c[0], true, c[1], c[2])
		var same := true
		for k: String in ["pieces", "doors", "marks", "props", "caps", "sign", "truck", "pass", "fades"]:
			if a[k] != b[k]:
				same = false
				print("      %s 다름: %s" % [k, b[k]])
		print("    %s%s: 조각 %d, 무늬 %d, 지나가는 차 줄 %.0f, 같음 %s" % [c[0], " 사이 구간" if c[2] else "", b["pieces"].size(), b["marks"], b["pass"], same])
		_check(same, "%s 인자 있을 때 바뀜" % c[0])


## 지나가는 차를 트럭과 겹친 자리에 두고 그림: passers_shown 바퀴 줄, 그리는 차례 (지나가는 차 → 우리 트럭)
func _passers() -> void:
	for route: String in ["town", "city"]:
		for kind: String in ["bicycle", "cultivator", "rival_truck"]:
			await _shot(route, true)
			side.spawn_passer(kind)
			side.passer["x"] = side.truck_rect().position.x + 10.0
			side.queue_redraw()
			await process_frame
			var p: Array = side.passers_shown[0] if not side.passers_shown.is_empty() else []
			var want: float = side.road["wheel_y_own"] - Feel.SIDE_THIN_PASS_UP
			print("    %s %s: 바퀴 줄 %s (기대 %.0f), 그린 자리 %s" % [route, kind, p[2] if p.size() > 2 else "-", want, p[1] if p.size() > 1 else "-"])
			_check(p.size() == 4 and p[2] == want, "%s %s %s" % [route, kind, p])
	# 그리는 차례: _draw 안에서 지나가는 차가 우리 트럭보다 먼저 (U3 그대로) — 소스에서 확인
	var src := FileAccess.get_file_as_string("res://scripts/ui/side_view.gd")
	var at_pass := src.find("\t\t\t_draw_passer()")
	var at_truck := src.find("\t\t\t_draw_truck(r)")
	_check(at_pass > 0 and at_truck > at_pass, "그리는 차례 지나가는 차 %d 트럭 %d" % [at_pass, at_truck])
	side.passer = {}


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
