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


## U14 트럭 깊이: 트럭 바닥 줄 y(bottom)의 거리 (row_y를 거꾸로. 두 캔버스 높이 270이 같음). 길가 물건 100% 크기·서는 곳 거리.
## 그림(town.gd Picture.near_z)은 보이는 바퀴 바닥(트럭 그림 아래 투명 줄 뺌)을 넘김
static func truck_z(bottom: float) -> float:
	var s_far := 1.0 / far()
	return 1.0 / (s_far + (bottom - Feel.HORIZON_Y) / (Feel.SMALL_CANVAS.y - Feel.HORIZON_Y) * (1.0 - s_far))


## U14 길가 물건 배율 = 트럭 깊이 near ÷ z (길 폭과 같은 비율. 트럭보다 가까우면 1보다 큼). 단계 없이 매 프레임 그대로
static func item_scale(z: float, near: float) -> float:
	return near / z


## U14 길가 물건 그림 크기 (캔버스 칸, 정수로 반올림): 원래 크기 × item_scale. 묶음·서는 곳도 각자 거리로
static func item_size(full: Vector2, z: float, near: float) -> Vector2:
	return (full * item_scale(z, near)).round()


## 길가 물체 하나의 그림 네모 (캔버스 칸, 왼쪽 위는 정수): 바닥 = 거리 z 줄, 가로는 옆 자리 기준
## edge 0 = 가운데가 그 자리, +1 = 왼쪽 끝이 그 자리(오른쪽으로 뻗음), −1 = 오른쪽 끝이 그 자리(왼쪽으로 뻗음). 그리기와 확인 ⑲⑳이 같이 씀
static func item_rect(z: float, side: float, edge: float, size: Vector2, canvas: Vector2, bend := 0.0) -> Rect2:
	var at := project(z, side, canvas, bend)
	return Rect2(Vector2(floorf(at.x - size.x * (1.0 - edge) / 2.0), floorf(at.y - size.y)), size)


## 화면 흐름 배수: 진짜 속도 배수 1~3배는 그대로, 3배 넘으면 3배 고정 (UI_PLAN 3.4 [확정])
static func flow_mult(mult: float) -> float:
	return minf(mult, Feel.ROAD_FLOW_CAP)


## 맵 묶음 (Trip.route_id. 모르는 노선이면 시골). U20: 도시는 운전 화면 맵이 따로 없어 주택가 것
static func map(route: String) -> Dictionary:
	return Feel.ROAD_MAPS.get("city" if route == "downtown" else route, Feel.ROAD_MAPS["town"])


## 길 줄무늬 띠들 [먼 쪽 z, 가까운 쪽 z, 짝수 띠인가], 먼 것부터 (그리는 순서). 띠 하나 = ROAD_SEGMENT 거리, 달리면 다가옴
static func bands(travel: float) -> Array:
	var out := []
	var seg := Feel.ROAD_SEGMENT
	var k := floori((travel + 1.0) / seg)
	while k * seg - travel < far():
		out.push_front([minf((k + 1) * seg - travel, far()), maxf(k * seg - travel, 1.0), k % 2 == 0])
		k += 1
	return out


## 지금 보이는 길가 물체들 [종류, 거리 z, 옆 자리, 번호(색 고르기), edge(item_rect), 묶음 이름], 먼 것부터 (그리는 순서).
## travel = 지금까지 달린 거리. U14: 지평선(far)까지 (아주 작은 것은 그릴 때 ROADSIDE_MIN_PX로 뺌). 레일(맵 "edges")이 있는 맵은 안쪽 끝이 옆 자리 (edge = 옆 자리 부호 → 레일 바깥으로 뻗음).
## U12: 줄의 다섯째 칸이 맵 "groups" 이름이면 그 물체 둘레에 묶음 (group). 묶음 이름 = "줄 번호:번호" (확인 ㉒는 묶음끼리만 겹침을 봄)
static func roadside(route: String, travel: float) -> Array:
	var m := map(route)
	var out := []
	var far_z := far()
	for r in m["sides"].size():
		var row: Array = m["sides"][r]
		var every: float = row[2]
		var edge := signf(row[1]) if m.has("edges") else 0.0
		var k := ceili((travel + Feel.ROAD_NEAR_CLIP - Feel.GROUP_REACH - row[3]) / every)   # 묶음 뒤 물체는 기준 물체보다 늦게 사라져서
		while row[3] + k * every - travel <= far_z:
			for it: Array in group(m, row[0], row[3] + k * every - travel, row[1], k, edge, row[4] if row.size() > 4 else "", "%d:%d" % [r, k]):
				if it[1] >= Feel.ROAD_NEAR_CLIP and it[1] <= far_z:
					out.append(it)
			k += 1
	out.sort_custom(func(a, b): return a[1] > b[1])
	return out


