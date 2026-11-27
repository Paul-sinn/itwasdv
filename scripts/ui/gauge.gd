## v11 U50 강화 연출 "계기판" (정비소 [강화], 왼쪽 그림 위): 조이기 → 긴장 → (main이 굴림) → 결과 reveal.
## 결과는 main이 계산(Enhance.try_enhance)으로 정한 것을 받아 늦게 보여 줄 뿐. 굴리기는 긴장이 끝날 때 (예전 뜸 자리: 그동안 꺼도 돈이 안 빠짐).
## 조이기·긴장 중 아무 데나 누르면 바로 굴림 (built), 결과 중 누르면 바로 닫음. 시계는 벽시계 (뜸 동안 Engine.time_scale 0이어도 돎).
## 움직임 줄이기면 떨림·번쩍·불꽃·김·금·연기 없이 바늘과 글만. 설정 "강화 연출 짧게"면 단계마다 Feel.GAUGE_SHORT초.
## shortcut: 도형 임시 그림 — 그림 담당 fx_enhance(gauge_base·needle·crack·burst·puff·blow·warn_lamp)가 art/style/fx/에 오면 _draw를 그림으로 갈아 끼움
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

signal built      ## 조이기·긴장이 끝남 (또는 눌러서 건너뜀) → main이 굴림
signal revealed   ## 결과를 다 보여 줌 (또는 눌러서 닫음). 퍼짐은 main이 이걸 기다린 뒤 예전 퍼짐 연출

var phase := ""          ## "" 없음 / "build" 조이기·긴장 / "wait" 굴리는 중 / "result" 결과
var dial := Rect2()      ## 계기판 자리 (화면 좌표, main이 큰 화면 왼쪽 그림에 맞춰 줌)
var star := 0            ## 누른 순간 단계
var danger := false      ## 퍼짐 확률 > 0 → 경고등
var result := ""         ## "success" / "fail" / "destroy"
var tint := Color.WHITE  ## 성공 불꽃 색 (새 단계 구간 색)
var first_tier := false  ## 구간을 처음 넘음 → 불꽃 2배 + 느린 화면
var skipped := false     ## 이번 연출을 눌러서 건너뜀 (확인용)
var build_seconds := 0.0 ## 이번 조이기 + 긴장 초 (확인용)
var fx_shown: Array = [] ## 이번 프레임에 그린 것 (확인용): ["needle", 값] ["rim"] ["lamp"] ["shake"] ["burst", 수] ["flash"] ["puff"] ["crack"] ["smoke"] ["red"]
var label: Label         ## 계기판 유리 위 큰 글 ("+18 → +19" / "그대로 +18" / "엔진 퍼짐… +15")
var note_label: Label    ## 그 아래 작은 글 (퍼짐: 스페어 쓴 글)
var _at := 0             ## 지금 단계가 시작된 벽시계 (ms)
var _tighten := 0.0
var _hold := 0.0
var _told := false       ## 이번 결과에 revealed를 보냈나


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	label = Label.new()
	note_label = Label.new()
	for l: Label in [label, note_label]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)


func active() -> bool:
	return phase != ""


static func short() -> bool:
	return Prefs.get_value("ui/fx_short")


## 긴장 초 (단계 구간: Feel.GAUGE_TENSION)
static func tension(at_star: int) -> float:
	var sec := 0.0
	for row: Array in Feel.GAUGE_TENSION:
		if at_star >= row[0]:
			sec = row[1]
	return sec


## [강화]를 누름: 조이기·긴장 시작. can_destroy = 퍼짐 확률 > 0 (경고등), k = main.suspense_scale. 조이기 + 긴장 초를 돌려줌
func start(at_star: int, can_destroy: bool, k: float) -> float:
	star = at_star
	danger = can_destroy
	result = ""
	skipped = false
	_tighten = (Feel.GAUGE_SHORT if short() else Feel.GAUGE_TIGHTEN) * k
	build_seconds = _tighten + (Feel.GAUGE_SHORT if short() else tension(at_star)) * k
	label.text = ""
	note_label.text = ""
	phase = "build"
	_at = Time.get_ticks_msec()
	size = get_viewport_rect().size   # main은 화면 크기가 아니라서 (guide와 같게) 화면 전체를 덮어 누르기를 받음
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP   # 조이기·긴장 중 누르면 건너뜀 (아래 버튼은 안 눌림)
	return build_seconds


