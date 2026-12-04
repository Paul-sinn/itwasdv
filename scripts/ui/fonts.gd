## v11 U113 게임 글꼴 한 곳 (Feel.FONT_SETS 조합 · Feel.FONT_SET 쓰는 조합). 조합 = art/fonts 파일 차례 (앞 글꼴에 없는 글자는 다음 글꼴, Font.fallbacks).
## 창(root) 테마 기본 글꼴 + ThemeDB.fallback_font (draw_string으로 직접 그리는 곳: 상자 칸·도감·아이콘 글자)를 같이 바꿈. 빈 조합 = 지금 글꼴 (Godot 기본) 그대로.
## 픽셀 글꼴이 또렷하게: 부드럽게 하기·힌팅·반 픽셀 자리·밉맵 끔. 디버그 F10 = 다음 조합 (main.next_font, 출시 때 뺌)
extends RefCounted

const Feel = preload("res://scripts/ui/feel.gd")

static var now := 0       ## 지금 쓰는 조합 번호
static var _base: Font    ## 처음 ThemeDB.fallback_font (Godot 기본 글꼴)


## 파일 차례대로 이은 글꼴 (빈 배열이면 null = 기본)
static func make(files: Array) -> Font:
	var chain: Array[FontFile] = []
	for f: String in files:
		var font: FontFile = load(Feel.FONT_DIR + f)
		font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		font.hinting = TextServer.HINTING_NONE
		font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		font.generate_mipmaps = false
		font.multichannel_signed_distance_field = false
		chain.append(font)
	for i in chain.size():   # 같은 파일을 다른 조합에서도 쓰니 매번 다시 이음
		chain[i].fallbacks = [chain[i + 1]] if i + 1 < chain.size() else []
	return chain[0] if not chain.is_empty() else null


## 조합 i를 게임 전체에 (번호는 돌아감). 이름을 돌려줌
static func apply(tree: SceneTree, i: int) -> String:
	if _base == null:
		_base = ThemeDB.fallback_font
	now = posmod(i, Feel.FONT_SETS.size())
	var font := make(Feel.FONT_SETS[now])
	if tree.root.theme == null:
		tree.root.theme = Theme.new()
	tree.root.theme.default_font = font
	ThemeDB.fallback_font = font if font != null else _base
	return combo_name(now)


## 조합 이름 (파일 이름 + 로, 빈 조합은 DEBUG_FONT_BASE)
static func combo_name(i: int) -> String:
	var files: Array = Feel.FONT_SETS[i]
	if files.is_empty():
		return TranslationServer.translate("DEBUG_FONT_BASE")
	return " + ".join(files.map(func(f: String): return f.get_basename()))
