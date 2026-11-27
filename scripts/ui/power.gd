## v11 U45 배송력 = 그 트럭의 시간당 내 돈 (Trip.hourly_net 반올림. 새 계산 없음, 화면 글자용)
## U47 처음보다 ×N = 지금 배송력 ÷ 새 게임 내 트럭(+0, 아무것도 없음)의 배송력 (새 GameState로 한 번 구해 둠)
extends RefCounted

const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")

static var _base_for = null   ## 처음 배송력을 구한 Balance (json을 다시 읽으면 다시 구함)
static var _base := 0
static var _sil := {}         ## U46 그림 → 실루엣 (그림마다 한 번)


static func of(b, s: GameState, i: int) -> int:
	return roundi(Trip.hourly_net(b, s, i))


static func base(b) -> int:
	if _base_for != b:
		_base_for = b
		_base = of(b, GameState.new_game(), 0)
	return _base


## v11 U46 강화 단계 구간: 0 = 없음, 1~6 = Feel.STAR_TIERS (+5, +10, +15, +18, +20, +25)
static func tier(star: int) -> int:
	var n := 0
	for k in Feel.STAR_TIERS.size():
		if star >= Feel.STAR_TIERS[k][0]:
			n = k + 1
	return n


## U46 구간 n 색. t = 진짜 초 (+25 무지개가 돎), 음수면 돌지 않음 (움직임 줄이기·탭 글자)
static func tier_color(n: int, t := -1.0) -> Color:
	if n <= 0:
		return Color.WHITE
	if n >= Feel.STAR_TIERS.size() and t >= 0.0:
		return Color.from_hsv(fmod(t * Feel.AURA_RAINBOW_HZ, 1.0), 0.5, 1.0)
	return Feel.STAR_TIERS[n - 1][1]


## U46 그림 t의 실루엣: 투명하지 않은 칸 = 흰색. 구간 색으로 물들여 윤곽 테두리 빛·잔상에 씀
static func silhouette(t: Texture2D) -> Texture2D:
	if not _sil.has(t):
		var img := t.get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				img.set_pixel(x, y, Color(1, 1, 1, 1.0 if img.get_pixel(x, y).a > 0.5 else 0.0))
		_sil[t] = ImageTexture.create_from_image(img)
	return _sil[t]


## U46 윤곽 테두리 빛 [바깥으로 칸, 알파] (구간 n에서 쓰는 Feel.AURA_OUTLINE 줄, 두꺼운 것부터 = 먼저 그림)
static func outline_rings(n: int) -> Array:
	var out: Array = Feel.AURA_OUTLINE.filter(func(o): return n >= o[2])
	out.reverse()
	return out


## U46 실루엣을 px칸 둘레 8방향으로 = 윤곽 밖 테두리가 되는 위치 차이 8개
static func ring_offsets(px: float) -> Array:
	var out: Array = []
	for d: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		out.append(d * px)
	return out


## "37.2" (소수 한 자리), 100배부터 정수 "137"
static func times_num(b, s: GameState, i: int) -> String:
	var r := float(of(b, s, i)) / maxf(1.0, float(base(b)))
	return "%d" % roundi(r) if r >= 100.0 else "%.1f" % r
