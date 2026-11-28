## v11 U64 자동차 라디오 판 (다듬기 13 더함·더함 2). 오른쪽 위 음표 단추(main.music_button)로 열고 닫음 (다시 누르거나 밖을 누르면 닫힘, Esc도).
## 그림 = A6 art/style/radio (조각 자리는 radio_layout.json을 Feel.RADIO_*로 옮겨 적음, check_bgm이 대조). 그림이 없는 조각은 도형.
## 크기 = Feel.RADIO_SIZE × 캔버스 배수 (RADIO_MAX_SCALE까지, 오른쪽 위 위 단추 줄 아래).
## 누름 단추 5개 = 방송 자동·시골·주택가·도시 (Feel.RADIO_STATIONS, 고른 것만 눌림) + 다음 곡. 켜짐 불 고리 = 켜기/끄기.
## 오른쪽 손잡이 = 지금 방송 안 곡 넘기기, 왼쪽 손잡이 = 소리 크기 (RADIO_VOLUME_STEP%씩). U64c: 손잡이 왼쪽 반 누르기 = 앞 (앞 곡·작게), 오른쪽 반 = 다음
## (다음 곡·크게), 누르는 넓이 = 그림 + 사방 RADIO_KNOB_HIT_PAD칸, 마우스를 올리면 양옆 ◀ ▶. 휠 = 판 어디서나 곡 넘기기 (소리 손잡이 위만 크기),
## 눈금 창 누르기 = 다음 곡. 끌기·오른쪽 단추는 없음 (사용자: 마우스로 돌리기 어려움).
## 눈금 창 = "방송 · N번 곡" + 곡마다 눈금 + 바늘 (그 방송 안 곡 자리). 값은 Prefs (설정 창 배경음 줄과 같은 값, 저장), 곡은 Bgm
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Bgm = preload("res://scripts/ui/bgm.gd")

var bgm: Bgm                  ## 곡 넘기기·효과음·지금 곡
var toggle_button: Button     ## 음표 단추 (밖 누르기에서 뺌)
var dial_label: Label         ## 눈금 창 글
var needle_x := -1.0          ## 바늘 x (판 안 칸, 방송 안 곡 자리로 움직임. 확인)
var knob_turns := 0           ## 오른쪽 손잡이가 돈 칸 (그림 8방향, 끝없이)
var drawn := {}               ## 이번 그림에 쓴 그림 이름 → true, 도형이면 "shape:<이름>" (확인)
var _k := 1                   ## 판 배수
var hover_knob := ""          ## U64c 마우스가 올라간 손잡이 (양옆 ◀ ▶, "" = 없음)
var _hover_next := false      ##   마우스가 손잡이 오른쪽 반 (▶ 진하게)
var _next_down := 0.0         ## 다음 곡 단추가 눌려 보일 남은 진짜 초
var _ms := 0
var _tex := {}
static var _icons := {}       ## [배수, 켜짐] → 음표 아이콘


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dial_label = Label.new()
	dial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dial_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	dial_label.add_theme_color_override("font_color", Feel.COLOR_RADIO_TEXT)
	dial_label.add_theme_constant_override("line_spacing", 0)
	dial_label.clip_text = true
	dial_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dial_label)
	_ms = Time.get_ticks_msec()


## 음표 아이콘 k배 (그림 icon_music / icon_music_off, 없으면 Feel.RADIO_NOTE 칸). 늘 정수배 그대로
static func icon(k: int, on: bool) -> Texture2D:
	var key := [k, on]
	if not _icons.has(key):
		var p := Feel.RADIO_DIR + ("icon_music.png" if on else "icon_music_off.png")
		var img: Image
		if ResourceLoader.exists(p):
			img = (load(p) as Texture2D).get_image()
			img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
		else:
			var rows: Array = Feel.RADIO_NOTE
			img = Image.create_empty(String(rows[0]).length() * k, rows.size() * k, false, Image.FORMAT_RGBA8)
			for y in rows.size():
				for x in String(rows[y]).length():
					if String(rows[y])[x] == "#":
						img.fill_rect(Rect2i(x * k, y * k, k, k), Feel.COLOR_TEXT if on else Feel.COLOR_DIM)
		_icons[key] = ImageTexture.create_from_image(img)
	return _icons[key]


