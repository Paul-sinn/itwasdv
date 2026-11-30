## v11 옆 화면 미리보기 PNG (창 없이). 확인 스크립트가 아니라 도우미.
## 화면 없는 실행은 그림 캔버스(SubViewport)를 PNG로 못 뽑아서, side_view.gd가 그린 것(log: 그림·네모·다각형·원)을 여기서 소프트웨어로 다시 그린다.
## 장면 = 옆 화면 480x270 한 장 (큰 화면·작은 창이 같은 그림. 글자는 원래 해상도 층이라 안 그림 → 표지판·위쪽 마을 이름도 안 보임). 2배로 두 칸씩,
## 맨 아래에 작은 창 1배 실제 크기 한 장 (첫 장면 그대로)
## 장면: 1번 마을 (빨래·주민·고양이) + 자전거 / 2번 마을 게시판 (우리 2위) + 라이벌 트럭 (로고) / 3번 바닷가 (갈매기·어부) + 경운기 /
##   1번 마을 끝 담 끝 → 사이 구간 (표지판·먼 층 겹침) / 사이 구간 → 3번 바닷가 담 끝 (뒤집음) + 보조 트럭 (반대, 우리 로고) / 1번 마을 문 앞에 서서 기사가 걷는 중
##
## 실행 (창이 안 뜸):
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/preview_side.gd -- "--out=<PNG 경로>" ["--dir=<그림 폴더 res://…/>"] ["--src=<원본 폴더 (절대 경로)>"]
##   --out이 없으면 프로젝트 바깥 _reports/ui_v11_u4_preview.png. --dir이 없으면 Feel.SIDE_DIR (없는 그림은 도형).
##   --src를 주면 그 폴더의 원본 PNG(art/inbox/side/src, 1672칸 = 480칸)를 0.2871배로 줄이고 알파 반 기준 0/1로 잘라 임시 그림으로 씀 (프로젝트 파일은 안 건드림, 가져오기 없이)
extends SceneTree

