## v11 U24 상하차 줄임 합계 한 줄 + 막대 (튜닝숍 사이드 스텝 탭·물류센터 [능력치] 상하차 줄이 같이 씀).
##   "상하차 줄임 합계 62% / 80% (80% 이상이면 싣기·정차 0초)" + 막대 (80%에서 꽉 참),
##   0초면 "싣기·정차 0초! (상하차 줄임 합계 85%)" 글자·막대 금색. 값은 Trip.unload_cut·unload_zero, 80% = balance unload_zero_at
extends VBoxContainer

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")

var text: Label
var bar: ProgressBar
var _fill: StyleBoxFlat
var _scale := 1.0


func _ready() -> void:
	text = Label.new()
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(text)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Feel.COLOR_UNLOAD_BAR_BG
	_fill = StyleBoxFlat.new()
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", _fill)
	add_child(bar)
	add_theme_constant_override("separation", 1)
	set_ui_scale(_scale)


## 트럭 i의 지금 값으로 (보이는 동안 매 프레임)
func refresh(b: Balance, s: GameState, i: int) -> void:
	var zero := Trip.unload_zero(b, s, i)
	text.text = line(b, s, i)
	text.add_theme_color_override("font_color", Feel.COLOR_UNLOAD_ZERO if zero else Feel.COLOR_DIM)
	bar.max_value = b.unload_zero_at
	bar.value = minf(Trip.unload_cut(b, s, i), b.unload_zero_at)
	_fill.bg_color = Feel.COLOR_UNLOAD_ZERO if zero else Feel.COLOR_UNLOAD_BAR


## 한 줄 글 (확인·[?] 창도 이것)
static func line(b: Balance, s: GameState, i: int) -> String:
	var cut := Fmt.percent(Trip.unload_cut(b, s, i))
	if Trip.unload_zero(b, s, i):
		return TranslationServer.translate("UNLOAD_ZERO") % cut
	var at := Fmt.percent(b.unload_zero_at)
	return TranslationServer.translate("UNLOAD_SUM") % [cut, at, at]


func set_ui_scale(s: float) -> void:
	_scale = s
	if text == null:
		return
	text.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.PANEL_SMALL_SIZE * s))))
	bar.custom_minimum_size.y = maxf(2.0, roundf(Feel.UNLOAD_BAR_HEIGHT * s))
