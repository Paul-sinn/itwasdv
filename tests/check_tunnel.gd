## v11 U89 터널 완료 기준 (docs/PROTOTYPE_V11.md "U89 터널 넣기", A14 조각). 진짜 게임 화면(main.tscn), 옆 화면 (side_view).
## ① 놓는 자리 [초안, U89 덧 3 사용자: 시골·장거리만]: 시골 = 마을 이음 SIDE_TUNNEL_EVERY번에 한 번 (SIDE_TUNNEL_AT번째, 읍내 → 어촌), 사이 구간 그림이 없는 장거리 4곳 = 이음마다,
##    주택가·도시 = 없음, 노선이 바뀌는 이음 = 한쪽이 시골·장거리면 늘 (그림은 그쪽 것), 주택가 ↔ 도시는 보통 사이 구간.
##    터널 = SIDE_TUNNEL_PIECES조각 사이 구간 (입구 → 출구), 그 조각엔 문 없음, 사막·설산은 그 언덕 그림 (A14c)
## ② 정차와 안 겹침: 바퀴 끝 물류센터·주유소, 고속도로 서는 곳 조각, 배달 문이 터널 조각에 안 놓임, 터널 안에서는 돌발로도 안 섬 (달리던 빠르기로 지나감)
##    U89 덧: 이어 달린 바퀴 끝 물류센터를 ±12% 안에 못 맞추게 막는 화면 밖 앞 터널은 보통 이음으로 (조각 수 그대로, 앞 마을이 길어짐), 보이는 터널·첫 바퀴는 그대로
## ③ 어두워짐: 트럭 앞이 입구 기둥에 닿으면 / 출구 기둥에 닿으면 옆 화면만 SIDE_TUNNEL_DIM_SECONDS 동안 어두워졌다 밝아짐 (가장 진할 때 ≈ SIDE_TUNNEL_DIM, 완전 검정 아님),
##    HUD는 옆 화면 바깥 층이라 그대로. U89 덧: 가장 진할 즈음 한 번 터널 안 그림 ↔ 바깥 그림으로 바뀜 (inside_look)
## ④ 움직임 줄이기: 깜빡임 없음, 안 그림으로는 바로 바뀜
## ⑤ 그림 (U89 덧 A14b 둥근 입구): 바깥 = 집 줄 입구·출구 + 시골 둘레, 입구·출구 길, 입구 기둥·산 앞면·출구 기둥 (트럭보다 나중에 그려 트럭이 기둥 뒤로),
##    앞 층 노선 그림은 머리벽 사이를 잘라 냄, 안 = 화면 전체가 tunnel_inside·tunnel_road·tunnel_front (산 앞면 없음), 터널엔 표지판 없음,
##    출구 머리벽 끝이 트럭 옆을 지나면 다음 마을 이름 (sign_passed)
## ⑥ U89 덧 4 연출: 입구 조각이 화면에 다 들어오면 그림 땅 (카메라)이 부드럽게 멈추고 (입구 조각 = 화면 0~480) 트럭만 달려 기둥 뒤로 →
##    어두워짐 → 안 장면 SIDE_TUNNEL_INSIDE_SECONDS초 (흐름 배수와 상관없이: 빠르면 출구 앞에 땅을 붙잡음) → 어두워짐 가장 진할 때 땅을 출구로 건너뜀 (트럭 앞 = 출구 구멍 왼쪽, 기둥 뒤) →
##    출구 조각이 서 있는 화면에서 트럭이 나와 평소 자리에 오면 카메라가 다시 따라감. 산 앞면 (가운데 조각)은 안 그림. 건너뛴 뒤 물류센터는 화면 밖 앞에서 다시 맞춤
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
const CRUISE_SCENE := 90.0   ## ⑥ U89 덧 4 땅 칸/초 (흐름 3배)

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
	_report("① 터널 자리 (U89 덧 3): 시골 = 이음 %d번에 한 번 (%d번째), 장거리 4곳 = 이음마다, 주택가·도시 = 없음, 노선이 바뀌는 이음 = 한쪽이 시골·장거리면 늘 (그쪽 그림), %d조각, 문 없음, 사막·설산은 그 언덕" % [
			Feel.SIDE_TUNNEL_EVERY, Feel.SIDE_TUNNEL_AT, Feel.SIDE_TUNNEL_PIECES])
	_no_stops()
	_report("② 물류센터·주유소·서는 곳·문이 터널 조각에 안 놓이고, 터널 안에서는 돌발로도 안 섬, 바퀴 끝이 터널에 막히면 화면 밖 그 터널만 보통 이음으로")
	await _dims()
	_report("③ 트럭 앞이 입구·출구 기둥에 닿으면 옆 화면만 %.1f초 어두워졌다 밝아지고 가장 진할 즈음 안 ↔ 바깥 그림 (가장 진할 때 %.2f), HUD는 그대로" % [Feel.SIDE_TUNNEL_DIM_SECONDS, Feel.SIDE_TUNNEL_DIM])
	await _still()
	_report("④ 움직임 줄이기: 깜빡임 없음, 안 그림으로 바로")
	await _art()
	_report("⑤ 바깥: 입구·출구·시골 둘레·길·기둥 (트럭이 기둥 뒤, U89 덧 4 산 앞면 없음, 카메라가 입구·출구 조각에 섬), 앞 층 노선 그림은 머리벽 사이를 잘라 냄 / 안: 화면 전체 터널 안 그림, 표지판 없음, 출구를 지나면 다음 마을 이름, 사막 = 모래 언덕")
	await _scene()
	_report("⑥ U89 덧 4 연출: 입구에서 카메라 멈춤 → 트럭만 구멍으로 → 안 %.0f초 (흐름과 상관없이) → 가장 어두울 때 땅을 출구로 건너뜀 → 출구에 서 있다가 트럭이 평소 자리에 오면 다시 따라감" % Feel.SIDE_TUNNEL_INSIDE_SECONDS)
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


