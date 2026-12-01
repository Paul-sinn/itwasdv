## v11 U91 새 마을 넣기 완료 기준 (docs/PROTOTYPE_V11.md "U91 새 마을 넣기", A13·A13b 조각). 진짜 게임 화면(main.tscn), 옆 화면 (side_view).
## ① 차례: 주택가 = 판자집 주택가 s1 → 언덕마을 s2 → 학교앞길 s3 → 단풍마을 s4 → (s1), 도시 = 중심가 d1 → d2 → d3 → d4 → d5 → (d1).
##    마을마다 SIDE_VILLAGE_PIECES조각 (<앞글자>_row_1~5), 마을 사이 1조각 = 다음 마을 이음 <앞글자>_join_row (첫 마을로 돌아올 땐 sgap), 터널 없음
## ② 바탕: 이음과 그 앞 마을 끝 조각 바탕 = 그 마을 바탕 (s1_mid·d1_mid, 주택가식 전환 바탕 없음), 첫 마을로 돌아오는 sgap 앞뒤만 전환 바탕 (도시)
## ③ 조각: 새 집 줄 35장 문 4~5개 (manifest, U91 덧 큰 학교 s3_row_1은 교문 하나·높이 170), 이음 7장 문 없음 (piece_kind "gap"), 앞 층 14장, 그림이 다 읽힘
## ④ 이름: 새 마을 7곳 + 바뀐 이름 (판자집 주택가·중심가) ko·en, 노선 안에서 안 겹침. 이음 가운데 표지판 = 다음 마을 이름, 지나면 sign_passed = 다음 마을
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_villages.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_villages.json"
const TEST_SETTINGS := "user://test_villages_settings.cfg"
const ORDER := { "city": ["s1", "s2", "s3", "s4"], "downtown": ["d1", "d2", "d3", "d4", "d5"] }
const SCHOOL := "s3_row_1"   ## U91 덧 A13c 큰 학교 조각
const NAMES := { "s1": ["판자집 주택가", "Clapboard Homes"], "s2": ["언덕마을", "Hillside"], "s3": ["학교앞길", "School Lane"], "s4": ["단풍마을", "Maple Row"],
	"d1": ["중심가", "City Center"], "d2": ["시장거리", "Market Alley"], "d3": ["역전광장", "Station Square"], "d4": ["업무지구", "Office Row"], "d5": ["창고부두", "Dockside"] }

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
	m.set_process(false)   # main이 지금 노선 (시골)으로 되돌리지 않게
	_order()
	_report("① 차례: 주택가 s1 → s2 → s3 → s4, 도시 d1 → d2 → d3 → d4 → d5, 마을 %d조각, 마을 사이 = 다음 마을 이음 그림 (첫 마을로 돌아올 땐 sgap), 터널 없음" % Feel.SIDE_VILLAGE_PIECES)
	_mids()
	_report("② 바탕: 이음과 그 앞 마을 끝 = 그 노선 바탕 (전환 바탕 없음), 첫 마을로 돌아오는 sgap 앞뒤만 전환 바탕")
	_pieces()
	_report("③ 조각: 새 집 줄 35장 문 4~5개 (큰 학교는 교문 하나), 이음 7장 문 없음 (사이 구간), 앞 층 14장")
	await _names()
	_report("④ 이름 ko·en (판자집 주택가·중심가 + 새 7곳), 이음 표지판 = 다음 마을, 지나면 그 마을 이름")
	m.set_process(true)
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _side():
	return m.town.side


func _w() -> float:
	return _side()._piece_w(_side()._layer("row"))


func _seg(r: String) -> void:
	var side = _side()
	side.segs = [[0, r, -1]]
	side._no_tunnel.clear()
	side.depots.clear()
	side.gases.clear()
	side.stops_at.clear()