## U12 되풀이 조각 (처음 자리 offset, 길이 length, 간격 every: 맵 fields)이 거리 near ~ far_z 띠에 걸친 부분들 [Vector2(먼 z, 가까운 z)].
## 달리면(travel) 다가옴
static func pieces(offset: float, length: float, every: float, travel: float, near: float, far_z: float) -> Array:
	var out := []
	var k := floori((near - length - offset + travel) / every)
	while offset + k * every - travel < far_z:
		var a := maxf(near, offset + k * every - travel)
		var b := minf(far_z, offset + k * every - travel + length)
		if b > a:
			out.append(Vector2(b, a))
		k += 1
	return out


## U12 묶음: 기준 물체 하나 + 맵 "groups"[name]의 물체들 [종류, 거리 차 (+ = 뒤), 바깥쪽으로 옆 자리 차, 번호 차].
## 바깥쪽 = 기준 물체가 뻗는 쪽 (edge 부호, edge 0이면 옆 자리 부호). U14: 크기는 물체마다 제 거리로 (같은 투영).
## 서는 집(town.gd)도 같은 묶음을 씀. 돌려주는 모양은 roadside와 같음 (정렬 안 함)
static func group(m: Dictionary, kind: String, z: float, side: float, k: int, edge: float, name: String, key: String) -> Array:
	var out := [[kind, z, side, k, edge, key]]
	var out_sign := signf(edge) if edge != 0.0 else signf(side)
	for g: Array in m.get("groups", {}).get(name, []):
		out.append([g[0], z + g[1], side + out_sign * g[2], k + g[3], edge, key])
	return out


## v10b U8 레일 ----------------------------------------------------------

## 레일 한 줄의 구간들 [종류, 가까운 쪽 z, 먼 쪽 z, 번호(구역)], 가까운 것부터. 종류는 EDGE_SECTION 거리마다 kinds를 번갈아,
## 구역 하나는 rail_count개 구간으로 딱 나눔 → 이웃 구간 끝이 같은 거리라 맞닿고 안 겹침 (확인 ⑲)
static func rail(kinds: Array, travel: float) -> Array:
	var s := Feel.EDGE_SECTION
	var out := []
	var j := floori((travel + Feel.ROAD_NEAR_CLIP) / s)
	while j * s - travel <= far():
		var kind: String = kinds[posmod(j, kinds.size())]
		var n := rail_count(kind)
		for i in n:
			var zn := j * s + s * i / n - travel
			var zf := j * s + s * (i + 1) / n - travel
			if zf >= Feel.ROAD_NEAR_CLIP and zn <= far():
				out.append([kind, zn, zf, j])
		j += 1
	return out


## 구역(EDGE_SECTION) 하나에 들어가는 구간 수: 구간 길이가 그림 폭/높이 × EDGE_DEPTH에 가장 가깝게 (몇 %만 늘거나 줄음)
static func rail_count(kind: String) -> int:
	var size: Vector2 = Feel.ROAD_ITEM_SIZE[kind]
	return maxi(1, roundi(Feel.EDGE_SECTION / (size.x / size.y * Feel.EDGE_DEPTH)))


## 거리 z에서 레일 높이 (캔버스 칸): 그림 높이 × EDGE_FULL_Z / z (멀수록 작게, 정수로 안 나눔)
static func rail_height(kind: String, z: float) -> float:
	return Feel.ROAD_ITEM_SIZE[kind].y * Feel.EDGE_FULL_Z / z


## 레일 구간 하나의 사다리꼴 [가까운 바닥, 먼 바닥, 먼 위, 가까운 위] (캔버스): 바닥은 옆 자리 side 줄, 위는 그 거리 높이만큼 위 (커브를 따라)
static func rail_quad(kind: String, zn: float, zf: float, side: float, canvas: Vector2, bend := 0.0) -> PackedVector2Array:
	var a := project(zn, side, canvas, bend)
	var b := project(zf, side, canvas, bend)
	return PackedVector2Array([a, b, b - Vector2(0, rail_height(kind, zf)), a - Vector2(0, rail_height(kind, zn))])