## 오른쪽 위 자리: right = 판 오른쪽 끝 x, top = 판 위 y, k = 캔버스 배수 (RADIO_MAX_SCALE까지)
func place(right: float, top: float, k: int) -> void:
	_k = clampi(k, 1, Feel.RADIO_MAX_SCALE)
	size = Feel.RADIO_SIZE * _k
	position = Vector2(right - size.x, top)
	var d := Feel.RADIO_DIAL
	dial_label.position = (d.position + Vector2(1, 0)) * _k
	dial_label.size = Vector2(d.size.x - 2.0, d.size.y - Feel.RADIO_TICK_H - 1.0) * _k
	dial_label.add_theme_font_size_override("font_size", roundi(Feel.RADIO_FONT * _k))


## 방송 안 i번 곡 (n곡 중) 바늘 x (판 안 칸): 첫 곡 RADIO_NEEDLE.x ~ 끝 곡 RADIO_NEEDLE_END
static func needle_at(i: int, n: int) -> float:
	return Feel.RADIO_NEEDLE.position.x + (Feel.RADIO_NEEDLE_END - Feel.RADIO_NEEDLE.position.x) * i / maxf(1.0, n - 1.0)


## 소리 크기 손잡이 그림 번호 (0% = 7시 반 … 100% = 4시 반, 7칸)
static func volume_frame(v: int) -> int:
	return Feel.RADIO_VOLUME_FRAMES[roundi(v / 100.0 * (Feel.RADIO_VOLUME_FRAMES.size() - 1))]


## 손잡이 한 칸: d = +1 / −1. channel = 지금 방송 안 곡 넘기기 (치직), volume = 크기 (0~100에서 멈춤)
func turn(knob: String, d: int) -> void:
	if knob == "channel":
		knob_turns += d
		if bgm != null and Bgm.is_on():
			bgm.skip(d)
			bgm.sfx("radio_static")
	else:
		Prefs.set_value("audio/bgm_volume", clampi(Prefs.get_value("audio/bgm_volume") + d * Feel.RADIO_VOLUME_STEP, 0, 100))


## 누름 단추 i: 0~3 = 방송 (치직), 4 = 다음 곡 (치직). 딸깍
func press(i: int) -> void:
	if bgm != null:
		bgm.sfx("radio_click")
	if i < Feel.RADIO_STATIONS.size():
		if Prefs.get_value("audio/bgm_station") != Feel.RADIO_STATIONS[i]:
			Prefs.set_value("audio/bgm_station", Feel.RADIO_STATIONS[i])
			if bgm != null and Bgm.is_on():
				bgm.sfx("radio_static")
	else:
		_next_down = Feel.RADIO_BUTTON_DOWN_SECONDS
		turn("channel", 1)


## 켜짐 불 고리: 켜기/끄기 (딸깍)
func toggle_power() -> void:
	Prefs.set_value("audio/bgm_on", not Prefs.get_value("audio/bgm_on"))
	if bgm != null:
		bgm.sfx("radio_click")


## 화면 좌표 (확인·녹화): 손잡이 가운데, 누름 단추 i 가운데, 불 고리 가운데
func knob_global(n: String) -> Vector2:
	return global_position + _knob_center(n) * _k


## 손잡이 가운데 (판 칸)
func _knob_center(n: String) -> Vector2:
	return Feel.RADIO_KNOBS[n] + Vector2.ONE * Feel.RADIO_KNOB_SIZE / 2.0


func button_global(i: int) -> Vector2:
	return global_position + (Feel.RADIO_BUTTONS[i] + Feel.RADIO_BUTTON_SIZE / 2.0) * _k


func lamp_global() -> Vector2:
	return global_position + Feel.RADIO_LAMP_CLICK.get_center() * _k


## 판 안 자리 p(픽셀)의 손잡이 ("" = 없음). U64c 누르는 넓이 = 그림 네모 + 사방 RADIO_KNOB_HIT_PAD칸
func knob_at(p: Vector2) -> String:
	for n: String in Feel.RADIO_KNOBS:
		var pad := Vector2.ONE * Feel.RADIO_KNOB_HIT_PAD
		if Rect2((Feel.RADIO_KNOBS[n] - pad) * _k, (Vector2.ONE * Feel.RADIO_KNOB_SIZE + pad * 2.0) * _k).has_point(p):
			return n
	return ""


