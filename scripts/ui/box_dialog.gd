## v11 U27 택배 보관함 창: 운전 화면·마을의 보관함 아이콘을 누르면 큰 화면 가운데 (전화번호부 창과 같은 틀).
##   제목 "택배 보관함" + [닫기] (U30: 제목 줄 오른쪽, 인벤토리가 2배 화면에서도 캔버스 안에 들게) + 보관함 칸 (box_tab.gd: 물류센터 [보관함] 탭과 같은 것)
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const BoxTab = preload("res://scripts/ui/box_tab.gd")

signal close_pressed

var tab: BoxTab
var close_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer
var _title: Label


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_BOX["gold"]
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	var top := HBoxContainer.new()
	_box.add_child(top)
	_title = Label.new()
	_title.add_theme_color_override("font_color", Feel.COLOR_BOX["gold"])
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	close_button = Button.new()
	close_button.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	close_button.pressed.connect(close_pressed.emit)
	top.add_child(close_button)
	tab = BoxTab.new()
	_box.add_child(tab)
	retranslate()
	set_ui_scale(1.0)


func retranslate() -> void:
	_title.text = tr("BOX_TITLE")
	close_button.text = tr("SETTINGS_CLOSE")
	tab.retranslate()


## 크기 배수 (1 = v0 패널 크기 기준. 전화번호부 창과 같은 폭)
func set_ui_scale(s: float) -> void:
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	_title.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.PANEL_TITLE_SIZE * s))))
	close_button.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.PANEL_BUTTON_SIZE * s))))
	tab.set_ui_scale(s)
	reset_size()
