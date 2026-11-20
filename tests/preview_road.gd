## v10c 운전 화면 미리보기 PNG (창 없이). 확인 스크립트가 아니라 도우미. (U12에서 만들고 U14·U14b에서 고침)
## 화면 없는 실행은 그림 캔버스(SubViewport)를 PNG로 못 뽑아서, town.gd Picture가 그린 것(log: 다각형·그림·타원)을
## 여기서 작은 소프트웨어 그리기로 다시 그린다. 트럭은 그림 파일을 바닥 가운데에. 연출(연기·바람선 등)은 뺌.
## U14b 결과: 시골 2번 집 하나를 먼 곳 → 중간 → 트럭 옆(선 때) → 지나간 뒤 4장 (진행 0.1·1.6·2·지난 뒤. 구간 길이만큼 앞의 3번 집도 보임). 위 두 줄 = 큰 화면 480x270 (왼→오, 위→아래),
## 맨 아래 줄 = 작은 창 180x270 4장 (같은 순서). 전체 2배
##
## 실행 (창이 안 뜸):
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/preview_road.gd -- "--out=<PNG 경로>"
##   (--out이 없으면 프로젝트 바깥 _reports/ui_v10c_u14b_preview.png)
extends SceneTree

const Feel = preload("res://scripts/ui/feel.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_preview.json"
const TEST_SETTINGS := "user://test_preview_settings.cfg"
const COMING := [0.1, 1.6]    ## 다가오는 2번 집: 진행 (Trip.lap_stop_progress). 0.1 = 먼 곳, 1.6 = 중간
const PASSED := 0.9           ## 지나간 뒤: 섰던 집 거리 (트럭 깊이보다 가까움 → 더 크고 화면 밖으로 나가는 중)
const GAP := 8

var _cache := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var out := ProjectSettings.globalize_path("res://").path_join("../_reports/ui_v10c_u14b_preview.png").simplify_path()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	Save.delete_file(TEST_SAVE)
	root.size = Feel.BACK_SMALL_CANVAS
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	m.drive_view = "back"   # v11: 뒤에서 보는 옛 운전 화면 미리보기 (옆 화면은 preview_side.gd)
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS if mode == ScreenMode.Mode.SMALL else Vector2i(1440, 810))
	Engine.time_scale = 0.0   # 게임은 멈춤 (그림도 안 흐름: 그림은 진짜 시간이 아니라 delta로)
	await _frames(3)
	var small := await _moments(m)
	await Walk.to_drive(self, m)
	await _frames(3)
	var big := await _moments(m)
	var sheet := Image.create(480 * 2 + GAP, 270 * 3 + GAP * 2, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	for i in 4:
		sheet.blit_rect(big[i], Rect2i(0, 0, 480, 270), Vector2i((i % 2) * (480 + GAP), (i / 2) * (270 + GAP)))
		sheet.blit_rect(small[i], Rect2i(0, 0, 180, 270), Vector2i(i * (180 + GAP), (270 + GAP) * 2))
	sheet.resize(sheet.get_width() * 2, sheet.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var err := sheet.save_png(out)
	print("미리보기 %s → %s" % [error_string(err), out])
	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit(0 if err == OK else 1)


## 지금 화면에서 시골 2번 집 4장: 먼 곳·중간 (COMING), 선 때 (트럭 옆), 떠난 뒤 PASSED 거리. lap_clock을 앞으로만 옮김 (땅 거리가 진행도로 쌓임)
func _moments(m: Node) -> Array:
	var t = m.state.truck(0)
	t.lap_chain = PackedByteArray()
	t.lap_delay = 0.0
	var pic = m.town.picture
	var out := []
	for p: float in COMING:
		t.lap_clock = _clock(m, p, "drive")
		await _frames(2)
		out.append(await _shot(m, pic.travel))
	t.lap_clock = _clock(m, 2.0, "stop")
	await _frames(2)
	out.append(await _shot(m, pic.travel))
	t.lap_clock = _clock(m, 2.0 + (pic.near_z() - PASSED) / pic.leg_len, "drive")
	await _frames(2)
	out.append(await _shot(m, pic.travel))
	return out


## lap_clock을 0부터 0.01초씩 (계산만) 훑어 Trip.phase가 want이고 진행이 p 이상인 첫 때
func _clock(m: Node, p: float, want: String) -> float:
	var t = m.state.truck(0)
	var c := 0.0
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) == want and Trip.lap_stop_progress(m.balance, m.state, 0) >= p - 0.000001:
			return c
		c += 0.01
	return 0.0


## 지금 화면(작은 창 180 / 큰 화면 480)의 운전 그림을 달린 거리 t에서 한 장
func _shot(m: Node, t: float) -> Image:
	var pic = m.town.picture
	pic.set_process(false)
	pic.travel = t
	pic.log = []
	pic.queue_redraw()
	await _frames(2)
	var ops: Array = pic.log
	pic.log = null
	pic.set_process(true)
	var size := Vector2i(pic.canvas)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color.BLACK)
	for op: Array in ops:
		match op[0]:
			"poly": _poly(img, op[1], op[2], PackedVector2Array(), null)
			"uv": _poly(img, op[1], op[4], op[2], _image(op[3]))
			"ellipse": _ellipse(img, op[1], op[2], op[3], op[4])
	var truck = m.town.trucks[m.town.view_truck]
	if truck.art != null:
		var r: Rect2 = truck.body_rect()
		_poly(img, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), Color.WHITE,
				PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), _image(truck.art))
	print("    %dx%d 달린 거리 %s: 그린 것 %d개, 길가 물건 %d개, 어깨 띠 %d, 밭 %d, 지평선 %d" % [size.x, size.y, t, ops.size(), pic.marks.size(),
			pic.strips.size(), pic.fields_shown.size(), pic.tree_line.size()])
	return img