func _button_at(p: Vector2) -> int:
	for i in Feel.RADIO_BUTTONS.size():
		if Rect2(Feel.RADIO_BUTTONS[i] * _k, Feel.RADIO_BUTTON_SIZE * _k).has_point(p):
			return i
	return -1


## 눈금 창 글: 꺼짐 / "자동 · 시골 2번 곡" / "주택가 방송 · 3번 곡"
func dial_text() -> String:
	if not Bgm.is_on():
		return tr("RADIO_OFF")
	if bgm == null or bgm.track == "":
		return tr("RADIO_STATION_" + String(Prefs.get_value("audio/bgm_station")).to_upper())
	var n := bgm.playlist().find(bgm.track) + 1
	if Prefs.get_value("audio/bgm_station") == "auto":
		return tr("RADIO_DIAL_AUTO") % [tr("RADIO_MAP_" + bgm.station_map().to_upper()), n]
	return tr("RADIO_DIAL") % [tr("RADIO_STATION_" + bgm.station_map().to_upper()), n]


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	var dt := (now - _ms) / 1000.0
	_ms = now
	_next_down = maxf(0.0, _next_down - dt)
	if not visible:
		return
	var list: Array = bgm.playlist() if bgm != null else []
	var want := needle_at(maxi(0, list.find(bgm.track if bgm != null else "")), list.size())
	var span := Feel.RADIO_NEEDLE_END - Feel.RADIO_NEEDLE.position.x
	needle_x = want if needle_x < 0.0 or Prefs.get_value("ui/reduce_motion") else move_toward(needle_x, want, span * dt / Feel.RADIO_NEEDLE_SECONDS)
	dial_label.text = dial_text()
	queue_redraw()