## U89 덧 땅을 travel로 옮기고 그 자리 안·바깥 그림을 바로 (어두워짐 없이: cut과 같음)
func _jump(travel: float) -> void:
	_hold(travel)
	_side()._tunnel_known = false
	_side()._dim_at = -100.0
	_side()._tc_k0 = -1   # U89 덧 4 안 장면 시계·붙잡기도 (cut과 같음)
	_side()._tc_out = -1
	_side()._tc_skip = false
	_side()._hold_debt = 0.0
	_side()._stop_k0 = -1   # 다듬기 26 카메라가 멈출 자리도 다시 (cut과 같음)


## 노선 r 한 구간으로 (같은 프레임 안에서만: main이 다음 프레임에 지금 노선으로 되돌림)
func _seg(r: String, switch_at := -1, to := "city") -> void:
	var side = _side()
	side.segs = [[0, r, -1]]
	side._no_tunnel.clear()   # U89 덧 게임이 물류센터 자리 때문에 뺀 터널 (다른 구간 것)
	if switch_at >= 0:
		side.segs.append([switch_at, to, side.section(switch_at - 1)[0]])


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
		var want_every: int = 0 if not Feel.SIDE_TUNNEL_ROUTES.has(r) else 1 if not ResourceLoader.exists(Feel.SIDE_DIR + Feel.SIDE_ROUTE_VILLAGES[r]["gap"] + "_row_1.png") else Feel.SIDE_TUNNEL_EVERY   # U89 덧 3 주택가·도시 0
		var theme: String = Feel.SIDE_TUNNEL_THEME.get(r, "")   # U89 덧 A14c 사막·설산 언덕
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
				if theme != "" and (s[2] == 0 or s[2] == s[6] - 1):
					want = want.replace("tunnel_", "tunnel_%s_" % theme)
				if img != want or not side.doors(img, 0, side._layer("row")[3]).is_empty() or SideView.piece_kind(img) != "gap":
					bad.append("조각 %d %s (기대 %s, 문 %s)" % [k, img, want, side.doors(img, 0, side._layer("row")[3])])
		for q in gaps.size():
			var tun: bool = want_every > 0 and posmod(q, want_every) == posmod(Feel.SIDE_TUNNEL_AT, want_every)
			if gaps[q][0] != tun or gaps[q][1] != (Feel.SIDE_TUNNEL_PIECES if tun else Feel.SIDE_GAP_PIECES):
				bad.append("이음 %d %s (기대 터널 %s)" % [q, gaps[q], tun])
		print("    %s: 이음 %d번에 한 번 (그림 없는 사이 구간 → 1), 처음 이음들 %s" % [r, every, gaps.slice(0, 6)])
		_check(every == want_every and bad.is_empty() and gaps.size() >= 6, "%s: every %d (기대 %d) %s" % [r, every, want_every, bad.slice(0, 4)])
	# 노선이 바뀌는 이음 (시골 → 주택가)은 늘 터널, 그 뒤 주택가 첫 마을. U89 덧 3 그림은 시골 쪽 (출구도 시골 둘레·풀 언덕)
	_seg("town", 40)
	var a: Array = side.section(40)
	var b: Array = side.section(40 + Feel.SIDE_TUNNEL_PIECES - 1)
	var c: Array = side.section(40 + Feel.SIDE_TUNNEL_PIECES)
	print("    시골 → 주택가 이음: %s → %s → %s, 출구 노선 그림 %s" % [a, b, c, side.tunnel_route(b, "out")])
	_check(a[1] and a[7] and a[2] == 0 and a[6] == Feel.SIDE_TUNNEL_PIECES and b[7] and b[2] == Feel.SIDE_TUNNEL_PIECES - 1 and a[5] == "city" and SideView.route_of(a[0]) == "town"
			and not c[1] and c[5] == "city" and c[0] == Feel.SIDE_ROUTE_VILLAGES["city"]["villages"][0] and side.tunnel_route(b, "out") == "town"
			and side._row_piece(40 + Feel.SIDE_TUNNEL_PIECES - 1, false)[0] == Feel.SIDE_TUNNEL["out"],
			"노선 바뀜 이음 %s / %s / %s, 출구 그림 노선 %s" % [a, b, c, side.tunnel_route(b, "out")])
	# U89 덧 3: 주택가 → 도시는 보통 사이 구간, 도시 → 사막 (장거리)은 터널이고 입구도 사막 언덕
	_seg("city", 40, "downtown")
	var d: Array = side.section(40)
	_seg("downtown", 40, "desert")
	var e: Array = side.section(40)
	var e_in: String = side._row_piece(40, false)[0]
	print("    주택가 → 도시 이음: %s / 도시 → 사막 이음: %s 입구 %s" % [d, e, e_in])
	_check(d[1] and not d[7] and d[6] == Feel.SIDE_GAP_PIECES and e[1] and e[7] and e[6] == Feel.SIDE_TUNNEL_PIECES and e_in == "tunnel_desert_in",
			"주택가 → 도시 %s, 도시 → 사막 %s %s" % [d, e, e_in])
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
	# U89 덧: 이어 달린 바퀴 끝 (짧은 바퀴 3570칸 = C46 전 시골, ±12%)이 3조각 터널 가운데면 화면 밖 앞 그 터널만 보통 이음으로 (조각 수 그대로 → 뒤 조각 번호 그대로),
	# 바뀐 이음 앞 마을이 그만큼 길고, 물류센터는 ±12% 안. 터널 입구가 화면에 보이면 안 바꿈, 켤 때·땅을 옮긴 뒤 첫 바퀴 (지난 물류센터 없음)도 안 바꿈
	var lap := 3570.0   # 빼기 경로를 보는 짧은 바퀴 (v11 U92 한 바퀴 3배 = 10710칸이면 ±12% = 1285칸이라 3조각 터널은 안 빼고도 맞음 → 빼기는 주택가·짧은 바퀴 몫)
	var after: Array = side.section(k0 + Feel.SIDE_TUNNEL_PIECES + 2)
	var x: float = (k0 * w + w * Feel.SIDE_TUNNEL_PIECES / 2.0 - center) / v   # 트럭 가운데가 터널 가운데에 오는 땅
	var drop := []
	for c: Array in [["밖", x - lap / v, 0.0], ["보임", (k0 * w - 100.0) / v, 0.0], ["처음", x - lap / v, -1.0]]:
		side._no_tunnel.clear()
		side.depots.clear()
		side.travel = c[1]
		side._depot_g = c[2]
		side._place_depot(1.0, x, x - lap / v, 3.0)
		var s0: Array = side.section(k0)
		var dk: int = side.depots.keys()[0] if not side.depots.is_empty() else -1
		var r: float = (side._depot_t - (x - lap / v)) / (lap / v)
		drop.append([c[0], side._no_tunnel.size(), s0[7], s0[8] if not s0[1] else -1, dk, snappedf(r, 0.001), side.section(k0 + Feel.SIDE_TUNNEL_PIECES + 2) == after])
	print("    바퀴 끝이 터널 가운데: %s ([경우, 뺀 터널 수, 그 자리 터널인가, 앞 마을 조각 수, 물류센터 조각, 바퀴 길이 비율, 뒤 조각 그대로])" % [drop])
	if not (drop[0][1] == 1 and not drop[0][2] and drop[0][3] == Feel.SIDE_VILLAGE_PIECES + Feel.SIDE_TUNNEL_PIECES - Feel.SIDE_GAP_PIECES and absf(drop[0][5] - 1.0) <= Feel.SIDE_LEG_FIT * 0.8 + 0.001 and drop[0][6]
			and drop[1][1] == 0 and drop[1][2] and drop[2][1] == 0 and drop[2][2]):
		bad.append("터널 빼기 %s" % [drop])
	side._no_tunnel.clear()
	side.depots.clear()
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


