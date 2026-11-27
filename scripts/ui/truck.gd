## v10a 트럭 뒷모습 자리 (운전 화면 캔버스에 도형으로. 그림은 나중에, 가짜 3D 길은 v10b).
## 노드 자리 = 바퀴 바닥 가운데 (캔버스 좌표), 크기 Feel.TRUCK_REAR_SIZE. 작은 창·큰 화면 캔버스 높이가 270으로 같아서 같은 크기.
## 랩핑(차체 색), 사이드 스텝(양옆 발판, 레이싱 이상 파워게이트 판), 오버부스트·강화 성공 불꽃, 퍼짐 연기, 강화 떨림·번쩍임.
## 돈·배송은 여기서 하지 않는다 ("+돈"은 town.gd가 트럭 위에).
## 옆모습(draw_body·body_shapes·step_shapes)은 튜닝숍 [랩핑] 미리 보기(wrap_tab.gd)가 쓴다
extends Node2D

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Power = preload("res://scripts/ui/power.gd")

const CAB_RATIO := 0.32      ## 옆모습 운전석 폭 / 트럭 폭
## v10b 뒷모습 그림 (UI_PLAN 8.1: 64x64 캔버스, 바닥 가운데 정렬, 늘리지 않음). Godot는 .aseprite를 못 읽어서 PNG만.
## 새로 넣은 PNG는 에디터를 열거나 --import를 한 번 해야 읽힘. 없으면 도형
const ART_PATH := "res://art/style/truck_back_base.png"
const SMOKE_SPREAD := 10.0   ## 퍼짐 연기가 처음 옆으로 흩어지는 폭 (캔버스 픽셀)

var tier := 0          ## v11 U46 강화 단계 구간 (0~6, town.set_truck_stars): 둘레 빛·김·불꽃·잔상 테·불티·무지개 (옆모습과 같은 겹, 뒷모습에 맞게)
var boosting := false  ## 오버부스트가 걸린 바퀴 (트럭 뒤 불꽃)
var turbo := false     ## v10b 속도 단계 2+ 터보 불꽃 (town.set_drive가 보이는 트럭만)
var box_color := Feel.COLOR_TRUCK_BOX   ## 짐칸 색 (v7a: 보조 트럭은 색만 다름. base_color)
var wrap := ""         ## 입힌 랩핑 id ("" = 없음). 뒷모습은 짐칸 색만 (무늬는 옆모습 미리 보기)
var step := -1         ## 사이드 스텝 등급 (−1 = 아직 안 열림, 0 순정 … 레이싱 이상이면 파워게이트)
var art: Texture2D = load_art(ART_PATH)   ## 뒷모습 그림 (null = 도형으로)
var _used := Rect2()      ## U12 그림의 투명하지 않은 부분 (ground_rect, 그림이 바뀔 때만 다시 셈)
var _used_of: Texture2D

var _smoke: Array[Vector2] = []   ## 퍼짐 연기 덩이들: (x 흔들림, 나온 뒤 지난 초)

# 강화 연출 (진짜 시간 기준)
var _shake_left := 0.0
var _shake_total := 0.0
var _shake_px := 0.0
var _shake_offset := Vector2.ZERO
var _flame_left := 0.0   ## 강화 성공 불꽃 남은 초 (진짜 시간)


## 엔진 떨림: seconds 동안 px 세기로 (끝으로 갈수록 ENGINE_SHAKE_GROW배까지 세짐). 캔버스 픽셀. 움직임 줄이기면 안 함
func shake(seconds: float, px: float) -> void:
	if Prefs.get_value("ui/reduce_motion"):
		return
	_shake_left = seconds
	_shake_total = seconds
	_shake_px = px


## 강화 성공: seconds 동안 트럭 뒤 불꽃
func boost(seconds: float) -> void:
	_flame_left = seconds


## 번쩍임: 하얗게 빛났다가 돌아옴. 움직임 줄이기면 안 함
func flash(seconds: float) -> void:
	if Prefs.get_value("ui/reduce_motion"):
		return
	modulate = Color(2.5, 2.5, 2.5)
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(self, "modulate", Color.WHITE, seconds)


## 퍼짐 순간 연기 한꺼번에
func smoke_burst(count: int) -> void:
	for i in count:
		_smoke.append(Vector2(randf_range(-SMOKE_SPREAD, SMOKE_SPREAD), randf_range(0.0, 0.5)))


