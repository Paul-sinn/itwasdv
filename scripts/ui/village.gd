## v10a 마을 화면 (큰 화면 ②, UI_PLAN 5.4): 정비소·튜닝숍·랩핑샵·물류센터 자리 네모 + 창업 뒤 사무실.
## 마우스를 올리면 빛남 + 이름표, 누르면 그 건물 화면 (main.gd가 building_at으로 가름. 예전 띠의 건물 규칙을 옮김).
## 그림(하늘·땅·길·건물 네모·빛남·명장 테두리·말풍선 꼬리)은 picture가 캔버스에, 간판·이름표·처음 말풍선 글자는 이 노드가 원래 해상도 층에.
## 처음 말풍선 "건물을 눌러보세요"는 건물을 한 번 누를 때까지 (v6-bal, 켜고 끄기는 main.gd)
## v10c U2: 건물 그림 art/style/building_<이름>.png가 있으면 그림 (늘리지 않음), 없으면 도형.
## v10c U3: 누르는 자리 = 그림에서 투명 여백을 뺀 네모 (spot_rect). 간판은 그 아래, 처음 말풍선 꼬리·이벤트 NPC 테두리도 그 네모 기준
##   이벤트 NPC가 온 날 그 NPC가 서 있는 가게(GUEST_SHOPS: 명장 → 정비소, 마술사 → 튜닝숍)에 그 NPC 색 테두리
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Town = preload("res://scripts/ui/town.gd")
const Truck = preload("res://scripts/ui/truck.gd")

## 건물 id (왼쪽부터)와 이름 번역 키. 사무실(OFFICE)은 set_office로 켬 (v11 U61부터 main이 늘 켬: 시골 순위)
const BUILDINGS := ["car_center", "tuning", "wrap", "depot"]
const OFFICE := "office"
const BUILDING_NAMES := { "car_center": "BUILDING_CAR_CENTER", "tuning": "BUILDING_TUNING", "wrap": "BUILDING_WRAP",
		"depot": "TOWN_DEPOT", "office": "BUILDING_OFFICE" }
const BUILDING_COLORS := { "car_center": Feel.COLOR_CAR_CENTER, "tuning": Feel.COLOR_TUNING, "wrap": Feel.COLOR_WRAP_SHOP,
		"depot": Feel.COLOR_DEPOT, "office": Feel.COLOR_OFFICE }
## 건물 id → 그림 파일 이름 (art/style/building_<이름>.png, 가게 shop_<이름>.png·npc_<이름>_normal.png) · 가게 번역 키 꼬리
const ART_NAMES := { "car_center": "garage", "tuning": "tuning", "wrap": "wrap", "depot": "depot", "office": "office" }
## v10c U7: 마을 배경 그림 (480x270, 하늘·산·풀밭·아래 길). 있으면 깔고, 없으면 도형 하늘·땅·길
const BG_ART := "village_bg.png"
## 이벤트 NPC → 그날 서 있는 가게 (UI_PLAN 5.2 [확정]). 가게 왼쪽 도형(shop.gd)과 마을 테두리가 같이 씀
const GUEST_SHOPS := { "master": "car_center", "magician": "tuning" }