## 트럭 앞이 x (집 줄 칸)보다 before칸 앞에 오게 두고 CRUISE로 흘려 frames 동안 [dims_shown 늘어난 것, 가장 진한 dim, dim > 0인 진짜 초, tunnel_dim 그림 프레임 수,
## U89 덧 안 ↔ 바깥 그림이 바뀐 것 [[안인가, 그때 dim]…]]
func _cross(x: float, before := 12.0, secs := Feel.SIDE_TUNNEL_DIM_SECONDS + 0.9, expire := false) -> Array:
	var side = _side()
	var nose: float = side.truck_rect().end.x
	_hold((x - before - nose) / _v())
	await _frames(2)
	if expire:   # U89 덧 4 나오는 것은 땅이 아니라 안 장면 시간 (SIDE_TUNNEL_INSIDE_SECONDS)이 다 될 때 → 다 된 것으로
		side._tc_in = side._t - Feel.SIDE_TUNNEL_INSIDE_SECONDS
	var n0: int = side.dims_shown.size()
	side.cruise = CRUISE / _v()
	var peak := 0.0
	var lit := 0.0
	var drawn := 0
	var flips := []
	var look: bool = side.inside_look()
	var t0 := Time.get_ticks_msec()
	var last := t0
	while Time.get_ticks_msec() - t0 < secs * 1000.0:
		await process_frame
		var now := Time.get_ticks_msec()
		var a: float = side.dim_alpha()
		if side.inside_look() != look:
			look = not look
			flips.append([look, snappedf(a, 0.01)])
		peak = maxf(peak, a)
		if a > 0.0:
			lit += (now - last) / 1000.0
		if side.fx_shown.any(func(f): return f[0] == "tunnel_dim"):
			drawn += 1
		last = now
	side.cruise = 1.0e-6
	return [side.dims_shown.slice(n0).map(func(d): return d[0]), peak, lit, drawn, flips]


