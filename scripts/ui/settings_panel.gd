## 큰 화면 [설정]을 누르면 가운데 뜨는 화면. v8b: 묶음 + [기본값으로] [닫기]
##   v10d 묶음 3개: 작은 창 (크기 1배·2배, 항상 위) / 큰 화면 (창 모드·전체 화면, 창 크기 2배~ 모니터에 들어가는 것만) /
##   그 밖 (언어, 숫자 표기, 알림, 급송 요청 전화, 움직임 줄이기)
## 고르면 신호만 보낸다. 저장·적용은 main.gd (Prefs 값: pref_picked → Prefs.set_value, 급송 전화: 게임 저장,
## 작은 창·큰 화면: screen_mode.gd). 지금 값은 main.gd가 show_style()·show_small()·show_big_scale()·show_rush()·show_prefs()로 알려준다.
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")

signal style_picked(style: ScreenMode.FullStyle)
signal close_pressed
signal rush_picked(on: bool)   ## 급송 요청 전화 켜기 / 끄기
signal pref_picked(key: String, value: Variant)   ## Prefs 키와 고른 값
signal defaults_pressed
signal small_scale_picked(k: int)   ## 작은 창 크기 (Feel.SMALL_SCALES)
signal on_top_picked(on: bool)      ## 작은 창 항상 위
signal big_scale_picked(k: int)     ## 큰 화면 창 크기 배수
signal logo_pressed                 ## v11 U55 회사 로고 [바꾸기] → main이 고르는 창

## 그 밖 묶음 Prefs 줄 [이름 번역 키, Prefs 키] (급송 전화 줄 앞). 값 버튼은 Prefs.CHOICES 순서
const OTHER_ROWS := [["SETTINGS_LANGUAGE", "ui/locale"], ["SETTINGS_NOTICES", "ui/notices"]]   ## v11 U58 숫자 표기 줄 지움 (돈은 늘 달러)
## 값 버튼 글 번역 키 (켜기/끄기는 _value_text가 만듦)
const VALUE_KEYS := {
	"ui/locale": { "ko": "SETTINGS_LOCALE_KO", "en": "SETTINGS_LOCALE_EN" },
}

var fullscreen_button: Button
var windowed_button: Button
var close_button: Button
var rush_on_button: Button
var rush_off_button: Button
var defaults_button: Button
var logo_icon: TextureRect   ## v11 U55 회사 로고 줄: 지금 로고 (24칸)
var logo_button: Button      ## U55 [바꾸기]
var pref_buttons := {}   ## Prefs 키 → { 값: 버튼 }
var small_scale_buttons := {}   ## 작은 창 배수 → 버튼
var on_top_on_button: Button
var on_top_off_button: Button
var big_scale_buttons := {}     ## 큰 화면 창 배수 → 버튼 (모니터에 들어가는 것만. show_big_scale이 만듦)
var _big_scale_row: HBoxContainer
var bgm_slider: HSlider         ## v11 U64 배경음 크기 0~100 (라디오 왼쪽 손잡이와 같은 값)

