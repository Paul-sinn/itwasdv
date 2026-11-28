## v11 U55 "우리 회사 로고를 고르세요" 창 (큰 화면 가운데). 새 게임 처음 (main: 진짜 저장이고 아직 안 골랐으면 큰 화면을 열 때) + [설정] 회사 로고 [바꾸기].
## 15개 격자 (24칸 그림 짝수배, U57, 누르면 그것만 눌림) → 아래 미리보기 = 우리 트럭 옆면에 붙은 모습 (side 트럭 그림 + 짐칸 옆면 판 가운데 Feel.SIDE_TRUCK_PANEL,
## 24칸 그림 1배를 트럭과 같은 정수배로)
## → [이걸로 시작] (설정에서 열면 [이걸로 바꾸기] + [닫기]). 고른 값은 main이 GameState.logo에 넣고 저장
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const SIDE_DIR := "res://art/style/side/"

signal picked(n: int)   ## [이걸로 시작]·[이걸로 바꾸기]
signal close_pressed    ## [닫기] (설정에서 연 때만)

var buttons: Array[Button] = []   ## 로고 0~14
var icons: Array[TextureRect] = []   ## U57 칸마다 24칸 그림 (버튼 가운데, 정수배 크기: Button.expand_icon은 정수배가 아니라 뭉개짐)
var ok_button: Button
var close_button: Button
var preview: Control
var choice := 0          ## 지금 고른 로고
var first := true        ## 새 게임 처음 ([이걸로 시작], [닫기] 없음) / 설정 ([이걸로 바꾸기] + [닫기])
var preview_shown := {}  ## 확인용: 미리보기에 그린 { truck, logo (경로), at (Rect2, 창 좌표) }

var _style: StyleBoxFlat
var _box: VBoxContainer
var _title: Label
var _sub: Label
var _grid: GridContainer
var _group := ButtonGroup.new()
var _font_sizes := {}
var _scale := 1.0
var _truck: Texture2D
var _spot := Feel.SIDE_SHAPE_TRUCK_LOGO   ## 트럭 그림 안 로고 자리 (그림이 있으면 짐칸 옆면 판, side_view._logo_spot과 같게)
var _logo: Texture2D                       ## 고른 로고 24칸 그림 (없으면 null)
var _logo_used := Rect2()                  ## 그 그림의 보이는 칸 (고를 때 잼: 그리는 중에 get_image를 부르면 진짜 창(GL)에서 다음 그림이 흰색으로 나옴, rec55)


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_STAR
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	_title = _label(Feel.PANEL_TITLE_SIZE, Feel.COLOR_STAR)
	_sub = _label(Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_grid = GridContainer.new()
	_grid.columns = Feel.LOGO_GRID_COLUMNS
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(_grid)
	for n in GameState.LOGO_COUNT:
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = _group
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_pick.bind(n))
		_grid.add_child(b)
		buttons.append(b)
		var icon := TextureRect.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_SCALE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.set_anchors_preset(Control.PRESET_CENTER)
		var p := Logos.path(n)
		icon.texture = load(p) as Texture2D if ResourceLoader.exists(p) else null
		b.add_child(icon)
		icons.append(icon)
	preview = Control.new()
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	preview.draw.connect(_draw_preview)
	_box.add_child(preview)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(row)
	ok_button = _button(row)
	ok_button.pressed.connect(func(): picked.emit(choice))
	close_button = _button(row)
	close_button.pressed.connect(close_pressed.emit)
	_truck = load(SIDE_DIR + "truck.png") as Texture2D if ResourceLoader.exists(SIDE_DIR + "truck.png") else null
	if _truck != null:
		_spot = Feel.SIDE_TRUCK_PANEL[Feel.SIDE_TRUCK]
	retranslate()
	set_ui_scale(_scale)


## 연다: now = 지금 내 로고 (그것이 눌린 채), is_first = 새 게임 처음 ([이걸로 시작]만)
func open(now: int, is_first: bool) -> void:
	first = is_first
	_pick(clampi(now, 0, GameState.LOGO_COUNT - 1))
	retranslate()
	visible = true
	reset_size()