func _dims() -> void:
	var side = _side()
	Engine.time_scale = 1.0
	Prefs.set_value("ui/reduce_motion", false)
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	var enter := await _cross(tn[6])   # 입구 기둥 왼쪽
	var leave := await _cross((tn[0] + tn[1] - 1) * _w(), 12.0, Feel.SIDE_TUNNEL_DIM_SECONDS + 0.9, true)   # 출구 조각 처음 앞 (U89 덧 4 안 장면 시간이 다 됨)
	var hud_ok: bool = side.get_viewport() != m.get_viewport() and m.town.modulate == Color.WHITE and m.town.self_modulate == Color.WHITE
	print("    들어감 %s 가장 진함 %.2f, %.2f초 어두움, 그린 프레임 %d, 안 그림 바뀜 %s / 나옴 %s %.2f, %.2f초, %d, %s, HUD 따로 %s" % [enter[0], enter[1], enter[2], enter[3], enter[4],
			leave[0], leave[1], leave[2], leave[3], leave[4], hud_ok])
	for r: Array in [[enter, [true]], [leave, [false]]]:
		var e: Array = r[0]
		_check(e[0] == r[1] and e[1] >= Feel.SIDE_TUNNEL_DIM * 0.7 and e[1] <= Feel.SIDE_TUNNEL_DIM + 0.0001 and e[1] < 1.0
				and absf(e[2] - Feel.SIDE_TUNNEL_DIM_SECONDS) <= 0.1 and e[3] > 0, "%s: %s" % [r[1], e])
		# 안 ↔ 바깥은 한 번, 가장 진할 즈음 (어두워짐 반쯤: 그 프레임 dim이 가장 진한 것의 70% 이상)
		_check(e[4].size() == 1 and e[4][0][0] == r[1][0] and e[4][0][1] >= Feel.SIDE_TUNNEL_DIM * 0.7, "%s 안 그림 바뀜 %s" % [r[1], e[4]])
	_check(hud_ok, "옆 화면이 HUD와 같은 층 %s" % [side.get_viewport() == m.get_viewport()])