var _style: StyleBoxFlat
var _box: VBoxContainer
var _rows: Array[BoxContainer] = []      ## 버튼 줄 (간격을 배수로)
var _grids: Array[GridContainer] = []    ## 묶음마다 [이름 | 버튼 줄] 표
var _keys := {}         ## 글자 → 번역 키 (언어를 바꾸면 retranslate가 다시 씀)
var _font_sizes := {}   ## 글자 → 배수 곱하기 전 크기
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)

	_box = VBoxContainer.new()
	add_child(_box)
	_label(_box, "SETTINGS", Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)

	var small := _group("SETTINGS_GROUP_SMALL")
	var size_row := _row(small, "SETTINGS_SMALL_SIZE")
	for k: int in Feel.SMALL_SCALES:
		small_scale_buttons[k] = _scale_button(size_row, k, small_scale_picked)
	var top := _row(small, "SETTINGS_SMALL_ON_TOP")
	on_top_on_button = _toggle(top, "SETTINGS_ON")
	on_top_off_button = _toggle(top, "SETTINGS_OFF")
	on_top_on_button.pressed.connect(func(): on_top_picked.emit(true))
	on_top_off_button.pressed.connect(func(): on_top_picked.emit(false))

	var big := _group("SETTINGS_GROUP_BIG")
	var screen := _row(big, "SETTINGS_SCREEN")
	fullscreen_button = _toggle(screen, "SETTINGS_FULLSCREEN")
	windowed_button = _toggle(screen, "SETTINGS_WINDOWED")
	fullscreen_button.pressed.connect(func(): style_picked.emit(ScreenMode.FullStyle.FULLSCREEN))
	windowed_button.pressed.connect(func(): style_picked.emit(ScreenMode.FullStyle.WINDOWED))
	_big_scale_row = _row(big, "SETTINGS_WINDOW_SIZE")
	_label(_box, "SETTINGS_WINDOWED_NOTE", Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)

	var other := _group("SETTINGS_GROUP_OTHER")
	for r: Array in OTHER_ROWS:
		_pref_row(other, r[0], r[1])
	var rush := _row(other, "SETTINGS_RUSH")
	rush_on_button = _toggle(rush, "SETTINGS_ON")
	rush_off_button = _toggle(rush, "SETTINGS_OFF")
	rush_on_button.pressed.connect(func(): rush_picked.emit(true))
	rush_off_button.pressed.connect(func(): rush_picked.emit(false))
	_pref_row(other, "SETTINGS_REDUCE_MOTION", "ui/reduce_motion")
	_pref_row(other, "SETTINGS_FX_SHORT", "ui/fx_short")   # v11 U50
	_pref_row(other, "SETTINGS_TRUCK_FX", "ui/truck_fx")   # v11 U77
	_pref_row(other, "SETTINGS_GUIDE", "ui/guide")
	var bgm := _row(other, "SETTINGS_BGM")   # v11 U64 배경음 크기 막대 + 켜기/끄기 (라디오와 같은 Prefs 값)
	bgm_slider = HSlider.new()
	bgm_slider.max_value = 100
	bgm_slider.step = Feel.RADIO_VOLUME_STEP
	bgm_slider.focus_mode = Control.FOCUS_NONE
	bgm_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bgm_slider.value_changed.connect(func(v: float): pref_picked.emit("audio/bgm_volume", int(v)))
	bgm.add_child(bgm_slider)
	pref_buttons["audio/bgm_on"] = {}
	for v: bool in [true, false]:
		_pref_button(bgm, "audio/bgm_on", v)
	var logo_row := _row(other, "SETTINGS_LOGO")   # v11 U55 지금 로고 + [바꾸기]
	logo_icon = TextureRect.new()
	logo_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logo_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_row.add_child(logo_icon)
	logo_button = _button(logo_row, "SETTINGS_LOGO_CHANGE", Feel.PANEL_TEXT_SIZE)
	logo_button.pressed.connect(func(): logo_pressed.emit())

	var bottom := HBoxContainer.new()
	_box.add_child(bottom)
	_rows.append(bottom)
	defaults_button = _button(bottom, "SETTINGS_DEFAULTS", Feel.PANEL_BUTTON_SIZE)
	close_button = _button(bottom, "SETTINGS_CLOSE", Feel.PANEL_BUTTON_SIZE)
	defaults_button.pressed.connect(func(): defaults_pressed.emit())
	close_button.pressed.connect(func(): close_pressed.emit())
	set_ui_scale(_scale)


## 지금 값 표시 (누른 상태로). 신호는 안 보냄
func show_style(style: ScreenMode.FullStyle) -> void:
	fullscreen_button.set_pressed_no_signal(style == ScreenMode.FullStyle.FULLSCREEN)
	windowed_button.set_pressed_no_signal(style == ScreenMode.FullStyle.WINDOWED)


## 작은 창 크기·항상 위 지금 값 표시. 신호는 안 보냄
func show_small(k: int, on_top: bool) -> void:
	for s: int in small_scale_buttons:
		small_scale_buttons[s].set_pressed_no_signal(s == k)
	on_top_on_button.set_pressed_no_signal(on_top)
	on_top_off_button.set_pressed_no_signal(not on_top)


## 큰 화면 창 크기: 고를 수 있는 배수(모니터가 바뀌면 버튼을 다시 만듦)·지금 배수. 전체 화면이면 못 누름. 신호는 안 보냄
func show_big_scale(choices: Array, current: int, windowed: bool) -> void:
	if big_scale_buttons.keys() != choices:
		for b: Button in big_scale_buttons.values():
			_font_sizes.erase(b)
			b.free()
		big_scale_buttons.clear()
		for k: int in choices:
			big_scale_buttons[k] = _scale_button(_big_scale_row, k, big_scale_picked)
		set_ui_scale(_scale)
	for k: int in big_scale_buttons:
		big_scale_buttons[k].set_pressed_no_signal(k == current)
		big_scale_buttons[k].disabled = not windowed


## 급송 요청 전화 지금 값 표시 (누른 상태로). 신호는 안 보냄
func show_rush(on: bool) -> void:
	rush_on_button.set_pressed_no_signal(on)
	rush_off_button.set_pressed_no_signal(not on)