## 노선 r 처음 n조각 [마을 앞글자 또는 "~그림"] 줄
func _run_of(r: String, n: int) -> Array:
	var side = _side()
	_seg(r)
	var out := []
	for k in n:
		var s: Array = side.section(k)
		var img: String = side._row_piece(k, false)[0]
		out.append(("~" + img) if s[1] else Feel.SIDE_VILLAGES[s[0]][1])
	return out


func _order() -> void:
	var side = _side()
	for r: String in ORDER:
		var vs: Array = ORDER[r]
		var want := []
		for lap in 2:
			for i in vs.size():
				for j in Feel.SIDE_VILLAGE_PIECES:
					want.append(vs[i])
				var nxt: String = vs[(i + 1) % vs.size()]
				want.append("~%s_join_row" % nxt if (i + 1) % vs.size() != 0 else "~sgap")
		var got := _run_of(r, want.size())
		var bad := []
		for k in want.size():
			var ok: bool = got[k] == want[k] or (want[k] == "~sgap" and String(got[k]).begins_with("~sgap_row_"))
			if not ok:
				bad.append("조각 %d %s (기대 %s)" % [k, got[k], want[k]])
		var rows_bad := []
		var tun := false
		for k in want.size():
			var s: Array = side.section(k)
			tun = tun or s[7]
			var img: String = side._row_piece(k, false)[0]
			if not s[1] and not img.begins_with(Feel.SIDE_VILLAGES[s[0]][1] + "_row_"):
				rows_bad.append([k, img])
		print("    %s: %s" % [r, _short(got)])
		_check(bad.is_empty() and rows_bad.is_empty() and not tun, "%s 차례 %s, 집 줄 %s, 터널 %s" % [r, bad.slice(0, 4), rows_bad.slice(0, 4), tun])


## 같은 것이 이어지면 "s1×6"으로 줄여 찍음
func _short(a: Array) -> String:
	var parts := []
	var i := 0
	while i < a.size():
		var j := i
		while j < a.size() and a[j] == a[i]:
			j += 1
		parts.append("%s×%d" % [a[i], j - i] if j - i > 1 else String(a[i]))
		i = j
	return " → ".join(parts)


func _mids() -> void:
	var side = _side()
	for r: String in ORDER:
		_seg(r)
		var base: String = Feel.SIDE_ROUTE_VILLAGES[r]["gap_mid"]
		var bad := []
		var loop_mids := []
		var n: int = ORDER[r].size() * (Feel.SIDE_VILLAGE_PIECES + Feel.SIDE_GAP_PIECES)
		for k in n:
			var s: Array = side.section(k)
			var mid: String = side._row_piece(k, true)[0]
			var into_first: bool = s[4] == Feel.SIDE_ROUTE_VILLAGES[r]["villages"][0]
			var at_join: bool = s[1] or s[2] == s[8] - 1   # 이음 또는 그 앞 마을 끝 조각
			if at_join and into_first:
				loop_mids.append(mid)
			elif mid != base:
				bad.append("조각 %d 바탕 %s" % [k, mid])
		# 도시 첫 마을로 돌아오는 sgap = 전환 바탕 (그림이 있을 때: sgap_mid_from_d1 → sgap_mid_to_d1), 주택가는 그대로
		var want_loop := [base, base]
		if r == "downtown" and side.tex("sgap_mid_from_d1") != null and side.tex("sgap_mid_to_d1") != null:
			want_loop = ["sgap_mid_from_d1", "sgap_mid_to_d1"]
		print("    %s 바탕: 첫 마을로 돌아오는 곳 %s, 다른 곳 어긋남 %s" % [r, loop_mids, bad.slice(0, 4)])
		_check(bad.is_empty() and loop_mids == want_loop, "%s 바탕 %s / 돌아오는 곳 %s (기대 %s)" % [r, bad.slice(0, 4), loop_mids, want_loop])


