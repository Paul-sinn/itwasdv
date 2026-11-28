## v11 U39 큰 운전 화면 "다음 강화" 줄 (배수 글자 바로 아래, 늘 보임): "다음 강화 +3 → +4 · 20.6만원" + 막대 (가진 돈 / 비용).
## (U53 판 줄이기: 가진 돈은 바로 위 첫 줄에 있어 "중 12만원"을 뺌. 막대가 얼마나 찼는지 보여 줌)
## 돈이 차면 막대·글자 금색 + "강화 가능!" + 은은한 깜빡 (움직임 줄이기면 색만). 스페어가 없어 막히면 "스페어 필요".
## 누르면 pressed → main이 정비소 [강화]로 바로. 값은 main이 보는 트럭으로 계산 쪽 함수 그대로 (Economy.enhance_cost + Enhance.insure_fee, Enhance.block_reason)
extends Button

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

var kind := ""        ## "" = 숨김 (최고 단계) / "money" = 모으는 중 / "ready" = 강화 가능 / "spare" = 스페어 필요
var star := 0         ## 지금 단계 (다음 = +1)
var cost := 0         ## 비용 + 보험료
var have := 0         ## 가진 돈
var label: Label
var bar: ProgressBar
var _fill := StyleBoxFlat.new()
var _k := 1.0


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	label = Label.new()
	label.add_theme_constant_override("outline_size", Feel.TEXT_OUTLINE_SIZE)
	label.add_theme_color_override("font_outline_color", Feel.COLOR_TEXT_OUTLINE)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Feel.COLOR_NEXT_BAR_BG
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", _fill)
	add_child(bar)
	set_scale_k(1.0)


## 글자 배수 (town.layout)
func set_scale_k(k: float) -> void:
	_k = k
	label.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.NEXT_FONT_SIZE * k))))
	label.add_theme_constant_override("outline_size", maxi(1, int(roundf(Feel.TEXT_OUTLINE_SIZE * k))))
	for st in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Feel.COLOR_NEXT_BG_HOVER if st.begins_with("hover") or st == "pressed" else Feel.COLOR_NEXT_BG
		box.set_corner_radius_all(int(roundf(Feel.NEXT_PAD * k)))
		add_theme_stylebox_override(st, box)
	_fit()


## main이 매 프레임 (바뀐 것만 고침)
func show_next(k: String, s: int, c: int, h: int) -> void:
	var text := ""
	match k:
		"ready":
			text = tr("DRIVE_NEXT_READY") % [s, s + 1]
		"spare":
			text = tr("DRIVE_NEXT_SPARE") % [s, s + 1]
		"money":
			text = tr("DRIVE_NEXT_ENHANCE") % [s, s + 1, Fmt.money(c)]
	kind = k
	star = s
	cost = c
	have = h
	bar.value = clampf(float(h) / c, 0.0, 1.0) if c > 0 else 0.0
	label.add_theme_color_override("font_color", Feel.COLOR_NEXT_READY if k == "ready" else (Feel.COLOR_DANGER if k == "spare" else Feel.COLOR_TEXT))
	if k != "ready":
		_fill.bg_color = Feel.COLOR_NEXT_BAR
	if label.text != text:
		label.text = text
		_fit()


func _process(_delta: float) -> void:
	if kind != "ready":
		return
	var f := 0.0 if Prefs.get_value("ui/reduce_motion") else 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * TAU / Feel.NEXT_BLINK_SECONDS)
	_fill.bg_color = Feel.COLOR_NEXT_READY.lerp(Feel.COLOR_NEXT_READY_HI, f)


## 깜빡이는 중 (확인용: 강화 가능 + 움직임 줄이기 아님)
func pulsing() -> bool:
	return kind == "ready" and not Prefs.get_value("ui/reduce_motion")


## 글자 → 그 아래 막대 → 바탕 크기
func _fit() -> void:
	var pad := roundf(Feel.NEXT_PAD * _k)
	var bh := maxf(1.0, roundf(Feel.NEXT_BAR_HEIGHT * _k))
	label.reset_size()
	var w := maxf(label.size.x, roundf(Feel.NEXT_MIN_WIDTH * _k))
	label.position = Vector2(pad, pad)
	bar.custom_minimum_size = Vector2(w, bh)
	bar.position = Vector2(pad, pad + label.size.y + roundf(Feel.NEXT_BAR_GAP * _k))
	bar.size = Vector2(w, bh)
	custom_minimum_size = Vector2(w + pad * 2.0, bar.position.y + bh + pad)
	size = custom_minimum_size
