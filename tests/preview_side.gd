## v11 옆 화면 미리보기 PNG (창 없이). 확인 스크립트가 아니라 도우미.
## 화면 없는 실행은 그림 캔버스(SubViewport)를 PNG로 못 뽑아서, side_view.gd가 그린 것(log: 그림·네모·다각형·원)을 여기서 소프트웨어로 다시 그린다.
## 한 줄 = 큰 화면 480x270 (왼쪽) + 작은 창 180x270 (오른쪽: 같은 그림을 180x101로 줄여 위쪽, 아래 바탕색. 글자는 원래 해상도 층이라 안 그림,
## 줄이기는 게임의 3x3 평균 셰이더 대신 Image 보간이라 조금 다를 수 있음). 땅 거리가 다른 두 순간 = 두 줄. 전체 2배
##
## 실행 (창이 안 뜸):
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/preview_side.gd -- "--out=<PNG 경로>" ["--dir=<그림 폴더 res://…/>"]
##   (--out이 없으면 프로젝트 바깥 _reports/ui_v11_u1_preview.png, --dir가 없으면 Feel.SIDE_DIR. 없는 폴더를 주면 도형 미리보기)
extends SceneTree

const Feel = preload("res://scripts/ui/feel.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_preview_side.json"
const TEST_SETTINGS := "user://test_preview_side_settings.cfg"
const MOMENTS := [["drive", 0.35], ["stop", 2.0]]   ## [하는 일, 진행 (Trip.lap_stop_progress)]: 1번 집 가는 길, 2번 집 문 앞에 서서 기사가 걷는 중 (U2)
const GAP := 8

var _cache := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var out := ProjectSettings.globalize_path("res://").path_join("../_reports/ui_v11_u1_preview.png").simplify_path()
	var dir := Feel.SIDE_DIR
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--dir="):
			dir = a.trim_prefix("--dir=")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	Save.delete_file(TEST_SAVE)
	root.size = Feel.SMALL_CANVAS
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	m.drive_view = "side"
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.SMALL_CANVAS if mode == ScreenMode.Mode.SMALL else Vector2i(1440, 810))
	Engine.time_scale = 0.0   # 게임은 멈춤. 땅 거리는 lap_clock으로만
	await _frames(3)
	var side = m.town.side
	side.use_dir(dir)
	var t = m.state.truck(0)
	t.lap_chain = PackedByteArray()
	t.lap_delay = 0.0
	var sheet := Image.create(480 * 2 + GAP + 180 * 2, (270 * 2 + GAP) * MOMENTS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	for i in MOMENTS.size():
		t.lap_clock = _clock(m, MOMENTS[i][0], MOMENTS[i][1])
		await _frames(2)
		side._stop_t = Feel.WALK_SECONDS * 0.3   # 서 있으면 기사가 문까지 가는 길 중간쯤
		var big := await _shot(side)
		var small := Image.create(Feel.SMALL_CANVAS.x, Feel.SMALL_CANVAS.y, false, Image.FORMAT_RGBA8)
		small.fill(Feel.COLOR_SIDE_SMALL_BG)
		var shrunk := big.duplicate() as Image
		var r: Rect2 = m.town.side_show.rect() if m.town.side_show.small else Rect2(0, Feel.SIDE_SMALL_TOP, 180, 101)
		shrunk.resize(int(r.size.x), int(r.size.y), Image.INTERPOLATE_LANCZOS)
		small.blit_rect(shrunk, Rect2i(Vector2i.ZERO, shrunk.get_size()), Vector2i(r.position))
		big.resize(960, 540, Image.INTERPOLATE_NEAREST)
		small.resize(360, 540, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(big, Rect2i(0, 0, 960, 540), Vector2i(0, i * (540 + GAP)))
		sheet.blit_rect(small, Rect2i(0, 0, 360, 540), Vector2i(960 + GAP, i * (540 + GAP)))
		print("  %s %.2f: 땅 %.1f칸, 그린 것 %s" % [MOMENTS[i][0], MOMENTS[i][1], side.travel, side.drawn.keys()])
	var err := sheet.save_png(out)
	print("미리보기 %s → %s" % [error_string(err), out])
	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit(0 if err == OK else 1)


## lap_clock을 0부터 0.01초씩 (계산만) 훑어 하는 일이 phase이고 진행이 p 이상인 첫 때
func _clock(m: Node, phase: String, p: float) -> float:
	var t = m.state.truck(0)
	var c := 0.0
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) == phase and Trip.lap_stop_progress(m.balance, m.state, 0) >= p:
			return c
		c += 0.01
	return 0.0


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
				if op[3].a >= 1.0:   # 잔상(반투명 트럭)은 뺌
					img.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(op[2].position))
			"rect":
				img.fill_rect(Rect2i(op[1]), op[2])
			"poly":
				for i in range(1, op[1].size() - 1):
					_tri(img, [op[1][0], op[1][i], op[1][i + 1]], op[2])
			"circle":
				var c: Vector2 = op[1]
				for y in range(floori(c.y - op[2]), ceili(c.y + op[2]) + 1):
					for x in range(floori(c.x - op[2]), ceili(c.x + op[2]) + 1):
						if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and Vector2(x + 0.5, y + 0.5).distance_to(c) <= op[2]:
							img.set_pixel(x, y, op[3])
	return img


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
