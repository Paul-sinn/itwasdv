## 복귀 팝업: 게임을 켰을 때 "자리 비운 N시간 동안 +금액". [확인]을 누르면 닫힘.
## 보여주기만 한다. 금액 계산은 main.gd → economy.gd
## v11 U69 open_count: 금액이 0부터 차오름 (RETURN_COUNT_SECONDS, 끝으로 갈수록 느리게) + 큰 글자 뒤에서 동전이 튀어 오름. 팝업을 누르면 바로 끝 금액, 움직임 줄이기면 처음부터 끝 금액
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

var counting := false      ## U69 금액이 차오르는 중
var coins_shown := 0       ## 확인: 이번에 그린 동전 수 (차오르는 동안)
var _fmt := ""             ## RETURN_MAIN 글 (%s 자리 = 자리 비운 시간, 금액)
var _away := ""
var _money := 0
var _t0 := 0

var _main_label: Label
var _note_label: Label
var _ok: Button


func _ready() -> void:
	custom_minimum_size.x = Feel.POPUP_WIDTH
	var style := StyleBoxFlat.new()
	style.bg_color = Feel.COLOR_PANEL_BG
	style.border_color = Feel.COLOR_PAYOUT
	style.set_border_width_all(Feel.PANEL_BORDER)
	style.set_corner_radius_all(Feel.PANEL_RADIUS)
	style.set_content_margin_all(Feel.PANEL_PADDING)
	add_theme_stylebox_override("panel", style)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)

	_main_label = Label.new()
	_main_label.add_theme_font_size_override("font_size", Feel.POPUP_MAIN_SIZE)
	_main_label.add_theme_color_override("font_color", Feel.COLOR_TEXT)
	_main_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_main_label)

	_note_label = Label.new()
	_note_label.add_theme_font_size_override("font_size", Feel.POPUP_NOTE_SIZE)
	_note_label.add_theme_color_override("font_color", Feel.COLOR_DIM)
	_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_note_label)

	var ok := Button.new()
	_ok = ok
	ok.focus_mode = Control.FOCUS_NONE
	ok.add_theme_font_size_override("font_size", Feel.PANEL_BUTTON_SIZE)
	ok.pressed.connect(func(): visible = false)
	box.add_child(ok)
	retranslate()


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름)
func retranslate() -> void:
	_ok.text = tr("POPUP_OK")


func open(main_text: String, note: String) -> void:
	counting = false
	_main_label.text = main_text
	_note_label.text = note
	_note_label.visible = note != ""
	visible = true
	reset_size()


## v11 U69 금액이 0 → money로 차오름. fmt = "자리 비운 %s 동안 +%s", away = 자리 비운 시간 글. 글 폭은 끝 금액으로 먼저 잡음 (차오르는 동안 판이 안 늘어남)
func open_count(fmt: String, away: String, money: int, note: String) -> void:
	_fmt = fmt
	_away = away
	_money = money
	open(fmt % [away, Fmt.money(money)], note)
	_main_label.custom_minimum_size.x = _main_label.size.x
	if Prefs.get_value("ui/reduce_motion") or money <= 0:
		return
	counting = true
	coins_shown = 0
	_t0 = -1   # 처음 보이는 프레임부터 (큰 화면을 처음 여는 첫 프레임들은 무거워서, 여는 순간부터 재면 차오름이 안 보인 채 지나감)
	_main_label.text = fmt % [away, Fmt.money(0)]


## 차오르기를 끝 금액으로 (팝업 누르기)
func finish_count() -> void:
	if counting:
		counting = false
		_main_label.text = _fmt % [_away, Fmt.money(_money)]
		queue_redraw()


func _process(_dt: float) -> void:
	if not counting or not visible:
		return
	if _t0 < 0:
		_t0 = Time.get_ticks_msec()
	var q := clampf((Time.get_ticks_msec() - _t0) / 1000.0 / Feel.RETURN_COUNT_SECONDS, 0.0, 1.0)
	_main_label.text = _fmt % [_away, Fmt.money(roundi(_money * (1.0 - pow(1.0 - q, 3.0))))]   # 끝으로 갈수록 느리게 (처음엔 $0 가까이에서)
	queue_redraw()
	if q >= 1.0:
		finish_count()


## 판 안 아무 데나 누르면 차오르기 끝 ([확인]은 단추가 먼저 받아 닫음)
func _gui_input(e: InputEvent) -> void:
	if counting and e is InputEventMouseButton and e.pressed:
		finish_count()
		accept_event()


## 동전: 큰 글자 오른쪽 끝 아래에서 금빛 동전이 위로 튀어 오르며 사라짐 (차오르는 동안, 글 뒤)
func _draw() -> void:
	if not counting or _t0 < 0:
		return
	var t := (Time.get_ticks_msec() - _t0) / 1000.0
	var r := _main_label.get_rect()   # 금액 글 바로 오른쪽 아래에서 (글이 한 줄일 때. 두 줄이면 판 오른쪽 끝)
	var fs := _main_label.get_theme_font_size("font_size")
	var tw := _main_label.get_theme_font("font").get_string_size(_main_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var from := Vector2(minf(r.position.x + tw + Feel.RETURN_COIN_SIZE * 2.5, r.end.x - Feel.RETURN_COIN_SIZE), r.end.y)
	for k in Feel.RETURN_COINS:
		var f := fmod(t / Feel.RETURN_COIN_SECONDS + float(k) / Feel.RETURN_COINS, 1.0)
		var at := from + Vector2((float(k % 3) - 1.0) * Feel.RETURN_COIN_SIZE * 1.6 + sin(k * 2.1) * 4.0, -Feel.RETURN_COIN_RISE * ease(f, 0.5))
		var c := Feel.COLOR_STAR
		c.a = 1.0 - f
		draw_circle(at, Feel.RETURN_COIN_SIZE, c)
		draw_circle(at + Vector2(-1, -1) * Feel.RETURN_COIN_SIZE * 0.3, Feel.RETURN_COIN_SIZE * 0.35, Color(1, 1, 0.85, c.a))
	coins_shown += 1


func main_text() -> String:
	return _fmt % [_away, Fmt.money(_money)] if counting else _main_label.text   # v11 U69 차오르는 중에도 뜻 = 끝 금액 (보이는 글은 _main_label)


func note_text() -> String:
	return _note_label.text