## main이 굴린 결과를 보여 줌: kind "success"/"fail"/"destroy", big = 유리 위 글, small = 그 아래 글, c = 성공 불꽃 색, first = 구간을 처음 넘음
func reveal(kind: String, big: String, small: String, c: Color, first: bool, k: float) -> void:
	result = kind
	tint = c
	first_tier = first
	label.text = big
	note_label.text = small
	_hold = (Feel.GAUGE_SHORT if short() else Feel.GAUGE_HOLD[kind] + (Feel.GAUGE_FIRST_TIER_SLOW if first else 0.0)) * k
	phase = "result"
	_told = false
	_at = Time.get_ticks_msec()
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # 결과 중엔 [강화]를 바로 다시 누를 수 있게 (+0~+9 연달아). 다른 곳을 누르면 _input이 닫음


## 굴리지 못함 (막힘): 그냥 닫음
func cancel() -> void:
	phase = ""
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _gui_input(e: InputEvent) -> void:
	if phase == "build" and e is InputEventMouseButton and e.pressed:
		skipped = true
		accept_event()
		_built()


func _input(e: InputEvent) -> void:
	if phase == "result" and e is InputEventMouseButton and e.pressed:   # 결과 중 아무 데나 누르면 닫음 (누른 것은 아래로 그대로)
		skipped = true
		_close()


func _built() -> void:
	phase = "wait"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	built.emit()


func _close() -> void:
	phase = ""
	visible = false
	if not _told:
		_told = true
		revealed.emit()


func _secs() -> float:
	return (Time.get_ticks_msec() - _at) / 1000.0


func _process(_delta: float) -> void:
	if phase == "":
		return
	var t := _secs()
	if phase == "build" and t >= build_seconds:
		_built()
	elif phase == "result":
		if t >= _hold and not _told:   # 결과를 다 보여 줌 → 퍼짐이면 main이 예전 퍼짐 연출을 이어 감 (계기판은 사라지는 중)
			_told = true
			revealed.emit()
		if t >= _hold + Feel.GAUGE_FADE * (0.0 if short() else 1.0):
			_close()
			return
	_place_labels()
	queue_redraw()


## 바늘 값 (0 = 왼쪽 아래, 1 = 빨간 구역 끝, 1보다 크면 끝을 넘음)
func needle() -> float:
	var t := _secs()
	var still: bool = Prefs.get_value("ui/reduce_motion")
	match phase:
		"build":
			if t < _tighten:
				return Feel.GAUGE_HOLD_AT * 0.8 * ease(t / maxf(_tighten, 0.001), 0.4)
			return Feel.GAUGE_HOLD_AT + (0.0 if still else Feel.GAUGE_TREMBLE * sin(t * 47.0))
		"result":
			var p := clampf(t / Feel.GAUGE_SWING, 0.0, 1.0)
			match result:
				"success":
					return lerpf(Feel.GAUGE_HOLD_AT, 1.0, ease(p, 0.5))
				"destroy":
					return lerpf(Feel.GAUGE_HOLD_AT, Feel.GAUGE_OVER, ease(p, 0.5))
				_:
					return lerpf(Feel.GAUGE_HOLD_AT, 0.0, ease(clampf(t / (Feel.GAUGE_SWING * 1.5), 0.0, 1.0), 2.0))
	return Feel.GAUGE_HOLD_AT


## 바늘 값 v의 각도 (왼쪽 아래 135°에서 시계 방향 270°)
static func angle(v: float) -> float:
	return deg_to_rad(135.0 + 270.0 * v)


func _alpha() -> float:
	if phase == "result" and _secs() > _hold:
		return clampf(1.0 - (_secs() - _hold) / maxf(Feel.GAUGE_FADE, 0.001), 0.0, 1.0)
	return 1.0