func _still() -> void:
	var side = _side()
	Prefs.set_value("ui/reduce_motion", true)
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	var enter := await _cross(tn[6], 12.0, 0.8)
	var art: bool = side.tunnels_shown.any(func(t): return t[0] == "inside")
	Prefs.set_value("ui/reduce_motion", false)
	print("    움직임 줄이기 들어감: 어두워짐 %s 가장 진함 %.2f, 안 그림 바뀜 %s, 터널 그림 %d개" % [enter[0], enter[1], enter[4], side.tunnels_shown.size()])
	_check(enter[0].is_empty() and enter[1] == 0.0 and enter[4] == [[true, 0.0]] and art, "%s 안 그림 %s" % [enter, art])


## U89 덧 화면 왼쪽 끝을 집 줄 칸 off에 두고 (그 자리 안·바깥 그림 바로) 한 번 그린 것 [그린 차례 log, 덧그림 [층, 이름], 집 줄 조각 이름들, 안 그림인가]
func _view(off: float) -> Array:
	var side = _side()
	_jump(off / _v())
	side.log = []
	await _frames(2)
	var ops: Array = side.log
	side.log = null
	return [ops, side.tunnels_shown.map(func(t): return [t[0], t[2]]), side.pieces_shown.filter(func(p): return p[0] == "row").map(func(p): return p[2]), side.inside_look()]


## 그린 차례에서 그림 t를 처음 그린 번호 (없으면 −1)
func _first_op(ops: Array, t: Texture2D) -> int:
	for i in ops.size():
		if ops[i][0] in ["tex", "tex_part"] and ops[i][1] == t:
			return i
	return -1


## 앞 층 노선 그림 (마을·사이 구간 앞쪽): 머리벽 사이 [x0, x1) (캔버스)에 통째로 그린 것이 없고 잘라 그린 것은 있어야 함 → [통째, 잘라 그림 수, 안쪽에 그린 수]
func _front_cut(ops: Array, x0: float, x1: float) -> Array:
	var side = _side()
	var front_tex := {}
	for nm: String in ["v1_front_1", "v1_front_2", "v2_front_1", "v2_front_2", "v3_front_1", "v3_front_2", Feel.SIDE_GAP_FRONT]:
		if side.tex(nm) != null:
			front_tex[side.tex(nm)] = nm
	var whole: Array = ops.filter(func(o): return o[0] == "tex" and front_tex.has(o[1]) and o[2].position.x < x1 and o[2].end.x > x0)
	var parts: Array = ops.filter(func(o): return o[0] == "tex_part" and front_tex.has(o[1]))
	var into: Array = parts.filter(func(o): return o[2].position.x < x1 - 0.5 and o[2].end.x > x0 + 0.5)
	return [whole.map(func(o): return front_tex[o[1]]), parts.size(), into.size()]


