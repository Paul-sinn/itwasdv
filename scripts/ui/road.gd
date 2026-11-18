## v10b 가짜 3D 길 (UI_PLAN 3.3, 아웃런 방식). 화면 없이 시험할 수 있는 순수 함수만. 그리기는 town.gd Picture가 이걸 불러서.
## 거리 z: 1 = 캔버스 아래 끝, far() = 지평선 (그 너머는 안 그림). 크기 배수 = 1/z (멀수록 작고 지평선 쪽).
## far를 "아래 길 폭 ÷ 지평선 길 폭"으로 잡아서 길 가장자리는 v10a 사다리꼴과 같은 직선. 길 가운데 = 캔버스 가운데라
## 큰 화면(480)은 같은 길을 넓게, 작은 창(180)은 그 가운데 180칸.
## 카메라 높이·각도는 고정 (UI_PLAN 3.3 [확정]). 달린 거리(travel)만 늘어남
extends RefCounted

const Feel = preload("res://scripts/ui/feel.gd")


## 그리는 가장 먼 거리 (지평선)
static func far() -> float:
	return Feel.ROAD_BOTTOM_WIDTH / Feel.ROAD_TOP_WIDTH


## 거리 z의 줄 높이 (캔버스 y): z = 1 → canvas_h (아래 끝), far → 지평선. 가까울수록 아래 (z < 1은 캔버스 밖 아래)
static func row_y(z: float, canvas_h: float) -> float:
	var s_far := 1.0 / far()
	return Feel.HORIZON_Y + (canvas_h - Feel.HORIZON_Y) * (1.0 / z - s_far) / (1.0 - s_far)


## 거리 z에서 길 반폭 (캔버스 칸)
static func half_width(z: float) -> float:
	return Feel.ROAD_BOTTOM_WIDTH / 2.0 / z


## 거리 z, 옆 자리 side (길 반폭의 몇 배, − = 왼쪽) → 캔버스 점 (길가 물체면 바닥 가운데)
static func project(z: float, side: float, canvas: Vector2) -> Vector2:
	return Vector2(canvas.x / 2.0 + side * half_width(z), row_y(z, canvas.y))


## 길가 물체 그림 높이 단계: ROAD_SIZE_STEPS 중 64/z를 넘지 않는 가장 큰 것 (가장 작은 단계 아래로는 안 줄임). 마구 늘리지 않음
static func size_step(z: float) -> int:
	var steps: Array = Feel.ROAD_SIZE_STEPS
	var top: float = steps.back()
	var out: int = steps[0]
	for s: int in steps:
		if s <= top / z:
			out = s
	return out


## 화면 흐름 배수: 진짜 속도 배수 1~3배는 그대로, 3배 넘으면 3배 고정 (UI_PLAN 3.4 [확정])
static func flow_mult(mult: float) -> float:
	return minf(mult, Feel.ROAD_FLOW_CAP)


## 맵 묶음 (Trip.route_id. 모르는 노선이면 시골)
static func map(route: String) -> Dictionary:
	return Feel.ROAD_MAPS.get(route, Feel.ROAD_MAPS["town"])


## 길 줄무늬 띠들 [먼 쪽 z, 가까운 쪽 z, 짝수 띠인가], 먼 것부터 (그리는 순서). 띠 하나 = ROAD_SEGMENT 거리, 달리면 다가옴
static func bands(travel: float) -> Array:
	var out := []
	var seg := Feel.ROAD_SEGMENT
	var k := floori((travel + 1.0) / seg)
	while k * seg - travel < far():
		out.push_front([minf((k + 1) * seg - travel, far()), maxf(k * seg - travel, 1.0), k % 2 == 0])
		k += 1
	return out


## 지금 보이는 길가 물체들 [종류, 거리 z, 옆 자리, 번호(색 고르기)], 먼 것부터 (그리는 순서). travel = 지금까지 달린 거리
static func roadside(route: String, travel: float) -> Array:
	var out := []
	for row: Array in map(route)["sides"]:
		var every: float = row[2]
		var k := ceili((travel + Feel.ROAD_NEAR_CLIP - row[3]) / every)
		while row[3] + k * every - travel <= far():
			out.append([row[0], row[3] + k * every - travel, row[1], k])
			k += 1
	out.sort_custom(func(a, b): return a[1] > b[1])
	return out
