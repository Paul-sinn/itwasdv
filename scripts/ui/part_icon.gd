## v11 U114 부품 아이콘: 부품 등급 색 네모 (Feel.SETTING_GRADE_COLORS, 0 순정 = 회색) 위에 부품마다 어두운 도형 + 어두운 테두리
## (그림 파일 없음: 튜닝숍 부품 탭에 그림 아이콘이 없어 도형으로). 튜닝숍 부품 등급 줄·왼쪽 위 판 (Control) 과 옆 화면 드랍 연출 (paint) 이 같이 씀
extends Control

const Feel = preload("res://scripts/ui/feel.gd")

var part := ""
var grade := 0


func _draw() -> void:
	paint(self, Rect2(Vector2.ZERO, size), part, grade)


## r 안에 그림 (9칸 격자 기준. 작게 그려도 모양이 남게 굵은 선)
static func paint(ci: CanvasItem, r: Rect2, part: String, grade: int) -> void:
	var u := r.size.x / 9.0
	var ink := Feel.COLOR_PART_ICON_INK
	var bg: Color = Feel.SETTING_GRADE_COLORS[clampi(grade, 0, Feel.SETTING_GRADE_COLORS.size() - 1)]
	var g := func(x: float, y: float) -> Vector2: return r.position + Vector2(x, y) * u
	ci.draw_rect(r, bg)
	match part:
		"cargo_box":   # 상자 + 뚜껑 줄
			ci.draw_rect(Rect2(g.call(2, 3), Vector2(5, 4) * u), ink)
			ci.draw_rect(Rect2(g.call(2, 4), Vector2(5, 0.7) * u), bg)
		"ecu":   # 칩 + 다리
			ci.draw_rect(Rect2(g.call(2.5, 2.5), Vector2(4, 4) * u), ink)
			for i in 3:
				ci.draw_rect(Rect2(g.call(3 + i * 1.3, 1.3), Vector2(0.7, 1.2) * u), ink)
				ci.draw_rect(Rect2(g.call(3 + i * 1.3, 6.5), Vector2(0.7, 1.2) * u), ink)
		"tire":   # 바퀴 + 휠
			ci.draw_circle(g.call(4.5, 4.5), 3.0 * u, ink)
			ci.draw_circle(g.call(4.5, 4.5), 1.3 * u, bg)
		"turbo":   # 둥근 몸 + 날개 셋
			ci.draw_arc(g.call(4.5, 4.5), 2.8 * u, 0.0, TAU, 16, ink, maxf(1.0, u))
			for i in 3:
				var a := i * TAU / 3.0
				ci.draw_line(g.call(4.5, 4.5), g.call(4.5, 4.5) + Vector2(cos(a), sin(a)) * 2.4 * u, ink, maxf(1.0, u))
		_:   # 사이드 스텝: 발판 두 칸
			ci.draw_rect(Rect2(g.call(1.5, 3), Vector2(6, 1.2) * u), ink)
			ci.draw_rect(Rect2(g.call(1.5, 5.5), Vector2(6, 1.2) * u), ink)
	ci.draw_rect(r.grow(-0.5), ink, false, 1.0)