const Feel = preload("res://scripts/ui/feel.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_preview_side.json"
const TEST_SETTINGS := "user://test_preview_side_settings.cfg"
const GAP := 8
const SRC_SCALE := 480.0 / 1672.0   ## 원본 한 화면 틀 1672칸 = 캔버스 480칸
const SRC_NAMES := { "v1_sky": "sky", "v1_road": "road", "truck_a": "truck" }   ## 원본 이름 → 게임 그림 이름 (나머지는 같음)
const SRC_SKIP := ["truck_b", "truck_c", "truck_d"]
const ROAD_Y := 185.0   ## 원본 길 그림 위 끝 645칸 × 0.2871

var _cache := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var out := ProjectSettings.globalize_path("res://").path_join("../_reports/ui_v11_u4_preview.png").simplify_path()
	var dir := Feel.SIDE_DIR
	var src := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--dir="):
			dir = a.trim_prefix("--dir=")
		elif a.begins_with("--src="):
			src = a.trim_prefix("--src=")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	Save.delete_file(TEST_SAVE)
	root.size = Feel.SMALL_CANVAS
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	m.drive_view = "side"
	root.add_child(m)
	Engine.time_scale = 0.0   # 게임은 멈춤
	await _frames(3)
	m.set_process(false)      # 옆 화면 상태는 여기서 직접 (main이 덮지 않게)
	var side = m.town.side
	side.use_dir(dir)
	if src != "":
		_use_src(side, src)
	var t = m.state.truck(0)
	t.lap_chain = PackedByteArray()
	t.lap_delay = 0.0
	var p: float = Trip.lap_stop_progress(m.balance, m.state, 0)
	var n: int = Trip.stops(m.balance, m.state, 0)
	side.set_state("town", 1.0, p, n, "drive")
	var at := func(img: String) -> float:   # 그 조각이 화면 왼쪽 끝에 오는 땅 (처음 나오는 것)
		var k := 0
		while side._row_piece(k, false)[0] != img:
			k += 1
		return (k * 480.0 + 0.5) / 0.8
	# [이름, 땅 거리, 지나가는 차 (종류, 보조 트럭인가, 캔버스 x), 순위, 서 있나]
	var scenes := [
		["1번 마을 (빨래·주민) + 자전거", at.call("v1_row_1") + 60.0 / 0.8, ["bicycle", false, 330.0], 0, false],
		["2번 마을 게시판 (우리 2위) + 라이벌 트럭", at.call("v2_row_4") + 40.0 / 0.8, ["rival_truck", false, 300.0], 2, false],
		["3번 바닷가 (갈매기·어부) + 경운기", at.call("v3_row_1"), ["cultivator", false, 300.0], 0, false],
		["1번 마을 끝 → 사이 구간 (표지판)", side.travel_at(0, true) - 120.0 / 0.8, [], 0, false],
		["사이 구간 → 3번 바닷가 + 보조 트럭", side.travel_at(1, true) + 180.0 / 0.8, [Feel.SIDE_TRUCK, true, 330.0], 0, false],
		["1번 마을 문 앞에 섬 (기사 걸어감)", side.travel_at(0) + 900.0 / 0.8, [], 0, true],
	]
	var cols := 2
	var rows := ceili(scenes.size() / float(cols))
	var sheet := Image.create(960 * cols + GAP * (cols - 1), (540 + GAP) * rows + Feel.BIG_CANVAS.y, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	for i in scenes.size():
		var sc: Array = scenes[i]
		side.travel = sc[1]
		side.plan = []
		side.rank = sc[3]
		side.helpers = 1
		side.passer = {}
		if sc[4]:   # 가장 가까운 문이 트럭 옆에 오게 (서는 곳 계획과 같은 식) + 배달 모습 0 (U7: 트럭만 섬)
			var ts: Array = side.door_travels(side.travel - 300.0, side.travel + 300.0)
			ts.sort_custom(func(a, b): return absf(a - sc[1]) < absf(b - sc[1]))
			if not ts.is_empty():
				side.travel = ts[0]
			side.set_state("town", 1.0, p, n, "stop", 0)
			side.travel = ts[0] if not ts.is_empty() else sc[1]
		else:
			side.set_state("town", 1.0, p, n, "drive")
			side.travel = sc[1]
		if not sc[2].is_empty():
			side.spawn_passer(sc[2][0], sc[2][1])
			side.passer["x"] = sc[2][2]
		var big := await _shot(side)
		if i == 0:   # 작은 창 1배 실제 크기 (맨 아래 왼쪽)
			sheet.blit_rect(big, Rect2i(Vector2i.ZERO, Feel.BIG_CANVAS), Vector2i(0, (540 + GAP) * rows))
		big.resize(960, 540, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(big, Rect2i(0, 0, 960, 540), Vector2i((i % cols) * (960 + GAP), (i / cols) * (540 + GAP)))
		print("  %s: 땅 %.1f칸, 조각 %s, 먼 층 %s, 담 끝 %s, 표지판 → %d, 포스터 %s, 차 %s, 낱개 %s, 로고 %s" % [sc[0], side.travel,
				side.pieces_shown.filter(func(pc): return pc[0] == "row" or pc[0] == "mid").map(func(pc): return pc[2]), side.fades_shown,
				side.caps_shown.map(func(c): return [c[0], c[1]]), side.sign_village, side.posters_shown.map(func(ps): return [ps[0], ps[1], ps[2]]),
				side.passers_shown.map(func(ps): return [ps[0], ps[1]]), side.props_shown.map(func(pr): return [pr[0], pr[1]]), side.logos_shown.map(func(l): return [l[0], l[1]])])
	var err := sheet.save_png(out)
	print("미리보기 %s → %s" % [error_string(err), out])
	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit(0 if err == OK else 1)


## 원본 폴더의 PNG를 임시 그림으로: 0.2871배 (한 화면 틀 1672x941 → 480x270), 알파 반 기준 0/1, 옆 화면 그림 캐시에 바로 넣음 (가져오기 없이).
## 한 화면 틀 그림은 위 y 0, 길은 ROAD_Y (manifest 대신)
func _use_src(side, src: String) -> void:
	var count := 0
	for f: String in DirAccess.get_files_at(src):
		if not f.ends_with(".png") or f.begins_with("_"):
			continue
		var name: String = SRC_NAMES.get(f.get_basename(), f.get_basename())
		if SRC_SKIP.has(f.get_basename()):
			continue
		var img := Image.load_from_file(src.path_join(f))
		if img == null:
			continue
		img.convert(Image.FORMAT_RGBA8)
		var full := img.get_width() == 1672
		var size := Vector2i(480, 270) if full and img.get_height() == 941 else Vector2i(roundi(img.get_width() * SRC_SCALE), roundi(img.get_height() * SRC_SCALE))
		img.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				c.a = 1.0 if c.a >= 0.5 else 0.0
				img.set_pixel(x, y, c)
		side._tex[name] = ImageTexture.create_from_image(img)
		if full:
			side.man["files"][name] = { "y": ROAD_Y if name == "road" else 0.0 }
		count += 1
	print("임시 그림 %d장 (%s)" % [count, src])


## 옆 화면 한 장 (480x270): side_view가 이번 프레임에 그린 것을 다시 그림
func _shot(side) -> Image:
	side.set_process(false)
	side.log = []
	side.queue_redraw()
	await _frames(2)
	var ops: Array = side.log
	side.log = null
	side.set_process(true)
	var img := Image.create(Feel.BIG_CANVAS.x, Feel.BIG_CANVAS.y, false, Image.FORMAT_RGBA8)
	img.fill(Color.BLACK)
	for op: Array in ops:
		match op[0]:
			"tex":
				var src := _image(op[1])
				var r: Rect2 = op[2]
				if Vector2i(r.size) != src.get_size():   # 로고처럼 늘리거나 줄인 것 (nearest)
					src = src.duplicate()
					src.resize(maxi(1, int(r.size.x)), maxi(1, int(r.size.y)), Image.INTERPOLATE_NEAREST)
				if op.size() > 4 and op[4]:   # 뒤집음
					src = src.duplicate()
					src.flip_x()
				if op[3].a < 1.0:   # 반투명 (먼 층 겹침·잔상): 알파를 곱해서
					src = src.duplicate()
					for y in src.get_height():
						for x in src.get_width():
							var c := src.get_pixel(x, y)
							c.a *= op[3].a
							src.set_pixel(x, y, c)
				img.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(r.position))
			"tex_part":   # v11 U89 잘라 그린 것 (터널 앞 층): [그림, 캔버스 칸, 그림 안 칸]
				img.blend_rect(_image(op[1]), Rect2i(op[3]), Vector2i(op[2].position))
			"rect":
				_fill(img, op[1], op[2])
			"poly":
				for i in range(1, op[1].size() - 1):
					_tri(img, [op[1][0], op[1][i], op[1][i + 1]], op[2])
			"circle":
				var c: Vector2 = op[1]
				for y in range(floori(c.y - op[2]), ceili(c.y + op[2]) + 1):
					for x in range(floori(c.x - op[2]), ceili(c.x + op[2]) + 1):
						if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and Vector2(x + 0.5, y + 0.5).distance_to(c) <= op[2]:
							img.set_pixel(x, y, img.get_pixel(x, y).blend(op[3]))
	return img


## 네모 (반투명이면 섞어서)
func _fill(img: Image, r: Rect2, c: Color) -> void:
	var a := Rect2i(r).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if c.a >= 1.0:
		img.fill_rect(a, c)
		return
	for y in range(a.position.y, a.end.y):
		for x in range(a.position.x, a.end.x):
			img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


func _image(t: Texture2D) -> Image:
	if not _cache.has(t):
		var i := t.get_image()
		if i.is_compressed():
			i.decompress()
		i.convert(Image.FORMAT_RGBA8)
		_cache[t] = i
	return _cache[t]


## 세모 하나 (화소 가운데로 판정, preview_road.gd와 같은 방식)
func _tri(img: Image, v: Array, color: Color) -> void:
	var area: float = (v[1] - v[0]).cross(v[2] - v[0])
	if absf(area) < 0.0001:
		return
	for y in range(maxi(0, floori(minf(v[0].y, minf(v[1].y, v[2].y)))), mini(img.get_height() - 1, ceili(maxf(v[0].y, maxf(v[1].y, v[2].y)))) + 1):
		for x in range(maxi(0, floori(minf(v[0].x, minf(v[1].x, v[2].x)))), mini(img.get_width() - 1, ceili(maxf(v[0].x, maxf(v[1].x, v[2].x)))) + 1):
			var q := Vector2(x + 0.5, y + 0.5)
			var w0: float = (v[2] - v[1]).cross(q - v[1]) / area
			var w1: float = (v[0] - v[2]).cross(q - v[2]) / area
			if w0 >= 0.0 and w1 >= 0.0 and w0 + w1 <= 1.0:
				img.set_pixel(x, y, img.get_pixel(x, y).blend(color))


func _frames(n: int) -> void:
	for i in n:
		await process_frame