## Prefs 지금 값 표시 (누른 상태로). 언어는 지금 쓰는 언어. 신호는 안 보냄
func show_prefs() -> void:
	for key: String in pref_buttons:
		var cur: Variant = Prefs.get_value(key)
		if key == "ui/locale":
			cur = "ko" if TranslationServer.get_locale().begins_with("ko") else "en"
		for v: Variant in pref_buttons[key]:
			pref_buttons[key][v].set_pressed_no_signal(v == cur)
	bgm_slider.set_value_no_signal(Prefs.get_value("audio/bgm_volume"))


## 언어를 바꾸면 main.gd가 부름 (propagate_call)
func retranslate() -> void:
	for c: Control in _keys:
		c.text = tr(_keys[c])
	for key: String in pref_buttons:
		for v: Variant in pref_buttons[key]:
			pref_buttons[key][v].text = _value_text(key, v)
	for buttons: Dictionary in [small_scale_buttons, big_scale_buttons]:
		for k: int in buttons:
			buttons[k].text = tr("SETTINGS_SCALE") % k


## 크기 배수 (1 = v0 패널 크기 기준)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_PANEL_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for row: BoxContainer in _rows:
		row.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for g: GridContainer in _grids:
		g.add_theme_constant_override("h_separation", int(roundf(Feel.PANEL_GAP * s)))
		g.add_theme_constant_override("v_separation", int(roundf(Feel.SETTINGS_ROW_GAP * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	logo_icon.custom_minimum_size = Vector2.ONE * Feel.LOGO_ROW_PX * maxi(1, floori(s))   # U55 24칸 그림 정수배
	bgm_slider.custom_minimum_size.x = Feel.SETTINGS_BGM_SLIDER * s
	reset_size()


## v11 U55 지금 회사 로고 (열 때·고른 뒤). 신호는 안 보냄
func show_logo(n: int) -> void:
	var p := Logos.path(n)
	logo_icon.texture = load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null


## 묶음 제목 + 표 (이름 | 버튼 줄)
func _group(key: String) -> GridContainer:
	_label(_box, key, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
	var grid := GridContainer.new()
	grid.columns = 2
	_box.add_child(grid)
	_grids.append(grid)
	return grid


## 표에 한 줄: 이름 + 버튼 줄 (줄 안 버튼은 하나만 눌림)
func _row(grid: GridContainer, key: String) -> HBoxContainer:
	var title := _label(grid, key, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.set_meta("group", ButtonGroup.new())
	grid.add_child(row)
	_rows.append(row)
	return row


func _pref_row(grid: GridContainer, name_key: String, key: String) -> void:
	var row := _row(grid, name_key)
	pref_buttons[key] = {}
	for v: Variant in Prefs.CHOICES[key]:
		_pref_button(row, key, v)


func _pref_button(row: HBoxContainer, key: String, v: Variant) -> void:
	var btn := _toggle(row, "")
	btn.text = _value_text(key, v)
	btn.pressed.connect(func(): pref_picked.emit(key, v))
	pref_buttons[key][v] = btn


## 배수 버튼 ("2배"). 누르면 picked(k)
func _scale_button(row: HBoxContainer, k: int, picked: Signal) -> Button:
	var b := _toggle(row, "")
	b.text = tr("SETTINGS_SCALE") % k
	b.pressed.connect(func(): picked.emit(k))
	return b


func _value_text(key: String, v: Variant) -> String:
	if v is bool:   # 알림·움직임 줄이기
		return tr("SETTINGS_ON" if v else "SETTINGS_OFF")
	return tr(VALUE_KEYS[key][v])


func _label(parent: Node, key: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = tr(key)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys[l] = key
	_font_sizes[l] = font_size
	parent.add_child(l)
	return l


func _button(parent: Node, key: String, font_size: int) -> Button:
	var btn := Button.new()
	if key != "":
		btn.text = tr(key)
		_keys[btn] = key
	btn.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[btn] = font_size
	parent.add_child(btn)
	return btn


## 줄 안에서 하나만 눌리는 버튼. 고른 쪽은 글자를 노랗게 (눌린 모양만으로는 잘 안 보여서)
func _toggle(row: HBoxContainer, key: String) -> Button:
	var b := _button(row, key, Feel.PANEL_TEXT_SIZE)
	b.toggle_mode = true
	b.button_group = row.get_meta("group")
	b.add_theme_color_override("font_pressed_color", Feel.COLOR_STAR)
	b.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_STAR)
	return b