func _get_tooltip(at: Vector2) -> String:
	var i := _button_at(at)
	if i >= 0:
		return tr("RADIO_NEXT") if i >= Feel.RADIO_STATIONS.size() else tr("RADIO_STATION_" + String(Feel.RADIO_STATIONS[i]).to_upper())
	return tr("RADIO_ONOFF") if Rect2(Feel.RADIO_LAMP_CLICK.position * _k, Feel.RADIO_LAMP_CLICK.size * _k).has_point(at) else ""


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:   # U64c 손잡이 위면 양옆 ◀ ▶ (마우스 쪽이 진함)
		hover_knob = knob_at(e.position)
		_hover_next = hover_knob != "" and e.position.x >= _knob_center(hover_knob).x * _k
		return
	if not (e is InputEventMouseButton):
		return
	accept_event()   # 판 위 누르기는 운전 화면으로 안 샘
	if not e.pressed:
		return
	var knob := knob_at(e.position)
	if e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:   # 판 어디서나 곡 넘기기, 소리 손잡이 위만 크기
		turn("volume" if knob == "volume" else "channel", 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
	elif e.button_index != MOUSE_BUTTON_LEFT:
		return
	elif knob != "":   # 왼쪽 반 = 앞 (앞 곡·작게), 오른쪽 반 = 다음 (다음 곡·크게)
		turn(knob, 1 if e.position.x >= _knob_center(knob).x * _k else -1)
	elif Rect2(Feel.RADIO_DIAL.position * _k, Feel.RADIO_DIAL.size * _k).has_point(e.position):   # 눈금 창 = 다음 곡
		turn("channel", 1)
	elif _button_at(e.position) >= 0:
		press(_button_at(e.position))
	elif Rect2(Feel.RADIO_LAMP_CLICK.position * _k, Feel.RADIO_LAMP_CLICK.size * _k).has_point(e.position):
		toggle_power()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT or what == NOTIFICATION_VISIBILITY_CHANGED:
		hover_knob = ""


## 판 밖을 누르면 닫힘 (음표 단추는 그 단추가 닫음). 누른 것은 아래로 그대로 감
func _input(e: InputEvent) -> void:
	if visible and e is InputEventMouseButton and e.pressed and not get_global_rect().has_point(e.position) \
			and (toggle_button == null or not toggle_button.get_global_rect().has_point(e.position)):
		visible = false


func _draw() -> void:
	drawn.clear()
	var k := float(_k)
	var on: bool = Bgm.is_on()
	_piece("radio_body", Rect2(Vector2.ZERO, Feel.RADIO_SIZE), Feel.COLOR_RADIO_BODY)
	var d := Feel.RADIO_DIAL
	if not on:   # 불 꺼진 눈금 창 (그림이 따로 없어 어두운 반투명, A6 보고 권함)
		draw_rect(Rect2(d.position * k, d.size * k), Feel.COLOR_RADIO_GLASS_OFF)
	var list: Array = bgm.playlist() if bgm != null else []
	for i in list.size():   # 곡마다 눈금 (바늘 가운데)
		draw_rect(Rect2(Vector2(needle_at(i, list.size()) + Feel.RADIO_NEEDLE.size.x / 2.0 - 0.5, d.end.y - Feel.RADIO_TICK_H) * k, Vector2(1, Feel.RADIO_TICK_H) * k), Feel.COLOR_RADIO_TEXT)
	_piece("radio_needle", Rect2(Vector2(roundf(needle_x), Feel.RADIO_NEEDLE.position.y), Feel.RADIO_NEEDLE.size), Feel.COLOR_RADIO_NEEDLE)
	for n: String in Feel.RADIO_KNOBS:
		var f: int = volume_frame(Prefs.get_value("audio/bgm_volume")) if n == "volume" else posmod(knob_turns, 8)
		_piece("radio_knob_%d" % f, Rect2(Feel.RADIO_KNOBS[n], Vector2.ONE * Feel.RADIO_KNOB_SIZE), Feel.COLOR_RADIO_KNOB, true)
	if hover_knob != "":   # U64c 손잡이 양옆 ◀ ▶ (누르는 넓이 안, 마우스가 있는 쪽이 진함)
		var c := _knob_center(hover_knob)
		var h := Feel.RADIO_HINT
		for side: int in [-1, 1]:
			var tip := c.x + side * (Feel.RADIO_KNOB_SIZE / 2.0 + Feel.RADIO_KNOB_HIT_PAD)
			var base := tip - side * h.x
			draw_colored_polygon(PackedVector2Array([Vector2(tip, c.y) * k, Vector2(base, c.y - h.y / 2.0) * k, Vector2(base, c.y + h.y / 2.0) * k]),
					Feel.COLOR_RADIO_HINT if (side > 0) == _hover_next else Feel.COLOR_RADIO_HINT_DIM)
		drawn["hint:" + hover_knob] = true
	var st := Feel.RADIO_STATIONS.find(Prefs.get_value("audio/bgm_station"))
	for i in Feel.RADIO_BUTTONS.size():
		var down: bool = i == st or (i == Feel.RADIO_STATIONS.size() and _next_down > 0.0)
		_piece("radio_button_down" if down else "radio_button_up", Rect2(Feel.RADIO_BUTTONS[i], Feel.RADIO_BUTTON_SIZE),
				Feel.COLOR_RADIO_BUTTON_DOWN if down else Feel.COLOR_RADIO_BUTTON)
	_piece("radio_lamp_on" if on else "radio_lamp_off", Feel.RADIO_LAMP, Feel.COLOR_RADIO_LAMP_ON if on else Feel.COLOR_RADIO_LAMP_OFF, true)


## 조각 그림 name을 r(판 안 칸)에 k배로. 없으면 도형 (round = 동그라미)
func _piece(name: String, r: Rect2, shape: Color, round := false) -> void:
	if not _tex.has(name):
		var p := Feel.RADIO_DIR + name + ".png"
		_tex[name] = load(p) as Texture2D if ResourceLoader.exists(p) else null
	var px := Rect2(r.position * _k, r.size * _k)
	if _tex[name] != null:
		draw_texture_rect(_tex[name], px, false)
		drawn[name] = true
	elif round:
		draw_circle(px.get_center(), px.size.x / 2.0, shape)
		drawn["shape:" + name] = true
	else:
		draw_rect(px, shape)
		drawn["shape:" + name] = true
