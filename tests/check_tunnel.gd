## v11 U89 터널 완료 기준 (docs/PROTOTYPE_V11.md "U89 터널 넣기", A14 조각). 진짜 게임 화면(main.tscn), 옆 화면 (side_view).
## ① 놓는 자리 [초안]: 시골·주택가·도시 = 마을 이음 SIDE_TUNNEL_EVERY번에 한 번 (SIDE_TUNNEL_AT번째, 시골은 읍내 → 어촌), 사이 구간 그림이 없는 장거리 4곳 = 이음마다,
##    노선이 바뀌는 이음 = 늘. 터널 = SIDE_TUNNEL_PIECES조각 사이 구간 (입구 → 출구), 그 조각엔 문 없음
## ② 정차와 안 겹침: 바퀴 끝 물류센터·주유소, 고속도로 서는 곳 조각, 배달 문이 터널 조각에 안 놓임, 터널 안에서는 돌발로도 안 섬 (달리던 빠르기로 지나감)
## ③ 어두워짐: 트럭 앞이 입구 기둥에 닿으면 / 출구 기둥에 닿으면 옆 화면만 SIDE_TUNNEL_DIM_SECONDS 동안 어두워졌다 밝아짐 (가장 진할 때 ≈ SIDE_TUNNEL_DIM, 완전 검정 아님),
##    HUD는 옆 화면 바깥 층이라 그대로
## ④ 움직임 줄이기: 깜빡임 없음 (터널 그림은 그대로)
## ⑤ 그림: 집 줄 입구·출구 + 시골 둘레, 터널 길, 기둥 앞면·걷는 길, 앞 층 노선 그림은 입구~출구 사이를 잘라 냄 (풀끝이 터널 길 위에 안 넘어옴), 터널엔 표지판 없음,
##    출구 기둥이 트럭 옆을 지나면 다음 마을 이름 (sign_passed)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_tunnel.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_tunnel.json"
const TEST_SETTINGS := "user://test_tunnel_settings.cfg"
const ROUTES := ["town", "city", "downtown", "long", "coast", "desert", "snow"]
const CRUISE := 60.0   ## ③ 땅 칸/초 (집 줄)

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
	await _frames(3)
	await Walk.to_drive(self, m)
	await _frames(2)
	_places()
	_report("① 터널 자리: 시골·주택가·도시 = 이음 %d번에 한 번 (%d번째), 장거리 4곳 = 이음마다, 노선이 바뀌는 이음 = 늘, %d조각 (입구 → 출구), 문 없음" % [
			Feel.SIDE_TUNNEL_EVERY, Feel.SIDE_TUNNEL_AT, Feel.SIDE_TUNNEL_PIECES])
	_no_stops()
	_report("② 물류센터·주유소·서는 곳·문이 터널 조각에 안 놓이고, 터널 안에서는 돌발로도 안 섬")
	await _dims()
	_report("③ 트럭 앞이 입구·출구 기둥에 닿으면 옆 화면만 %.1f초 어두워졌다 밝아짐 (가장 진할 때 %.2f), HUD는 그대로" % [Feel.SIDE_TUNNEL_DIM_SECONDS, Feel.SIDE_TUNNEL_DIM])
	await _still()
	_report("④ 움직임 줄이기: 깜빡임 없음, 터널 그림은 그대로")
	await _art()
	_report("⑤ 입구·출구·시골 둘레·터널 길·기둥 앞면, 앞 층 노선 그림은 입구~출구 사이를 잘라 냄, 표지판 없음, 출구를 지나면 다음 마을 이름")
	Prefs.set_value("ui/reduce_motion", false)
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _side():
	return m.town.side


func _w() -> float:
	return _side()._piece_w(_side()._layer("row"))


func _v() -> float:
	return _side()._layer("row")[1]


## 땅을 travel에 붙잡아 둠 (녹화 도우미 cruise를 아주 작게: 게임이 짐 싣는 중이어도 땅을 물류센터로 안 되돌림)
func _hold(travel: float) -> void:
	var side = _side()
	side.cruise = 1.0e-6
	side.travel = travel
	side.plan = []


## 노선 r 한 구간으로 (같은 프레임 안에서만: main이 다음 프레임에 지금 노선으로 되돌림)
func _seg(r: String, switch_at := -1) -> void:
	var side = _side()
	side.segs = [[0, r, -1]]
	if switch_at >= 0:
		side.segs.append([switch_at, "city", side.section(switch_at - 1)[0]])


## 첫 터널 첫 조각 (k0부터 찾음, 없으면 −1)
func _first_tunnel(from := 0) -> int:
	for k in range(from, from + 200):
		var s: Array = _side().section(k)
		if s[1] and s[7] and s[2] == 0:
			return k
	return -1


