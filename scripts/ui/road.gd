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


## 거리 z의 줄 높이 (캔버스 y): z = 1 → canvas_h (아래 끝), far → 지평선. 가까울수록 아래 (z < 1은 캔버스 밖 아래).
## horizon은 확인이 다른 지평선(100·120)으로 시험할 때만 넘김
static func row_y(z: float, canvas_h: float, horizon := Feel.HORIZON_Y) -> float:
	var s_far := 1.0 / far()
	return horizon + (canvas_h - horizon) * (1.0 / z - s_far) / (1.0 - s_far)


## 거리 z에서 길 반폭 (캔버스 칸)
static func half_width(z: float) -> float:
	return Feel.ROAD_BOTTOM_WIDTH / 2.0 / z


## 거리 z, 옆 자리 side (길 반폭의 몇 배, − = 왼쪽) → 캔버스 점 (길가 물체면 바닥 가운데). bend = 지금 커브 세기 (curve)
static func project(z: float, side: float, canvas: Vector2, bend := 0.0) -> Vector2:
	return Vector2(canvas.x / 2.0 + side * half_width(z) + curve_dx(z, bend, canvas.y), row_y(z, canvas.y))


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


## v10b U2 ---------------------------------------------------------------

## 배수 숫자 (앞의 "×"는 번역 글자 DRIVE_SPEED): 10 미만은 소수 한 자리, 10 이상은 정수. 둘 다 버림 (9.97 → "9.9", 24.8 → "24")
static func mult_text(mult: float) -> String:
	if mult < 10.0:
		return "%.1f" % (floorf(mult * 10.0 + 0.0001) / 10.0)
	return str(floori(mult + 0.0001))


## 속도 단계 0~3 (UI_PLAN 3.4): SPEED_STAGE_AT[k] 이상이면 k+1 단계 (기준 배수에서 바로 올라감)
static func speed_stage(mult: float) -> int:
	var out := 0
	for at: float in Feel.SPEED_STAGE_AT:
		if mult >= at:
			out += 1
	return out


## 배달 모습 0~3 (UI_PLAN 3.5): 남는 정차 몫(Trip.unload_left)이 DELIVERY_STAGE_AT[k] 아래면 k+1 (0.70 = 0단계, 0.69 = 1단계)
static func delivery_stage(unload_left: float) -> int:
	var out := 0
	for at: float in Feel.DELIVERY_STAGE_AT:
		if unload_left < at:
			out += 1
	return out


## 화면 흐름 배수: 달리는 중은 flow_mult, 집·창고 앞은 배달 모습대로 (STOP_FLOW), 싣는 중·돌발은 멈춤. 보이는 것만 (계산 시간은 Trip 그대로)
static func flow(mult: float, phase: String, delivery: int) -> float:
	match phase:
		"drive":
			return flow_mult(mult)
		"stop":
			return flow_mult(mult) * Feel.STOP_FLOW[delivery]
	return 0.0


## 이번 프레임에 그릴 연출 이름들 (town.gd Picture 그리기와 확인이 같이 씀).
## 움직이는 동안: "exhaust" (늘), 속도 단계 1+ "wind", 2+ "afterimage"·"turbo"·"speed_lines", 3 "light_streak".
## 섬: 서는 곳 ("house"·"warehouse" = 맵 stop) + 배달 모습 "walk"/"throw"/"throw"/"fly". 돌발: "flat"(갓길 타이어 교체) / "rest"(휴게소).
## 연속 배송 뛰어가는 중: "chain"
static func acts(mult: float, phase: String, delivery: int, incident: String, route: String, chaining: bool) -> Array[String]:
	var out: Array[String] = []
	if flow(mult, phase, delivery) > 0.0:
		out.append("exhaust")
		var st := speed_stage(mult)
		if st >= 1:
			out.append("wind")
		if st >= 2:
			out.append_array(["afterimage", "turbo", "speed_lines"])
		if st >= 3:
			out.append("light_streak")
	if phase == "stop":
		out.append(map(route)["stop"])
		out.append(["walk", "throw", "throw", "fly"][delivery])
	elif phase == "incident":
		out.append("rest" if incident == "drowsy" else "flat")
	if chaining:
		out.append("chain")
	return out


## v10b U4 (UI_PLAN 3.3 답 8) ---------------------------------------------

## 지금 커브 세기 −1~1 (+ = 오른쪽으로 굽음). ROAD_CURVE_EVERY 거리마다 끝의 ROAD_CURVE_LENGTH 동안만 0 → 1 → 0으로 굽고
## 나머지는 직선 (완만하게, 가끔). 굽는 쪽은 번갈아
static func curve(travel: float) -> float:
	var every := Feel.ROAD_CURVE_EVERY
	var u := fposmod(travel, every) - (every - Feel.ROAD_CURVE_LENGTH)
	if u <= 0.0:
		return 0.0
	return (1.0 if posmod(floori(travel / every), 2) == 0 else -1.0) * sin(PI * u / Feel.ROAD_CURVE_LENGTH)


## 커브로 거리 z의 줄이 옆으로 밀리는 칸: 트럭 바닥 줄(TRUCK_REAR_BOTTOM)과 그 아래(캔버스 아래 끝까지) 0 → 지평선 bend × ROAD_CURVE_PX.
## 화면 높이 비율의 제곱이라 화면에서 포물선 (줄마다 조금씩 더 밀림). 트럭은 가운데 고정이라 트럭 밑 길은 안 움직임
static func curve_dx(z: float, bend: float, canvas_h: float) -> float:
	var d := clampf((Feel.TRUCK_REAR_BOTTOM - row_y(z, canvas_h)) / (Feel.TRUCK_REAR_BOTTOM - Feel.HORIZON_Y), 0.0, 1.0)
	return bend * Feel.ROAD_CURVE_PX * d * d


## 하늘·먼 산 띠가 옆으로 밀리는 칸: 지금 커브 세기 × SKY_CURVE_SHIFT (굽는 쪽 반대로). 쌓이지 않고 직선이면 0.
## room = 띠가 캔버스 밖으로 남는 한쪽 폭 (520 띠 → 480 캔버스 20, 180 캔버스 170). 최대 SKY_SHIFT_MAX
static func sky_shift(bend: float, room: float) -> float:
	var lim := clampf(room, 0.0, Feel.SKY_SHIFT_MAX)
	return clampf(-bend * Feel.SKY_CURVE_SHIFT, -lim, lim)


## 길가 그림 크기: 크기 단계 64(가까움)는 그림 그대로, 32·16·8은 정수로 나눈 크기 (1/2·1/4·1/8)
## shortcut: 한 크기 그림을 nearest로 줄여 씀, 거리별 그림(UI_PLAN 8.1 32·16·8)이 오면 갈아 끼움
static func art_size(full: Vector2i, step: int) -> Vector2i:
	return full / (int(Feel.ROAD_SIZE_STEPS.back()) / step)