func _place_labels() -> void:
	var r := dial.size.x / 2.0
	var c := dial.get_center() - global_position
	label.add_theme_font_size_override("font_size", maxi(1, roundi(r * Feel.GAUGE_TEXT_K)))
	label.add_theme_constant_override("outline_size", maxi(1, roundi(r * 0.06)))
	label.add_theme_color_override("font_color", Feel.COLOR_GAUGE_TEXT.get(result, Color.WHITE))
	note_label.add_theme_font_size_override("font_size", maxi(1, roundi(r * Feel.GAUGE_NOTE_K)))
	note_label.add_theme_constant_override("outline_size", maxi(1, roundi(r * 0.04)))
	label.reset_size()
	note_label.reset_size()
	label.position = (c + Vector2(-label.size.x / 2.0, r * 0.28)).round()   # 축 아래 (눈금이 없는 아래쪽 빈 곳)
	note_label.position = (c + Vector2(-note_label.size.x / 2.0, r * 1.08)).round()
	label.modulate.a = _alpha()
	note_label.modulate.a = _alpha()


func _draw() -> void:
	fx_shown.clear()
	if phase == "":
		return
	var t := _secs()
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var a := _alpha()
	var full := Rect2(Vector2.ZERO, size)
	var r := dial.size.x / 2.0
	var c := dial.get_center() - global_position
	if phase == "build" or phase == "wait":   # 조이기: 화면 살짝 어두워짐, 계기판이 아래에서 올라옴
		var k := clampf(t / maxf(_tighten, 0.001), 0.0, 1.0)
		draw_rect(full, Color(0, 0, 0, Feel.GAUGE_DIM * k))
		c.y += (1.0 - ease(k, 0.4)) * r * 0.8
		if t >= _tighten and not still:   # 긴장: 계기판 떨림 (퍼질 수 있는 단계면 더 세게)
			c += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * r * (0.035 if star >= Feel.GAUGE_TENSION[-1][0] else 0.015)
			fx_shown.append(["shake"])
	else:
		draw_rect(full, Color(0, 0, 0, Feel.GAUGE_DIM * a))
	# 몸통·눈금·빨간 구역
	draw_circle(c, r * 1.06, Color(Feel.COLOR_GAUGE_RIM, a))
	draw_circle(c, r, Color(Feel.COLOR_GAUGE_FACE, a))
	var rim := phase == "build" and t >= _tighten and star >= Feel.GAUGE_TENSION[-1][0] and fmod(t, 0.3) < 0.15 and not still
	if rim:   # 퍼질 수 있는 단계: 둘레가 빨갛게 깜빡 (움직임 줄이기면 안 깜빡)
		draw_arc(c, r * 1.03, 0.0, TAU, 64, Color(Feel.COLOR_GAUGE_RED, a), r * 0.07)
		fx_shown.append(["rim"])
	draw_arc(c, r * 0.84, angle(Feel.GAUGE_RED_FROM), angle(1.0), 24, Color(Feel.COLOR_GAUGE_RED, a), r * 0.12)
	for k in 11:
		var v := k / 10.0
		var d := Vector2.from_angle(angle(v))
		draw_line(c + d * r * 0.72, c + d * r * 0.92, Color(Feel.COLOR_GAUGE_RED if v >= Feel.GAUGE_RED_FROM else Feel.COLOR_GAUGE_TICK, a), maxf(1.0, r * 0.04))
	if danger:   # 퍼짐 확률이 있으면 경고등 (긴장 중 깜빡, 퍼지면 켜짐)
		var on := (phase == "result" and result == "destroy") or still or fmod(t, 0.4) < 0.2
		draw_circle(c + Vector2(r * 0.42, -r * 0.42), r * 0.11, Color(Feel.COLOR_GAUGE_RED if on else Feel.COLOR_GAUGE_RED.darkened(0.6), a))
		fx_shown.append(["lamp"])
	var v := needle()
	var tip := c + Vector2.from_angle(angle(v)) * r * 0.86
	draw_line(c, tip, Color(Feel.COLOR_GAUGE_NEEDLE, a), maxf(2.0, r * 0.06))
	draw_circle(c, r * 0.1, Color(Feel.COLOR_GAUGE_RIM, a))
	fx_shown.append(["needle", v])
	if phase != "result" or still:
		return
	var p := clampf((t - Feel.GAUGE_SWING) / maxf(_hold, 0.001), 0.0, 1.0)   # 바늘이 다 간 뒤 0 → 1
	match result:
		"success":   # 바늘 끝에서 터짐: 빛 덩이 + 퍼지는 금빛 고리 + 금·구간 색·흰 불꽃 (구간을 처음 넘으면 불꽃 2배·느리게) + 화면 흰 번쩍
			if t >= Feel.GAUGE_SWING:
				var q := clampf((t - Feel.GAUGE_SWING) / (Feel.GAUGE_BURST_SECONDS * (1.6 if first_tier else 1.0)), 0.0, 1.0)
				draw_circle(tip, r * (0.18 + 0.4 * q), Color(tint.lerp(Color.WHITE, 0.5), 0.7 * a * (1.0 - q)))
				draw_arc(tip, r * (0.2 + 1.2 * ease(q, 0.4)), 0.0, TAU, 40, Color(Feel.COLOR_STAR, 0.85 * a * (1.0 - q)), r * 0.06)
				var n := Feel.GAUGE_BURST * (2 if first_tier else 1)
				for k in n:
					var d := Vector2.from_angle(TAU * k / n + sin(k * 2.3) * 0.25)
					var at := tip + d * r * (0.1 + 1.25 * ease(q, 0.35)) * (1.0 if k % 2 == 0 else 0.72)
					var bc: Color = [Feel.COLOR_STAR, tint, Color.WHITE][k % 3]
					bc.a = a * (1.0 - q * q)
					var sz := r * Feel.GAUGE_SPARK_K * (1.0 - 0.5 * q)
					draw_rect(Rect2(at - Vector2.ONE * sz / 2.0, Vector2.ONE * sz), bc)
				fx_shown.append(["burst", n])
				var fl := 1.0 - clampf((t - Feel.GAUGE_SWING) / 0.25, 0.0, 1.0)
				if fl > 0.0:
					draw_rect(full, Color(1, 1, 1, 0.45 * fl))
					fx_shown.append(["flash"])
		"fail":   # 바늘이 툭 떨어지고 계기판 양옆으로 흰 김 푸쉬 (rec50: 가운데서 올라오면 "그대로 +N" 글을 가림)
			for k in 6:
				var side := -1.0 if k < 3 else 1.0
				var j := k % 3
				var at := c + Vector2(side * r * (0.95 + 0.45 * p + 0.12 * j), r * (0.15 - 0.28 * j) - r * 0.3 * p)
				draw_circle(at, r * (0.12 + 0.16 * p), Color(1, 1, 1, 0.6 * a * (1.0 - p)))
			fx_shown.append(["puff"])
		"destroy":   # 바늘이 끝을 넘어 유리가 깨짐 → 검은 연기·화면 빨갛게
			if t >= Feel.GAUGE_SWING * 0.8:
				for d: Vector2 in [Vector2(0.9, -0.3), Vector2(-0.6, -0.8), Vector2(-0.8, 0.5), Vector2(0.4, 0.9), Vector2(0.95, 0.35)]:
					draw_line(tip.lerp(c, 0.3), c + d * r * 0.98, Color(1, 1, 1, 0.8 * a), maxf(1.0, r * 0.025))
				fx_shown.append(["crack"])
				for k in 6:
					var at := c + Vector2(sin(k * 1.7) * r * 0.5, -r * 0.2 - r * 1.1 * fmod(p + k / 6.0, 1.0))
					draw_circle(at, r * (0.15 + 0.15 * fmod(p + k / 6.0, 1.0)), Color(0.08, 0.08, 0.08, 0.7 * a * (1.0 - fmod(p + k / 6.0, 1.0))))
				fx_shown.append(["smoke"])
				draw_rect(full, Color(Feel.COLOR_GAUGE_RED, 0.35 * a * (1.0 - p * 0.5)))
				fx_shown.append(["red"])
