## v10c U2 전화번호부 창 (UI_PLAN 6장 [확정]): 운전 화면·마을의 전화 아이콘을 누르면 큰 화면 가운데 뜬다 (가게 밖, 어디서나).
##   내용은 예전 튜닝숍 [방문] 칸 그대로 (visit_tab.gd: 이번 주 손님·방문일·명장 보너스·전화번호부 [전화]) + [닫기]
##   주간 예고 전화가 와 있으면 main.gd가 이 창 위에 요일 고르는 창(call_dialog.gd)을 같이 띄운다
extends PanelContainer

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const VisitTab = preload("res://scripts/ui/visit_tab.gd")

signal close_pressed

var visit: VisitTab
var close_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	visit = VisitTab.new()
	_box.add_child(visit)
	close_button = Button.new()
	close_button.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	close_button.pressed.connect(close_pressed.emit)
	_box.add_child(close_button)
	retranslate()
	set_ui_scale(1.0)


func retranslate() -> void:
	close_button.text = tr("SETTINGS_CLOSE")


## 크기 배수 (1 = v0 패널 크기 기준. 요일 고르는 창과 같은 폭)
func set_ui_scale(s: float) -> void:
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	close_button.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.PANEL_BUTTON_SIZE * s))))
	visit.set_ui_scale(s)
	reset_size()


## 보이는 동안 매 프레임 (main.gd)
func refresh(b: Balance, s: GameState) -> void:
	visit.refresh(b, s)
	reset_size()