func _places() -> void:
	var side = _side()
	side.depots.clear()   # 게임이 지금 노선에 놓아 둔 바퀴 끝 물류센터 (다른 노선 조각 번호로 읽지 않게)
	side.gases.clear()
	if not side.has_tunnels():
		_check(false, "터널 그림 (%s·%s)이 없음" % [Feel.SIDE_TUNNEL["in"], Feel.SIDE_TUNNEL["out"]])
		return
	for r: String in ROUTES:
		_seg(r)
		var every: int = side.tunnel_every(r)
		var want_every: int = 1 if not ResourceLoader.exists(Feel.SIDE_DIR + Feel.SIDE_ROUTE_VILLAGES[r]["gap"] + "_row_1.png") else Feel.SIDE_TUNNEL_EVERY
		var gaps := []   # 이음마다 [터널인가, 조각 수]
		var bad := []
		for k in 300:
			var s: Array = side.section(k)
			if not s[1]:
				continue
			if s[2] == 0:
				gaps.append([s[7], s[6]])
			if s[7]:
				var img: String = side._row_piece(k, false)[0]
				var want: String = Feel.SIDE_TUNNEL["in" if s[2] == 0 else ("out" if s[2] == s[6] - 1 else "inside")]
				if img != want or not side.doors(img, 0, side._layer("row")[3]).is_empty() or SideView.piece_kind(img) != "gap":
					bad.append("조각 %d %s (기대 %s, 문 %s)" % [k, img, want, side.doors(img, 0, side._layer("row")[3])])
		for q in gaps.size():
			var tun: bool = want_every > 0 and posmod(q, want_every) == posmod(Feel.SIDE_TUNNEL_AT, want_every)
			if gaps[q][0] != tun or gaps[q][1] != (Feel.SIDE_TUNNEL_PIECES if tun else Feel.SIDE_GAP_PIECES):
				bad.append("이음 %d %s (기대 터널 %s)" % [q, gaps[q], tun])
		print("    %s: 이음 %d번에 한 번 (그림 없는 사이 구간 → 1), 처음 이음들 %s" % [r, every, gaps.slice(0, 6)])
		_check(every == want_every and bad.is_empty() and gaps.size() >= 6, "%s: every %d (기대 %d) %s" % [r, every, want_every, bad.slice(0, 4)])
	# 노선이 바뀌는 이음 (시골 → 주택가)은 늘 터널, 그 뒤 주택가 첫 마을
	_seg("town", 40)
	var a: Array = side.section(40)
	var b: Array = side.section(40 + Feel.SIDE_TUNNEL_PIECES - 1)
	var c: Array = side.section(40 + Feel.SIDE_TUNNEL_PIECES)
	print("    시골 → 주택가 이음: %s → %s → %s" % [a, b, c])
	_check(a[1] and a[7] and a[2] == 0 and a[6] == Feel.SIDE_TUNNEL_PIECES and b[7] and b[2] == Feel.SIDE_TUNNEL_PIECES - 1 and a[5] == "city" and SideView.route_of(a[0]) == "town"
			and not c[1] and c[5] == "city" and c[0] == Feel.SIDE_ROUTE_VILLAGES["city"]["villages"][0],
			"노선 바뀜 이음 %s / %s / %s" % [a, b, c])
	side.cut()