func _image(t: Texture2D) -> Image:
	if not _cache.has(t):
		var i := t.get_image()
		if i.is_compressed():
			i.decompress()
		i.convert(Image.FORMAT_RGBA8)
		_cache[t] = i
	return _cache[t]


## 다각형 (부채꼴 세모들, GPU처럼 화소 가운데로 판정). uvs가 있으면 그림을 가장 가까운 점으로
func _poly(img: Image, p: PackedVector2Array, color: Color, uvs: PackedVector2Array, src: Image) -> void:
	for i in range(1, p.size() - 1):
		_tri(img, [p[0], p[i], p[i + 1]], color, [uvs[0], uvs[i], uvs[i + 1]] if src != null else [], src)


func _tri(img: Image, v: Array, color: Color, uv: Array, src: Image) -> void:
	var area: float = (v[1] - v[0]).cross(v[2] - v[0])
	if absf(area) < 0.0001:
		return
	var x0 := maxi(0, floori(minf(v[0].x, minf(v[1].x, v[2].x))))
	var x1 := mini(img.get_width() - 1, ceili(maxf(v[0].x, maxf(v[1].x, v[2].x))))
	var y0 := maxi(0, floori(minf(v[0].y, minf(v[1].y, v[2].y))))
	var y1 := mini(img.get_height() - 1, ceili(maxf(v[0].y, maxf(v[1].y, v[2].y))))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var q := Vector2(x + 0.5, y + 0.5)
			var w0: float = (v[2] - v[1]).cross(q - v[1]) / area
			var w1: float = (v[0] - v[2]).cross(q - v[2]) / area
			var w2 := 1.0 - w0 - w1
			if w0 < 0.0 or w1 < 0.0 or w2 < 0.0:
				continue
			var c := color
			if src != null:
				var u: Vector2 = uv[0] * w0 + uv[1] * w1 + uv[2] * w2
				c = src.get_pixel(clampi(floori(u.x * src.get_width()), 0, src.get_width() - 1), clampi(floori(u.y * src.get_height()), 0, src.get_height() - 1)) * color
			if c.a > 0.0:
				img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


func _ellipse(img: Image, c: Vector2, rx: float, ry: float, color: Color) -> void:
	for y in range(maxi(0, floori(c.y - ry)), mini(img.get_height(), ceili(c.y + ry) + 1)):
		for x in range(maxi(0, floori(c.x - rx)), mini(img.get_width(), ceili(c.x + rx) + 1)):
			if pow((x + 0.5 - c.x) / rx, 2) + pow((y + 0.5 - c.y) / ry, 2) <= 1.0:
				img.set_pixel(x, y, img.get_pixel(x, y).blend(color))


func _frames(n: int) -> void:
	for i in n:
		await process_frame