## v10c U14b (땅·길가 물건·서는 집이 한 속도로) ---------------------------------
## 땅 거리(travel) = (끝낸 구간 수 + 지금 구간 진행도) × 구간 길이. 진행도 = Trip.lap_stop_progress (town.gd Picture.set_state가 셈).
## 서는 곳 h의 거리 = 트럭 깊이 + (h − 진행도) × 구간 길이 → 진행도가 h가 되는 순간(phase stop) 트럭 옆, 땅과 같은 빠르기로 옴


## 구간 하나(서는 곳 → 다음 서는 곳)의 땅 길이 = 맵 lap ÷ (서는 곳 n + 1). 진짜 배수(real)가 화면 흐름 배수(flow_mult(shown): 3배 상한,
## 움직임 줄이기면 shown ≤ 1)보다 크면 그만큼 짧게 → 땅 빠르기(구간 길이 ÷ 구간 초)는 3배(움직임 줄이기 1배)에서 멈춤 (UI_PLAN 3.4 [확정])
static func leg_length(lap: float, n: int, shown: float, real: float) -> float:
	var flow := flow_mult(shown)
	return lap / (n + 1) * flow / maxf(real, flow)


## 진행 p에서 뒤로 back·앞으로 ahead 구간 안의 서는 곳들 [곳 (lap_stop_progress 값), "stop"/"rest", 옆집 있음], 가까운 곳부터.
## n = Trip.stops, chain = 이번 바퀴 연속 배송 (TruckState.lap_chain: 곳 k = chain[k − 1] == 1이면 안 서고 앞 곳의 옆집 = 옆집 있음),
## rest = 이번 바퀴 졸음운전 돌발 (n + 0.5 휴게소. 펑크는 갓길이라 없음). 복귀 길에서는 다음 바퀴 곳도 n + 1 + 곳으로 미리 (다음 바퀴 연속 배송은 아직 모름 → 다 섬)
static func stop_places(p: float, n: int, chain: PackedByteArray, rest: bool, back: float, ahead: float) -> Array:
	var out := []
	for h in range(maxi(1, ceili(p - back)), mini(n, floori(p + ahead)) + 1):
		if h > chain.size() or chain[h - 1] == 0:
			out.append([float(h), "stop", h < chain.size() and chain[h] == 1])
	if rest and n + 0.5 >= p - back and n + 0.5 <= p + ahead:
		out.append([n + 0.5, "rest", false])
	for k in range(1, maxi(0, floori(p + ahead - n - 1.0)) + 1):
		out.append([n + 1.0 + k, "stop", false])
	return out


## v10b U2 ---------------------------------------------------------------

## 배수 숫자 (앞의 "×"는 번역 글자 DRIVE_SPEED): 10 미만은 소수 두 자리, 10 이상은 정수. 둘 다 버림 (9.997 → "9.99", 24.8 → "24").
## v11 U12 [사용자 결정]: 소수 둘째 자리 (+0~+9는 한 단계 0.05씩 → 첫째 자리면 "×1.0 → ×1.0"). 정비소 [강화] 속도 줄도 이것
static func mult_text(mult: float) -> String:
	if mult < 10.0:
		return "%.2f" % (floorf(mult * 100.0 + 0.0001) / 100.0)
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


## U10 길가 물건 거리별 그림: 그리는 배율 → 100 (원본) / 50 (<이름>_50) / 25 (<이름>_25). 0.5보다 크면 원본, 0.25 초과 ~ 0.5는 50, 0.25 이하는 25.
## U14: 배율 = item_scale (바로 위 단계 그림을 item_size로 늘리고 줄임, nearest)
static func art_tier(scale: float) -> int:
	for tier: int in Feel.ROAD_ART_TIERS:
		if scale <= tier / 100.0:
			return tier
	return 100


## 원본 그림 경로 → 거리별 그림 경로 (res://art/style/tree.png, 50 → res://art/style/props/tree_50.png). 100이면 그대로
static func tier_path(path: String, tier: int) -> String:
	return path if tier >= 100 else "%s/props/%s_%d.png" % [path.get_base_dir(), path.get_file().get_basename(), tier]