## 뒷모습 그림 파일이 있으면 그 그림, 없으면 null (도형)
static func load_art(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## 짐칸 뒷면 사각형 (노드 자기 좌표: (0,0) = 바퀴 바닥 가운데)
static func rear_box() -> Rect2:
	var s := Feel.TRUCK_REAR_SIZE
	return Rect2(-s.x / 2.0, -s.y - Feel.WHEEL_RADIUS * 1.2, s.x, s.y)


## 트럭 그림이 차지하는 사각형 (캔버스 좌표, 떨림·불꽃 빼고). "+돈"을 이 위에 띄움
func body_rect() -> Rect2:
	if art != null:
		return Rect2(position + _art_at(), art.get_size())
	var r := rear_box()
	return Rect2(position + r.position, Vector2(r.size.x, r.size.y + Feel.WHEEL_RADIUS * 1.2))


## U12 그림에서 실제로 보이는 부분 (캔버스 좌표. 그림 아래 투명 줄을 뺌 → 그림자가 바퀴 밑에 닿게). 도형이면 body_rect
func ground_rect() -> Rect2:
	if art == null:
		return body_rect()
	if _used_of != art:   # 그림이 바뀔 때만 다시 셈
		_used_of = art
		_used = Rect2(art.get_image().get_used_rect())
	return Rect2(position + _art_at() + _used.position, _used.size)


## 그림 왼쪽 위 (노드 자기 좌표): 바닥 가운데 정렬, 정수 칸
func _art_at() -> Vector2:
	return Vector2(-floorf(art.get_width() / 2.0), -art.get_height())


## 연기가 퍼지는 사각형 (캔버스 좌표). 연기가 없으면 크기 0
func smoke_rect() -> Rect2:
	if _smoke.is_empty():
		return Rect2()
	var o := position + _smoke_origin()
	var side := SMOKE_SPREAD * 4.0 + Feel.SMOKE_SIZE.y   # 옆으로 퍼지는 폭 (_draw 참고)
	var up := Feel.SMOKE_RISE + Feel.SMOKE_SIZE.y
	return Rect2(o.x - side, o.y - up, side * 2.0, up + Feel.SMOKE_SIZE.y)


## 불꽃이 나오나: 오버부스트 바퀴 동안, 속도 단계 2+, 강화 성공 순간
func flaming() -> bool:
	return boosting or turbo or _flame_left > 0.0


## 연기가 나오는 곳: 짐칸 위 가운데 (노드 자기 좌표)
func _smoke_origin() -> Vector2:
	return Vector2(0.0, rear_box().position.y)


## 바퀴 바닥부터 짐칸 위까지 높이 (옆모습 트럭 자기 좌표)
static func body_height() -> float:
	return Feel.TRUCK_SIZE.y + Feel.WHEEL_RADIUS * 1.6


## 트럭 번호의 원래 짐칸 색 (0 = 내 트럭, 1~ = 보조 트럭은 HELPER_TRUCK_COLORS를 돌아가며)
static func base_color(i: int) -> Color:
	return Feel.COLOR_TRUCK_BOX if i == 0 else Feel.HELPER_TRUCK_COLORS[(i - 1) % Feel.HELPER_TRUCK_COLORS.size()]


## 트럭 몸통 (짐칸·운전석 + 랩핑 무늬 = body_shapes, 그리고 바퀴)을 ci에 그림. 왼쪽 위 = (0,0), 폭 TRUCK_SIZE.x, 높이 body_height().
## 띠·큰 화면 트럭(_draw)과 튜닝숍 [랩핑] 미리 보기(wrap_tab.gd)가 같이 씀
static func draw_body(ci: CanvasItem, face: int, box_color: Color, wrap: String) -> void:
	for shape: Array in body_shapes(face, box_color, wrap):
		ci.draw_colored_polygon(shape[0], shape[1])
	var w := Feel.TRUCK_SIZE.x
	var h := Feel.TRUCK_SIZE.y
	var wr := Feel.WHEEL_RADIUS
	ci.draw_circle(Vector2(w * 0.22, h + wr * 0.6), wr, Feel.COLOR_WHEEL)
	ci.draw_circle(Vector2(w * 0.78, h + wr * 0.6), wr, Feel.COLOR_WHEEL)


## 짐칸·운전석 + 랩핑 무늬 도형들 [점들, 색] (그리는 순서). face 1 = 오른쪽을 봄(운전석이 오른쪽).
## 랩핑(v8a)은 차체 색·무늬만 바꾸고 짐칸·운전석 사각형 밖으로 안 나감 (보이는 곳 그대로. check_v8a가 점마다 확인)
static func body_shapes(face: int, box_color: Color, wrap: String) -> Array:
	var w := Feel.TRUCK_SIZE.x
	var h := Feel.TRUCK_SIZE.y
	var cab_w := w * CAB_RATIO
	# 앞(운전석)은 보는 쪽
	var cab := Rect2(w - cab_w if face > 0 else 0.0, h * 0.3, cab_w, h * 0.7)
	var box := Rect2(0.0 if face > 0 else cab_w, 0, w - cab_w, h)
	var colors: Array = Feel.WRAP_BODY.get(wrap, [box_color, Feel.COLOR_TRUCK_CAB])
	var out := [[_quad(box), colors[0]], [_quad(cab), colors[1]]]
	match wrap:
		"stripe":   # 짐칸·운전석을 가로지르는 줄무늬 두 줄
			for top: float in Feel.WRAP_STRIPES:
				var band := Rect2(0, h * top, w, h * Feel.WRAP_STRIPE_HEIGHT)
				for part: Rect2 in [band.intersection(box), band.intersection(cab)]:
					if part.has_area():
						out.append([_quad(part), Feel.COLOR_WRAP_STRIPE])
		"flame":   # 짐칸 앞(운전석 쪽)에서 뒤로 뻗는 불꽃 혀 (위쪽 조금 빼고)
			var front := box.end.x if face > 0 else box.position.x
			var back := -float(face)
			var n: int = Feel.WRAP_FLAME_LENGTHS.size()
			var top := h * Feel.WRAP_FLAME_TOP
			var step := (h - top) / n
			for k in n:
				var reach: float = box.size.x * Feel.WRAP_FLAME_LENGTHS[k]
				var y0 := top + step * k
				out.append([PackedVector2Array([Vector2(front, y0), Vector2(front + back * reach, y0 + step * 0.3), Vector2(front, y0 + step)]),
						Feel.COLOR_WRAP_FLAME])
				out.append([PackedVector2Array([Vector2(front, y0 + step * 0.25), Vector2(front + back * reach * 0.55, y0 + step * 0.4),
						Vector2(front, y0 + step * 0.75)]), Feel.COLOR_WRAP_FLAME_CORE])
		"gold18":   # 금색 차체 + 비스듬한 반짝임 띠
			var x0 := box.position.x + box.size.x * Feel.WRAP_SHINE_X
			var dx := box.size.x * Feel.WRAP_SHINE_WIDTH
			var lean := box.size.x * Feel.WRAP_SHINE_LEAN
			out.append([PackedVector2Array([Vector2(x0 + lean, 0), Vector2(x0 + lean + dx, 0), Vector2(x0 + dx, h), Vector2(x0, h)]),
					Feel.COLOR_WRAP_SHINE])
		"bandage":   # 원래 색 짐칸에 X자로 붙인 반창고 두 장 + 가운데 거즈
			var inset := box.grow(-h * Feel.WRAP_BANDAGE_INSET)
			var half := h * Feel.WRAP_BANDAGE_WIDTH / 2.0
			for d: Array in [[inset.position, inset.end], [Vector2(inset.position.x, inset.end.y), Vector2(inset.end.x, inset.position.y)]]:
				var a: Vector2 = d[0]
				var b: Vector2 = d[1]
				var side := (b - a).normalized().orthogonal() * half
				out.append([PackedVector2Array([a + side, b + side, b - side, a - side]), Feel.COLOR_WRAP_BANDAGE])
			var pad := Vector2.ONE * half * 1.6
			out.append([_quad(Rect2(inset.get_center() - pad / 2.0, pad)), Feel.COLOR_WRAP_BANDAGE_PAD])
		"rookie":   # v9 새내기: 원래 색 짐칸 가운데 초보 마크 (V자, 왼쪽 노랑 · 오른쪽 초록)
			var cx := box.get_center().x
			var a := h * Feel.WRAP_ROOKIE_HALF
			var y0 := h * Feel.WRAP_ROOKIE_TOP
			var y1 := h * Feel.WRAP_ROOKIE_BOTTOM
			var d := h * Feel.WRAP_ROOKIE_DIP
			out.append([PackedVector2Array([Vector2(cx - a, y0), Vector2(cx, y0 + d), Vector2(cx, y1), Vector2(cx - a, y1 - d)]), Feel.COLOR_WRAP_ROOKIE_LEFT])
			out.append([PackedVector2Array([Vector2(cx, y0 + d), Vector2(cx + a, y0), Vector2(cx + a, y1 - d), Vector2(cx, y1)]), Feel.COLOR_WRAP_ROOKIE_RIGHT])
	return out


## v9 사이드 스텝 도형 [점들, 색] (grade −1 = 아직 안 열림 → 없음). face 1 = 오른쪽을 봄. 왼쪽 위 = (0,0) (draw_body와 같은 좌표).
## 앞바퀴 바로 뒤 발판: 등급이 오를수록 길고 단이 늘어남 (윗면 띠 = 세팅 등급 색).
## 레이싱(POWERGATE_GRADE) 이상은 짐칸 뒤(보는 쪽 반대) 파워게이트 = 기둥 + 내려온 리프트 판.
## 전부 트럭 몸통 사각형(폭 × body_height) 안이라 보이는 곳(click_rect)이 안 늘어남
static func step_shapes(face: int, grade: int) -> Array:
	if grade < 0:
		return []
	var w := Feel.TRUCK_SIZE.x
	var h := Feel.TRUCK_SIZE.y
	var accent: Color = Feel.SETTING_GRADE_COLORS[grade]
	var rects := []   # [사각형 (오른쪽을 볼 때), 색]
	var right := w * 0.78 - Feel.WHEEL_RADIUS - Feel.STEP_GAP   # 앞바퀴(draw_body) 바로 뒤
	for k in Feel.STEP_TIERS[grade]:
		var length: float = w * Feel.STEP_LENGTHS[grade] * pow(Feel.STEP_TIER_SHRINK, k)
		var top: float = h + Feel.STEP_BAR * k
		rects.append([Rect2(right - length, top, length, Feel.STEP_BAR), Feel.COLOR_STEP])
		rects.append([Rect2(right - length, top, length, Feel.STEP_BAR * Feel.STEP_EDGE), accent])
	if grade >= Feel.POWERGATE_GRADE:
		var floor_y := body_height() - Feel.POWERGATE_LIFT
		var rail_top := h * Feel.POWERGATE_TOP
		rects.append([Rect2(0, rail_top, Feel.POWERGATE_RAIL, floor_y - rail_top), Feel.COLOR_STEP])
		rects.append([Rect2(0, floor_y - Feel.STEP_BAR, Feel.POWERGATE_DEPTH, Feel.STEP_BAR), accent])
	var out := []
	for r: Array in rects:
		var rr: Rect2 = r[0]
		if face < 0:
			rr.position.x = w - rr.end.x
		out.append([_quad(rr), r[1]])
	return out


static func _quad(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


func _process(delta: float) -> void:
	# 연출은 진짜 시간으로 (F2 배속이어도 같은 빠르기)
	var real := delta / Engine.time_scale if Engine.time_scale > 0.0 else delta
	_update_effects(real)
	_update_smoke(real)
	queue_redraw()


func _update_effects(real: float) -> void:
	if _shake_left > 0.0:
		_shake_left = maxf(0.0, _shake_left - real)
		var k := 1.0 - _shake_left / _shake_total   # 0 → 1
		var px := _shake_px * lerpf(1.0, Feel.ENGINE_SHAKE_GROW, k)
		_shake_offset = Vector2(randf_range(-px, px), randf_range(-px, px) * 0.5)
	else:
		_shake_offset = Vector2.ZERO
	_flame_left = maxf(0.0, _flame_left - real)


## 연기 덩이 나이를 먹이고 다 된 건 지운다
func _update_smoke(delta: float) -> void:
	for i in range(_smoke.size() - 1, -1, -1):
		_smoke[i].y += delta
		if _smoke[i].y >= Feel.SMOKE_LIFE:
			_smoke.remove_at(i)


## v11 U46 지금 그리는 겹 (Feel.AURA_LAYERS 앞에서 구간 수만큼. 오버부스트 불꽃이 나오는 동안 구간 불꽃은 빼고). _draw가 이 목록대로 그림
func aura_layers() -> Array:
	var out: Array = Feel.AURA_LAYERS.slice(0, clampi(tier, 0, Feel.AURA_LAYERS.size()))
	if flaming():
		out.erase("flame")
	return out


## 뒷모습: 그림 파일(art) 또는 도형(_draw_shapes) → 불꽃 → 연기
func _draw() -> void:
	draw_set_transform(_shake_offset)
	var box := rear_box()
	var layers := aura_layers()
	var still: bool = Prefs.get_value("ui/reduce_motion")
	var secs := Time.get_ticks_msec() / 1000.0
	var c := Power.tier_color(tier, -1.0 if still else secs)
	var body := Rect2(_art_at() + _used.position, _used.size) if art != null and _used_of == art else box
	var sil: Texture2D = Power.silhouette(art) if tier > 0 and art != null else null
	if layers.has("afterimage") and sil != null:   # U46 잔상: 구간 색 실루엣 3겹을 양옆으로 (몸보다 먼저 = 뒤에. 도형이면 없음)
		for k in range(Feel.AURA_ECHO.size() - 1, -1, -1):
			var ec := Power.tier_color(tier, -1.0 if still else secs + k * 0.5)
			ec.a = Feel.AURA_ECHO[k][1]
			for side: float in [-0.5, 0.5]:
				draw_texture(sil, _art_at() + Vector2(Feel.AURA_ECHO[k][0] * side, 0.0), ec)
	if layers.has("glow"):   # U46 차 밑 네온 빛 (옆모습과 같은 줄, 트럭 폭만큼 바닥에서 아래로)
		var y := body.end.y - 3.0
		for g: Array in Feel.AURA_GLOW:
			draw_rect(Rect2(body.position.x - g[0], y, body.size.x + g[0] * 2.0, g[1]), Color(c.r, c.g, c.b, g[2]))
			y += g[1]
	if sil != null:   # U46 윤곽 테두리 빛 (옆모습과 같음)
		for o: Array in Power.outline_rings(tier):
			for d: Vector2 in Power.ring_offsets(o[0]):
				draw_texture(sil, _art_at() + d, Color(c.r, c.g, c.b, o[1]))
	if art != null:   # 그림 하나 (랩핑·발판·브레이크등 층은 그림이 나뉜 뒤에)
		draw_texture(art, _art_at())
	else:
		_draw_shapes(box)
	if flaming():   # 배기구(왼쪽 아래)에서 아래로 뻗는 세모 두 겹
		var len := Feel.FLAME_LENGTH * randf_range(Feel.FLAME_FLICKER_MIN, Feel.FLAME_FLICKER_MAX)
		var at := Vector2(box.position.x + 6.0, box.end.y)
		for k: Array in [[1.0, 1.0, Feel.COLOR_FLAME], [Feel.FLAME_CORE_LENGTH, Feel.FLAME_CORE_WIDTH, Feel.COLOR_FLAME_CORE]]:
			var half: float = Feel.FLAME_WIDTH * k[1] / 2.0
			draw_colored_polygon(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(-half * 0.3, len * k[0] * 0.5), at + Vector2(half, 0)]), k[2])
	if layers.has("steam"):   # U46 배기구(왼쪽 아래)에서 흰 김 (+5), 구간 색 불꽃 (+15, 오버부스트 불꽃이 나오는 동안은 그것만), 불티 (+20)
		var ex := Vector2(box.position.x + 6.0, box.end.y)
		var steam := c.lerp(Color.WHITE, 0.5)
		for k in Feel.AURA_STEAM_PUFFS:
			var f := float(k) / Feel.AURA_STEAM_PUFFS if still else fmod(secs / Feel.AURA_STEAM_SECONDS + float(k) / Feel.AURA_STEAM_PUFFS, 1.0)
			draw_circle(ex + Vector2(Feel.AURA_STEAM_DRIFT.x * 0.5 * f, -4.0 + Feel.AURA_STEAM_DRIFT.y * 0.6 * f), lerpf(Feel.AURA_STEAM_SIZE.x, Feel.AURA_STEAM_SIZE.y, f) * 0.7, Color(steam.r, steam.g, steam.b, 0.8 * (1.0 - f)))
		if layers.has("flame"):   # 트럭 높이 1/3 길이로 아래로 (안쪽 흰빛 심)
			var len := body.size.y * Feel.AURA_FLAME.y * (1.0 if still else 0.85 + 0.15 * sin(secs * 31.0))
			draw_colored_polygon(PackedVector2Array([ex + Vector2(-4.0, 0), ex + Vector2(0, len), ex + Vector2(4.0, 0)]), c)
			draw_colored_polygon(PackedVector2Array([ex + Vector2(-2.0, 0), ex + Vector2(0, len * 0.5), ex + Vector2(2.0, 0)]), c.lerp(Color.WHITE, 0.65))
		if layers.has("sparks"):
			var n := Feel.AURA_SPARKS
			for k in n:
				var f := float(k) / n if still else fmod(secs / Feel.AURA_SPARK_SECONDS + float(k) / n, 1.0)
				var spc := Power.tier_color(tier, -1.0 if still else secs + k * 0.3).lerp(Color.WHITE, 0.35 if k % 2 == 0 else 0.0)
				spc.a = 1.0 - f
				draw_rect(Rect2(body.position.x + body.size.x * k / (n - 1.0) - Feel.AURA_SPARK_SIZE / 2.0, body.position.y - 3.0 - 24.0 * f, Feel.AURA_SPARK_SIZE, Feel.AURA_SPARK_SIZE), spc)
	var origin := _smoke_origin()
	for puff in _smoke:   # 연기: 짐칸 위에서 올라가며 커지고 흐려짐
		var t := puff.y / Feel.SMOKE_LIFE
		var color := Feel.COLOR_SMOKE
		color.a *= 1.0 - t
		draw_circle(origin + Vector2(puff.x * (1.0 + t * 3.0), -Feel.SMOKE_RISE * t), lerpf(Feel.SMOKE_SIZE.x, Feel.SMOKE_SIZE.y, t), color)