## 마을 도형 (캔버스 480x270 좌표)
class Picture extends Node2D:
	var village: Node   ## 빛남·사무실·이벤트 NPC·말풍선 상태를 읽음
	var art_dir := "res://art/style/"   ## 그림 폴더 (확인 스크립트가 없는 폴더로 바꾸면 도형)
	var arts := {}      ## 건물 id → 그림 (null = 도형). load_arts가 채움
	var bg: Texture2D   ## 배경 그림 (null = 도형)
	var used := {}      ## 건물 id → 그림 안에서 투명 아닌 네모 (그림 좌표)

	func load_arts() -> void:
		used.clear()
		bg = Truck.load_art(art_dir + BG_ART)
		for id: String in ART_NAMES:
			var tex: Texture2D = Truck.load_art(art_dir + "building_%s.png" % ART_NAMES[id])
			arts[id] = tex
			if tex != null:
				used[id] = Rect2(tex.get_image().get_used_rect())
		queue_redraw()

	## 누르는 자리 (캔버스): 그림이 있으면 투명 여백을 뺀 그림 네모 (바닥 가운데 = 건물 자리 바닥 가운데, 정수 칸), 없으면 건물 자리
	func spot_rect(id: String) -> Rect2:
		var d: Rect2 = Feel.VILLAGE_SPOTS[id]
		if arts.get(id) == null:
			return d
		var u: Rect2 = used[id]
		return Rect2(Vector2(floorf(d.get_center().x - u.size.x / 2.0), d.end.y - u.size.y), u.size)

	## 그림 파일 전체(투명 여백 포함)가 놓이는 네모. 그림이 없으면 건물 자리 그대로
	func art_rect(id: String) -> Rect2:
		var tex: Texture2D = arts.get(id)
		if tex == null:
			return Feel.VILLAGE_SPOTS[id]
		return Rect2(spot_rect(id).position - used[id].position, tex.get_size())

	func _draw() -> void:
		var c := Vector2(Feel.BIG_CANVAS)
		if bg != null:   # 늘리지 않고 그대로 (480x270)
			draw_texture(bg, Vector2.ZERO)
		else:
			draw_rect(Rect2(0, 0, c.x, Feel.HORIZON_Y), Feel.COLOR_SKY)
			draw_rect(Rect2(0, Feel.HORIZON_Y, c.x, c.y - Feel.HORIZON_Y), Feel.COLOR_TOWN_GROUND)
			draw_rect(Feel.VILLAGE_ROAD, Feel.COLOR_ROAD)
		for id: String in village.spots():
			var d: Rect2 = Feel.VILLAGE_SPOTS[id]
			var lit: bool = id == village.hovered
			var tex: Texture2D = arts.get(id)
			if tex != null:   # 그림: 올리면 밝게 (색을 곱함. 늘리지 않음)
				draw_texture(tex, art_rect(id).position, Color.WHITE * Feel.BUILDING_ART_LIT if lit else Color.WHITE)
			else:
				var color: Color = BUILDING_COLORS[id]
				if lit:
					draw_rect(d.grow(Feel.BUILDING_GLOW_PX), Feel.COLOR_BUILDING_GLOW)
				draw_rect(d, color.lightened(Feel.BUILDING_GLOW_LIGHTEN) if lit else color)
				var door := Feel.BUILDING_DOOR_SIZE
				draw_rect(Rect2(d.end.x - d.size.x * Feel.BUILDING_DOOR_RIGHT, d.end.y - d.size.y * door.y, d.size.x * door.x, d.size.y * door.y), Feel.COLOR_ROAD_EDGE)
			if village.guest != "" and GUEST_SHOPS[village.guest] == id:
				draw_rect(spot_rect(id), Feel.NPC_FACE_COLORS[village.guest], false, Feel.MASTER_MARK_WIDTH)
		if village.hint.visible:   # 말풍선 꼬리 (글상자는 hint 글자가 그 위에, 글상자 바닥 1칸 안쪽부터)
			var tip: Vector2 = village.hint_tip()
			var y: float = tip.y - Feel.HINT_TAIL_LEN - 1.0
			draw_colored_polygon(PackedVector2Array([Vector2(tip.x - Feel.HINT_TAIL_HALF, y), tip, Vector2(tip.x + Feel.HINT_TAIL_HALF, y)]), Feel.COLOR_HINT_BG)


var picture := Picture.new()   ## 캔버스 쪽 그림 (main.gd가 SubViewport에 넣음)
var hovered := ""            ## 마우스가 올라가 있는 건물 id ("" = 없음)
var office_open := false     ## 사무실 건물이 있나 (set_office. v11 U61 시골부터 늘)
var guest := ""              ## 오늘 온 이벤트 NPC가 가게에 서 있으면 그 id ("master" / "magician"). 그 가게에 색 테두리 (set_guest)
var hint: Label              ## 처음 말풍선 "건물을 눌러보세요" (켜고 끄기는 main.gd → set_hint)
var origin := Vector2.ZERO   ## 캔버스 (0,0)이 화면 어디에 오나
var zoom := 2                ## 캔버스 정수배
var text_scale := 1.0

var _signs := {}          ## 건물 id → 간판 글자
var _name_tag: Label      ## 마우스 올린 건물 위 이름표


var office_dot: Panel   ## v11 U102 사무실 건물 점 (set_office_alert)
var tuning_dot: Panel   ## v11 U114 튜닝숍 간판 점: 합성할 수 있음 (set_tuning_alert)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # 건물 클릭은 main.gd가 building_at으로
	picture.village = self
	picture.load_arts()