func _pieces() -> void:
	var side = _side()
	var row_y = side._layer("row")[3]
	var bad := []
	var n_rows := 0
	for p: String in ["s2", "s3", "s4", "d2", "d3", "d4", "d5"]:
		for i in 5:
			var img := "%s_row_%d" % [p, i + 1]
			var d: Array = side.doors(img, i, row_y)
			n_rows += 1
			var school := img == SCHOOL   # U91 덧 A13c 큰 학교: 문 = 교문 하나 (보도 바로 위), 조각이 집보다 훨씬 높음
			var doors_ok: bool = (d.size() == 1 and d[0] == Vector2(245, 164) and side.tex(img).get_height() == 170) if school else (d.size() >= 4 and d.size() <= 5)
			if side.tex(img) == null or not doors_ok or SideView.piece_kind(img) != "house":
				bad.append("%s 문 %d %s" % [img, d.size(), SideView.piece_kind(img)])
		var j := "%s_join_row" % p
		if side.tex(j) == null or not side.doors(j, 0, row_y).is_empty() or SideView.piece_kind(j) != "gap":
			bad.append("%s 문 %s %s" % [j, side.doors(j, 0, row_y), SideView.piece_kind(j)])
		for i in Feel.SIDE_VILLAGE_FRONTS:
			if side.tex("%s_front_%d" % [p, i + 1]) == null:
				bad.append("%s_front_%d 없음" % [p, i + 1])
	print("    새 집 줄 %d장, 어긋남 %s" % [n_rows, bad])
	_check(bad.is_empty() and n_rows == 35, "조각 %s" % [bad])


func _names() -> void:
	var side = _side()
	var bad := []
	for loc: int in 2:
		TranslationServer.set_locale(["ko", "en"][loc])
		for r: String in ORDER:
			var seen := {}
			for v: int in Feel.SIDE_ROUTE_VILLAGES[r]["villages"]:
				var p: String = Feel.SIDE_VILLAGES[v][1]
				var t := tr(Feel.SIDE_VILLAGES[v][0])
				if t != NAMES[p][loc] or seen.has(t):
					bad.append("%s %s = %s (기대 %s)" % [["ko", "en"][loc], p, t, NAMES[p][loc]])
				seen[t] = true
	TranslationServer.set_locale("ko")
	# 이음 가운데 표지판 = 다음 마을 (언덕마을), 지나면 sign_passed = 언덕마을
	var w := _w()
	var v: float = side._layer("row")[1]
	_seg("city")
	var kj := Feel.SIDE_VILLAGE_PIECES   # 첫 이음 (s1 → s2)
	var s2: int = Feel.SIDE_ROUTE_VILLAGES["city"]["villages"][1]
	side.cruise = 1.0e-6
	side.plan = []
	side.travel = (kj * w + w / 2.0 - Feel.BIG_CANVAS.x / 2.0) / v
	await _frames(2)
	var rows: Array = side.pieces_shown.filter(func(p): return p[0] == "row").map(func(p): return p[2])
	var sign_v: int = side.sign_village
	var passed := []
	var hear := func(vg: int): passed.append(vg)
	side.sign_passed.connect(hear)
	var mark := kj * w + w / 2.0
	for d: float in [-6.0, -2.0, 2.0, 6.0]:
		side.travel = (mark + d - side.door_x()) / v
		await _frames(1)
	side.sign_passed.disconnect(hear)
	side.cruise = 0.0
	side.cut()
	print("    이름 어긋남 %s / 이음 화면 집 줄 %s, 표지판 마을 %d (%s), 지나면 %s" % [bad, rows, sign_v, tr(Feel.SIDE_VILLAGES[sign_v][0]) if sign_v >= 0 else "", passed])
	_check(bad.is_empty(), "이름 %s" % [bad])
	_check(rows.has("s2_join_row") and sign_v == s2 and passed == [s2], "이음 화면 %s 표지판 %d 지남 %s (기대 %d)" % [rows, sign_v, passed, s2])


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
	_now = []