func _art() -> void:
	var side = _side()
	var w := _w()
	var v := _v()
	side.cut()
	await _frames(2)
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	var rim: String = Feel.SIDE_TUNNEL_RIM["town"]
	var truck: Texture2D = side.tex(Feel.SIDE_TRUCK)
	var T: Dictionary = Feel.SIDE_TUNNEL
	# 바깥 들어가기 전: 입구 조각 + 산 앞면 처음이 보임, 트럭 앞은 입구 기둥 앞
	var a: Array = await _view(k0 * w + 100.0)
	var a_need := ([["row", T["rim_in"] % rim]] if rim != "" else []) + [["road", T["road_in"]], ["front", T["front_in"]]]   # U89 덧 4 A14f 둘레 없음
	var a_cut := _front_cut(a[0], tn[2] - k0 * w, tn[3] - k0 * w)   # U89 덧 4 카메라가 입구 조각 왼쪽에 멈춤
	var a_order := [_first_op(a[0], truck), _first_op(a[0], side.tex(T["front_in"])), _first_op(a[0], side.tex(T["front_in"]))]
	var a_face: bool = a[1].any(func(x): return x[1].contains("face"))
	var a_sign: int = side.sign_village
	print("    바깥 입구 (터널 %d): 안 그림 %s, 집 줄 %s, 덧그림 %s, 앞 층 (통째 %s, 잘라 그림 %d, 머리벽 안쪽 %d), 그린 차례 트럭 %d < 입구 기둥 %d·산 앞면 %d, 표지판 %d" % [
			k0, a[3], a[2], a[1], a_cut[0], a_cut[1], a_cut[2], a_order[0], a_order[1], a_order[2], a_sign])
	_check(not a[3] and a[2].has(T["in"]) and a_need.all(func(x): return a[1].has(x)) and not a_face, "입구: 안 그림 %s, 빠진 덧그림 %s, 집 줄 %s, 산 앞면 %s" % [a[3], a_need.filter(func(x): return not a[1].has(x)), a[2], a_face])
	_check(a_cut[0].is_empty() and a_cut[1] > 0 and a_cut[2] == 0, "입구 앞 층 %s" % [a_cut])
	_check(a_order[0] >= 0 and a_order[0] < a_order[1], "입구 그린 차례 (트럭이 기둥 뒤) %s" % [a_order])
	# 바깥 나온 뒤: 산 앞면 끝 + 출구 조각이 보임, 트럭 앞은 출구 기둥을 지남
	var off_b: float = (k0 + tn[1] - 1) * w - 100.0
	var b: Array = await _view(off_b)
	var b_need := ([["row", T["rim_out"] % rim]] if rim != "" else []) + [["road", T["road_out"]], ["front", T["front_out"]]]
	var x1: float = (k0 + tn[1] - 1) * w
	var b_cut := _front_cut(b[0], tn[2] - x1, tn[3] - x1)   # U89 덧 4 카메라가 출구 조각 왼쪽에 서 있음
	var b_face: bool = b[1].any(func(x): return x[1].contains("face"))
	var b_sign: int = side.sign_village
	print("    바깥 출구: 안 그림 %s, 집 줄 %s, 덧그림 %s, 앞 층 (통째 %s, 잘라 그림 %d, 머리벽 안쪽 %d), 표지판 %d" % [b[3], b[2], b[1], b_cut[0], b_cut[1], b_cut[2], b_sign])
	_check(not b[3] and b[2].has(T["out"]) and b_need.all(func(x): return b[1].has(x)) and not b_face, "출구: 안 그림 %s, 빠진 덧그림 %s, 집 줄 %s, 산 앞면 %s" % [b[3], b_need.filter(func(x): return not b[1].has(x)), b[2], b_face])
	_check(b_cut[0].is_empty() and b_cut[1] > 0 and b_cut[2] == 0, "출구 앞 층 %s" % [b_cut])
	# 안: 트럭 앞이 입구 기둥 ~ 출구 조각 사이 → 화면 전체 터널 안 그림, 바깥 덧그림 (산 앞면 등) 없음, 트럭은 안 그림 위
	var c: Array = await _view(k0 * w + w)
	var c_need := [["inside", T["inside"]], ["inside", T["road"]], ["inside", T["front"]]]
	var c_out: Array = c[1].filter(func(x): return x[0] != "inside")
	var c_cover: Array = c[0].filter(func(o): return o[0] == "tex" and o[1] == side.tex(T["inside"])).map(func(o): return o[2])
	var c_order := [_first_op(c[0], side.tex(T["road"])), _first_op(c[0], truck)]
	var c_sign: int = side.sign_village
	print("    안: 안 그림 %s, 덧그림 %s, 안 그림 칸 %s, 그린 차례 터널 길 %d < 트럭 %d, 표지판 %d" % [c[3], c[1], c_cover, c_order[0], c_order[1], c_sign])
	var covers: bool = c_cover.any(func(r): return r.position.x <= 0.0) and c_cover.any(func(r): return r.end.x >= Feel.BIG_CANVAS.x)
	_check(c[3] and c_need.all(func(x): return c[1].has(x)) and c_out.is_empty() and covers, "안: 안 그림 %s, 빠진 것 %s, 바깥 덧그림 %s, 화면을 덮음 %s" % [
			c[3], c_need.filter(func(x): return not c[1].has(x)), c_out, covers])
	_check(c_order[0] >= 0 and c_order[0] < c_order[1], "안 그린 차례 %s" % [c_order])
	_check(a_sign == -1 and b_sign == -1 and c_sign == -1, "터널에 표지판 %d %d %d" % [a_sign, b_sign, c_sign])
	# 출구 머리벽 끝이 트럭 옆 (door_x)을 지나면 다음 마을 이름 (한 조각보다 작게 움직일 때)
	var passed := []
	var hear := func(vg: int): passed.append(vg)
	var mark: float = tn[3]
	_jump((mark - 10.0 - side.door_x()) / v)   # U89 덧 4 안 장면을 끝내고 출구 뒤로 (붙잡기 없이)
	await _frames(1)
	side.sign_passed.connect(hear)
	for d: float in [-6.0, -2.0, 2.0, 6.0]:
		_hold((mark + d - side.door_x()) / v)
		await _frames(1)
	side.sign_passed.disconnect(hear)
	side.cruise = 0.0
	var next: int = side.section(k0)[4]
	print("    출구를 지남: sign_passed %s (기대 %d)" % [passed, next])
	_check(passed == [next], "sign_passed %s (기대 [%d])" % [passed, next])
	# U89 덧 A14c 사막: 입구·산 앞면·출구가 모래 언덕, 둘레 없음 (main을 잠깐 멈추고 사막 노선으로)
	m.set_process(false)
	_seg("desert")
	var dk := _first_tunnel()
	var dn: int = side.section(dk)[6]
	var din: Array = await _view(dk * w + 100.0)
	var dout: Array = await _view((dk + dn - 1) * w - 100.0)
	m.set_process(true)
	side.cut()
	var d_need := [["front", "tunnel_desert_in_front"]]
	var d_need2 := [["front", "tunnel_desert_out_front"]]
	var rims: Array = din[1].filter(func(x): return x[0] == "row") + dout[1].filter(func(x): return x[0] == "row")
	print("    사막 터널 %d: 입구 집 줄 %s 덧그림 %s / 출구 집 줄 %s 덧그림 %s" % [dk, din[2], din[1], dout[2], dout[1]])
	_check(din[2].has("tunnel_desert_in") and d_need.all(func(x): return din[1].has(x)) and dout[2].has("tunnel_desert_out") and d_need2.all(func(x): return dout[1].has(x)) and rims.is_empty(),
			"사막: 입구 %s %s / 출구 %s %s" % [din[2], din[1], dout[2], dout[1]])