func _ready() -> void:
	for id: String in Feel.VILLAGE_SPOTS:
		var board := Town.make_label(Feel.LABEL_FONT_SIZE, Feel.COLOR_TEXT)
		board.visible = id != OFFICE
		add_child(board)
		_signs[id] = board
	_name_tag = Town.make_label(Feel.NAME_TAG_FONT_SIZE, Feel.COLOR_NAME_TAG)
	_name_tag.visible = false
	add_child(_name_tag)
	hint = Label.new()
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE   # 말풍선을 눌러도 아무 일 없음
	hint.add_theme_color_override("font_color", Feel.COLOR_HINT_TEXT)
	hint.visible = false
	add_child(hint)
	retranslate()


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름. 자리는 그 뒤 main이 layout으로)
func retranslate() -> void:
	for id: String in _signs:
		_signs[id].text = tr(BUILDING_NAMES[id])
	hint.text = tr("TOWN_HINT_BUILDING")
	if hovered != "":
		_name_tag.text = tr(BUILDING_NAMES[hovered])


## top_left = 캔버스 왼쪽 위 (창 좌표), k = 캔버스 정수배, text_k = 글자 배수
func layout(top_left: Vector2, k: int, text_k: float) -> void:
	origin = top_left
	zoom = k
	text_scale = text_k
	var plate := StyleBoxFlat.new()   # 간판 글자 바탕 (배경 그림 위에서도 읽히게. 글자 둘레 테두리도 그대로)
	plate.bg_color = Feel.COLOR_SIGN_BG
	plate.set_corner_radius_all(int(roundf(Feel.SIGN_PAD.y * 2.0 * text_scale)))
	plate.content_margin_left = Feel.SIGN_PAD.x * text_scale
	plate.content_margin_right = Feel.SIGN_PAD.x * text_scale
	plate.content_margin_top = Feel.SIGN_PAD.y * text_scale
	plate.content_margin_bottom = Feel.SIGN_PAD.y * text_scale
	for id: String in _signs:   # 간판: 그림 바로 아래 가운데 (사무실은 창업 전에도 자리만 잡아 둠)
		var board: Label = _signs[id]
		_set_font(board, Feel.LABEL_FONT_SIZE)
		board.add_theme_stylebox_override("normal", plate)
		board.reset_size()
		var r := view_rect(picture.spot_rect(id))
		board.position = Vector2(r.get_center().x - board.size.x / 2.0, r.end.y + Feel.SIGN_GAP * zoom)
	_set_font(_name_tag, Feel.NAME_TAG_FONT_SIZE)
	_place_name_tag()
	_place_hint()
	picture.queue_redraw()


func to_view(p: Vector2) -> Vector2:
	return origin + p * zoom


func view_rect(r: Rect2) -> Rect2:
	return Rect2(to_view(r.position), r.size * zoom)


## 지금 있는 건물 id (사무실은 set_office로 켰을 때)
func spots() -> Array:
	return BUILDINGS + [OFFICE] if office_open else BUILDINGS


## 건물 id → 건물 사각형 (창 좌표). 클릭·마우스 올림이 같이 씀
func building_rects() -> Dictionary:
	var out := {}
	for id: String in spots():
		out[id] = view_rect(picture.spot_rect(id))
	return out


## p(창 좌표)에 있는 건물 id. 없으면 ""
func building_at(p: Vector2) -> String:
	var rects := building_rects()
	for id: String in rects:
		if rects[id].has_point(p):
			return id
	return ""


## v11 U102 사무실 간판 오른쪽 점 (보조 트럭을 살 수 있음·보조 기사 포인트가 남음. main.gd가 매 프레임). 레벨 옆 점과 같은 모양
func set_office_alert(on: bool) -> void:
	if office_dot == null:
		office_dot = Panel.new()
		office_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := StyleBoxFlat.new()
		st.bg_color = Feel.COLOR_POINT_DOT
		office_dot.add_theme_stylebox_override("panel", st)
		add_child(office_dot)
	office_dot.visible = on and office_open
	if office_dot.visible:
		var d := roundf(Feel.POINT_DOT_SIZE * zoom)
		var r: Rect2 = _signs[OFFICE].get_global_rect()   # 간판 "사무실" 바로 오른쪽 (건물 위는 꽃·지붕에 묻힘, rec102)
		office_dot.size = Vector2(d, d)
		(office_dot.get_theme_stylebox("panel") as StyleBoxFlat).set_corner_radius_all(int(ceilf(d / 2.0)))
		office_dot.position = Vector2(r.end.x + d / 2.0, r.get_center().y - d / 2.0).round() - global_position   # 창 좌표 → 마을 자기 좌표


