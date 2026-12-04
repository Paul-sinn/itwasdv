## v11 U111 정비소·튜닝숍 판 그림 (A18c, art/style/panel/<rural|suburb|city>/, tools/panel_a18c.py가 만듦).
## 지금 장 → 그림 묶음, 조각 → 캔버스 배수 k로 키운 9칸 늘림 StyleBoxTexture (Feel.PANEL_PIECES).
## 그림이 없으면 null (부르는 쪽은 지금 평평한 모양 그대로). 한 번 만든 것은 묶음·조각·k마다 기억
extends RefCounted

const Company = preload("res://scripts/core/company.gd")
const Feel = preload("res://scripts/ui/feel.gd")

static var dir := "res://art/style/panel/"   ## 확인 스크립트가 없는 폴더로 바꾸면 그림 없음
static var _tex := {}
static var _box := {}
static var _man := {}


## 지금 장의 그림 묶음 ("rural" / "suburb" / "city")
static func region(b, s) -> String:
	return Feel.PANEL_REGIONS.get(Company.chapter_id(b, s), "rural")


## 묶음 region의 조각 piece를 k배로 키운 그림 (가장 가까운 칸으로)
static func tex(region_id: String, piece: String, k: int) -> Texture2D:
	var key := "%s%s/%s@%d" % [dir, region_id, piece, k]
	if not _tex.has(key):
		var p := dir + region_id + "/" + piece + ".png"
		var t: Texture2D = load(p) if ResourceLoader.exists(p) else null
		if t != null and k > 1:
			var img := t.get_image()
			img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
			t = ImageTexture.create_from_image(img)
		_tex[key] = t
	return _tex[key]


## 조각을 9칸 늘림 판으로 (테두리·안쪽 여백 = Feel.PANEL_PIECES × k). 그림이 없으면 null
static func box(region_id: String, piece: String, k: int) -> StyleBoxTexture:
	var key := "%s%s/%s@%d" % [dir, region_id, piece, k]
	if not _box.has(key):
		var t := tex(region_id, piece, k)
		var sb: StyleBoxTexture = null
		if t != null:
			sb = StyleBoxTexture.new()
			sb.texture = t
			var m: Array = Feel.PANEL_PIECES[piece]
			var e := expand(region_id, piece)   # 그림은 자리보다 위아래로 넘쳐 그림 (글 여백은 자리 기준이라 그만큼 뺌)
			for i in 4:
				sb.set_texture_margin(i, m[0][i] * k)
				sb.set_content_margin(i, m[1][i] * k)
			sb.expand_margin_top = e[0] * k
			sb.expand_margin_bottom = e[1] * k
			sb.content_margin_top = maxf(0.0, m[1][1] - e[0]) * k
			sb.content_margin_bottom = maxf(0.0, m[1][3] - e[1]) * k
			# 짧은 조각 (시골 스위치 줄 11칸 등)도 가운데 늘림 칸이 한 줄은 남게 아래·오른쪽 그림 여백을 줄임
			sb.texture_margin_bottom = minf(sb.texture_margin_bottom, t.get_height() - sb.texture_margin_top - k)
			sb.texture_margin_right = minf(sb.texture_margin_right, t.get_width() - sb.texture_margin_left - k)
		_box[key] = sb
	return _box[key]


## 게이지 칸 [[x0, x1], …] (gauge_empty 그림 안 x, 끝 포함. manifest gauge.cells_local)
static func cells(region_id: String) -> Array:
	return _manifest(region_id).get("gauge", {}).get("cells_local", [])


## 조각이 A18c 자리보다 위·아래로 넘치는 칸 [위, 아래] (manifest expand, tools/panel_a18c.py가 layout.json과 견줘 적음)
static func expand(region_id: String, piece: String) -> Array:
	return _manifest(region_id).get("expand", {}).get(piece, [0, 0])


static func _manifest(region_id: String) -> Dictionary:
	var key := dir + region_id
	if not _man.has(key):
		var f := FileAccess.open(dir + region_id + "/manifest.json", FileAccess.READ)
		var man = JSON.parse_string(f.get_as_text()) if f != null else null
		_man[key] = man if man is Dictionary else {}
	return _man[key]
