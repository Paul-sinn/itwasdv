## [?] 작은 글 창 (큰 화면 가운데): 제목 + 글 줄 몇 개 + [닫기].
## v11 U99 (사용자: "'?' 에 들어간 텍스트가 너무 많아. 옵션들이 뭐뭐 있는지 꼭 다 알려 줘야 해?"):
##   튜닝숍 [세팅] [?] = 세 줄 안팎만 (help_lines): ① 돌리면 줄 N개를 새로 뽑음 ② 등급이 오를 확률 N% · N번 안에는 꼭 오름 (지금 등급 것만)
##   ③ (그 부품에 있으면) 레이싱부터 특수 줄. 옵션 전체 목록·확률 표·줄마다 등급·잡옵 짝·특수 효과·나중에 뜨는 옵션은 뺌 (줄 뜻은 튜닝숍 줄 옆 설명으로만).
##   정비소 [강화] [?] = open_lines (engine_tab.detail_lines, 5줄 이하)
## 숫자는 전부 계산 함수에서 읽음 (여기서 셈 안 함). 버튼은 신호만
extends PanelContainer

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")

signal close_pressed

var title: Label
var notes: Label      ## 글 줄들 (줄마다 하나)
var close_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	title = _label(_box, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	notes = _label(_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	close_button = Button.new()
	close_button.focus_mode = Control.FOCUS_NONE
	_font_sizes[close_button] = Feel.PANEL_BUTTON_SIZE
	_box.add_child(close_button)
	close_button.pressed.connect(close_pressed.emit)
	set_ui_scale(_scale)


## 제목 + 글 줄들로 채우고 보임 (정비소 [?]는 이것만)
func open_lines(head: String, lines: PackedStringArray, color := Feel.COLOR_STAR) -> void:
	title.text = head
	title.add_theme_color_override("font_color", color)
	notes.text = "\n".join(lines)
	close_button.text = tr("PERSONA_CLOSE")
	set_ui_scale(_scale)
	visible = true


## 튜닝숍 [세팅] [?]: 트럭 truck의 부품 part (지금 등급) 세 줄
func open(b: Balance, s: GameState, truck: int, part: String) -> void:
	var p := s.truck(truck).part(part)
	var grade: int = p["grade"]
	var counter: int = p["counters"][grade] if grade < Setting.max_grade(b) else 0
	open_lines(tr("SETTING_ODDS_TITLE") % [tr("SETTING_PART_" + part.to_upper()), tr("SETTING_GRADE_%d" % grade)],
			help_lines(b, s, part, grade, counter), Feel.SETTING_GRADE_COLORS[grade])


## U99 세 줄: 줄 수 (Setting.line_count), 등급업 확률 (Setting.up_chance, 마술사 날 표시) · 천장까지 남은 번 (Setting.ceiling − 지금 센 수),
## 특수 줄이 처음 나오는 등급 (그 부품 옵션 중 특수가 생기는 첫 등급, 없으면 줄 없음)
static func help_lines(b: Balance, s: GameState, part: String, grade: int, counter: int) -> PackedStringArray:
	var out := PackedStringArray([TranslationServer.translate("SETTING_HELP_REROLL") % Setting.line_count(b, grade)])
	if grade >= Setting.max_grade(b):
		out.append(TranslationServer.translate("SETTING_MAX_GRADE"))
	else:
		var up := TranslationServer.translate("SETTING_HELP_UP") % Fmt.percent(Setting.up_chance(b, grade, s))
		if Visitor.today(s) == "magician":   # 위 확률에 이미 곱해져 있음
			up += " " + TranslationServer.translate("SETTING_MAGICIAN") % Fmt.num(b.magician_up_mult)
		var cap := Setting.ceiling(b, grade)
		if cap > 0:
			up += " · " + TranslationServer.translate("SETTING_HELP_CEILING") % maxi(1, cap - counter)
		out.append(up)
	for g in Setting.max_grade(b) + 1:
		if Setting.option_chances(b, part, g).keys().any(func(op): return Setting.is_special(b, op)):
			out.append(TranslationServer.translate("SETTING_HELP_SPECIAL") % TranslationServer.translate("SETTING_GRADE_%d" % g))
			break
	return out


func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTING_ODDS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[l] = font_size
	parent.add_child(l)
	return l