func _no_stops() -> void:
	var side = _side()
	var w := _w()
	var v := _v()
	var center: float = side.truck_rect().get_center().x
	# 바퀴 끝 물류센터·주유소: 터널 앞뒤 어느 자리를 바라도 터널 조각은 고르지 않음
	_seg("town")
	var k0 := _first_tunnel()
	var bad := []
	for want in range(k0 - 1, k0 + Feel.SIDE_TUNNEL_PIECES + 1):
		for gas: bool in [false, true]:
			side.depots.clear()
			side.gases.clear()
			side._place_depot(0.0, (want * w + w / 2.0 - center + Feel.BIG_CANVAS.x / 2.0) / v, -INF, 3.0, gas)
			for k: int in side.depots.keys() + side.gases.keys():
				if side.section(k)[1]:
					bad.append("물류센터 %s 주유소 %s (바란 조각 %d, 터널 %d~)" % [side.depots.keys(), side.gases.keys(), want, k0])
	side.depots.clear()
	side.gases.clear()
	side._depot_g = -1.0
	# 배달 문: 터널 둘레 땅에 문 없음
	var span := [k0 * w / v - Feel.BIG_CANVAS.x, (k0 + Feel.SIDE_TUNNEL_PIECES) * w / v]
	var doors: Array = side.door_travels(span[0], span[1]).filter(func(t): return side.section(floori((t * v + side.door_x()) / w))[1])
	if not doors.is_empty():
		bad.append("터널 조각 문 %s" % [doors])
	# 고속도로 서는 곳 조각
	_seg("long")
	var lk := _first_tunnel()
	side.stops_at.clear()
	for want in range(lk - 2, lk + Feel.SIDE_TUNNEL_PIECES + 2):
		side._place_stop((want * w + 240.0 - side.door_x()) / v, -1.0e9)
	var stop_bad: Array = side.stops_at.keys().filter(func(k): return side.section(k)[1])
	if stop_bad.size() > 0 or side.stops_at.is_empty():
		bad.append("고속도로 서는 곳 %s (터널 %d~)" % [side.stops_at.keys(), lk])
	side.stops_at.clear()
	print("    물류센터·주유소: 터널 %d~%d 앞뒤 바람 → 터널 밖, 서는 곳 %d개 터널 밖" % [k0, k0 + Feel.SIDE_TUNNEL_PIECES - 1, stop_bad.size()])
	# 돌발 정차: 트럭 옆이 터널 조각이면 달리던 빠르기로 지나감, 밖이면 섬
	_seg("town")
	var moved := []
	for inside: bool in [true, false]:
		var at: float = (k0 + (0 if inside else -2)) * w + w * 0.6   # 터널 첫 조각 / 마을 조각 안
		side.cruise = 0.0
		side.travel = (at - side.door_x()) / v
		side._last_travel = side.travel
		side.phase = "incident"
		side._v = 40.0
		var t0: float = side.travel
		side._process(0.1)
		moved.append(side.travel - t0)
	print("    돌발 0.1초: 터널 안 %.1f칸, 밖 %.1f칸 (달리던 40칸/초)" % moved)
	if absf(moved[0] - 4.0) > 0.01 or absf(moved[1]) > 0.001:
		bad.append("돌발 터널 안 %.2f 밖 %.2f" % moved)
	side.cut()
	_check(bad.is_empty(), "%s" % [bad])


## 트럭 앞이 x (집 줄 칸)보다 before칸 앞에 오게 두고 CRUISE로 흘려 frames 동안 [dims_shown 늘어난 것, 가장 진한 dim, dim > 0인 진짜 초, tunnel_dim 그림 프레임 수]
func _cross(x: float, before := 12.0, secs := 1.2) -> Array:
	var side = _side()
	var nose: float = side.truck_rect().end.x
	_hold((x - before - nose) / _v())
	await _frames(2)
	var n0: int = side.dims_shown.size()
	side.cruise = CRUISE / _v()
	var peak := 0.0
	var lit := 0.0
	var drawn := 0
	var t0 := Time.get_ticks_msec()
	var last := t0
	while Time.get_ticks_msec() - t0 < secs * 1000.0:
		await process_frame
		var now := Time.get_ticks_msec()
		var a: float = side.dim_alpha()
		peak = maxf(peak, a)
		if a > 0.0:
			lit += (now - last) / 1000.0
		if side.fx_shown.any(func(f): return f[0] == "tunnel_dim"):
			drawn += 1
		last = now
	side.cruise = 1.0e-6
	return [side.dims_shown.slice(n0).map(func(d): return d[0]), peak, lit, drawn]


func _dims() -> void:
	var side = _side()
	Engine.time_scale = 1.0
	Prefs.set_value("ui/reduce_motion", false)
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	var out: Array = side.portal("out")
	var enter := await _cross(tn[2])
	var leave := await _cross(tn[3] - (float(out[1]) - float(out[0])))
	var hud_ok: bool = side.get_viewport() != m.get_viewport() and m.town.modulate == Color.WHITE and m.town.self_modulate == Color.WHITE
	print("    들어감 %s 가장 진함 %.2f, %.2f초 어두움, 그린 프레임 %d / 나옴 %s %.2f, %.2f초, %d, HUD 따로 %s" % [enter[0], enter[1], enter[2], enter[3],
			leave[0], leave[1], leave[2], leave[3], hud_ok])
	for r: Array in [[enter, [true]], [leave, [false]]]:
		var e: Array = r[0]
		_check(e[0] == r[1] and e[1] >= Feel.SIDE_TUNNEL_DIM * 0.7 and e[1] <= Feel.SIDE_TUNNEL_DIM + 0.0001 and e[1] < 1.0
				and absf(e[2] - Feel.SIDE_TUNNEL_DIM_SECONDS) <= 0.1 and e[3] > 0, "%s: %s" % [r[1], e])
	_check(hud_ok, "옆 화면이 HUD와 같은 층 %s" % [side.get_viewport() == m.get_viewport()])