## U89 덧 4 ⑥ 입구 200칸 앞에서 CRUISE_SCENE으로 한 터널을 다 지나며 프레임마다 [땅 칸, 그림 땅 칸, 트럭 밀림, 안 그림인가, dim]
func _scene() -> void:
	var side = _side()
	var w := _w()
	var v := _v()
	Engine.time_scale = 1.0
	Prefs.set_value("ui/reduce_motion", false)
	side.cut()
	await _frames(2)
	_seg("town")
	var k0 := _first_tunnel()
	var tn: Array = side.tunnel_at(k0)
	var x0: float = k0 * w
	var x1: float = (k0 + tn[1] - 1) * w
	var e := Feel.SIDE_TUNNEL_STOP_EASE
	var nose: float = side.truck_rect().end.x
	_jump((x0 - 200.0) / v)
	await _frames(2)
	var skips0: int = side.skips_shown.size()
	side.cruise = CRUISE_SCENE / v
	var rows := []
	var t0 := Time.get_ticks_msec()
	var flips := []   # [안인가, 진짜 초]
	var look: bool = side.inside_look()
	while Time.get_ticks_msec() - t0 < 40000:
		await process_frame
		_seg("town")   # main이 지금 노선으로 되돌려도 (같은 노선이라 그대로)
		var x: float = side.travel * v
		var vt: float = side.view_travel() * v
		var now := (Time.get_ticks_msec() - t0) / 1000.0
		if side.inside_look() != look:
			look = not look
			flips.append([look, now, x])
		rows.append([x, vt, side.truck_shift(), look, side.dim_alpha(), side.tunnels_shown.map(func(t): return t[2])])
		if flips.size() >= 2 and x > x1 + e + 60.0:
			break
	side.cruise = 1.0e-6
	var held: float = side._hold_debt   # 안 장면 동안 출구 앞에 붙잡은 땅 (흐름 90칸/초면 안 그림 땅 560칸 < 12초 몫 → 붙잡음)
	var bad := []
	if held <= 0.0 or held > Feel.SIDE_TUNNEL_HOLD_MAX:
		bad.append("붙잡은 땅 %.0f칸 (한도 %.0f)" % [held, Feel.SIDE_TUNNEL_HOLD_MAX])
	# 입구: x ≤ x0 − e 그대로, x ≥ x0 + e 그림 땅 = x0 (멈춤), 그 사이 그림 땅이 거꾸로 안 감
	var stopped := rows.filter(func(r): return not r[3] and r[0] >= x0 + e and r[0] < x0 + 400.0)
	var free := rows.filter(func(r): return r[0] <= x0 - e)
	var prev := -INF
	for r: Array in rows:
		if not r[3] and r[0] < x0 + 400.0:
			if r[1] < prev - 0.001:
				bad.append("입구 그림 땅이 거꾸로 %.1f → %.1f" % [prev, r[1]])
			prev = r[1]
	if free.is_empty() or free.any(func(r): return absf(r[1] - r[0]) > 0.01) or stopped.is_empty() or stopped.any(func(r): return absf(r[1] - x0) > 0.01):
		bad.append("입구 카메라: 그대로 %d프레임 (어긋남 %s), 멈춤 %d프레임 (어긋남 %s)" % [free.size(), free.filter(func(r): return absf(r[1] - r[0]) > 0.01).slice(0, 2),
				stopped.size(), stopped.filter(func(r): return absf(r[1] - x0) > 0.01).slice(0, 2)])
	# 멈춘 동안 트럭은 앞으로 (밀림 = 땅 − x0), 산 앞면 덧그림 없음
	if stopped.any(func(r): return absf(r[2] - roundf(r[0] - x0)) > 1.0) or rows.any(func(r): return r[5].any(func(n): return String(n).contains("face"))):
		bad.append("멈춘 동안 트럭 밀림 %s / 산 앞면 %s" % [stopped.slice(-2).map(func(r): return [r[0], r[2]]), rows.filter(func(r): return r[5].any(func(n): return String(n).contains("face"))).size()])
	# 안 장면 길이: 들어감 (안 = true) → 나옴 (false) 진짜 초 ≈ SIDE_TUNNEL_INSIDE_SECONDS
	var inside_s: float = (flips[1][1] - flips[0][1]) if flips.size() >= 2 and flips[0][0] and not flips[1][0] else -1.0
	if absf(inside_s - Feel.SIDE_TUNNEL_INSIDE_SECONDS) > 0.25:
		bad.append("안 장면 %.2f초 (기대 %.1f) 바뀜 %s" % [inside_s, Feel.SIDE_TUNNEL_INSIDE_SECONDS, flips])
	# 들어갈 때 트럭 앞 (화면) ≈ 입구 기둥 (구멍 오른쪽) 지나서
	var in_x: float = (flips[0][2] - x0) + nose if not flips.is_empty() else -1.0
	if in_x < float(side.portal("in")["hole"][1]) or in_x > float(side.portal("in")["hole"][1]) + CRUISE_SCENE * Feel.SIDE_TUNNEL_DIM_SECONDS:
		bad.append("들어갈 때 트럭 앞 화면 %.0f (기둥 %s)" % [in_x, side.portal("in")["hole"][1]])
	# 건너뜀: 한 번, 칸 > 0, 나온 뒤 첫 프레임 트럭 앞 = 출구 구멍 왼쪽 (기둥 뒤), 그림 땅 = x1
	var after := rows.filter(func(r): return r[0] >= x1 - 400.0 and not r[3])
	var skips: Array = side.skips_shown.slice(skips0)
	var first_out: Array = after[0] if not after.is_empty() else []
	var hole_l := float(side.portal("out")["hole"][0])
	if skips.size() != 1 or skips[0][1] <= 0.0 or first_out.is_empty() or absf(first_out[0] + nose - (x1 + hole_l)) > CRUISE_SCENE * 0.1 or absf(first_out[1] - x1) > 0.01:
		bad.append("건너뜀 %s, 나온 첫 프레임 %s (기대 땅 %.0f 그림 땅 %.0f)" % [skips, first_out.slice(0, 3), x1 + hole_l - nose, x1])
	# 출구: 트럭이 평소 자리 (밀림 0)로 오고 x ≥ x1 + e면 그림 땅 = 땅, 밀림은 줄기만 (거꾸로 안 감)
	var tail := after.filter(func(r): return r[0] >= x1 + e)
	var p2 := -INF
	for r: Array in after:
		if r[2] < p2 - 1.0:
			bad.append("출구 트럭이 뒤로 %.0f → %.0f" % [p2, r[2]])
			break
		p2 = r[2]
	if tail.is_empty() or tail.any(func(r): return absf(r[1] - r[0]) > 0.01 or r[2] != 0.0):
		bad.append("출구 뒤 카메라 %s" % [tail.slice(0, 2).map(func(r): return r.slice(0, 3))])
	print("    출구 앞에 붙잡은 땅 %.0f칸" % held)
	print("    입구 x0 %.0f: 그대로 %d·멈춤 %d프레임, 들어갈 때 트럭 앞 화면 %.0f, 안 장면 %.2f초, 건너뜀 %s, 나온 첫 프레임 땅 %.0f 그림 땅 %.0f 밀림 %.0f, 출구 뒤 따라감 %d프레임" % [
			x0, free.size(), stopped.size(), in_x, inside_s, skips.map(func(s): return roundf(s[1])), first_out[0] if not first_out.is_empty() else -1.0,
			first_out[1] if not first_out.is_empty() else -1.0, first_out[2] if not first_out.is_empty() else 0.0, tail.size()])
	_check(bad.is_empty(), "%s" % [bad])
	side.cut()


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