## v11 U114 튜닝숍 간판 오른쪽 점 (합성할 부품이 모임. main.gd가 매 프레임). 사무실 점과 같은 모양
func set_tuning_alert(on: bool) -> void:
	if tuning_dot == null:
		tuning_dot = Panel.new()
		tuning_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := StyleBoxFlat.new()
		st.bg_color = Feel.COLOR_POINT_DOT
		tuning_dot.add_theme_stylebox_override("panel", st)
		add_child(tuning_dot)
	tuning_dot.visible = on and _signs.has("tuning")
	if tuning_dot.visible:
		var d := roundf(Feel.POINT_DOT_SIZE * zoom)
		var r: Rect2 = _signs["tuning"].get_global_rect()
		tuning_dot.size = Vector2(d, d)
		(tuning_dot.get_theme_stylebox("panel") as StyleBoxFlat).set_corner_radius_all(int(ceilf(d / 2.0)))
		tuning_dot.position = Vector2(r.end.x + d / 2.0, r.get_center().y - d / 2.0).round() - global_position


## 사무실 건물 켜고 끄기 (main.gd: v11 U61부터 늘 켬)
func set_office(on: bool) -> void:
	if office_open == on:
		return
	office_open = on
	_signs[OFFICE].visible = on
	if not on and hovered == OFFICE:
		set_hover("")
	picture.queue_redraw()


## 마우스를 올린 건물: 빛남 + 이름표 ("" = 끔)
func set_hover(id: String) -> void:
	if id == hovered:
		return
	hovered = id
	_name_tag.visible = id != ""
	if id != "":
		_name_tag.text = tr(BUILDING_NAMES[id])
		_place_name_tag()
	picture.queue_redraw()


## 이름표: 건물 바로 위 가운데. 캔버스 밖으로는 안 나감
func _place_name_tag() -> void:
	if hovered == "":
		return
	_name_tag.reset_size()
	var r: Rect2 = building_rects()[hovered]
	var box := Rect2(origin, Vector2(Feel.BIG_CANVAS) * zoom)
	var x := clampf(r.get_center().x - _name_tag.size.x / 2.0, box.position.x, box.end.x - _name_tag.size.x)
	var y := maxf(box.position.y, r.position.y - _name_tag.size.y - Feel.NAME_TAG_GAP * zoom)
	_name_tag.position = Vector2(x, y)


## 오늘 온 NPC (Visitor.today). 가게에 서는 NPC(GUEST_SHOPS)면 그 가게 둘레에 그 NPC 색 테두리, 아니면 없음
func set_guest(id: String) -> void:
	id = id if GUEST_SHOPS.has(id) else ""
	if guest != id:
		guest = id
		picture.queue_redraw()


## 처음 말풍선 켜고 끄기 (main.gd: 아직 건물을 안 눌렀을 때만 켬)
func set_hint(on: bool) -> void:
	if hint.visible != on:
		hint.visible = on
		picture.queue_redraw()   # 꼬리


## 처음 말풍선 꼬리 끝 (캔버스): HINT_BUILDING 그림 위쪽 가운데 바로 위
func hint_tip() -> Vector2:
	var r: Rect2 = picture.spot_rect(Feel.HINT_BUILDING)
	return Vector2(floorf(r.get_center().x), r.position.y - 1.0)


## 말풍선: 글자 크기·여백·둥글기를 글자 배수에 맞추고, 바닥 가운데를 꼬리 끝에서 꼬리 길이만큼 위에
func _place_hint() -> void:
	hint.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.HINT_FONT_SIZE * text_scale))))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Feel.COLOR_HINT_BG
	sb.set_corner_radius_all(int(roundf(Feel.HINT_RADIUS * text_scale)))
	sb.content_margin_left = Feel.HINT_PAD.x * text_scale
	sb.content_margin_right = Feel.HINT_PAD.x * text_scale
	sb.content_margin_top = Feel.HINT_PAD.y * text_scale
	sb.content_margin_bottom = Feel.HINT_PAD.y * text_scale
	hint.add_theme_stylebox_override("normal", sb)
	hint.reset_size()
	hint.position = to_view(hint_tip() - Vector2(0.0, Feel.HINT_TAIL_LEN)) - Vector2(hint.size.x / 2.0, hint.size.y)


func _set_font(l: Label, base: int) -> void:
	l.add_theme_font_size_override("font_size", maxi(1, int(roundf(base * text_scale))))
	l.add_theme_constant_override("outline_size", maxi(1, int(roundf(Feel.TEXT_OUTLINE_SIZE * text_scale))))