func _pick(n: int) -> void:
	choice = n
	for i in buttons.size():   # 눌린 칸은 늘 하나 (set_pressed_no_signal은 ButtonGroup의 다른 칸을 안 풂, rec55 거북이·펭귄 둘 다 테두리)
		buttons[i].set_pressed_no_signal(i == n)
	var p := Logos.path(n)
	_logo = load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null
	_logo_used = Rect2(_logo.get_image().get_used_rect()) if _logo != null else Rect2()
	preview.queue_redraw()


func retranslate() -> void:
	_title.text = tr("LOGO_TITLE")
	_sub.text = tr("LOGO_SUB")
	ok_button.text = tr("LOGO_START" if first else "LOGO_CHANGE")
	close_button.text = tr("SETTINGS_CLOSE")
	close_button.visible = not first


## 크기 배수 (main._fit). 로고 칸·미리보기는 정수배 (픽셀 그림이 안 뭉개지게)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER_DANGER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	var gap := int(roundf(Feel.PANEL_GAP_SMALL * s))
	_grid.add_theme_constant_override("h_separation", gap)
	_grid.add_theme_constant_override("v_separation", gap)
	var cell := 24.0 * _logo_k()
	for i in buttons.size():
		var b := buttons[i]
		b.custom_minimum_size = Vector2(cell, cell) + Vector2(gap, gap) * 2.0
		icons[i].offset_left = -cell / 2.0   # 버튼 가운데에 정확히 24 × k칸
		icons[i].offset_top = -cell / 2.0
		icons[i].offset_right = cell / 2.0
		icons[i].offset_bottom = cell / 2.0
		for st in ["pressed", "hover_pressed"]:   # 고른 칸: 금색 테두리 (rec55: 어두운 바탕만으로는 잘 안 보임)
			var box := StyleBoxFlat.new()
			box.bg_color = Feel.COLOR_PANEL_BG.lightened(0.15)
			box.border_color = Feel.COLOR_STAR
			box.set_border_width_all(maxi(2, roundi(2.0 * s)))
			box.set_corner_radius_all(maxi(1, roundi(Feel.PANEL_RADIUS * s)))
			b.add_theme_stylebox_override(st, box)
	var tk := _truck_k()
	var tsize := Vector2(_truck.get_size()) if _truck != null else Vector2(73, 43)
	preview.custom_minimum_size = tsize * tk
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()
	preview.queue_redraw()


## 격자 로고 배수: 24칸 그림 짝수배 (U55 48칸 1배 = 24칸 2배와 같은 크기, 창 배수 1.5 아래면 2배)
func _logo_k() -> int:
	return 2 * maxi(1, floori(_scale * Feel.LOGO_CELL_SCALE))


## 미리보기 트럭 배수 (정수)
func _truck_k() -> int:
	return maxi(1, floori(_scale * Feel.LOGO_PREVIEW_SCALE))


## 미리보기: 트럭 그림 (없으면 도형 상자) + 고른 로고 24칸을 로고 자리 가운데에 (보이는 칸 기준, 트럭과 같은 배수)
func _draw_preview() -> void:
	var k := float(_truck_k())
	var tsize := Vector2(_truck.get_size()) if _truck != null else Vector2(73, 43)
	if _truck != null:
		preview.draw_texture_rect(_truck, Rect2(Vector2.ZERO, tsize * k), false)
	else:
		preview.draw_rect(Rect2(Vector2.ZERO, tsize * k), Feel.COLOR_PANEL_BG.lightened(0.6))
	if _logo == null:
		preview_shown = { "truck": _truck != null, "logo": "", "at": Rect2() }
		return
	var used := _logo_used
	var spot := Rect2(_spot.position * k, _spot.size * k)
	var at := (spot.get_center() - (used.position + used.size / 2.0) * k).floor()
	preview.draw_texture_rect(_logo, Rect2(at, _logo.get_size() * k), false)
	preview_shown = { "truck": _truck != null, "logo": _logo.resource_path, "at": Rect2(preview.global_position + at + used.position * k, used.size * k) }


func _label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[l] = font_size
	_box.add_child(l)
	return l


func _button(parent: Node) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	_font_sizes[b] = Feel.PANEL_BUTTON_SIZE
	parent.add_child(b)
	return b