## 도형 뒷모습 (그림 파일이 없을 때): 바퀴 두 개 → 사이드 스텝 발판 → 짐칸(랩핑 색) → 범퍼·브레이크등 → 파워게이트 판
func _draw_shapes(box: Rect2) -> void:
	var wr := Feel.WHEEL_RADIUS
	for x: float in [box.position.x + wr, box.end.x - wr * 3.0]:
		draw_rect(Rect2(x, -wr * 2.0, wr * 2.0, wr * 2.0), Feel.COLOR_WHEEL)
	if step >= 0:   # 양옆 발판 (짐칸 양 끝에 반씩 걸침, 등급 색 윗면. 등급이 오를수록 김)
		var accent: Color = Feel.SETTING_GRADE_COLORS[step]
		var len: float = box.size.x * Feel.STEP_LENGTHS[step] * 0.5
		for x: float in [box.position.x - len / 2.0, box.end.x - len / 2.0]:
			draw_rect(Rect2(x, box.end.y, len, Feel.STEP_BAR), Feel.COLOR_STEP)
			draw_rect(Rect2(x, box.end.y, len, Feel.STEP_BAR * Feel.STEP_EDGE), accent)
	var colors: Array = Feel.WRAP_BODY.get(wrap, [box_color, Feel.COLOR_TRUCK_CAB])
	draw_rect(box, colors[0])
	draw_rect(box, Feel.COLOR_ROAD_EDGE, false, 1.0)
	draw_line(Vector2(box.get_center().x, box.position.y + 2.0), Vector2(box.get_center().x, box.end.y - 2.0), Feel.COLOR_ROAD_EDGE, 1.0)   # 문 틈
	var bumper := Rect2(box.position.x, box.end.y - 4.0, box.size.x, 4.0)
	draw_rect(bumper, Feel.COLOR_ROAD_EDGE)
	for x: float in [box.position.x + 2.0, box.end.x - 7.0]:
		draw_rect(Rect2(x, bumper.position.y - 5.0, 5.0, 4.0), Feel.COLOR_TRUCK_LIGHT)
	if step >= Feel.POWERGATE_GRADE:   # 파워게이트: 범퍼 아래 리프트 판 (등급 색 띠)
		var gate := Rect2(box.position.x + 4.0, box.end.y, box.size.x - 8.0, Feel.STEP_BAR * 1.5)
		draw_rect(gate, Feel.COLOR_STEP)
		draw_rect(Rect2(gate.position, Vector2(gate.size.x, Feel.STEP_BAR * Feel.STEP_EDGE)), Feel.SETTING_GRADE_COLORS[step])