func _still() -> void:
	var side = _side()
	Prefs.set_value("ui/reduce_motion", true)
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	var enter := await _cross(tn[2], 12.0, 0.8)
	var art: bool = side.tunnels_shown.size() > 0
	Prefs.set_value("ui/reduce_motion", false)
	print("    움직임 줄이기 들어감: 어두워짐 %s 가장 진함 %.2f, 터널 그림 %d개" % [enter[0], enter[1], side.tunnels_shown.size()])
	_check(enter[0].is_empty() and enter[1] == 0.0 and art, "%s 그림 %s" % [enter, art])


func _art() -> void:
	var side = _side()
	var w := _w()
	var v := _v()
	side.cut()
	await _frames(2)
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	_hold(((tn[2] + tn[3]) / 2.0 - 240.0) / v)   # 터널 가운데가 화면 가운데
	side.log = []
	await _frames(2)
	var ops: Array = side.log
	side.log = null
	var shown: Array = side.tunnels_shown.map(func(t): return [t[0], t[2]])
	var rim: String = Feel.SIDE_TUNNEL_RIM["town"]
	var want := [["row", Feel.SIDE_TUNNEL["rim_in"] % rim], ["row", Feel.SIDE_TUNNEL["rim_out"] % rim], ["road", Feel.SIDE_TUNNEL["road_in"]], ["road", Feel.SIDE_TUNNEL["road_out"]],
			["front", Feel.SIDE_TUNNEL["front_in"]], ["front", Feel.SIDE_TUNNEL["front_out"]]]
	var missing := want.filter(func(x): return not shown.has(x))
	var rows: Array = side.pieces_shown.filter(func(p): return p[0] == "row").map(func(p): return p[2])
	# 앞 층 노선 그림 (마을·사이 구간 앞쪽): 입구~출구 사이 [x0, x1)에 통째로 그린 것이 없어야 함 (잘라 그린 것은 있음)
	var x0: float = tn[2] - floorf(side.travel * v)
	var x1: float = tn[3] - floorf(side.travel * v)
	var front_tex := {}
	for nm: String in ["v1_front_1", "v1_front_2", "v2_front_1", "v2_front_2", "v3_front_1", "v3_front_2", Feel.SIDE_GAP_FRONT]:
		if side.tex(nm) != null:
			front_tex[side.tex(nm)] = nm
	var whole: Array = ops.filter(func(o): return o[0] == "tex" and front_tex.has(o[1]) and o[2].position.x < x1 and o[2].end.x > x0)
	var parts: Array = ops.filter(func(o): return o[0] == "tex_part" and front_tex.has(o[1]))
	var into: Array = parts.filter(func(o): return o[2].position.x < x1 - 0.5 and o[2].end.x > x0 + 0.5)
	print("    터널 %d: 화면 x %.0f~%.0f, 집 줄 %s, 덧그림 %s, 앞 층 잘라 그림 %d (안쪽 %d), 통째 %d, 표지판 %d" % [k0, x0, x1, rows, shown, parts.size(), into.size(), whole.size(), side.sign_village])
	_check(missing.is_empty() and rows.has(Feel.SIDE_TUNNEL["in"]) and rows.has(Feel.SIDE_TUNNEL["out"]), "빠진 덧그림 %s, 집 줄 %s" % [missing, rows])
	_check(whole.is_empty() and parts.size() > 0 and into.is_empty(), "앞 층: 통째 %s, 잘라 그림 %d, 안쪽에 그림 %s" % [whole.map(func(o): return front_tex[o[1]]), parts.size(), into.size()])
	_check(side.sign_village == -1, "터널 가운데에 표지판 %d" % side.sign_village)
	# 출구 기둥 오른쪽이 트럭 옆 (door_x)을 지나면 다음 마을 이름 (한 조각보다 작게 움직일 때)
	var passed := []
	var hear := func(vg: int): passed.append(vg)
	side.sign_passed.connect(hear)
	var mark: float = tn[3]
	for d: float in [-6.0, -2.0, 2.0, 6.0]:
		_hold((mark + d - side.door_x()) / v)
		await _frames(1)
	side.sign_passed.disconnect(hear)
	side.cruise = 0.0
	var next: int = side.section(k0)[4]
	print("    출구를 지남: sign_passed %s (기대 %d)" % [passed, next])
	_check(passed == [next], "sign_passed %s (기대 [%d])" % [passed, next])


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
