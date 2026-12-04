## v10a 운전 화면: 작은 세로 창(늘)과 큰 화면 ①. 그림(하늘·길·트럭 뒷모습)은 picture가 캔버스(SubViewport, main.gd가 넣음)에
## 도형으로, 글자·아이콘·버튼은 이 노드가 원래 해상도 층에 (UI_PLAN 3.3 [확정 2026-11-17] 글자는 또렷한 일반 글꼴).
## v10b: 길은 가짜 3D (road.gd) + 맵 3개 (보이는 트럭의 노선: 시골·주택가·고속도로), 흐름 속도 = 진짜 배수 1~3배 (3배 고정).
##
## 작은 창 (UI_PLAN 4장): 돈 + 속도 배수("×3.64", v10b: Trip.speed_mult, 오버부스트 바퀴는 반짝임) + 편지봉투·전화 아이콘 + 트럭 위 "+돈". 트럭은 늘 본차(1호차)
## v10b U2: 속도 단계 효과·배달 모습·돌발(갓길·휴게소 + 말풍선)·연속 배송 그림 (Picture.acts). 말풍선 글자는 원래 해상도 층
## v10d 움직임 줄이기 (Prefs ui/reduce_motion): 그림은 배수 1로 쳐서 길 흐름 1배·속도 단계 효과(바람선·잔상·터보·속도선·빛줄기) 없음,
##   오버부스트 배수 글자 반짝임도 끔. 배수 글자("×3.64")는 진짜 배수 그대로
## 큰 운전 화면 (UI_PLAN 5.3): 왼쪽 위 "+N"·돈·"Lv.N"·점·"N위"·"급송 N건 남음", 그 아래 시간당 수입·배수,
##   위쪽 가운데 트럭 탭(2대 이상), 오른쪽 위 아이콘(위 버튼 줄 아래) + 그 왼쪽 알림, 왼쪽 아래 다음 할 일·"장거리 배송 중"
## 마을·가게 화면에서는 돈 줄과 알림만 (아이콘은 마을까지. 가게는 오른쪽에 건물 화면이 있어 알림을 왼쪽 절반에)
## 지난 버전 연출(그대로 옮김): 대형·VIP·급송 "+금액" 글자·색(v6b), 팁(v5b), 스페어 엔진 +1(v3), 오버부스트!(v6-bal),
##   알림 하나씩 차례로·알림 끄기(v5·v8b, notify(text, true) = 끄기여도), 전화 아이콘은 급송 벨 먼저 → 주간 예고 전화(v9)
## v11: main.drive_view "side"(기본, Feel.DRIVE_VIEW)면 운전 그림은 옆 화면 (side_view.gd, make_side·SideShow). 위 Picture는 숨긴 채 상태만 받음.
##   작은 창도 옆 화면 480x270 그대로 (창이 가로 480x270·960x540, 사용자 확정 2026-11-19). 글자는 그림 위 왼쪽 위에 돈·배수 (옛 작은 창과 같은 자리),
##   아이콘은 오른쪽 위. "+돈"·말풍선은 옆 트럭 위 (_truck_rect)
## 그리기만 한다. 돈·배송은 main.gd → scripts/core/trip.gd (배송 이벤트가 오면 show_payout)
extends Control

const PartIcon = preload("res://scripts/ui/part_icon.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const Power = preload("res://scripts/ui/power.gd")
const TownIcon = preload("res://scripts/ui/town_icon.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Road = preload("res://scripts/ui/road.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
const NextLine = preload("res://scripts/ui/next_line.gd")


signal rush_accept_pressed   ## 급송 전화 아이콘
signal letter_pressed        ## 편지봉투 아이콘
signal call_pressed          ## 전화 아이콘 (급송 벨이 없을 때): 전화번호부 (+ 주간 예고 전화면 요일 창). v10c U2
signal box_pressed           ## v11 U27 택배 보관함 아이콘
signal give_up_pressed       ## v11 U94 장거리 의뢰 줄 옆 [포기]
signal rank_pressed          ## v11 U104 왼쪽 위 판 "N위" 글 → 순위 팝업

## 대형·VIP "+금액" 앞 글자 번역 키와 색 (배송 이벤트의 kind. "normal"은 글자 없음)
const PAY_KEYS := { "large": "TOWN_PAY_LARGE", "vip": "TOWN_PAY_VIP" }
const PAY_COLORS := { "large": Feel.COLOR_PAYOUT_LARGE, "vip": Feel.COLOR_PAYOUT_VIP }


## 운전 장면 도형 (캔버스 좌표, 가짜 3D 길 = road.gd). 트럭들은 이 노드의 자식.
## 층 (UI_PLAN 3.2): 하늘 → 먼 산·지붕 → 땅·길 줄무늬 (U12 시골: 밭 조각·길 어깨) → (U12) 지평선 나무 줄 → 가드레일(고속도로)·레일(시골)
## → 길가 물체 (먼 것부터, U12: 물건마다 발밑 풀 자리 → 그림자 → 그림, 집은 묶음) → 서는 곳 → (U12) 트럭 그림자 → 효과·기사·상자 → 트럭(자식)
## 무엇을 그리나는 acts (Road.acts). 보이는 모습만 바꾸고 계산(Trip)은 안 건드림
class Picture extends Node2D:
	var canvas := Vector2(Feel.BACK_SMALL_CANVAS)
	var route := "town"   ## 보이는 트럭의 노선 (Trip.route_id)
	var mult := 1.0       ## 그리는 속도 배수 = 보이는 트럭의 진짜 배수 (Trip.speed_mult). 움직임 줄이기면 1까지
	var phase := "drive"  ## 보이는 트럭이 지금 하는 일 (Trip.phase)
	var delivery := 0     ## 배달 모습 0~3 (Road.delivery_stage)
	var travel := 0.0     ## 땅 거리 (U14b: (끝낸 구간 수 + 지금 구간 진행도) × 구간 길이. set_state가 진행도가 는 만큼 더함)
	var leg_len := 0.0    ## U14b 구간 하나의 땅 길이 (Road.leg_length. 0 = 아직 상태를 안 받음)
	var truck_box := Rect2()   ## 보이는 트럭 그림 사각형 (캔버스 좌표. town이 넣음)
	var acts: Array[String] = []   ## 지금 그리는 연출 이름들 (Road.acts. 확인도 이걸 봄)
	var _t := 0.0                 ## 연출 시계 (진짜 초)
	var _p := -1.0                ## 지금 구간 진행도 (Trip.lap_stop_progress. −1 = 아직 안 받음)
	var _n := 0                   ## 이번 바퀴 서는 곳 수 (Trip.stops)
	var _rest := false            ## 이번 바퀴 졸음운전 돌발 (n + 0.5 휴게소)
	var stops_shown: Array = []   ## 이번 그림에 그린 서는 곳 [종류, 거리 z, "stop"(선 곳·지난 곳)/"ahead"] (확인 ⑰⑱용)
	var _stop_t := 0.0            ## 선 뒤 지난 초
	var bend := 0.0               ## 지금 커브 세기 −1~1 (Road.curve(travel). 길·길가·서는 곳이 같이 밀림)
	var sky_dx := 0.0             ## 하늘·먼 산 띠가 지금 밀린 칸 (Road.sky_shift)
	var drawn := {}               ## 이번 그림에서 쓴 것: 그림 파일 경로, 또는 도형이면 "shape:종류" (확인용)
	var _tex := {}                ## 그림 파일 경로 → Texture2D (없는 파일은 null). 파일마다 한 번만 읽음
	## v10c U12 (확인 check_v10b ㉓~㉗·미리보기용으로 이번 그림에 그린 것을 적음)
	var truck_ground := Rect2()   ## 보이는 트럭 그림의 보이는 부분 (Truck.ground_rect. town이 넣음) → 트럭 그림자
	var marks: Array = []         ## 길가 물건·서는 곳마다 [종류, 그림 네모, 그림자 [가운데, 반폭, 반높이], 그림자 순서, 그림 순서, 묶음 이름]
	var truck_shadow: Array = []  ## [가운데, 반폭, 반높이] ([] = 안 그림)
	var strips: Array = []        ## 길 어깨 띠 [안쪽, 바깥쪽 (부호 = 왼/오른), 먼 z, 가까운 z, 사다리꼴]
	var fields_shown: Array = []  ## 밭 조각 [안쪽, 바깥쪽, 먼 z, 가까운 z, 사다리꼴]
	var tree_line: Array = []     ## 지평선 나무 줄 [["band" 또는 "tree", Rect2] …]
	var log = null                ## 미리보기(tests/preview_road.gd)가 배열을 넣으면 그린 것을 [종류, …]로 적음
	var _seq := 0                 ## 그린 순서 (층 확인용)
	var _last_quad := PackedVector2Array()   ## 방금 _quad가 그린 네 점 (어깨·밭 기록용)

	## U14 트럭 깊이: 보이는 트럭 바퀴 바닥 줄의 거리 (그림 아래 투명 줄 뺌. town이 truck_ground를 넣기 전엔 TRUCK_REAR_BOTTOM).
	## 길가 물건 100% 크기·서는 곳이 이 거리
	func near_z() -> float:
		return Road.truck_z(truck_ground.end.y if truck_ground.has_area() else Feel.TRUCK_REAR_BOTTOM)

	## 그림 파일 (없으면 null = 도형으로)
	func tex(path: String) -> Texture2D:
		if not _tex.has(path):
			_tex[path] = Truck.load_art(path)
		return _tex[path]

	## main.gd → town.set_drive가 매 프레임 (progress = Trip.lap_stop_progress, places = Trip.stops,
	## incident = 이번 바퀴 돌발 종류 또는 ""). U14b: 진행도가 는 만큼 땅 거리를 더함 (바퀴가 바뀌어 0으로 돌아가면 지난 바퀴 남은 몫 + 새 진행도 → 안 튐).
	## 서 있으면 진행도가 안 늘어서 땅·길가·서는 집이 다 멈춤
	func set_state(r: String, m: float, p: String, d: int, incident: String, progress := 0.0, places := 0) -> void:
		if (p == "stop" or p == "incident") and not (phase == "stop" or phase == "incident"):
			_stop_t = 0.0
		route = r
		mult = minf(m, 1.0) if Prefs.get_value("ui/reduce_motion") else m
		phase = p
		delivery = d
		leg_len = Road.leg_length(Road.map(r)["lap"], places, mult, m)
		if _p >= 0.0:
			travel += (progress - _p if progress >= _p else _n + 1.0 - _p + progress) * leg_len
		_p = progress
		_n = places
		_rest = incident == "drowsy"
		acts = Road.acts(mult, p, d, incident, r)

	func _process(delta: float) -> void:
		var real := delta / Engine.time_scale if Engine.time_scale > 0.0 else delta
		_t += real
		_stop_t += real
		queue_redraw()

	func _draw() -> void:
		var m := Road.map(route)
		var hy := Feel.HORIZON_Y
		bend = Road.curve(travel)
		drawn.clear()
		for a: Array in [marks, strips, fields_shown, tree_line]:
			a.clear()
		truck_shadow = []
		_seq = 0
		_draw_sky(m)
		_box(Rect2(0, hy, canvas.x, canvas.y - hy), m["grass"][1])
		var dash := Feel.ROAD_DASH_WIDTH / Feel.ROAD_BOTTOM_WIDTH   # 점선 반폭 (길 반폭의 몇 배)
		var road: Array = m.get("road", [Feel.COLOR_ROAD, Feel.COLOR_ROAD_DARK])
		var rumble: Array = m.get("rumble", Feel.COLOR_RUMBLE)
		for b: Array in Road.bands(travel):
			var z0: float = b[0]
			var z1: float = b[1]
			var even: bool = b[2]
			if even:
				_box(Rect2(0, Road.row_y(z0, canvas.y), canvas.x, Road.row_y(z1, canvas.y) - Road.row_y(z0, canvas.y)), m["grass"][0])
			for f: Array in m.get("fields", []):   # U12 밭 조각: 이 띠(z1 ~ z0)에 걸친 만큼
				for piece: Vector2 in Road.pieces(f[2], f[3], f[4], travel, z1, z0):
					_quad(piece.x, piece.y, f[0], f[1], f[5][0 if even else 1])
					fields_shown.append([f[0], f[1], piece.x, piece.y, _last_quad])
			for sh: Array in m.get("shoulder", []):   # U12 길 어깨: 흰 줄 바깥 흙 → 짙은 풀 (길과 같은 원근)
				for sg: float in [-1.0, 1.0]:
					_quad(z0, z1, sg * sh[0], sg * sh[1], sh[2][0 if even else 1])
					strips.append([sg * sh[0], sg * sh[1], z0, z1, _last_quad])
			_quad(z0, z1, -Feel.ROAD_RUMBLE, Feel.ROAD_RUMBLE, rumble[0 if even else 1])
			_quad(z0, z1, -1.0, 1.0, road[0 if even else 1])
			if even:
				_quad(z0, z1, -dash, dash, Feel.COLOR_TEXT)
			if m["guardrail"]:
				for side: float in [-Feel.ROAD_GUARDRAIL, Feel.ROAD_GUARDRAIL]:
					var a := Road.project(z0, side, canvas, bend)
					var c := Road.project(z1, side, canvas, bend)
					draw_primitive(PackedVector2Array([a, c, c - Vector2(0, Feel.ROAD_GUARDRAIL_HEIGHT / z1),
							a - Vector2(0, Feel.ROAD_GUARDRAIL_HEIGHT / z0)]), PackedColorArray([Feel.COLOR_GUARDRAIL]), PackedVector2Array())
		if m.get("tree_line", false):
			_draw_tree_line(m)
		for row: Array in m.get("edges", []):   # U8 레일 (길가 물체는 레일 바깥이라 안 겹침: 확인 ㉒)
			for seg: Array in Road.rail(row[1], travel):
				_draw_rail(m, seg, row[0])
		for item: Array in Road.roadside(route, travel):
			_draw_item(m, item[0], item[1], item[2], item[3], item[4], item[5])
		# 서는 곳 (길가 위 층, UI_PLAN 3.2). U14b: 곳 h 거리 = 트럭 깊이 + (h − 진행도) × 구간 길이 → 다음·다다음 곳이 미리 서 있고 땅과 같이 옴,
		# 지난 곳은 땅과 같이 캔버스 아래로. 먼 것부터
		stops_shown.clear()
		var near := near_z()
		var cur := []   # 지금 선 곳 또는 막 지난 곳 [종류, 거리] (기사·상자가 가는 문)
		if _p >= 0.0:
			var places := Road.stop_places(_p, _n, _rest, (near - Feel.ROAD_NEAR_CLIP) / leg_len, (Road.far() - near) / leg_len)
			for i in range(places.size() - 1, -1, -1):
				var pl: Array = places[i]
				var kind: String = "rest" if pl[1] == "rest" else m["stop"]
				var z: float = near + (pl[0] - _p) * leg_len
				var what := "stop" if pl[0] <= _p else "ahead"   # 서 있으면 진행 = 곳 번호(휴게소 n + 0.5) 그대로
				_draw_stop(m, kind, z, what)
				if what == "stop" and cur.is_empty():
					cur = [kind, z]
		if cur.is_empty():
			cur = [m["stop"], near]
		var door := _door(m, cur[0], maxf(cur[1], Feel.ROAD_NEAR_CLIP))
		if truck_ground.has_area():   # U12 트럭 밑 그림자 (트럭은 이 노드의 자식이라 그 위에 그려짐)
			var rx := truck_ground.size.x * Feel.TRUCK_SHADOW_WIDTH / 2.0
			truck_shadow = [Vector2(truck_ground.get_center().x, truck_ground.end.y), rx, rx * Feel.TRUCK_SHADOW_FLAT]
			_ellipse(truck_shadow[0], rx, truck_shadow[2], Feel.COLOR_TRUCK_SHADOW)
		_draw_fx(door)

	## 서는 곳 하나 (안쪽 끝 = STOP_SIDE, 오른쪽으로 뻗음). 보이는 거리일 때만, 그린 것은 stops_shown에
	func _draw_stop(m: Dictionary, kind: String, z: float, what: String) -> void:
		if z < Feel.ROAD_NEAR_CLIP or z > Road.far():
			return
		var parts := Road.group(m, kind, z, Feel.STOP_SIDE, 0, 1.0, "home" if kind == "house" else "", "stop:" + what)
		parts.sort_custom(func(a, b): return a[1] > b[1])   # U12 서는 집도 묶음 (뒤 나무 → 집 → 앞 덤불)
		for it: Array in parts:
			if it[1] >= Feel.ROAD_NEAR_CLIP:
				_draw_item(m, it[0], it[1], it[2], it[3], it[4], it[5])
		stops_shown.append([kind, z, what])

	## 서는 곳 문 앞 (캔버스): 그림 바닥, 왼쪽 끝에서 폭의 STOP_DOOR
	func _door(m: Dictionary, kind: String, z: float) -> Vector2:
		var r := _item_rect(m, kind, z, Feel.STOP_SIDE, 0, 1.0)
		return Vector2(r.position.x + r.size.x * Feel.STOP_DOOR, r.end.y)

	## 속도 단계 효과·배달 모습·돌발 (acts대로). door = 서는 곳 문 앞 (캔버스)
	func _draw_fx(door: Vector2) -> void:
		var box := truck_box
		var cycle := Feel.FX_CYCLE / maxf(Road.flow(mult, phase, delivery), 0.001)
		if acts.has("light_streak"):   # 브레이크등에서 화면 아래로
			for x: float in [box.position.x + 4.0, box.end.x - 4.0]:
				draw_line(Vector2(x, box.end.y - 8.0), Vector2(x + (x - box.get_center().x) * 0.8, canvas.y), Feel.COLOR_LIGHT_STREAK, Feel.LIGHT_STREAK_WIDTH)
		if acts.has("afterimage"):   # 트럭 아래로 흐린 잔상 (트럭이 위에 그려져서 아래 끝만 보임)
			for k in range(Feel.AFTERIMAGES, 0, -1):
				var c := Feel.COLOR_AFTERIMAGE
				c.a = Feel.AFTERIMAGE_ALPHA / k
				draw_rect(Rect2(box.position + Vector2(0, Feel.AFTERIMAGE_GAP * k), box.size), c)
		if acts.has("wind"):   # 트럭 양옆으로 지나가는 하얀 줄
			for k in Feel.WIND_LINES:
				var f := fmod(_t / cycle + float(k) / Feel.WIND_LINES, 1.0)
				var y := box.position.y + f * (canvas.y - box.position.y)
				for x: float in [box.position.x - 5.0 - k * 4.0, box.end.x + 5.0 + k * 4.0]:
					draw_line(Vector2(x, y), Vector2(x, y + Feel.WIND_LINE_LENGTH), Feel.COLOR_WIND, 1.0)
		if acts.has("speed_lines"):   # 소실점에서 화면 가장자리로 뻗는 줄
			var v := Road.project(Road.far(), 0.0, canvas, bend)   # 소실점 (커브를 따라)
			for k in Feel.SPEED_LINES:
				var f := fmod(_t / cycle * 1.5 + float(k) / Feel.SPEED_LINES, 1.0)
				var y := Feel.HORIZON_Y - 30.0 + (canvas.y - Feel.HORIZON_Y + 30.0) * (k + 0.5) / Feel.SPEED_LINES
				for edge: Vector2 in [Vector2(0, y), Vector2(canvas.x, y)]:
					draw_line(v.lerp(edge, 0.55 + 0.4 * f), v.lerp(edge, minf(1.0, 0.7 + 0.4 * f)), Feel.COLOR_SPEED_LINE, 1.0)
		if acts.has("exhaust"):   # 배기구(왼쪽 아래)에서 뒤로 퍼지는 연기
			for k in Feel.EXHAUST_PUFFS:
				var f := fmod(_t / Feel.EXHAUST_SECONDS + float(k) / Feel.EXHAUST_PUFFS, 1.0)
				var c := Feel.COLOR_SMOKE
				c.a *= 0.6 * (1.0 - f)
				draw_circle(Vector2(box.position.x + 6.0 - 6.0 * f, box.end.y - 2.0 + 10.0 * f), 1.5 + 3.0 * f, c)
		var side := Vector2(box.end.x, box.end.y - 4.0)   # 트럭 오른쪽 (기사가 내리는 곳)
		if acts.has("walk"):   # 서서 기사가 문 앞까지 갔다 옴
			var p := fmod(_stop_t, Feel.WALK_SECONDS) / Feel.WALK_SECONDS
			_draw_driver(side.lerp(door, 1.0 - absf(1.0 - 2.0 * p)))
		if acts.has("throw"):   # 상자를 문 앞으로 휙
			_draw_parcel(side, door, fmod(_stop_t, Feel.THROW_SECONDS) / Feel.THROW_SECONDS)
		if acts.has("fly"):   # 안 서고 양쪽으로 슝슝
			var p := fmod(_stop_t, Feel.FLY_SECONDS) / Feel.FLY_SECONDS
			for to: Vector2 in [Vector2(-4.0, box.position.y), Vector2(canvas.x + 4.0, box.position.y)]:
				_draw_parcel(Vector2(box.get_center().x, box.position.y), to, p)
		if acts.has("flat"):   # 갓길: 기사가 오른쪽 뒷바퀴 옆에서 타이어 교체
			draw_circle(Vector2(box.end.x + 10.0, box.end.y - Feel.SPARE_TIRE_RADIUS), Feel.SPARE_TIRE_RADIUS, Feel.COLOR_WHEEL)
			_draw_driver(Vector2(box.end.x + 3.0, box.end.y + sin(_t * 8.0)))
		if acts.has("rest"):   # 휴게소 앞에 서 있음 (말풍선 글자는 town이 원래 해상도 층에)
			_draw_driver(Vector2(box.end.x + 4.0, box.end.y))

	## 기사 (바닥 가운데 at): 몸 + 머리
	func _draw_driver(at: Vector2) -> void:
		var s := Feel.DRIVER_SIZE
		draw_rect(Rect2(at.x - s.x / 2.0, at.y - s.y * 0.7, s.x, s.y * 0.7), Feel.COLOR_DRIVER)
		draw_circle(Vector2(at.x, at.y - s.y * 0.85), s.x * 0.4, Feel.COLOR_TRUNK)

	## 상자가 from → to로 포물선 (p = 0~1)
	func _draw_parcel(from: Vector2, to: Vector2, p: float) -> void:
		var at := from.lerp(to, p) - Vector2(0, Feel.THROW_ARC * 4.0 * p * (1.0 - p))
		draw_rect(Rect2(at - Feel.PARCEL_SIZE / 2.0, Feel.PARCEL_SIZE), Feel.COLOR_PARCEL)

	## 길 위 사다리꼴: 거리 z0(먼 쪽) ~ z1, 옆 자리 left ~ right (길 반폭의 몇 배).
	## draw_primitive = 네 점 그대로 (draw_colored_polygon은 지평선 쪽 1칸도 안 되는 띠를 못 나눠서 오류)
	func _quad(z0: float, z1: float, left: float, right: float, color: Color) -> void:
		_last_quad = PackedVector2Array([Road.project(z0, left, canvas, bend), Road.project(z0, right, canvas, bend),
				Road.project(z1, right, canvas, bend), Road.project(z1, left, canvas, bend)])
		_fill(_last_quad, color)

	# ---- U12 그리기 도우미: 그리면서 순서(_seq)를 세고, 미리보기면 log에 적음 ----

	func _fill(points: PackedVector2Array, color: Color) -> void:
		draw_primitive(points, PackedColorArray([color]), PackedVector2Array())
		_note(["poly", points, color])

	func _box(r: Rect2, color: Color) -> void:
		draw_rect(r, color)
		_note(["poly", PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), color])

	func _tex_rect(t: Texture2D, r: Rect2, tint := Color.WHITE) -> void:
		draw_texture_rect(t, r, false, tint)
		_note(["uv", PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
				PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), t, tint])

	func _uv(points: PackedVector2Array, uvs: PackedVector2Array, t: Texture2D) -> void:
		draw_primitive(points, PackedColorArray([Color.WHITE]), uvs, t)
		_note(["uv", points, uvs, t, Color.WHITE])

	## 납작한 타원 (가운데, 반폭, 반높이). 지평선 쪽 아주 작은 것은 안 그림 (반높이 0.5칸 아래)
	func _ellipse(c: Vector2, rx: float, ry: float, color: Color) -> void:
		_seq += 1
		if ry < 0.5:
			return
		draw_set_transform(c, 0.0, Vector2(1.0, ry / rx))
		draw_circle(Vector2.ZERO, rx, color)
		draw_set_transform(Vector2.ZERO)
		if log != null:
			log.append(["ellipse", c, rx, ry, color])

	func _note(op: Array) -> void:
		_seq += 1
		if log != null:
			log.append(op)

	## U12 지평선 나무 줄: 지평선 바로 아래 짙은 띠 + 작은 초록 나무(맵 tree 첫 그림의 _25)를 겹쳐 세움 → 하늘 띠와 땅 이음매를 가림.
	## 길 끝(커브를 따라) 양옆 TREE_LINE_ROAD_GAP은 비움. 나무 무늬는 땅에 붙어 커브만큼 같이 밀림
	func _draw_tree_line(m: Dictionary) -> void:
		var end := Road.project(Road.far(), 0.0, canvas, bend)   # 길이 지평선에서 끝나는 곳
		var gap := Feel.ROAD_TOP_WIDTH / 2.0 + Feel.TREE_LINE_ROAD_GAP
		var hy := Feel.HORIZON_Y
		for r: Rect2 in [Rect2(0, hy, end.x - gap, Feel.TREE_LINE_BAND), Rect2(end.x + gap, hy, canvas.x - end.x - gap, Feel.TREE_LINE_BAND)]:
			if r.size.x > 0.0:
				_box(r, Feel.COLOR_TREE_LINE)
				tree_line.append(["band", r])
		var t := tex(Road.tier_path(m["art"]["tree"][0], Feel.ROAD_ART_TIERS[0]))
		if t == null:
			return   # 나무 그림이 없으면 띠만
		var step := Feel.TREE_LINE_STEP
		var dx := end.x - canvas.x / 2.0
		for j in range(floori((-step * 2.0 - dx) / step), ceili((canvas.x + step - dx) / step) + 1):
			var x := floorf(j * step + dx) + posmod(j * 5, Feel.TREE_LINE_JITTER + 1)
			var r := Rect2(Vector2(x - floorf(t.get_width() / 2.0), hy + posmod(j * 7, int(Feel.TREE_LINE_DROP) + 1) - t.get_height()), t.get_size())
			if r.end.x > end.x - gap and r.position.x < end.x + gap:
				continue
			_tex_rect(t, r, Feel.COLOR_TREE_LINE_TINT)
			tree_line.append(["tree", r])

	## 하늘 (맵 하늘색) + 하늘·먼 산 띠: 그림(sky_art)이 있으면 가운데·아래 끝 = 지평선, 늘리지 않고 모자란 곳은 하늘색.
	## 커브 때 지금 세기만큼 옆으로 (그림 폭이 허락하는 만큼, 최대 ±SKY_SHIFT_MAX). 그림이 없으면 산·지붕 도형
	func _draw_sky(m: Dictionary) -> void:
		_box(Rect2(0, 0, canvas.x, Feel.HORIZON_Y), m["sky"])
		var t: Texture2D = tex(m["sky_art"]) if m.has("sky_art") else null
		if t == null:
			sky_dx = Road.sky_shift(bend, Feel.SKY_SHIFT_MAX)
			_draw_far(m)
			drawn["shape:sky"] = true
			return
		sky_dx = Road.sky_shift(bend, (t.get_width() - canvas.x) / 2.0)
		_tex_rect(t, Rect2(Vector2(floorf((canvas.x - t.get_width()) / 2.0 + sky_dx), Feel.HORIZON_Y - t.get_height()), t.get_size()))
		drawn[m["sky_art"]] = true

	## 지평선 위 먼 산 세모 / 지붕 줄 (캔버스 180칸마다 같은 개수라 480은 넓게. 커브 때 sky_dx만큼 옆으로, 양 끝 하나씩 더 그림)
	func _draw_far(m: Dictionary) -> void:
		var far: Array = m["far"]
		var n := ceili(far[2] * canvas.x / Feel.BACK_SMALL_CANVAS.x)
		var w := canvas.x / n
		for k in range(-1, n + 1):
			var x0 := k * w + sky_dx
			var top: float = Feel.HORIZON_Y - far[1] * (0.6 + 0.4 * float((k * 7) % 5) / 4.0)   # 높이를 조금씩 다르게
			if m["far_shape"] == "blocks":
				draw_rect(Rect2(x0, top, w - 1.0, Feel.HORIZON_Y - top), far[0])
			else:
				draw_colored_polygon(PackedVector2Array([Vector2(x0 - w * 0.3, Feel.HORIZON_Y), Vector2(x0 + w / 2.0, top),
						Vector2(x0 + w * 1.3, Feel.HORIZON_Y)]), far[0])

	## 길가 물체 그림 파일 (맵 "art"에서 번호대로 돌아가며. 없으면 null = 도형)
	func _item_path(m: Dictionary, kind: String, k: int) -> String:
		var paths: Array = m.get("art", {}).get(kind, [])
		return paths[posmod(k, paths.size())] if not paths.is_empty() else ""

	func _item_tex(m: Dictionary, kind: String, k: int) -> Texture2D:
		var path := _item_path(m, kind, k)
		return tex(path) if path != "" else null

	## 길가 물체 그림 네모 (Road.item_rect): U14 원래 크기(그림이면 그림 크기, 도형이면 ROAD_ITEM_SIZE) × 거리 배율 (Road.item_size)
	func _item_rect(m: Dictionary, kind: String, z: float, side: float, k: int, edge: float) -> Rect2:
		var t := _item_tex(m, kind, k)
		var full: Vector2 = Vector2(t.get_size()) if t != null else Feel.ROAD_ITEM_SIZE[kind]
		return Road.item_rect(z, side, edge, Road.item_size(full, z, near_z()), canvas, bend)

	## 레일 구간 하나 (Road.rail의 [종류, 가까운 z, 먼 z, 번호]): 그림을 원근 사다리꼴로 붙임. 그림 왼쪽 끝이 화면 왼쪽에 오게
	## (왼쪽 레일은 가까운 쪽 = 그림 왼쪽, 오른쪽 레일은 먼 쪽 = 그림 왼쪽). 앞뒤 높이 차 EDGE_SLICE_PX마다 잘게 나눔. 그림이 없으면 색 사다리꼴
	func _draw_rail(m: Dictionary, seg: Array, side: float) -> void:
		var kind: String = seg[0]
		var zn: float = seg[1]
		var zf: float = seg[2]
		var t := _item_tex(m, kind, seg[3])
		if t == null:
			drawn["shape:" + kind] = true
			var c: Color = Feel.COLOR_GUARDRAIL if kind == "guardrail" else (m.get("wall", Feel.COLOR_WAREHOUSE) if kind == "wall" else Feel.COLOR_TRUNK)
			_fill(Road.rail_quad(kind, zn, zf, side, canvas, bend), c)
			return
		drawn[_item_path(m, kind, seg[3])] = true
		var n := maxi(1, ceili((Road.rail_height(kind, zn) - Road.rail_height(kind, zf)) / Feel.EDGE_SLICE_PX))
		for i in n:
			var u0 := float(i) / n
			var u1 := float(i + 1) / n
			if side > 0.0:
				u0 = 1.0 - u0
				u1 = 1.0 - u1
			_uv(Road.rail_quad(kind, lerpf(zn, zf, float(i) / n), lerpf(zn, zf, float(i + 1) / n), side, canvas, bend),
					PackedVector2Array([Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)]), t)

	## 길가 물체 하나: 바닥 = 거리 z 줄, 가로는 옆 자리 기준 (edge: Road.item_rect. 커브를 따라). 그림 파일이 있으면 그림, 없으면 도형
	## U12: 그림 아래에 발밑 짙은 풀 자리 → 닿는 그림자 (그림 바닥 줄 = 땅). group = 묶음 이름 (확인용). U14: ROADSIDE_MIN_PX보다 낮으면 안 그림
	func _draw_item(m: Dictionary, kind: String, z: float, side: float, k: int, edge := 0.0, group := "") -> void:
		var r := _item_rect(m, kind, z, side, k, edge)
		if r.size.y < Feel.ROADSIDE_MIN_PX:
			return
		var foot := Vector2(r.get_center().x, r.end.y)
		var rx := r.size.x * Feel.SHADOW_WIDTH / 2.0
		_ellipse(foot, r.size.x * Feel.FOOT_WIDTH / 2.0, r.size.x * Feel.FOOT_WIDTH / 2.0 * Feel.SHADOW_FLAT, Feel.COLOR_FOOT)
		_ellipse(foot, rx, rx * Feel.SHADOW_FLAT, Feel.COLOR_SHADOW)
		marks.append([kind, r, [foot, rx, rx * Feel.SHADOW_FLAT], _seq, _seq + 1, group])
		var t := _item_tex(m, kind, k)
		if t != null:   # U10: 거리별 그림(props/<이름>_50·_25)이 있으면 그것을 같은 네모에 (없으면 원본을 줄임)
			var path := _item_path(m, kind, k)
			var far_path := Road.tier_path(path, Road.art_tier(Road.item_scale(z, near_z())))
			if far_path != path and tex(far_path) != null:
				path = far_path
				t = tex(path)
			_tex_rect(t, r)
			drawn[path] = true
			return
		_seq += 1
		drawn["shape:" + kind] = true
		match kind:
			"tree":
				draw_rect(Rect2(r.get_center().x - r.size.x * 0.1, r.position.y + r.size.y * 0.6, r.size.x * 0.2, r.size.y * 0.4), Feel.COLOR_TRUNK)
				draw_circle(Vector2(r.get_center().x, r.position.y + r.size.y * 0.35), r.size.x / 2.0, m["tree"][posmod(k, m["tree"].size())])
			"house":
				var roof := r.position.y + r.size.y * 0.4
				draw_rect(Rect2(r.position.x + r.size.x * 0.1, roof, r.size.x * 0.8, r.end.y - roof), m["house"][posmod(k, m["house"].size())])
				draw_colored_polygon(PackedVector2Array([Vector2(r.position.x, roof), Vector2(r.get_center().x, r.position.y), Vector2(r.end.x, roof)]), m["roof"])
				draw_rect(Rect2(r.get_center().x - r.size.x * 0.1, r.end.y - r.size.y * 0.3, r.size.x * 0.2, r.size.y * 0.3), Feel.COLOR_ROAD_EDGE)
			"sign":
				draw_rect(Rect2(r.get_center().x - 1.0, r.position.y, 2.0, r.size.y), Feel.COLOR_ROAD_EDGE)
				draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), Feel.COLOR_SIGN)
			"warehouse":
				draw_rect(r, Feel.COLOR_WAREHOUSE)
				draw_rect(Rect2(r.position.x + r.size.x * 0.25, r.position.y + r.size.y * 0.45, r.size.x * 0.5, r.size.y * 0.55), Feel.COLOR_ROAD_EDGE)
			"rest":   # 휴게소: 낮고 넓은 건물 + 지붕 간판
				draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.3, r.size.x, r.size.y * 0.7), Feel.COLOR_REST_STOP)
				draw_rect(Rect2(r.position.x + r.size.x * 0.2, r.position.y, r.size.x * 0.6, r.size.y * 0.25), Feel.COLOR_SIGN)
				draw_rect(Rect2(r.position.x + r.size.x * 0.4, r.end.y - r.size.y * 0.4, r.size.x * 0.2, r.size.y * 0.4), Feel.COLOR_ROAD_EDGE)
			"bush":
				draw_circle(Vector2(r.get_center().x, r.end.y - r.size.y * 0.45), r.size.y * 0.45, m.get("bush", m["tree"][0]))


## v11 옆 화면 그림(side_stage)을 운전 캔버스(main.stage)에 그대로 붙임 (큰 화면·작은 창 둘 다 480x270, 정수배는 main.stage_rect가)
class SideShow extends Node2D:
	var stage: SubViewport        ## 옆 화면 그림 캔버스

	## 그림이 놓이는 곳 (운전 캔버스 좌표. v11 U112 늘린 작은 창이면 그 폭)
	func rect() -> Rect2:
		return Rect2(Vector2.ZERO, Vector2(stage.size))

	func _draw() -> void:
		draw_texture_rect(stage.get_texture(), rect(), false)


var picture := Picture.new()   ## 캔버스 쪽 그림 (main.gd가 SubViewport에 넣음)
var gear_dot: PartIcon = null   ## v11 U114 왼쪽 위 판 합성 표시 (PartIcon)
var parts_dropped: Array = []  ## U114 확인: drop_part [부품, 등급]
var _part_wait: Array = []     ## U114 다음 배달을 기다리는 부품 [부품, 등급, 글]
var side: SideView = null     ## v11 옆 화면 (main.drive_view "side"면 make_side). null = 뒤에서 보는 옛 화면 (picture)
var side_stage: SubViewport   ## 옆 화면 그림 캔버스 480x270 (큰 화면·작은 창이 같은 그림. main.gd가 stage 안에 넣음)
var side_show: SideShow       ## side_stage 그림을 운전 캔버스에 붙이는 것 (main.gd가 stage에 넣음)
var small_canvas := Vector2(Feel.SIDE_SMALL_CANVAS)   ## v11 U112 옆 화면 작은 창 캔버스 (가로를 늘린 폭. main이 layout 전에)
var truck: Truck              ## 내 트럭 (= trucks[0])
var trucks: Array[Truck] = []   ## 계산 쪽 트럭 번호 순 (1~ = 보조 트럭). 운전 장면에는 view_truck 하나만 보임
var view_truck := 0           ## 운전 장면에 보이는 트럭 (작은 창은 늘 0, 큰 화면은 v11 U63 위쪽 탈것 고르기 main.picker)
var lap_route := ""           ## v11 U65 돈 버는 노선 (Trip.route_id, main이 set_drive 전에). 옆 화면 땅 빠르기는 이 노선 길이로 (보는 동네는 그림만)
var long_map := "long"        ## U26 장거리 바퀴 옆 화면 노선 키 (main.gd: 의뢰 중이면 LongJob.job_id → Feel.SIDE_LONG_JOBS. 끝나도 그 바퀴 끝까지 그대로)
var view := "small"           ## "small" / "drive" / "village" / "shop" (main.gd가 layout으로)
var origin := Vector2.ZERO    ## 캔버스 (0,0)이 화면 어디에 오나
var zoom := 1                 ## 캔버스 정수배
var text_scale := 1.0         ## 글자 배수
var payouts_shown := 0       ## 지금까지 띄운 "+금액" 수 (확인용. 안 보이는 트럭·화면 것도 셈)
var bundles_shown: Array = []   ## v11 U95 묶음 "+$N ×2" [트럭, 이어진 수, 글, 글자 크기] (확인용, 보이는 트럭만)
var bundle_mult := 2.0       ## v11 U95 묶음 배수 (main: Balance.bundle_mult)
var bundle_totals_shown: Array = []   ## v11 U105 "묶음 합계" [트럭, 합, 이어진 수, 글, 글자 아래 y, 바로 앞 "+$" 글 위 y − 틈] (확인용, 보이는 트럭만)
var spares_shown := 0        ## 지금까지 띄운 "스페어 엔진 +1" 수 (확인용)
var boosts_shown := 0        ## 지금까지 띄운 "오버부스트!" 수 (확인용)
var dice_shown: Array = []   ## v11 U93·U101 굴린 터보 게이지 [트럭, 걸림, 구간, 보였나] (확인용. 이름은 U93 주사위 그대로)
var dice_texts := 0          ## U93·U101 결과가 날 때 띄운 "오버부스트!" 수 (확인용)
var _dice: TurboGauge        ## U101 터보 게이지 그림 (작은 창·운전 화면, 보이는 트럭 오른쪽 위. U93 주사위 자리)
var _dice_ms := -1           ## 굴리기 시작한 벽시계 (Time.get_ticks_msec), −1 = 없음
var _dice_which := 0
var _dice_hit := false
var _dice_landed := false
var _dice_text := false      ## 걸린 구간 "오버부스트!" 글을 떨어질 때 띄울 것 (show_boost가 구르는 중에 옴)
var tips_shown: Array[String] = []   ## 지금까지 띄운 "팁! +금액" 글자 (확인용)
var payout_log: Array = []   ## 지금까지 받은 "+금액"마다 [트럭 번호, 금액, 그 안의 기름값] (확인용. v11 C4: 금액 − 기름값 = 예전 식 내 돈)
var fuel_shown: Array[String] = []   ## v11 U11: 지금까지 띄운 주유 글자 ("-N원" / "외상 N원") (확인용)
var point_dot: Panel         ## 레벨 옆 점: 찍을 능력치 포인트가 남음 (set_point_dot)
var rush_button: TownIcon     ## 전화 아이콘: 급송 벨(+ 남은 시간 막대, 누르면 받음) / 주간 예고 전화 (set_call) / 전화번호부 (v10c U2: 큰 화면엔 늘, 새 명함이면 "!" set_book)
var letter_button: TownIcon   ## 편지봉투 + 느낌표 (NPC가 온 날. set_letter)
var box_button: TownIcon      ## v11 U27 택배 보관함 (상자 수 + 황금·파랑 색 점. set_box). 큰 화면은 늘, 작은 창은 상자가 있을 때만. 늘면 커졌다 돌아옴
var box_pops := 0             ## U27 상자가 늘어 아이콘이 커졌다 돌아온 수 (확인용)
var notices_shown: Array[String] = []   ## 지금까지 띄운 알림 글자, 띄운 순서대로 (확인용)
var speed_pops := 0           ## v11 U12: 강화 성공 뒤 운전 화면에서 배수 글자가 튀어 오른 수 (확인용)
var next_line: NextLine       ## v11 U39 큰 운전 화면 "다음 강화" 줄 (배수 글자 아래, 누르면 main이 정비소 [강화]로). set_next_enhance
var _next_on := false         ## U39 줄을 보일 때 (최고 단계면 숨김)
var hooks_shown: Array[String] = []   ## v11 U40 지금까지 띄운 강화 뒤 트럭 위 글자 ("+3 → +4", "그대로 +3") (확인용)
var _hook := {}               ## U40 가게에서 강화한 결과 (운전 화면이 뜰 때 보여 줌) { truck, from, to } (빈 것 = 없음)
var _hook_top: Label          ## U40 트럭 위 "+3 → +4" / "그대로 +3" (U45: 아래 "시간당 +N원" 줄은 ×배 팝업으로 바뀜)
var mult_pop: Label            ## v11 U45·U49 화면 가운데 위 큰 줄 "×7.7배 → ×8.1배" (오르면 뒤 배수가 드르륵, 내려가면 회색)
var hourly_pop: Label          ## U49 그 아래 "시간당 115만원 ▲ +4만원" (내려가면 회색 "▼ −N")
var powers_shown: Array[String] = []   ## U45 띄운 팝업 (다 올라간 뒤 두 줄 "큰 줄\n아래 줄". 확인용)
var helper_tag: Label         ## v11 U104 지나가는 우리 보조 트럭 위 이름표 "2호차 +12" (작은 창은 "2호차"). 라이벌 트럭에는 없음
var _stars: Array = []        ## U104 트럭마다 강화 단계 (set_truck_stars)
var tier_label: Label         ## v11 U46 구간을 처음 넘은 뒤 그 트럭이 보이는 운전 화면에서 "+10 달성" (구간 색)
var tiers_shown: Array[String] = []    ## U46 띄운 "+N 달성" (확인용)
var tier_sub: Label           ## v11 U62 큰 글 아래 줄 (순위 보너스 "보너스 +$…". 다른 큰 글이거나 돈 0이면 빈 글 = 숨김)
var ranks_shown: Array[String] = []    ## U62 띄운 순위 오름 ("N위 달성!" + 있으면 아래 줄 "보너스 +$…", 알림으로 간 것도) (확인용)
var long_done_shown: Array[String] = []   ## v11 U94 장거리 의뢰 성공 (가운데 큰 글 + 아래 줄 "+$…", 알림으로 간 것도) (확인용)
var _rank_pop := {}           ## U62 떠 있는 순위 오름 { rank, money } (떠 있는 동안 또 오르면 합침)
var _long_pop := false        ## v11 U94 가운데 글이 "장거리 의뢰 완료!" (떠 있는 동안 순위 오름·추월 글은 그 뒤에)
var _rank_pend := {}          ## U94 완료 글 뒤에 띄울 순위 오름 { rank, money } (그동안 또 오르면 합침)
var passes_shown: Array[String] = []   ## v11 U48 띄운 "○○ 추월! N위" (같은 글 자리, 확인용)
var _overtake := {}           ## U48 순위를 올린 순간 넘은 회사 (옆 화면이 생기면 넘김)
var _pass_pend := ""          ## v11 U87 덧 2 띄울 "○○ 추월! N위" (운전 화면·작은 창에서, 순위 오름 글이 떠 있으면 그 글 뒤)
var _tier_pend := {}          ## U46 { truck, star } 가게에서 구간을 처음 넘음 (운전 화면이 뜰 때 보여 줌)
var _tier_left := 0.0         ## U46 글 남은 진짜 초
var _tier_at := 0             ## U46 글이 뜬 벽시계 (Time.get_ticks_msec)
var _power := {}              ## U45 지금 팝업 { from (차이 기준), start (드르륵 시작), to, up }
var _power_t := 0.0           ## U45 팝업이 뜬 뒤 진짜 초 (드르륵. 벽시계라 배속·멈춤과 상관없음)
var _power_left := 0.0        ## U45 팝업 남은 진짜 초
var _power_at := 0            ## U45 팝업이 뜬 벽시계 (Time.get_ticks_msec)
var box_unlocked := true      ## v11 U41 큰 화면 보관함 아이콘: 첫 상자 뒤부터 (main.set_unlocks. 작은 창은 상자가 있을 때만 그대로)
var phone_unlocked := true    ## v11 U41 큰 화면 전화 아이콘: 첫 전화·명함 뒤부터 (울리는 중·예고 전화·새 명함이면 늘 보임 그대로)
var hud_plate: Panel          ## v11 U42 왼쪽 위 글 뒤 어두운 반투명 판 (밝은 하늘·구름 위에서도 읽히게. 큰 운전 화면·마을)
var fold_button: Button       ## v11 U53 판 오른쪽 위 [▲]/[▼] (큰 운전 화면만). 누르거나 H 키 → toggle_fold
var folded := false           ## U53 판을 한 줄 알약으로 접어 둠 (설정 파일 ui/hud_folded, 껐다 켜도 그대로. 기본 펼침)
var force_open := false       ## U53 처음 안내가 판의 줄("다음 강화")을 가리키는 동안 펼침 (저장값은 그대로. main._show_guide)
var _fold_k := 0.0            ## U53 0 = 펼침 ~ 1 = 접힘 (HUD_FOLD_SECONDS 동안 움직임)
var _fold_ms := 0             ## U53 지난 프레임 벽시계 (강화 뜸·배속과 상관없이 접힘이 움직이게)
var _fold_mult: Label         ## U53 접힌 알약 첫 줄 돈 뒤 "×N배" (v11 U60 시간당·"· "는 뺌: 알약이 펼친 판보다 길어서. 돈 흰색 ↔ ×배 금색으로 나뉨)
var _hook_left := 0.0         ## U40 트럭 위 글자가 떠 있을 남은 진짜 초
var _speed_pop_truck := -1    ## U12: 가게에서 강화에 성공한 트럭 → 그 트럭이 보이는 운전 화면(작은 창·큰 화면)이 처음 뜰 때 배수 글자 pop 한 번

var _ringing := false         ## 급송 벨이 울리는 중 (전화 아이콘은 급송 먼저)
var _ring_fresh := true       ## v11 U107 ③ 처음 울리는 중 (막대·흔들림). 장거리 의뢰가 다음 전화까지 남아 있는 동안은 false → "!"만
var _calling := false         ## 주간 예고 전화가 와 있음 (요일을 아직 안 고름)
var _book_alert := false      ## 새 명함을 아직 전화번호부에서 안 봄 (전화 아이콘 "!". 작은 창에도 아이콘이 뜸)
var _letter := false          ## 편지봉투 (NPC가 와 있음)
var _dot_on := false
var _rank_on := false
var _rush_left_on := false
var _long_on := false
var _top_px := 0.0            ## 큰 화면 위 버튼 줄 높이 (아이콘을 그 아래에)
var _hud: HBoxContainer
var _star_label: Label
var _money_label: Label
var _level_label: Label
var _mult_label: Label    ## v11 U49 "×7.7배" = 처음보다 몇 배 (큰 운전 화면 왼쪽 위 "+N" 아래, 보는 트럭. 금색 크게)
var _hourly_label: Label  ## U49 그 아래 "시간당 +N원". v11 U83 = 회사 전체 (모든 트럭 Power.of 합, 크게). 오르면 드르륵 + 톡
var _all := -1                 ## U83 지금 회사 전체 시간당 (main, −1 = 아직 모름)
var _all_from := 0             ## U83 드르륵 시작 값
var _all_at := -100000         ## U83 드르륵 시작 벽시계 (Time.get_ticks_msec)
var _all_trucks := 1           ## U83 트럭 수 (2대부터 "전체 시간당")
var _speed_label: Label   ## 속도 배수 "×3.64" / "×24" (보이는 트럭의 Trip.speed_mult. set_drive)
var _mult := 1.0          ## 보이는 트럭의 진짜 배수 (글자용)
var _boosting := false    ## 보이는 트럭이 오버부스트 바퀴 (배수 글자 반짝임)
var _bubble: Label        ## 휴게소 말풍선 "잠깐 쉬어갈게요" (돌발 졸음운전으로 서 있는 동안). v11 U8 옆 화면: 오래 서는 까닭 (짐 싣는 중·펑크·졸음)
var hold_bar: ProgressBar ## v11 U8 옆 화면: 그 말풍선 아래 진행 막대 (짐 싣기 = 지난번 싣기 초, 돌발 = lap_delay. 아직 모르면 흐르는 막대)
var load_secs := 0.0      ## v11 U109 보는 트럭 이번 짐 싣기 초 (main이 싣는 동안 매 프레임, 0 = 모름 → 흐르는 막대). 전엔 지난번 싣기를 재서 켜고 첫 싣기는 늘 흐르는 막대였음
var _hold_from := 0.0     ## U8: 돌발로 서기 시작한 바퀴 시계
var _was := ""            ## U8: 지난 set_drive의 하는 일
var _sign_label: Label    ## v11 U3 사이 구간 초록 표지판 위 다음 마을 이름 (원래 해상도 글자 층, side.sign_board 자리. U4: 큰 운전 화면 2배 이상만)
var _banner: Label        ## v11 U4 표지판이 트럭을 지난 뒤 위쪽 가운데 다음 마을 이름 (글자 층, 작은 창에서도)
var _banner_left := 0.0   ## 그 글자가 떠 있을 남은 진짜 초
var _quest_label: Label   ## "다음 할 일: 배송 20건 3/20" (v11 U88 오른쪽 위 전화 아이콘 아래, 어두운 받침)
var helper_label: Label   ## v11 U102 큰 운전 화면 왼쪽 위 판 맨 아래 "3호차까지 $M 남음 · 약 N시간 뒤" (다음 보조 트럭 값의 절반 이상 모였을 때. set_helper_hint)
var office_dot: Panel     ## v11 U102 순위 "N위" 옆 점: 보조 트럭을 살 수 있음·보조 기사 포인트가 남음 (사무실에 가 보라는 표시. 작은 창에서도 점만)
var _helper_on := false
var _office_dot_on := false
var _long_label: Label    ## U25 "해안도로 의뢰 1:02:05 남음 · 보너스 +N원" (의뢰 중일 때. set_long_job. 왼쪽 위 보너스 줄 아래. U26 지역 이름). U94 "해안도로 의뢰 · 쌓인 돈 $N · 1:02:05 남음"
var give_up_button: Button   ## v11 U94 그 줄 오른쪽 [포기] (판 위 작은 버튼, 판이 접히면 숨김) → give_up_pressed
var _rush_left: Label     ## "급송 N건 남음" (받은 급송이 남아 있을 때)
var _rank_label: Label    ## "N위" (창업 뒤)
var _notice: Label        ## 지금 떠 있는 알림 (하나만)
var _notice_queue: Array[String] = []   ## 차례를 기다리는 알림
var _notice_make: Array = []   ## U11 [QA]: 줄 선 알림마다 글자를 다시 만드는 Callable (글자로 받았으면 null) → 언어를 바꾸면 새 언어로
var _notice_now = null         ## U11: 지금 떠 있는 알림의 Callable (없으면 null)
var _fuel_label: Label         ## v11 U11 큰 운전 화면 "기름값 N원 쌓임" (state.fuel_due > 0일 때)
var _fuel_on := false
var _buff_label: Label         ## v11 U17 큰 운전 화면 "적재량 +20% · 3바퀴 남음" (짐 싣기 보너스가 남았을 때, 기름값 줄 아래)
var _buff_on := false
var _fuel_lap := false         ## U11: 이번 짐 싣기는 주유로 시작 (내 트럭 주유 이벤트, 짐 싣기가 끝나면 끔)
var _fuel_text := ""           ## v11 U84 덧 2 주유기 앞에 선 뒤 띄울 "-N원" 글 (옆 화면, show_fuel → _show_hold)
var _payouts: Array[Label] = []   ## 떠오르는 중인 "+금액"·"스페어 엔진 +1"들
var _last_payout: Label   ## 마지막 "+금액" (팁이 오면 그 옆에 "팁!"을 붙임)
var _dot_style: StyleBoxFlat


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # 빈 곳은 main.gd가 (작은 창 끌기·누르기)
	truck = Truck.new()
	picture.add_child(truck)
	trucks.append(truck)


func _ready() -> void:
	hud_plate = Panel.new()   # U42 글보다 먼저 (= 뒤에) 그림
	hud_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_plate.visible = false
	add_child(hud_plate)
	_hud = HBoxContainer.new()
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)
	_star_label = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_STAR)
	_money_label = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_TEXT)
	_level_label = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_LEVEL)
	_fold_mult = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_STAR)   # U53 접힌 알약 (돈은 지금 자리 그대로, 그 뒤에)
	_hud.add_child(_star_label)
	_hud.add_child(_money_label)
	_hud.add_child(_fold_mult)
	_hud.add_child(_level_label)
	for l in [_money_label, _level_label, _fold_mult]:   # U42 큰 "+N" 옆 작은 글은 아랫줄에 맞춤
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	point_dot = Panel.new()   # 둥근 바탕 = 점 (글꼴에 ● 가 없어도 보이게)
	point_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	point_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dot_style = StyleBoxFlat.new()
	_dot_style.bg_color = Feel.COLOR_POINT_DOT
	point_dot.add_theme_stylebox_override("panel", _dot_style)
	_hud.add_child(point_dot)
	_rank_label = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_RANK)
	_rank_label.mouse_filter = Control.MOUSE_FILTER_STOP   # v11 U104 누르면 순위 팝업
	_rank_label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_rank_label.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			rank_pressed.emit())
	_hud.add_child(_rank_label)
	office_dot = Panel.new()   # v11 U102 레벨 옆 점과 같은 점
	office_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	office_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	office_dot.add_theme_stylebox_override("panel", _dot_style)
	_hud.add_child(office_dot)
	gear_dot = PartIcon.new()   # v11 U114 합성할 수 있음: 그 부품 아이콘 (점 자리. 작은 창에서도)
	gear_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gear_dot.visible = false
	_hud.add_child(gear_dot)
	_rush_left = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_RUSH_LEFT)
	_hud.add_child(_rush_left)
	_mult_label = make_label(Feel.HUD_MULT_FONT_SIZE, Feel.COLOR_STAR)
	add_child(_mult_label)
	_hourly_label = make_label(Feel.QUEST_FONT_SIZE, Feel.COLOR_PAYOUT)
	add_child(_hourly_label)
	_speed_label = make_label(Feel.HUD_FONT_SIZE, Feel.COLOR_TEXT)
	add_child(_speed_label)
	fold_button = Button.new()   # U53
	fold_button.focus_mode = Control.FOCUS_NONE
	fold_button.visible = false
	fold_button.pressed.connect(toggle_fold)
	add_child(fold_button)
	folded = Prefs.get_value("ui/hud_folded")
	_fold_k = 1.0 if folded else 0.0
	_fold_ms = Time.get_ticks_msec()
	_fold_text()
	next_line = NextLine.new()
	next_line.visible = false
	add_child(next_line)
	_fuel_label = make_label(Feel.QUEST_FONT_SIZE, Feel.COLOR_FUEL_DUE)
	add_child(_fuel_label)
	_buff_label = make_label(Feel.QUEST_FONT_SIZE, Feel.COLOR_STAR)
	add_child(_buff_label)
	_quest_label = make_label(Feel.QUEST_FONT_SIZE, Feel.COLOR_QUEST)
	add_child(_quest_label)
	_long_label = make_label(Feel.QUEST_FONT_SIZE, Feel.COLOR_LONG)
	add_child(_long_label)
	helper_label = make_label(Feel.QUEST_FONT_SIZE, Feel.COLOR_STAR)   # v11 U102 의뢰 줄 아래
	add_child(helper_label)
	_dice = TurboGauge.new()   # U101 (U93 주사위 자리)
	_dice.visible = false
	_dice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dice)
	give_up_button = Button.new()   # U94
	give_up_button.focus_mode = Control.FOCUS_NONE
	give_up_button.visible = false
	give_up_button.pressed.connect(give_up_pressed.emit)
	add_child(give_up_button)
	_notice = make_label(Feel.NOTICE_FONT_SIZE, Feel.COLOR_NOTICE)
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_notice.visible = false
	add_child(_notice)
	_hook_top = make_label(Feel.HOOK_FONT_SIZE, Feel.COLOR_STAR)
	_hook_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hook_top.visible = false
	add_child(_hook_top)
	mult_pop = make_label(Feel.MULT_POP_FONT_SIZE, Feel.COLOR_STAR)
	hourly_pop = make_label(Feel.HOURLY_POP_FONT_SIZE, Feel.COLOR_TEXT)
	tier_label = make_label(Feel.TIER_FONT_SIZE, Feel.COLOR_STAR)
	tier_sub = make_label(Feel.RANK_SUB_FONT_SIZE, Feel.COLOR_TEXT)   # U62
	helper_tag = make_label(Feel.HELPER_TAG_FONT_SIZE, Color.WHITE)   # v11 U104 (어두운 외곽선)
	helper_tag.add_theme_color_override("font_outline_color", Feel.COLOR_SMALL_STAR_OUTLINE)
	helper_tag.visible = false
	add_child(helper_tag)
	for l: Label in [mult_pop, hourly_pop, tier_label, tier_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.visible = false
		add_child(l)
	_bubble = Label.new()
	_bubble.add_theme_color_override("font_color", Feel.COLOR_BUBBLE_TEXT)
	var bubble_bg := StyleBoxFlat.new()
	bubble_bg.bg_color = Feel.COLOR_BUBBLE_BG
	bubble_bg.set_corner_radius_all(Feel.BUBBLE_PAD)
	bubble_bg.set_content_margin_all(Feel.BUBBLE_PAD)
	_bubble.add_theme_stylebox_override("normal", bubble_bg)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.visible = false
	add_child(_bubble)
	hold_bar = ProgressBar.new()
	hold_bar.show_percentage = false
	hold_bar.max_value = 1.0
	hold_bar.step = 0.0
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Feel.COLOR_HOLD_BAR_BG   # v11 U109 빈 칸이 보이게 (어두운 칸 + 초록 채움)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Feel.COLOR_HOLD_BAR
	hold_bar.add_theme_stylebox_override("background", bar_bg)
	hold_bar.add_theme_stylebox_override("fill", bar_fill)
	hold_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_bar.visible = false
	add_child(hold_bar)
	_sign_label = make_label(Feel.SIDE_SIGN_FONT_MAX, Color.WHITE)
	_sign_label.visible = false
	add_child(_sign_label)
	_banner = make_label(Feel.SIDE_BANNER_FONT, Color.WHITE)
	_banner.visible = false
	add_child(_banner)
	rush_button = TownIcon.new("phone")
	rush_button.pressed.connect(func(): (rush_accept_pressed if _ringing else call_pressed).emit())
	add_child(rush_button)
	letter_button = TownIcon.new("letter")
	letter_button.pressed.connect(func(): letter_pressed.emit())
	add_child(letter_button)
	box_button = TownIcon.new("box")
	box_button.pressed.connect(func(): box_pressed.emit())
	add_child(box_button)
	retranslate()
	layout(Vector2.ZERO, 1, 1.0, "small", 0.0)


## v11 옆 화면으로 (main.gd가 add_child 전에. seed = 조각 섞기 씨앗, 연출용 난수). 옛 뒤 화면 picture는 숨긴 채 상태만 받음
func make_side(seed: int) -> void:
	side = SideView.new()
	side.shuffle_seed = seed
	side_stage = SubViewport.new()
	side_stage.size = Feel.BIG_CANVAS
	side_stage.disable_3d = true
	side_stage.gui_disable_input = true
	side_stage.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	side_stage.snap_2d_transforms_to_pixel = true
	side_stage.snap_2d_vertices_to_pixel = true
	side_stage.add_child(side)
	side.sign_passed.connect(show_village_banner)
	side_show = SideShow.new()
	side_show.stage = side_stage


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름)
func retranslate() -> void:
	_speed_label.text = tr("DRIVE_SPEED_HUD") % Road.mult_text(_mult)
	_bubble.text = tr("DRIVE_REST_BUBBLE")
	for i in mini(_notice_queue.size(), _notice_make.size()):   # U11 [QA]: 줄 선·떠 있는 알림도 새 언어로
		if _notice_make[i] is Callable:
			_notice_queue[i] = _notice_make[i].call()
	if _notice_now is Callable and _busy():
		_notice.text = _notice_now.call()
		_place_notice()


## 어디에 얼마나 크게: top_left = 캔버스 왼쪽 위 (이 노드 좌표 = 창 좌표), k = 캔버스 정수배, text_k = 글자 배수,
## kind = "small" / "drive" / "village" / "shop", top_px = 큰 화면 위 버튼 줄 높이 (아이콘을 그 아래에)
func layout(top_left: Vector2, k: int, text_k: float, kind: String, top_px: float) -> void:
	origin = top_left
	zoom = k
	text_scale = text_k
	view = kind
	_top_px = top_px
	# 지금 캔버스 (아이콘·글자 자리도 이것 기준). 작은 창 = 옆 화면이면 가로 480x270, 옛 뒤 화면이면 세로 180x270 (옆 화면일 때 옛 그림은 숨김)
	picture.canvas = (small_canvas if side else Vector2(Feel.BACK_SMALL_CANVAS)) if kind == "small" else Vector2(Feel.BIG_CANVAS)
	if side:   # v11 U112 옆 화면 폭 = 캔버스 폭 (큰 화면 480, 늘린 작은 창은 그 폭)
		side.view_w = picture.canvas.x
		side_stage.size = Vector2i(picture.canvas)
		side_show.queue_redraw()
	if kind == "small":
		view_truck = 0
	_place_trucks()
	if side:   # v11: 운전 화면이 안 보이면 옆 화면 캔버스는 안 그림
		side_stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS if kind == "small" or kind == "drive" else SubViewport.UPDATE_DISABLED

	for l in [_star_label, _money_label, _level_label, _rush_left, _rank_label, _speed_label]:
		_set_font(l, Feel.HUD_FONT_SIZE)
	if kind != "small":   # U42 강화 단계 "+N"이 가장 크게 (주인공 숫자), 돈이 그다음. 작은 창은 돈·배수만 지금 크기
		_set_font(_star_label, Feel.HUD_STAR_FONT_SIZE)
		_set_font(_money_label, Feel.HUD_MONEY_FONT_SIZE)
		_set_font(_speed_label, Feel.HUD_SPEED_FONT_SIZE)   # U53 덜 중요한 줄 한 단계 작게
	_set_font(_fold_mult, Feel.HUD_FONT_SIZE)
	fold_button.add_theme_font_size_override("font_size", maxi(1, roundi(Feel.HUD_FOLD_FONT_SIZE * text_scale)))
	give_up_button.add_theme_font_size_override("font_size", maxi(1, roundi(Feel.HUD_FOLD_FONT_SIZE * text_scale)))   # U94 같은 작은 버튼
	give_up_button.add_theme_color_override("font_color", Feel.COLOR_LONG)
	for st in ["normal", "hover", "pressed", "hover_pressed"]:   # U53 판 위 작은 버튼
		var fb := StyleBoxFlat.new()
		fb.bg_color = Feel.COLOR_HUD_FOLD if st == "normal" else Feel.COLOR_HUD_FOLD_HOVER
		fb.set_corner_radius_all(maxi(1, roundi(Feel.HUD_PLATE_PAD * text_scale)))
		fb.content_margin_left = roundf(Feel.HUD_FOLD_PAD.x * text_scale)
		fb.content_margin_right = fb.content_margin_left
		fb.content_margin_top = roundf(Feel.HUD_FOLD_PAD.y * text_scale)
		fb.content_margin_bottom = fb.content_margin_top
		fold_button.add_theme_stylebox_override(st, fb)
		give_up_button.add_theme_stylebox_override(st, fb)
	fold_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	give_up_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for l in [_level_label, _rush_left, _rank_label]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	var plate := StyleBoxFlat.new()
	plate.bg_color = Feel.COLOR_HUD_PLATE
	plate.set_corner_radius_all(int(roundf(Feel.HUD_PLATE_PAD * text_scale)))
	hud_plate.add_theme_stylebox_override("panel", plate)
	for l in [_quest_label, _long_label, _fuel_label, _buff_label, helper_label]:
		_set_font(l, Feel.QUEST_FONT_SIZE)
	_set_font(_hourly_label, Feel.HUD_HOURLY_FONT_SIZE)   # v11 U83
	_set_font(_mult_label, Feel.HUD_MULT_FONT_SIZE)
	_set_font(_notice, Feel.NOTICE_FONT_SIZE)
	_set_font(_banner, Feel.SIDE_BANNER_FONT)
	_set_font(_hook_top, Feel.HOOK_FONT_SIZE)
	_set_font(mult_pop, Feel.MULT_POP_FONT_SIZE)
	_set_font(hourly_pop, Feel.HOURLY_POP_FONT_SIZE)
	_set_font(helper_tag, Feel.HELPER_TAG_SMALL_FONT_SIZE if kind == "small" else Feel.HELPER_TAG_FONT_SIZE)   # U104
	helper_tag.add_theme_constant_override("outline_size", maxi(1, roundi(Feel.HELPER_TAG_OUTLINE * text_scale)))
	helper_tag.add_theme_stylebox_override("normal", _dark_plate())   # rec104: 파란 구간 색 글이 하늘·건물 위에서 안 읽혀 "+$" 묶음 글과 같은 어두운 판
	_set_font(tier_label, Feel.TIER_FONT_SIZE)
	_set_font(tier_sub, Feel.RANK_SUB_FONT_SIZE)
	for l in [_hook_top, mult_pop, hourly_pop, tier_label, tier_sub]:   # U40·U45·U46·U62 그림 위에서 읽히게 어두운 바탕
		var bg := StyleBoxFlat.new()
		bg.bg_color = Feel.COLOR_HOOK_BG
		bg.set_corner_radius_all(int(roundf(Feel.NEXT_PAD * text_scale)))
		bg.content_margin_left = roundf(Feel.HOOK_PAD.x * text_scale)
		bg.content_margin_right = bg.content_margin_left
		bg.content_margin_top = roundf(Feel.HOOK_PAD.y * text_scale)
		bg.content_margin_bottom = bg.content_margin_top
		l.add_theme_stylebox_override("normal", bg)
	next_line.set_scale_k(text_scale)
	# U7: 알림 줄은 반투명 어두운 바탕 (가게 그림 위). v11 U44: 운전·마을도 (하늘 위에서 노란 글이 안 읽힘)
	var dark := _dark_plate()
	_notice.add_theme_stylebox_override("normal", dark)
	_quest_label.add_theme_stylebox_override("normal", dark)   # v11 U88 풀밭·하늘 위에서도 읽히게 알림 줄과 같은 받침
	_bubble.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.BUBBLE_FONT_SIZE * text_scale))))
	hold_bar.custom_minimum_size.y = maxf(1.0, roundf(Feel.HOLD_BAR_HEIGHT * text_scale))
	var d := Feel.POINT_DOT_SIZE * text_scale
	point_dot.custom_minimum_size = Vector2(d, d)
	office_dot.custom_minimum_size = Vector2(d, d)
	gear_dot.custom_minimum_size = Vector2.ONE * roundf(Feel.GEAR_ICON_SIZE * text_scale)   # U114
	_dot_style.set_corner_radius_all(int(ceilf(d / 2.0)))
	_apply_visibility()

	# 왼쪽 위 줄 (마을·가게는 [뒤로] 버튼 줄 아래), 큰 운전 화면은 그 아래 시간당 수입·배수
	var y := to_view(Feel.DRIVE_HUD_POS).y + (top_px if kind == "village" or kind == "shop" else 0.0)
	_hud.reset_size()
	_hud.position = Vector2(to_view(Feel.DRIVE_HUD_POS).x, y)
	if kind == "small":
		# 작은 창: 돈만 (나머지 _hud 글자는 숨김) 그 아래 배수 (v11 옆 화면도 그림 위 왼쪽 위에 같은 자리)
		_speed_label.reset_size()
		_speed_label.position = _hud.position + Vector2(0, _hud.get_combined_minimum_size().y)
	else:
		_mult_label.reset_size()   # U49 "×N배" → 그 아래 "시간당 +N원" (U53 그 오른쪽 "속도 ×N")
		var pull := roundf(Feel.HUD_LINE_PULL * text_scale)   # U53 글꼴 위아래 빈 여백만큼 겹쳐 판 높이를 줄임
		_mult_label.position = _hud.position + Vector2(0, _hud.get_combined_minimum_size().y - pull)
		_hourly_label.reset_size()
		_hourly_label.position = _mult_label.position + Vector2(0, _mult_label.get_combined_minimum_size().y - pull)
		_speed_label.reset_size()
		_place_speed()
		_fuel_label.reset_size()
		_place_left()
	_place_icons()
	_place_quest()
	if _speed_pop_truck >= 0 and (kind == "small" or kind == "drive") and view_truck == _speed_pop_truck:   # U12
		_speed_pop_truck = -1
		speed_pops += 1
		pop(_speed_label, Feel.POP_PIVOT_LEFT)
	if not _hook.is_empty() and (kind == "small" or kind == "drive") and view_truck == _hook["truck"]:   # U40
		_show_hook()
	_place_hook()
	if not _tier_pend.is_empty() and (kind == "small" or kind == "drive") and view_truck == _tier_pend["truck"]:   # U46
		_show_tier()
	_place_tier()

	# 떠오르던 "+금액"은 자리가 안 맞게 되니 지운다
	for p in _payouts:
		if is_instance_valid(p):
			p.queue_free()
	_payouts.clear()


## 운전 장면 트럭: 바닥 가운데 (보이는 트럭 하나만)
func _place_trucks() -> void:
	for i in trucks.size():
		trucks[i].position = Vector2(picture.canvas.x / 2.0, Feel.TRUCK_REAR_BOTTOM)
		trucks[i].visible = i == view_truck


## 무엇을 보일지 (모양·켜고 끈 값에 따라)
func _apply_visibility() -> void:
	var small := view == "small"
	var drive := view == "drive"
	_hud.visible = view != "shop"   # U7: 가게는 왼쪽 위 줄을 숨김 (가게 그림 위라 안 읽힘. 돈은 메뉴 판 오른쪽 위)
	var lines := drive and _fold_k < 1.0   # U53 판 둘째 줄부터 (다 접히면 숨김)
	var pill := drive and _fold_k > 0.0    # U53 접힌 알약 "×N배" (첫 줄 돈 뒤. 레벨·순위는 빠짐, 점·급송 남음은 그대로. U60 시간당 뺌)
	_star_label.visible = not small
	_level_label.visible = not small and not pill
	point_dot.visible = _dot_on and not small
	office_dot.visible = _office_dot_on and view != "shop"   # U102 작은 창에서도 (점만)
	gear_dot.visible = not gear_dot.part.is_empty() and view != "shop"   # U114
	_rank_label.visible = _rank_on and not small and not pill
	_rush_left.visible = _rush_left_on and not small
	_fold_mult.visible = pill
	_hud.add_theme_constant_override("separation", int(roundf((Feel.HUD_PILL_SEP if pill else Feel.HUD_SEP) * text_scale)))
	_hud.reset_size()   # 숨긴 글만큼 첫 줄 상자도 줄임 (판·다른 글이 그 크기를 씀)
	fold_button.visible = drive
	_mult_label.visible = lines
	_hourly_label.visible = lines
	_speed_label.visible = small or lines
	_fuel_label.visible = _fuel_on and lines
	_buff_label.visible = _buff_on and lines
	_quest_label.visible = drive
	_long_label.visible = _long_on and lines
	helper_label.visible = _helper_on and lines   # U102 큰 운전 화면 펼친 판에만
	give_up_button.visible = _long_label.visible and not is_folded()   # U94 접힌 판 (흐려지는 중 포함)에서는 못 누름
	next_line.visible = false   # v11 U83 판에서 뺌 (사용자: "다음 강화 빼고 시간당 수익"). 줄 값(kind)은 안내가 "강화 가능"을 알려고 씀
	_hook_top.visible = _hook_left > 0.0 and (small or drive)   # U40
	mult_pop.visible = _power_left > 0.0 and not small   # U45 큰 화면 (운전·마을·가게)
	hourly_pop.visible = mult_pop.visible and hourly_pop.text != ""
	tier_label.visible = _tier_left > 0.0 and (small or drive)   # U46
	tier_sub.visible = tier_label.visible and tier_sub.text != ""   # U62
	var icons := small or drive or view == "village"
	letter_button.visible = _letter and icons
	rush_button.visible = (_ringing or _calling or _book_alert or (not small and phone_unlocked)) and icons   # 큰 화면은 늘 (전화번호부), U41 첫 전화·명함 뒤부터
	box_button.visible = (box_button.count > 0 or (not small and box_unlocked)) and icons   # U27 큰 화면은 늘 (보관함 창), U41 첫 상자 뒤부터
	hud_plate.visible = _hud.visible and (drive or view == "village")   # U42
	_notice.visible = _busy() and not small   # 작은 창은 글자를 줄임 (알림은 차례대로 지나감)


## 캔버스 좌표 → 이 노드 좌표 (창 좌표)
func to_view(p: Vector2) -> Vector2:
	return origin + p * zoom


## 캔버스 전체가 차지하는 사각형 (창 좌표)
func area() -> Rect2:
	return Rect2(origin, picture.canvas * zoom)


## 트럭 수를 계산 쪽에 맞춤 (보조 트럭을 사면 늘고, F3 처음부터면 줄어듦)
func set_truck_count(n: int) -> void:
	if side:   # v11 U3: 보조 트럭을 샀으면 옆 화면 반대 차선으로 가끔
		side.helpers = n - 1
	if n == trucks.size():
		return
	while trucks.size() < n:
		var t := Truck.new()
		t.box_color = Truck.base_color(trucks.size())
		picture.add_child(t)
		trucks.append(t)
	while trucks.size() > maxi(n, 1):
		trucks.pop_back().queue_free()
	view_truck = mini(view_truck, trucks.size() - 1)
	_place_trucks()


## 운전 장면 (main.gd가 매 프레임, 보이는 트럭 하나): 노선(Trip.route_id)·진짜 배수(Trip.speed_mult)·하는 일(Trip.phase)·
## 남는 정차 몫(Trip.unload_left → 배달 모습)·오버부스트 바퀴·돌발 종류("flat"/"drowsy", 이번 바퀴 incident 이벤트. 없으면 "")
## U6: 다음에 설 곳이 다가오게 progress = Trip.lap_stop_progress, places = Trip.stops
func set_drive(route: String, mult: float, phase: String, unload_left: float, boost: bool, incident: String,
		progress := 0.0, places := 0, clock := 0.0, delay := 0.0, fuel := false) -> void:
	var t := trucks[view_truck]
	t.position.x = picture.canvas.x / 2.0 + (Feel.INCIDENT_TRUCK_SHIFT if phase == "incident" else 0.0)   # 갓길·휴게소로 비킴
	picture.truck_box = t.body_rect()
	picture.truck_ground = t.ground_rect()   # U14: set_state가 서는 곳을 이 바퀴 바닥 깊이에 놓아서 먼저
	picture.set_state(route, mult, phase, Road.delivery_stage(unload_left), incident, progress, places)
	if side:   # v11 옆 화면도 같은 진행도·하는 일로 (U2 배달 문·배달 모습·돌발·연속 배송. 트럭 도형이면 보이는 트럭의 짐칸 색·랩핑)
		side.lap_route = lap_route
		side.zero_unload = unload_left <= 0.0   # v11 U107 ①
		side.set_state(long_map if route == "long" else route, mult, progress, places, phase, picture.delivery, incident, clock, fuel)   # U26 지역 맵
		side.box_color = t.box_color
		side.wrap = t.wrap
	for i in trucks.size():
		trucks[i].turbo = i == view_truck and picture.acts.has("turbo")
	_mult = mult
	_boosting = boost
	var text := tr("DRIVE_SPEED_HUD") % Road.mult_text(mult)   # U49 "속도 ×1.05" (위 "×N배"와 헷갈리지 않게)
	if _speed_label.text != text:
		_speed_label.text = text
		_speed_label.reset_size()
	_show_hold(phase, incident, clock, delay)


## 트럭 위 말풍선 + 진행 막대 (v11 U8: 옆 화면에서 오래 서는 까닭. 뒤 화면은 예전처럼 졸음 말풍선만).
## 짐 싣기 = "짐 싣는 중", 막대 = 바퀴 시계 ÷ 지난번 싣기 초. 돌발 = 펑크·졸음 말풍선, 막대 = 선 뒤 바퀴 시계 ÷ lap_delay
func _show_hold(phase: String, incident: String, clock: float, delay: float) -> void:
	if phase == "incident" and _was != "incident":
		_hold_from = clock
	if phase != "load":
		_fuel_lap = false
		_fuel_text = ""
	_was = phase
	var key := ""
	var fill := -1.0   # 막대 0~1 (−1 = 막대 없음, 2 = 아직 모름 → 흐르는 막대)
	if not _shows(view_truck):
		pass
	elif side and phase == "load":   # U11 주유로 시작한 짐 싣기: "주유 중" → (물류센터로 가는 동안 없음) → 남은 동안 "짐 싣는 중"
		var gas := _fuel_lap and view_truck == 0
		var from: float = side.gas_done_at() if gas else 0.0   # v11 U81 옮겨 대는 초는 거리마다 (흐름 상한)
		var at: float = side.gas_arrive_at() if gas else 0.0   # v11 U84 덧 2 주유기 앞에 선 뒤부터 (주유기로 옮겨 가는 동안은 말풍선·글 없음)
		if gas and clock >= at and clock < at + Feel.SIDE_GAS_SECONDS:
			key = "DRIVE_FUEL_BUBBLE"
			fill = (clock - at) / Feel.SIDE_GAS_SECONDS
			if _fuel_text != "":
				_float_fuel(_fuel_text)
				_fuel_text = ""
		elif clock >= from:
			key = "DRIVE_LOAD_BUBBLE"
			fill = (clock - from) / (load_secs - from) if load_secs > from else 2.0
	elif side and phase == "incident":
		key = "DRIVE_REST_BUBBLE" if incident == "drowsy" else "DRIVE_FLAT_BUBBLE"
		fill = (clock - _hold_from) / delay if delay > 0.0 else 2.0
	elif picture.acts.has("rest"):
		key = "DRIVE_REST_BUBBLE"
	_bubble.visible = key != ""
	hold_bar.visible = _bubble.visible and fill >= 0.0
	if not _bubble.visible:
		return
	if _bubble.text != tr(key):
		_bubble.text = tr(key)
	_bubble.reset_size()
	_bubble.position = _bubble_pos(hold_bar.visible)
	if hold_bar.visible:   # 트럭 위 가운데, 캔버스 밖으로는 안 나감
		hold_bar.indeterminate = fill > 1.5
		hold_bar.value = clampf(fill, 0.0, 1.0)
		hold_bar.size = Vector2(_bubble.size.x, hold_bar.custom_minimum_size.y)
		hold_bar.position = _bubble.position + Vector2(0.0, _bubble.size.y + 1.0)


## 말풍선 왼쪽 위 (지금 _bubble 크기로): 트럭 위 가운데, 막대(bar)가 있으면 그만큼 더 위, 캔버스 밖으로는 안 나감
func _bubble_pos(bar: bool) -> Vector2:
	var under := hold_bar.custom_minimum_size.y + 1.0 if bar else 0.0   # 막대는 말풍선과 트럭 사이
	var body := _truck_rect()
	var top := to_view(Vector2(body.get_center().x, body.position.y - Feel.BUBBLE_ABOVE_TRUCK))
	var box := area()
	return Vector2(clampf(top.x - _bubble.size.x / 2.0, box.position.x, maxf(box.position.x, box.end.x - _bubble.size.x)),
			maxf(box.position.y, top.y - _bubble.size.y - under))


## 보이는 트럭 그림 사각형 (운전 캔버스 좌표. "+돈"·말풍선을 이 위에). v11 옆 화면이면 옆 트럭 (작은 창은 줄인 자리)
func _truck_rect() -> Rect2:
	if side == null:
		return trucks[view_truck].body_rect()
	return side.truck_rect()




## v11 U3 사이 구간 표지판 위에 다음 마을 이름 (글자 층): 판 높이에 맞춘 크기에서 판 폭에 들어갈 때까지 줄임 (가장 작게 SIDE_SIGN_FONT_MIN).
## 판이 화면 안에 다 들어올 때만, 큰 운전 화면 SIDE_SIGN_TEXT_ZOOM배 이상에서만 (U4 사용자 답: 작은 창·1배는 판이 작아 안 읽힘 → 위쪽 가운데 글자로)
func _place_sign() -> void:
	var on := side != null and side.sign_board.has_area() and side_show.visible and view == "drive" and zoom >= Feel.SIDE_SIGN_TEXT_ZOOM
	_sign_label.visible = on
	if not on:
		return
	var text := tr(Feel.SIDE_VILLAGES[side.sign_village][0])
	var box := Rect2(to_view(side.sign_board.position), side.sign_board.size * zoom)
	var font := _sign_label.get_theme_font("font")
	var size := mini(Feel.SIDE_SIGN_FONT_MAX * zoom, int(box.size.y * 0.8))
	while size > Feel.SIDE_SIGN_FONT_MIN and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > box.size.x:
		size -= 1
	size = maxi(size, Feel.SIDE_SIGN_FONT_MIN)
	if _sign_label.text != text or _sign_label.get_theme_font_size("font_size") != size:
		_sign_label.text = text
		_sign_label.add_theme_font_size_override("font_size", size)
		_sign_label.reset_size()
	_sign_label.position = (box.get_center() - _sign_label.size / 2.0).round()


## v11 U4 표지판이 트럭을 지나면 (side.sign_passed): 다음 마을 이름을 위쪽 가운데에 SIDE_BANNER_SECONDS 동안
func show_village_banner(village: int) -> void:
	_banner.text = tr(Feel.SIDE_VILLAGES[village][0])
	_banner_left = Feel.SIDE_BANNER_SECONDS


## 마을 이름 글자: real 진짜 초만큼 줄이고, 운전 화면·작은 창이면 캔버스 위쪽 가운데에. 처음·끝 SIDE_BANNER_FADE초 페이드 (움직임 줄이기면 페이드 없이)
func banner_step(real: float) -> void:
	_banner_left = maxf(0.0, _banner_left - real)
	_banner.visible = _banner_left > 0.0 and side != null and side_show.visible and (view == "drive" or view == "small")
	if not _banner.visible:
		return
	_banner.reset_size()
	_banner.position = (to_view(Vector2(picture.canvas.x / 2.0, Feel.SIDE_BANNER_Y)) - _banner.size / 2.0).round()

	var edge := minf(_banner_left, Feel.SIDE_BANNER_SECONDS - _banner_left)
	_banner.modulate.a = 1.0 if Prefs.get_value("ui/reduce_motion") else clampf(edge / Feel.SIDE_BANNER_FADE, 0.0, 1.0)


## 오버부스트 바퀴: 배수 글자 반짝임 (진짜 시간)
func _process(delta: float) -> void:
	_place_sign()
	_place_plate()
	if _hook_left > 0.0:   # U40 트럭 위 글자 (진짜 초)
		_hook_left -= delta / Engine.time_scale if Engine.time_scale > 0.0 else delta
		if _hook_left <= 0.0:
			_apply_visibility()
	if _quest_label.visible:
		_place_quest()
	if _tier_left > 0.0:   # U46 "+N 달성" (벽시계 초)
		_tier_left = Feel.TIER_SECONDS - (Time.get_ticks_msec() - _tier_at) / 1000.0
		if _tier_left <= 0.0:
			_apply_visibility()
	_show_pass()
	if _power_left > 0.0:   # U45 ×배 팝업 (벽시계 초: 강화 뜸 동안 진행을 멈춰도 드르륵·사라짐은 그대로)
		var gone := (Time.get_ticks_msec() - _power_at) / 1000.0
		_power_t = maxf(_power_t, gone)
		_power_left = Feel.POWER_SECONDS - gone
		_power_text()
		if _power_left <= 0.0:
			_apply_visibility()
	banner_step(delta / Engine.time_scale if Engine.time_scale > 0.0 else 0.0)
	_fold_step()
	_dice_step()
	_place_helper_tag()
	var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * TAU * Feel.MULT_SPARKLE_HZ) if _boosting and not Prefs.get_value("ui/reduce_motion") else 0.0
	_speed_label.modulate = Color(Color.WHITE.lerp(Feel.COLOR_FLAME, k), _lines_alpha())


## v11 U53 판 접기·펼치기 (판 [▲]/[▼]·main H 키). 설정 파일에 저장
func toggle_fold() -> void:
	set_folded(not folded)


func set_folded(on: bool) -> void:
	folded = on
	Prefs.set_value("ui/hud_folded", on)
	_fold_text()


## U53 처음 안내가 판의 줄을 가리키는 동안 펼침 (main이 매 프레임. 저장값은 그대로 → 안내가 끝나면 다시 접힘)
func set_force_open(on: bool) -> void:
	if on != force_open:
		force_open = on
		_fold_text()


## U53 지금 보이는 모양이 접힘인가 (안내 때는 펼침)
func is_folded() -> bool:
	return folded and not force_open


func _fold_text() -> void:
	fold_button.text = "▼" if is_folded() else "▲"   # 펼침 = 위로 접기, 접힘 = 아래로 펼치기


## U53 매 프레임: 접힘 값을 벽시계로 HUD_FOLD_SECONDS 동안 옮김 (운전 화면이 아니거나 움직임 줄이기면 바로). 바뀌면 보임·투명도
func _fold_step() -> void:
	if Prefs.get_value("ui/hud_folded") != folded:   # [설정] [기본값으로]도 바로 따라감
		folded = Prefs.get_value("ui/hud_folded")
		_fold_text()
	var now := Time.get_ticks_msec()
	var dt := (now - _fold_ms) / 1000.0
	_fold_ms = now
	var want := 1.0 if is_folded() else 0.0
	if _fold_k == want:
		return
	var snap: bool = view != "drive" or Prefs.get_value("ui/reduce_motion")
	_fold_k = want if snap else move_toward(_fold_k, want, dt / Feel.HUD_FOLD_SECONDS)
	_apply_visibility()
	for c: CanvasItem in [_mult_label, _hourly_label, next_line, _fuel_label, _buff_label, _long_label, give_up_button, helper_label]:
		c.modulate.a = _lines_alpha()
	_fold_mult.modulate.a = _fold_k


## U53 판 둘째 줄부터의 투명도 (접히는 동안 흐려짐. 작은 창 "속도 ×N"은 늘 1)
func _lines_alpha() -> float:
	return 1.0 - _fold_k if view == "drive" else 1.0


## v11 U55 우리 회사 로고 번호 (GameState.logo, main이 매 프레임) → 옆 화면 트럭·보조 트럭·게시판
func set_logo(n: int) -> void:
	if side:
		side.my_logo = n


## U36 트럭마다 강화 단계 (main.gd가 매 프레임): 구간 겹·작은 창 "+N" (v11 U63 위쪽 탈것 고르기 글·색은 main.picker)
func set_truck_stars(stars: Array) -> void:
	var fx: bool = Prefs.get_value("ui/truck_fx")   # v11 U77 트럭 이펙트를 끄면 겹 없음 (아래 "+N" 글 색은 그대로)
	_stars = stars
	for i in mini(stars.size(), trucks.size()):   # v11 U46 작은 창 뒷모습 겹, 옆모습은 보는 트럭 (탭·화면이 바뀌어도 매 프레임)
		trucks[i].tier = Power.tier(stars[i]) if fx else 0
	if side:
		side.aura_tier = Power.tier(stars[view_truck]) if view_truck < stars.size() and fx else 0
		side.stars = stars   # v11 U110 트럭 단계 겉모습 (내 트럭·지나가는 보조 트럭)
		side.view_i = view_truck


## 큰 운전 화면에 보일 트럭 (v11 U63 main._pick_vehicle: 위쪽 탈것 고르기·키보드. 작은 창은 늘 본차)
func pick_truck(i: int) -> void:
	if side and clampi(i, 0, trucks.size() - 1) != view_truck:   # U15: 다른 트럭 = 그 트럭 노선 조각으로 바로 (물류센터를 기다리지 않음)
		side.cut()
	view_truck = clampi(i, 0, trucks.size() - 1)
	_place_trucks()


## "N위" (rank 0 = 대리점 전 → 숨김)
func set_rank(rank: int) -> void:
	if side:   # v11 U3: 2번 마을 게시판 포스터
		side.rank = rank
	_rank_on = rank > 0
	if rank > 0:
		_rank_label.text = tr("TOWN_RANK") % rank
	_apply_visibility()


## 급송 전화: ringing이면 전화 아이콘 (ratio = 벨 남은 시간 비율 1 → 0, 막대), left > 0이면 "급송 N건 남음".
## v11 U107 ③ fresh = 처음 울리는 중 (막대 + 흔들림). 아니면 (C61 장거리 의뢰가 다음 전화까지 남음) 아이콘에 "!"만 (누르면 그 의뢰 창)
func set_rush(ringing: bool, ratio: float, left: int, fresh := true) -> void:
	_ringing = ringing
	_ring_fresh = fresh
	rush_button.set_bar(_ringing and fresh)
	rush_button.wiggle = _ringing and fresh
	_phone_alert()
	rush_button.set_ratio(ratio)
	_rush_left_on = left > 0
	if left > 0:
		_rush_left.text = tr("TOWN_RUSH_LEFT") % left
	_show_icons()


## 주간 예고 전화: on이면 전화 아이콘 (급송 벨이 울리는 동안은 급송이 먼저 씀)
func set_call(on: bool) -> void:
	_calling = on
	rush_button.set_bar(_ringing and _ring_fresh)
	_show_icons()


## 전화번호부 새 명함 "!" (main.gd: card 알림에 켜고, 전화번호부 창을 열면 끔). 급송 벨이 울리는 동안은 "!" 대신 막대
func set_book(alert: bool) -> void:
	_book_alert = alert
	_phone_alert()
	_show_icons()


## 전화 아이콘 "!": 새 명함 (벨이 울리는 동안은 막대가 먼저), v11 U107 남아 있는 장거리 의뢰
func _phone_alert() -> void:
	rush_button.set_alert((_book_alert and not _ringing) or (_ringing and not _ring_fresh))


## U27 택배 보관함: n = 상자 수 (Box.count 합), dot = 황금이 있으면 황금 색·파랑이 있으면 파랑 색·없으면 투명 (main.gd). 늘면 아이콘이 커졌다 돌아옴 (작은 창에서도)
func set_box(n: int, dot: Color) -> void:
	var grew := n > box_button.count
	box_button.set_box(n, dot)
	_show_icons()
	if grew and box_button.visible:
		box_pops += 1
		pop(box_button)


## 편지봉투: on = NPC가 와 있음, alert = 느낌표 (아직 안 열어 봄). 언제 켜나는 main.gd
func set_letter(on: bool, alert: bool) -> void:
	letter_button.set_alert(alert)
	_letter = on
	_show_icons()


func _show_icons() -> void:
	var before := [letter_button.visible, rush_button.visible, box_button.visible]
	_apply_visibility()
	if before != [letter_button.visible, rush_button.visible, box_button.visible]:
		_place_icons()


## 오른쪽 위 아이콘: 캔버스 오른쪽 끝부터 편지봉투 → 전화 → U27 보관함 (보이는 것만, 크기는 글자 배수). 큰 화면은 위 버튼 줄 아래. 알림은 그 왼쪽에
func _place_icons() -> void:
	var right_top := _icons_right_top()
	var x := right_top.x
	for icon: TownIcon in [letter_button, rush_button, box_button]:
		icon.size = Feel.TOWN_ICON_SIZE * text_scale
		if icon.visible:
			x -= icon.size.x
			icon.position = Vector2(x, right_top.y)
			x -= Feel.TOWN_ICON_GAP * text_scale
		icon.queue_redraw()
	_place_notice()


func _icons_right_top() -> Vector2:
	var right := origin.x + picture.canvas.x * zoom + Feel.DRIVE_ICON_RIGHT_TOP.x * zoom
	var s := Feel.TOWN_ICON_SIZE * text_scale
	var a := deg_to_rad(Feel.PHONE_WIGGLE_DEG)
	var rise := s.x / 2.0 * sin(a) + s.y / 2.0 * cos(a) - s.y / 2.0   # U107 흔들리는 전화 아이콘 모서리가 위 버튼 줄 ([작게]·[설정])에 안 닿게
	var top := origin.y + (_top_px + rise if view != "small" else Feel.DRIVE_ICON_RIGHT_TOP.y * zoom)
	return Vector2(right, top)


## 아이콘 줄의 왼쪽 끝 (아이콘과 띄울 간격 포함. 보이는 아이콘이 없으면 아이콘 줄 오른쪽 끝)
func _icons_left() -> float:
	var x := _icons_right_top().x
	for icon: TownIcon in [letter_button, rush_button, box_button]:
		if icon.visible:
			x = minf(x, icon.position.x - Feel.TOWN_ICON_GAP * text_scale)
	return x


## v11 U88 다음 할 일 (처음 안내 줄): 오른쪽 위 아이콘 줄 (전화 아이콘) 바로 아래, 그 오른쪽 끝에 맞춤 (아이콘이 없어도 같은 자리).
## 알림 줄 (아이콘 왼쪽에서 아래로 길어짐)과 겹치면 그 아래로 (U45 팝업과 같은 방법). 알림이 바뀌니 매 프레임
func _place_quest() -> void:
	_quest_label.reset_size()
	var rt := _icons_right_top()
	var gap := roundf(Feel.TOWN_ICON_GAP * text_scale)
	var r := Rect2(Vector2(rt.x - _quest_label.size.x, rt.y + Feel.TOWN_ICON_SIZE.y * text_scale + gap), _quest_label.size)
	if _notice.visible and r.intersects(_notice.get_rect()):
		r.position.y = _notice.get_rect().end.y + gap
	_quest_label.position = r.position.round()


func set_hud(money: int, star: int, level: int) -> void:
	_star_label.text = "+%d" % star
	_money_label.text = tr("MONEY") % Fmt.money(money)
	_level_label.text = tr("TOWN_LEVEL") % level


## v11 U49 큰 운전 화면 왼쪽 위 "×7.7배" (times = Power.times_num, 보는 트럭) + 그 아래 시간당 (main.gd가 매 프레임).
## v11 U83 시간당 = 회사 전체 all (모든 트럭 Power.of 합 = 탈것 고르기 트럭별 값의 합, 트럭 한 대면 그 트럭 값), 트럭 2대부터 "전체 시간당".
## 오르면 POWER_ROLL_SECONDS 동안 드르륵 + 톡 (U45·U12 연출, 움직임 줄이기면 바로). 접힌 알약 = 회사 전체 시간당 "+N/시간" (U60 "×N배" 대신)
func set_mult(times: String, all: int, trucks := 1) -> void:
	var now := Time.get_ticks_msec()
	if all != _all:
		if _all >= 0 and all > _all and not Prefs.get_value("ui/reduce_motion"):
			_all_from = _shown_all(now)
			_all_at = now
			pop(_hourly_label, Feel.POP_PIVOT_LEFT)
		else:
			_all_at = -100000
		_all = all
	_all_trucks = trucks
	var mult := tr("DRIVE_MULT") % times
	var per := tr("DRIVE_HOURLY_ALL" if trucks > 1 else "DRIVE_HOURLY") % Fmt.money(_shown_all(now))
	if _mult_label.text == mult and _hourly_label.text == per:
		return
	_mult_label.text = mult
	_hourly_label.text = per
	_fold_mult.text = tr("DRIVE_HOURLY_PILL") % Fmt.money(_shown_all(now))   # 알약은 짧게 (U60 펼친 판 너비 이하)
	_mult_label.reset_size()
	_hourly_label.reset_size()
	_place_speed()


## v11 U83 지금 보이는 회사 전체 시간당 (드르륵 중이면 앞은 빠르게 끝은 천천히, _power_value와 같은 곡선)
func _shown_all(now: int) -> int:
	var k := clampf((now - _all_at) / 1000.0 / Feel.POWER_ROLL_SECONDS, 0.0, 1.0)
	return roundi(lerpf(float(_all_from), float(_all), 1.0 - pow(1.0 - k, 3.0))) if k < 1.0 else _all


## U53 큰 화면 "속도 ×N"은 시간당 줄 오른쪽 (판 높이를 줄임. 작은 창은 돈 아래 그대로 = layout)
func _place_speed() -> void:
	if view != "small":
		_speed_label.position = _hourly_label.position + Vector2(_hourly_label.get_combined_minimum_size().x + roundf(Feel.HUD_SPEED_GAP * text_scale), 0)


## v11 U45·U49 시간당 내 돈이 바뀜 (main: 보는 트럭, 가게면 고른 트럭의 Trip.hourly_net 반올림이 지난 프레임과 다를 때). 큰 화면 가운데 위에 POWER_SECONDS초.
## 큰 줄 "×a배 → ×b배" (base = Power.base, 처음 값) + 아래 줄 "시간당 N원 ▲ +차이원". 오르면 금색, b와 시간당이 POWER_ROLL_SECONDS 동안
## from → to로 드르륵 (움직임 줄이기면 바로). 내려가면 두 줄 다 회색 "▼ −차이", 드르륵 없음. 떠 있는 동안 같은 쪽으로 또 바뀌면 처음 값부터 이어서
func show_power(from: int, to: int, base_v: int) -> void:
	var up := to > from
	var same: bool = _power_left > 0.0 and _power["up"] == up
	_power = { "from": _power["from"] if same else from, "start": _power_value() if same else from, "to": to, "up": up, "base": base_v }
	_power["digits"] = Power.times_digits(float(_power["from"]) / maxf(1.0, float(base_v)), float(to) / maxf(1.0, float(base_v)))
	_power_t = 0.0 if up and not Prefs.get_value("ui/reduce_motion") else Feel.POWER_ROLL_SECONDS
	_power_left = Feel.POWER_SECONDS
	_power_at = Time.get_ticks_msec()
	mult_pop.add_theme_color_override("font_color", Feel.COLOR_STAR if up else Feel.COLOR_POWER_DOWN)
	hourly_pop.add_theme_color_override("font_color", Feel.COLOR_TEXT if up else Feel.COLOR_POWER_DOWN)
	_power_text()
	var end := _pop_lines(to)
	powers_shown.append(end[0] + "\n" + end[1])
	_apply_visibility()


## U49 팝업 두 줄 (지금 보이는 시간당 v). 배수 소수 자리는 뜰 때 정한 것 (Power.times_digits: 같아 보이면 둘 다 두 자리)
func _pop_lines(v: int) -> Array[String]:
	var base_v := maxf(1.0, float(_power["base"]))
	var out: Array[String] = [tr("MULT_CHANGE") % [Power.times_str(float(_power["from"]) / base_v, _power["digits"]), Power.times_str(v / base_v, _power["digits"])],
			tr("HOURLY_UP" if _power["up"] else "HOURLY_DOWN") % [Fmt.money(v), Fmt.money(absi(int(_power["to"]) - int(_power["from"])))]]
	return out


## U45 드르륵 중 지금 보이는 숫자 (앞은 빠르게, 끝은 천천히)
func _power_value() -> int:
	if _power.is_empty():
		return 0
	var k := clampf(_power_t / Feel.POWER_ROLL_SECONDS, 0.0, 1.0)
	return roundi(lerpf(float(_power["start"]), float(_power["to"]), 1.0 - pow(1.0 - k, 3.0)))


func _power_text() -> void:
	var lines := _pop_lines(_power_value())
	mult_pop.text = lines[0]
	hourly_pop.text = lines[1]
	_place_power()


## U45 자리: 큰 화면 위 버튼 줄 아래 가운데 (가게는 왼쪽 그림 가운데, POWER_SHOP_Y 높이: 위쪽은 [뒤로]를 가리키는 안내 말풍선·알림 자리). 알림 줄과 겹치면 그 아래로
func _place_power() -> void:
	mult_pop.reset_size()
	hourly_pop.reset_size()
	var cx := origin.x + Feel.BIG_CANVAS.x * zoom * (0.25 if view == "shop" else 0.5)
	var top := _icons_right_top().y
	if view == "shop":
		top = maxf(top, origin.y + roundf(Feel.BIG_CANVAS.y * zoom * Feel.POWER_SHOP_Y))
	var w := maxf(mult_pop.size.x, hourly_pop.size.x)
	var r := Rect2(cx - w / 2.0, top, w, mult_pop.size.y + hourly_pop.size.y)
	if _notice.visible and r.intersects(_notice.get_rect()):
		top = _notice.get_rect().end.y + roundf(Feel.NEXT_GAP * text_scale)
	mult_pop.position = Vector2(cx - mult_pop.size.x / 2.0, top).round()
	hourly_pop.position = Vector2(cx - hourly_pop.size.x / 2.0, top + mult_pop.size.y).round()


## "장거리 배송 중 · N분 N초": count = 나가 있는 장거리 트럭 수 (0 = 숨김), seconds = 가장 빨리 돌아오는 트럭의 남은 초
## U25 장거리 의뢰 줄: on = 의뢰 중, left = 남은 켜 둔 초, bonus = 지금까지 쌓인 돈 (main.gd: LongJob 값. v11 C50 = 평소 몫 + 덤), U26 place = 지역 이름 (Fmt.job_name).
## U94 "지역 의뢰 · 쌓인 돈 $N · h:mm:ss 남음" + 오른쪽 [포기]
func set_long_job(on: bool, left: float, bonus: int, place := "") -> void:
	var text := tr("TOWN_LONG_JOB") % [place, Fmt.money(bonus), Fmt.duration(left)]
	if on == _long_on and _long_label.text == text:
		return
	_long_on = on
	_long_label.text = text
	_long_label.reset_size()
	give_up_button.text = tr("LONG_GIVE_UP")
	_place_give_up()
	_apply_visibility()


## v11 U102 왼쪽 위 판 맨 아래 보조 트럭 줄 ("" = 숨김. main.gd가 매 프레임)
func set_helper_hint(text: String) -> void:
	if (text != "") == _helper_on and helper_label.text == text:
		return
	_helper_on = text != ""
	helper_label.text = text
	helper_label.reset_size()
	_apply_visibility()
	_place_buff()


## v11 U102 순위 옆 점 (보조 트럭을 살 수 있음·보조 기사 포인트가 남음 = 사무실에 가 보라는 표시)
func set_office_dot(on: bool) -> void:
	if on != _office_dot_on:
		_office_dot_on = on
		_apply_visibility()


## 레벨 옆 점 (찍을 능력치 포인트가 남았으면 켬. 물류센터에 가 보라는 표시)
## v11 U114 왼쪽 위 판 합성 표시: part = 합성할 수 있는 부품 ("" = 없음), grade = 나올 등급 (테두리 색)
func set_gear_dot(part: String, grade: int) -> void:
	if part == gear_dot.part and grade == gear_dot.grade:
		return
	gear_dot.part = part
	gear_dot.grade = grade
	gear_dot.queue_redraw()
	_apply_visibility()


## v11 U114 드랍 글: 방금 "+$" 글 바로 위에서 같이 떠오름 (안 겹침)
func _float_part_text(text: String, color: Color) -> void:
	var above: float = _last_payout.position.y - Feel.GEAR_TEXT_GAP * text_scale if is_instance_valid(_last_payout) else INF
	_float_text(text, Feel.PAYOUT_FONT_SIZE, color, Feel.PAYOUT_RISE, Feel.PAYOUT_DURATION, 0.0, above, true)


## v11 U114 부품이 떨어짐 (C65 part_drop, 켜 둔 동안): 다음에 보이는 트럭이 배달한 집에서 아이콘이 트럭으로 톡 (옆 화면). 큰 화면은 트럭 위 짧은 글도
func drop_part(part: String, grade: int, text: String) -> void:
	parts_dropped.append([part, grade])
	_part_wait.append([part, grade, text])


func set_point_dot(on: bool) -> void:
	_dot_on = on
	_apply_visibility()


## v11 U11 큰 운전 화면 "기름값 N원 쌓임" (main.gd가 state.fuel_due: 다음 주유 때 빠질 돈, 0이면 숨김). 작은 창에는 없음
func set_fuel_due(amount: int) -> void:
	var text := tr("DRIVE_FUEL_DUE") % Fmt.money(amount)
	if (amount > 0) == _fuel_on and _fuel_label.text == text:
		return
	_fuel_on = amount > 0
	_fuel_label.text = text
	_fuel_label.reset_size()
	_apply_visibility()
	_place_left()


## 짐 싣기 보너스 (main.gd: Minigame.load_buff). laps 0이면 숨김
func set_load_buff(laps: int, bonus: float) -> void:
	var text := tr("TOWN_LOAD_BUFF") % [Fmt.percent(bonus), laps]
	if (laps > 0) == _buff_on and _buff_label.text == text:
		return
	_buff_on = laps > 0
	_buff_label.text = text
	_buff_label.reset_size()
	_apply_visibility()
	_place_buff()


## U39 배수 글자 아래 "다음 강화" 줄 (숨기면 그 자리) → 기름값 줄 → 보너스·장거리 의뢰 줄 (큰 화면. U53 시간당·속도 줄 아래)
func _place_left() -> void:
	var below := _hourly_label.position + Vector2(0, maxf(_hourly_label.get_combined_minimum_size().y, _speed_label.get_combined_minimum_size().y))
	next_line.position = below + Vector2(0, roundf(Feel.NEXT_GAP * text_scale))
	if next_line.visible:
		below = next_line.position + Vector2(0, next_line.size.y + roundf(Feel.NEXT_GAP * text_scale))
	_fuel_label.position = below
	_place_buff()


## v11 U39 "다음 강화" 줄 (main.gd가 매 프레임, 보는 트럭): kind "" = 숨김 (최고 단계) / "money" / "ready" / "spare", star = 지금 단계,
## cost = Economy.enhance_cost, have = 가진 돈
## v11 U41 큰 화면 보관함·전화 아이콘을 보일지 (main: 첫 상자 뒤 / 첫 전화·명함 뒤)
func set_unlocks(box: bool, phone: bool) -> void:
	if box != box_unlocked or phone != phone_unlocked:
		box_unlocked = box
		phone_unlocked = phone
		_show_icons()   # U44 아이콘 자리·그 왼쪽 알림 자리도 다시 (떠 있던 알림을 새 아이콘이 가리던 것)


## U41 전화 아이콘이 알릴 것이 있나 (급송·의뢰 벨, 주간 예고 전화, 새 명함): main이 "전화를 본 적 있음"으로 적음
func phone_alert() -> bool:
	return _ringing or _calling or _book_alert


## U42 왼쪽 위 판: 보이는 왼쪽 위 글 전부를 감쌈 (글이 바뀌면 크기도. town._process가 매 프레임).
## U53 접히는 동안 첫 줄 크기로 줄어듦, [▲]/[▼]는 판 오른쪽 위 구석 (첫 줄 가운데 높이)
func _place_plate() -> void:
	if not hud_plate.visible:
		return
	var row := Rect2(_hud.global_position, _hud.get_combined_minimum_size())   # 숨긴 글만큼 줄어든 첫 줄 (상자 크기는 안 줄어서)
	var r := row
	for c: Control in [_mult_label, _hourly_label, _speed_label, next_line, _fuel_label, _buff_label, _long_label, give_up_button, helper_label]:
		if c.visible:
			r = r.merge(c.get_global_rect())
	r.size = r.size.lerp(row.size, _fold_k)
	if fold_button.visible:
		fold_button.reset_size()
		var b := fold_button.size
		var at := Vector2(maxf(row.end.x + roundf(Feel.HUD_FOLD_GAP * text_scale), r.end.x - b.x), row.get_center().y - b.y / 2.0).round()
		fold_button.position = at - global_position
		r = r.merge(Rect2(at, b))
	var pad := roundf(Feel.HUD_PLATE_PAD * text_scale)
	hud_plate.position = r.position - Vector2(pad, pad) - global_position
	hud_plate.size = r.size + Vector2(pad, pad) * 2.0


func set_next_enhance(kind: String, star: int, cost: int, have: int) -> void:
	next_line.show_next(kind, star, cost, have)
	if (kind != "") != _next_on:
		_next_on = kind != ""
		_apply_visibility()
		_place_left()


## v11 U40 가게에서 트럭 which 강화 결과 → 그 트럭이 보이는 운전 화면(큰 화면·작은 창)이 다음에 뜰 때 트럭 위에 HOOK_SECONDS초.
## from → to 단계. 실패(유지)는 to == from. 가게에서 여러 번 눌렀으면 처음 단계 → 마지막 단계 (퍼지면 main이 clear_hook)
func pend_hook(which: int, from: int, to: int) -> void:
	if _hook.get("truck", -1) == which:
		from = _hook["from"]
	_hook = { "truck": which, "from": from, "to": to }


func clear_hook() -> void:
	_hook = {}


## v11 U46 가게에서 트럭 which가 강화 단계 구간을 처음 넘음 (main: 성공 전 Stats.best_star의 구간보다 높아짐) → 그 트럭이 보이는 운전 화면이 다음에 뜰 때
func pend_tier(which: int, star: int) -> void:
	_tier_pend = { "truck": which, "star": star }


## v11 U48 길 라이벌 회사 (main이 매 프레임, Company 순위·rival_sales). 넘은 회사가 생기면 pend_overtake
func set_road_rival(r: Dictionary) -> void:
	if side:
		side.road_rival = r
		if not _overtake.is_empty():
			side.overtake = _overtake
			_overtake = {}
			if side.passer.is_empty():
				side._pass_wait = minf(side._pass_wait if side._pass_wait >= 0.0 else Feel.SIDE_OVERTAKE_WAIT, Feel.SIDE_OVERTAKE_WAIT)


## U48 순위를 하나 올린 순간 넘은 회사 { name, logo, rank, ratio } → 다음 라이벌 트럭이 그 회사.
## v11 U86 지나가는 차는 들러리: "○○ 추월! N위"는 순위가 오른 이때 (화면에서 그 트럭을 지나쳤나와 상관없이, 치고 나감 없음)
func pend_overtake(o: Dictionary) -> void:
	_overtake = o
	_on_overtook(o["name"], o["rank"])


func _on_overtook(name: String, rank: int) -> void:
	_pass_pend = tr("DRIVE_OVERTAKE") % [name, rank]
	_show_pass()


## v11 U87 덧 2 추월 글은 같은 오름의 "N위 달성! 보너스 +$…"를 안 덮음 (main은 한 프레임에 알림 → 순위 순서라 같이 오면 덮었음):
## 순위 오름 글이 끝난 뒤, 가게·마을이면 운전 화면·작은 창으로 돌아온 뒤 (하나만, 마지막 것)
func _show_pass() -> void:
	if not _rank_pend.is_empty() and not (_long_pop and _tier_left > 0.0):   # U94 완료 글이 끝남 → 미룬 순위 오름 먼저
		var r := _rank_pend
		_rank_pend = {}
		show_rank_up(r["rank"], r["money"])
	if _pass_pend == "" or not (view == "small" or view == "drive") or (_tier_left > 0.0 and (not _rank_pop.is_empty() or _long_pop)):
		return
	_show_big(_pass_pend, Feel.COLOR_STAR)
	passes_shown.append(_pass_pend)
	_pass_pend = ""


## U46·U48 운전 장면 가운데 큰 글 (구간 달성·추월) TIER_SECONDS초
func _show_big(text: String, c: Color) -> void:
	tier_label.text = text
	tier_sub.text = ""   # U62 아래 줄은 순위 보너스만
	_rank_pop = {}
	_long_pop = false
	tier_label.add_theme_color_override("font_color", c)
	_tier_at = Time.get_ticks_msec()
	_tier_left = Feel.TIER_SECONDS
	_apply_visibility()
	_place_tier()


## v11 U62 이 장에서 처음 오른 순위 (main: rank_up 알림, 오른 칸마다). 작은 창·운전 화면이면 가운데 큰 글 "N위 달성!" (1위는 1위 색) +
## 아래 줄 "보너스 +$…" (돈 0이면 없음), 떠 있는 동안 또 오르면 가장 높은 순위·돈 합으로 다시 띄움. 가게·마을이면 오른쪽 위 알림 한 줄 (돈이면 알림 끄기여도)
func show_rank_up(rank: int, money: int) -> void:
	if (view == "small" or view == "drive") and _long_pop and _tier_left > 0.0:   # U94 장거리 완료 글 뒤에
		_rank_pend = { "rank": mini(rank, _rank_pend.get("rank", rank)), "money": money + _rank_pend.get("money", 0) }
		return
	if view == "small" or view == "drive":
		if _tier_left > 0.0 and not _rank_pop.is_empty():
			rank = mini(rank, _rank_pop["rank"])
			money += _rank_pop["money"]
		elif _tier_left > 0.0 and not passes_shown.is_empty() and tier_label.text == passes_shown[-1]:
			_pass_pend = tier_label.text   # U87 덧 2 떠 있던 추월 글은 이 글 뒤에 다시
		_show_big(tr("RANK_UP") % rank, Feel.COLOR_RANK_FIRST if rank == 1 else Feel.COLOR_STAR)
		_rank_pop = { "rank": rank, "money": money }
		tier_sub.text = tr("RANK_UP_BONUS") % Fmt.money(money) if money > 0 else ""
		_apply_visibility()
		_place_tier()
	else:
		notify(func(): return tr("RANK_UP") % rank + (" " + tr("RANK_UP_BONUS") % Fmt.money(money) if money > 0 else ""), money > 0)
	ranks_shown.append(tr("RANK_UP") % rank + ("\n" + tr("RANK_UP_BONUS") % Fmt.money(money) if money > 0 else ""))


## v11 U94 장거리 의뢰 성공 (main: long_done, pay = 세금 뗀 받은 돈): 쌓인 돈이 한 번에 들어옴. 작은 창·운전 화면이면 가운데 큰 글 "장거리 의뢰 완료!" (의뢰 색) +
## 아래 줄 "+$N" + 돈 글자 튀어 오름 + 옆 화면 빛 테 (움직임 줄이기면 빛 없음). 가게·마을이면 오른쪽 위 알림 한 줄 (알림 끄기여도)
func show_long_done(pay: int) -> void:
	if view == "small" or view == "drive":
		if _tier_left > 0.0 and not passes_shown.is_empty() and tier_label.text == passes_shown[-1]:
			_pass_pend = tier_label.text   # 떠 있던 추월 글은 이 글 뒤에 다시
		_show_big(tr("LONG_DONE_BIG"), Feel.COLOR_LONG)
		_long_pop = true
		tier_sub.text = "+" + Fmt.money(pay)
		_apply_visibility()
		_place_tier()
		pop(_money_label)
		if side and not Prefs.get_value("ui/reduce_motion"):
			side.tier_flash(Feel.COLOR_LONG)
		long_done_shown.append(tier_label.text + " " + tier_sub.text)
	else:
		notify(func(): return tr("NOTICE_LONG_DONE") % Fmt.money(pay), true)
		long_done_shown.append(tr("NOTICE_LONG_DONE") % Fmt.money(pay))


## U46 "+10 달성" (넘은 구간의 첫 단계, 구간 색) TIER_SECONDS초 + 트럭이 한 번 번쩍 (큰 화면 = 옆모습 빛 테, 작은 창 = 뒷모습 하얗게). 움직임 줄이기면 글만
func _show_tier() -> void:
	var n := Power.tier(int(_tier_pend["star"]))
	var which: int = _tier_pend["truck"]
	_tier_pend = {}
	if n <= 0:
		return
	var c := Power.tier_color(n)
	_show_big(tr("DRIVE_TIER") % int(Feel.STAR_TIERS[n - 1][0]), c)
	tiers_shown.append(tier_label.text)
	if not Prefs.get_value("ui/reduce_motion"):
		if side:
			side.tier_flash(c)
		elif which < trucks.size():
			trucks[which].flash(Feel.TIER_FLASH_SECONDS)


## U46 글 자리: 운전 장면 가운데, 위에서 TIER_TEXT_Y
func _place_tier() -> void:
	tier_label.reset_size()
	var a := area()
	tier_label.position = (Vector2(a.get_center().x, a.position.y + a.size.y * Feel.TIER_TEXT_Y) - tier_label.size / 2.0).round()
	tier_sub.reset_size()   # U62 바로 아래
	tier_sub.position = Vector2(roundf(a.get_center().x - tier_sub.size.x / 2.0), tier_label.position.y + tier_label.size.y)


## U40 트럭 위 글자: 올랐으면 "+3 → +4" + 트럭이 한 번 치고 나감 (움직임 줄이기면 글만), 그대로면 조용히 "그대로 +3". 오른 시간당은 U45 팝업
func _show_hook() -> void:
	var up: bool = _hook["to"] > _hook["from"]
	_hook_top.text = tr("DRIVE_HOOK_UP") % [_hook["from"], _hook["to"]] if up else tr("DRIVE_HOOK_KEEP") % _hook["to"]
	_hook_top.add_theme_color_override("font_color", Feel.COLOR_STAR if up else Feel.COLOR_HOOK_KEEP)
	hooks_shown.append(_hook_top.text)
	if up and side:   # U48 길 라이벌 트럭과 거리가 눈에 띄게 좁혀짐 (움직임 줄이기여도: 그림 속 빠르기)
		side.surge()
	if up and side and not Prefs.get_value("ui/reduce_motion"):
		side.kick(true)   # v11 U67 치고 나가며 반짝
	_hook = {}
	_hook_left = Feel.HOOK_SECONDS
	_apply_visibility()


## U40 글자 자리: 보이는 트럭 가운데 위 (HOOK_LIFT칸 위)
## v11 U104 지나가는 우리 보조 트럭 위 이름표 (매 프레임): 몇 호차 = 지나간 차례 (passer.turn)로 보는 트럭 말고 다른 트럭을 돌아가며.
## 큰 운전 화면 "2호차 +12" (구간 색), 작은 창 "2호차". 터널 안처럼 차를 안 그리는 동안은 숨김
func _place_helper_tag() -> void:
	var p: Dictionary = side.passer if side else {}
	var others := range(trucks.size()).filter(func(i): return i != view_truck)
	var on: bool = (view == "small" or view == "drive") and p.get("helper", false) and not others.is_empty() \
			and side.passers_shown.any(func(x): return x[3])
	helper_tag.visible = on
	if not on:
		return
	var i: int = others[int(p.get("turn", 0)) % others.size()]
	var star: int = int(_stars[i]) if i < _stars.size() else 0
	var name := tr("TRUCK_TAB_HELPER") % (i + 1) if i > 0 else tr("TRUCK_TAB_MINE")
	var text := name if view == "small" else "%s +%d" % [name, star]
	if helper_tag.text != text:
		helper_tag.text = text
		helper_tag.add_theme_color_override("font_color", Power.tier_color(Power.tier(star)) if view != "small" else Color.WHITE)
		helper_tag.reset_size()
	var r: Rect2 = side.passer_rect()
	var p0 := to_view(Vector2(r.get_center().x, r.position.y - Feel.HELPER_TAG_LIFT)) - Vector2(helper_tag.size.x / 2.0, helper_tag.size.y)
	var box := area()   # 화면 끝에서 들어올 때 글이 잘리지 않게 (트럭이 다 보이기 전엔 끝에 붙음)
	p0.x = clampf(p0.x, box.position.x, maxf(box.position.x, box.end.x - helper_tag.size.x))
	helper_tag.position = p0.round()


## 순위 글 "N위"의 화면 사각형 (v11 U104 main이 순위 팝업을 그 아래에 둠)
func rank_rect() -> Rect2:
	return _rank_label.get_global_rect()


## 순위 글이 보이는가 (U104 안 보이면 팝업을 닫음)
func rank_shown() -> bool:
	return _rank_label.is_visible_in_tree()


func _place_hook() -> void:
	var r := _truck_rect()
	var mid := to_view(Vector2(r.get_center().x, r.position.y - Feel.HOOK_LIFT))
	_hook_top.reset_size()
	_hook_top.position = (mid - Vector2(_hook_top.size.x / 2.0, _hook_top.size.y)).round()


## 보너스 줄: 기름값 줄 아래 (기름값 줄이 없으면 그 자리), U25 장거리 의뢰 줄은 그 아래
func _place_buff() -> void:
	_buff_label.position = _fuel_label.position + Vector2(0, _fuel_label.get_combined_minimum_size().y if _fuel_on else 0.0)
	_long_label.position = _buff_label.position + Vector2(0, _buff_label.get_combined_minimum_size().y if _buff_on else 0.0)
	helper_label.position = _long_label.position + Vector2(0, _long_label.get_combined_minimum_size().y if _long_on else 0.0)   # U102
	_place_give_up()


## v11 U94 [포기]: 의뢰 줄 오른쪽 끝 + 틈, 줄 가운데 높이 (줄 글 폭이 바뀔 때마다: 쌓인 돈·남은 시간)
func _place_give_up() -> void:
	give_up_button.reset_size()
	var lh := _long_label.size
	give_up_button.position = (_long_label.position + Vector2(lh.x + roundf(Feel.HUD_FOLD_GAP * text_scale), (lh.y - give_up_button.size.y) / 2.0)).round()


## "다음 할 일" 한 줄 (글자는 main.gd가 만듦)
func set_quest(text: String) -> void:
	if _quest_label.text != text:
		_quest_label.text = text
		_place_quest()


## 알림을 줄 세운다. 앞의 알림이 사라진 뒤에 하나씩 뜬다 (진짜 시간). always = 설정 알림 끄기여도 띄움 (돈이 걸린 안내).
## text = 글자, 또는 글자를 돌려주는 Callable (U11 [QA]: 언어를 바꾸면 다시 불러 줄 선·떠 있는 알림도 새 언어로)
func notify(text, always := false) -> void:
	if not always and not Prefs.get_value("ui/notices"):
		return
	if _notice_make.size() != _notice_queue.size():   # 확인 스크립트가 줄을 직접 비웠으면 맞춤
		_notice_make.resize(_notice_queue.size())
	_notice_queue.append(text.call() if text is Callable else text)
	_notice_make.append(text if text is Callable else null)
	if not _busy():
		_next_notice()


## 알림 하나가 떠 있는 중 (작은 창이라 안 보여도 차례는 지나감)
func _busy() -> bool:
	return _notice.has_meta(&"tween") and (_notice.get_meta(&"tween") as Tween).is_valid()


func _next_notice() -> void:
	if _notice_queue.is_empty():
		_notice.visible = false
		_notice.text = ""
		return
	if _notice_make.size() != _notice_queue.size():
		_notice_make.resize(_notice_queue.size())
	var text: String = _notice_queue.pop_front()
	_notice_now = _notice_make.pop_front()
	notices_shown.append(text)
	_notice.text = text
	_notice.modulate.a = 0.0
	_notice.visible = view != "small"
	_place_notice()
	var hold := Feel.NOTICE_SECONDS_BUSY if _notice_queue.size() >= Feel.NOTICE_BUSY_QUEUE else Feel.NOTICE_SECONDS
	var tw := _notice.create_tween().set_ignore_time_scale(true)
	tw.tween_property(_notice, "modulate:a", 1.0, Feel.NOTICE_FADE)
	tw.tween_interval(hold)
	tw.tween_property(_notice, "modulate:a", 0.0, Feel.NOTICE_FADE)
	tw.tween_callback(_next_notice)
	_notice.set_meta(&"tween", tw)


## 알림: 오른쪽 맞춤 (아이콘이 있으면 그 왼쪽, 가게 화면은 왼쪽 절반 안), 캔버스 왼쪽 밖으로는 안 나감
func _place_notice() -> void:
	_notice.reset_size()
	var right := _icons_left()
	if view == "shop":
		right = origin.x + Feel.BIG_CANVAS.x * zoom / 2.0
	var top := _icons_right_top().y
	if view == "shop":
		top = _hud.position.y   # 숨긴 왼쪽 위 줄 자리 ([뒤로] 줄 아래)
	_notice.position = Vector2(maxf(origin.x, right - _notice.size.x), top)


## 성공 연출: "+N" 숫자가 커졌다 돌아옴
func pop_star() -> void:
	pop(_star_label)


## v11 U12 가게에서 트럭 which 강화 성공 → 그 트럭이 보이는 운전 화면이 다음에 뜰 때 배수 글자가 한 번 튀어 오름
func pend_speed_pop(which: int) -> void:
	_speed_pop_truck = which


## 배송 "+금액" (계산 쪽 배송 이벤트가 올 때). 운전 장면에 보이는 트럭(which)이면 그 트럭 위에서 떠올랐다가 사라짐.
## v6b: 대형·VIP·급송 배송은 앞에 글자("대형 +5,625", "급송 VIP +…")를 붙이고 색을 다르게 (대형·VIP 색이 급송 색보다 먼저)
## v7a: amount는 내 돈으로 들어온 금액. v11 C4: 기름값을 안 뺀 금액 (fuel = 그 안의 기름값, 다음 주유 때 냄)
## v11 U94 banked = 장거리 의뢰 중 내 트럭 (돈이 안 들어오고 쌓임): "쌓임 +N" (amount = 쌓인 금액, 의뢰 색)
## v11 U95 bundle = 묶음 배송 이어진 수 (0 = 아님): 뒤에 "×2", 2 이상이면 "N연속!" + 글자가 BUNDLE_FONT_STEP씩 커짐, 금색·어두운 판
func show_payout(amount: int, kind := "normal", rush := false, which := 0, fuel := 0, banked := false, bundle := 0) -> void:
	payouts_shown += 1
	payout_log.append([which, amount, fuel, banked, bundle])   # U94 [3] = 의뢰 중 쌓임, v11 U105 [4] = 묶음 이어진 수
	if not _shows(which):
		_last_payout = null
		return
	if not _part_wait.is_empty():   # v11 U114 기다리던 부품 하나가 이 집에서 튀어나옴
		var w: Array = _part_wait.pop_front()
		if side:
			side.pop_part(w[0], w[1])
		if view != "small":   # 작은 창은 아이콘만. 글은 이 집 "+$" 글 위에 (그 글을 만든 뒤)
			_float_part_text.call_deferred(w[2], Feel.SETTING_GRADE_COLORS[w[1]])
	var words := PackedStringArray()
	if rush:
		words.append(tr("TOWN_PAY_RUSH"))
	if PAY_KEYS.has(kind):
		words.append(tr(PAY_KEYS[kind]))
	words.append(tr("TOWN_PAY_BANKED") % Fmt.money(amount) if banked else "+" + Fmt.money(amount))
	var color: Color = Feel.COLOR_LONG if banked else PAY_COLORS.get(kind, Feel.COLOR_PAYOUT_RUSH if rush else Feel.COLOR_PAYOUT)
	if bundle > 0:
		words.append(tr("TOWN_BUNDLE_X") % Fmt.num(bundle_mult))
		if bundle >= 2:
			words.append(tr("TOWN_BUNDLE_RUN") % bundle)
		var size := Feel.PAYOUT_FONT_SIZE + Feel.BUNDLE_FONT_STEP * mini(bundle - 1, Feel.BUNDLE_FONT_STEPS_MAX)
		_last_payout = _float_text(" ".join(words), size, Feel.COLOR_BUNDLE, Feel.PAYOUT_RISE, Feel.PAYOUT_DURATION, 0.0, INF, true)
		bundles_shown.append([which, bundle, _last_payout.text, size])
		return
	_last_payout = _float_text(" ".join(words), Feel.PAYOUT_FONT_SIZE, color, Feel.PAYOUT_RISE, Feel.PAYOUT_DURATION)


## v11 U105 묶음 배송이 이어지다 끊김 (main): 트럭 위 "묶음 합계 +$N (M연속)" 한 번 크게 (금색·어두운 판, 바로 앞 "+$" 글보다 위에서, 커졌다 돌아옴, 오래)
func show_bundle_total(amount: int, n: int, which := 0) -> void:
	if not _shows(which):
		return
	var under := _last_payout.position.y - Feel.BUNDLE_TOTAL_GAP * text_scale if _last_payout != null and is_instance_valid(_last_payout) and _payouts.has(_last_payout) else INF
	var l := _float_text(tr("TOWN_BUNDLE_TOTAL") % [Fmt.money(amount), n], Feel.BUNDLE_TOTAL_FONT_SIZE, Feel.COLOR_BUNDLE, Feel.BUNDLE_TOTAL_RISE,
			Feel.BUNDLE_TOTAL_SECONDS, Feel.BUNDLE_TOTAL_HOLD, under, true)
	if not Prefs.get_value("ui/reduce_motion"):
		pop(l)
	bundle_totals_shown.append([which, amount, n, l.text, l.position.y + l.size.y, under])


## 운전 장면에 그 트럭이 보이나 (작은 창·큰 운전 화면 + 보는 트럭)
func _shows(which: int) -> bool:
	return (view == "small" or view == "drive") and which == view_truck


## v11 U95 main이 효과음을 낼지 (보이는 트럭만)
func shows(which: int) -> bool:
	return _shows(which)


## 배송에서 팁이 나옴: 바로 앞 "+금액" 옆에 "팁! +금액" (다른 색, 같이 떠오르고 같이 사라짐). "+금액"이 이미 없으면 트럭 위에 따로
func show_tip(amount: int, which := 0) -> void:
	var text := tr("TOWN_TIP") % Fmt.money(amount)
	tips_shown.append(text)
	if not _shows(which):
		return
	if _last_payout == null or not is_instance_valid(_last_payout) or not _payouts.has(_last_payout):
		_float_text(text, Feel.PAYOUT_FONT_SIZE, Feel.COLOR_TIP, Feel.PAYOUT_RISE, Feel.PAYOUT_DURATION)
		return
	var tip := make_label(Feel.PAYOUT_FONT_SIZE, Feel.COLOR_TIP)
	_set_font(tip, Feel.PAYOUT_FONT_SIZE)
	tip.text = text
	_last_payout.add_child(tip)
	tip.reset_size()
	tip.position = Vector2(_last_payout.size.x + Feel.TIP_GAP * text_scale, 0.0)
	# 캔버스 오른쪽 밖으로 나가면 "+금액"째 왼쪽으로
	var over := _last_payout.position.x + tip.position.x + tip.size.x - area().end.x
	if over > 0.0:
		_last_payout.position.x = maxf(area().position.x, _last_payout.position.x - over)


## 배송하다 스페어 엔진을 받음: "스페어 엔진 +1" (더 크게, 금색, 더 오래)
func show_spare(which := 0) -> void:
	spares_shown += 1
	if _shows(which):
		_float_text(tr("TOWN_SPARE"), Feel.SPARE_FONT_SIZE, Feel.COLOR_SPARE, Feel.SPARE_RISE, Feel.SPARE_DURATION)


## v11 U11 주유 (내 트럭 바퀴 끝 주유 이벤트 paid·left): 트럭 위 "-N원" (빨간 계열), 외상이 남으면 아래 줄 "외상 N원" (둘 다 0이면 글자 없음).
## 이번 짐 싣기 앞부분은 "주유 중" 말풍선 (_show_hold). U14 [진짜 창 녹화]: 글자는 그 말풍선(막대 포함) 위 끝보다 위에서 떠오르고 (안 겹침),
## FUEL_TEXT_HOLD초 또렷이 있다가 흐려짐 (테두리는 "+돈"과 같음)
func show_fuel(paid: int, left: int) -> void:
	_fuel_lap = true
	var lines := PackedStringArray()
	if paid > 0:
		lines.append(tr("DRIVE_FUEL_PAID") % Fmt.money(paid))
	if left > 0:
		lines.append(tr("DRIVE_FUEL_DEBT") % Fmt.money(left))
	var text := "\n".join(lines)
	fuel_shown.append(text)
	if text != "" and _shows(0):
		if side:   # v11 U84 덧 2 옆 화면: 주유기 앞에 선 뒤 "주유 중" 말풍선과 같이 (_show_hold)
			_fuel_text = text
		else:
			_float_fuel(text)


func _float_fuel(text: String) -> void:
	_bubble.text = tr("DRIVE_FUEL_BUBBLE")   # 말풍선은 다음 프레임 _show_hold가 띄움 → 그 크기·자리를 미리
	_bubble.reset_size()
	_float_text(text, Feel.PAYOUT_FONT_SIZE, Feel.COLOR_FUEL_PAID, Feel.PAYOUT_RISE, Feel.SIDE_GAS_SECONDS, Feel.FUEL_TEXT_HOLD,
			_bubble_pos(true).y - Feel.FUEL_TEXT_GAP * text_scale)


## 오버부스트가 걸린 바퀴 출발: 그 트럭(which) 위에 "오버부스트!". v11 U93·U101 그 트럭 게이지 바늘이 올라가는 중이면 결과가 날 때 띄움
func show_boost(which := 0) -> void:
	boosts_shown += 1
	if not _shows(which):
		return
	if dice_hides(which):
		_dice_text = true
		return
	_float_text(tr("TOWN_BOOST"), Feel.BOOST_FONT_SIZE, Feel.COLOR_FLAME, Feel.BOOST_RISE, Feel.BOOST_DURATION_TEXT, 0.0, INF, true)   # 사용자 rec93: 꽃·집 배경에 묻힘 → 알림처럼 어두운 판


## v11 U93·U101 트럭 which의 새 구간 leg 터보 게이지 (main._watch_leg, hit = Trip.leg_boosted). 보이는 트럭이면 오른쪽 위에서 바늘이 올라감
## (앞 게이지는 바로 바꿈), 안 보이면 기록만. 움직임 줄이기면 바로 결과
func roll_dice(which: int, hit: bool, leg := 0) -> void:
	var shown := _shows(which)
	dice_shown.append([which, hit, leg, shown])
	if not shown:
		return
	_dice_which = which
	_dice_hit = hit
	_dice_text = false
	_dice_landed = false
	_dice_ms = Time.get_ticks_msec()
	_dice.hit = false
	_dice_step()


## 게이지 바늘이 올라가는 중인가 (그 트럭 오버부스트 불꽃·배수 반짝임을 안 보임: 결과는 그 뒤)
func dice_hides(which: int) -> bool:
	return _dice_ms >= 0 and not _dice_landed and which == _dice_which


func _dice_roll_seconds() -> float:
	return 0.0 if Prefs.get_value("ui/reduce_motion") else Feel.DICE_ROLL_SECONDS


## U101 매 프레임: 바늘이 빨간 칸 앞까지 휙 올라가며 떨림 → 결과 (걸림 = 빨간 칸 끝까지 치고 불꽃 색 + 미뤄 둔 "오버부스트!" / 안 걸림 = 조용히 내려감)
## → 흐려짐 → 숨김. 다른 화면으로 가면 숨김
func _dice_step() -> void:
	if _dice_ms < 0:
		return
	var t := (Time.get_ticks_msec() - _dice_ms) / 1000.0
	var roll := _dice_roll_seconds()
	if t >= roll and not _dice_landed:
		_dice_landed = true
		_dice.hit = _dice_hit
		if _dice_text and _shows(_dice_which):
			_float_text(tr("TOWN_BOOST"), Feel.BOOST_FONT_SIZE, Feel.COLOR_FLAME, Feel.BOOST_RISE, Feel.BOOST_DURATION_TEXT, 0.0, INF, true)
			dice_texts += 1
		_dice_text = false
	if t >= roll + Feel.DICE_HOLD_SECONDS + Feel.DICE_FADE_SECONDS or not _shows(_dice_which):
		_dice_ms = -1
		_dice_landed = true   # 화면을 바꿔 숨긴 게이지도 불꽃은 다시 보임
		_dice_text = false
		_dice.visible = false
		return
	if not _dice_landed:   # 휙 올라가며 (앞은 빠르게) 빨간 칸 앞에서 떨림
		var f := t / roll
		_dice.value = Feel.TURBO_SWEEP * (1.0 - pow(1.0 - f, 3.0)) + Feel.TURBO_SHAKE * f * sin(t * 70.0)
	elif roll <= 0.0:   # 움직임 줄이기: 결과만
		_dice.value = 1.0 if _dice_hit else 0.0
	elif _dice_hit:
		_dice.value = lerpf(Feel.TURBO_SWEEP, 1.0, clampf((t - roll) / Feel.TURBO_HIT_SECONDS, 0.0, 1.0))
	else:
		_dice.value = Feel.TURBO_SWEEP * (1.0 - clampf((t - roll) / Feel.DICE_HOLD_SECONDS, 0.0, 1.0))
	var px := float(zoom)
	var body := _truck_rect()
	var gs := TurboGauge.size_px()
	var at := to_view(Vector2(body.end.x, body.position.y) + Feel.TURBO_OFFSET - Vector2(0.0, gs.y))
	var box := area()
	_dice.px = px
	_dice.size = gs * px
	_dice.position = Vector2(clampf(at.x, box.position.x, box.end.x - _dice.size.x), clampf(at.y, box.position.y, box.end.y - _dice.size.y)).round()
	_dice.modulate.a = 1.0 - clampf((t - roll - Feel.DICE_HOLD_SECONDS) / Feel.DICE_FADE_SECONDS, 0.0, 1.0)
	_dice.visible = true
	_dice.queue_redraw()


## v11 U101 터보 게이지 그림 (캔버스 칸 px 배수): 반원 계기판 = 밝은 테·어두운 판 (정비소 계기판과 같은 색 COLOR_GAUGE_*), 오른쪽 끝 빨간 칸
## (TURBO_RED_FROM부터, 걸리면 불꽃 색), 눈금 세 개, 바늘 (value 0 = 왼쪽 → 1 = 오른쪽 끝)
class TurboGauge extends Control:
	var value := 0.0
	var hit := false
	var px := 1.0

	## 캔버스 칸 크기 (폭 TURBO_GAUGE_PX, 높이 = 반지름 + 2)
	static func size_px() -> Vector2:
		var w := float(Feel.TURBO_GAUGE_PX)
		return Vector2(w, w / 2.0 + 2.0)

	func _draw() -> void:
		var w := float(Feel.TURBO_GAUGE_PX)
		var c := Vector2(w / 2.0, w / 2.0 + 1.0) * px   # 반원 가운데 (아래쪽 가운데)
		var r := (w / 2.0 - 1.0) * px
		draw_colored_polygon(_fan(c, r + px, 0.0, 1.0), Feel.COLOR_GAUGE_ART_EDGE)
		draw_colored_polygon(_fan(c, r, 0.0, 1.0), Feel.COLOR_GAUGE_ART_SHINE)
		draw_colored_polygon(_fan(c, r - px, 0.0, 1.0), Feel.COLOR_GAUGE_FACE)
		draw_colored_polygon(_fan(c, r - px, Feel.TURBO_RED_FROM, 1.0), Feel.COLOR_TURBO_HIT if hit else Feel.COLOR_GAUGE_RED)
		draw_colored_polygon(_fan(c, r - 3.0 * px, 0.0, 1.0), Feel.COLOR_GAUGE_FACE)   # 빨간 칸은 테 쪽 띠만
		for k in [0.25, 0.5, 0.75]:   # 눈금
			var d := Vector2.from_angle(PI + PI * k)
			draw_line(c + d * (r - 3.0 * px), c + d * (r - px), Feel.COLOR_GAUGE_TICK, px)
		var v := Vector2.from_angle(PI + PI * clampf(value, 0.0, 1.0))
		draw_line(c, c + v * (r - 1.5 * px), Feel.COLOR_GAUGE_NEEDLE, maxf(1.0, px))
		draw_rect(Rect2(c - Vector2(px, px), Vector2(px, px) * 2.0), Feel.COLOR_GAUGE_ART_SHINE)   # 축

	## 가운데 c, 반지름 r 부채꼴 (바늘 값 a → b, 위쪽 반원)
	static func _fan(c: Vector2, r: float, a: float, b: float) -> PackedVector2Array:
		var pts := PackedVector2Array([c])
		var n := 16
		for i in n + 1:
			pts.append(c + Vector2.from_angle(PI + PI * lerpf(a, b, float(i) / n)) * r)
		return pts


## 보이는 트럭 위쪽에서 글자가 떠올랐다가 사라짐 (캔버스 밖으로는 안 나감). hold초는 또렷이 있다가 흐려짐 (U14),
## floor_y = 글자 아래 끝이 이보다 위에서 시작 (U14 주유: 말풍선 위. 캔버스 위 끝이 모자라면 캔버스 안이 먼저).
## v11 U93·U95 plate = 알림 줄과 같은 반투명 어두운 판 위 (바쁜 배경에서도 읽히게: "오버부스트!"·묶음)
func _float_text(text: String, font_size: int, color: Color, rise_px: float, seconds: float, hold := 0.0, floor_y := INF, plate := false) -> Label:
	var label := make_label(font_size, color)
	_set_font(label, font_size)
	if plate:
		label.add_theme_stylebox_override("normal", _dark_plate())
	label.text = text
	add_child(label)   # 트리에 넣은 뒤에 크기를 재야 글자 폭이 맞음
	label.reset_size()
	var rise := rise_px * text_scale
	var body := _truck_rect()
	var top := to_view(Vector2(body.get_center().x, body.position.y - Feel.PAYOUT_ABOVE_TRUCK))
	var box := area()
	var x := clampf(top.x - label.size.x / 2.0, box.position.x, maxf(box.position.x, box.end.x - label.size.x))
	var y := maxf(minf(top.y, floor_y) - label.size.y, box.position.y + rise)
	label.position = Vector2(x, y)
	label.set_meta(&"rise", rise)
	_payouts.append(label)
	var tw := label.create_tween()
	label.set_meta(&"tween", tw)   # 확인용 (check_v11: 시간을 멈춘 채 hold초 감아 봄)
	tw.set_parallel(true)
	tw.tween_property(label, "position:y", label.position.y - rise, seconds)
	tw.tween_property(label, "modulate:a", 0.0, seconds - hold).set_ease(Tween.EASE_IN).set_delay(hold)
	tw.chain().tween_callback(func():
		_payouts.erase(label)
		label.queue_free())
	return label


## v11 U93·U95 알림 줄과 같은 반투명 어두운 판 (글자 배수만큼 둥근 모서리·여백)
func _dark_plate() -> StyleBoxFlat:
	var dark := StyleBoxFlat.new()
	dark.bg_color = Feel.COLOR_NOTICE_BG
	dark.set_corner_radius_all(int(roundf(Feel.NOTICE_PAD.y * 2.0 * text_scale)))
	dark.content_margin_left = Feel.NOTICE_PAD.x * text_scale
	dark.content_margin_right = Feel.NOTICE_PAD.x * text_scale
	dark.content_margin_top = Feel.NOTICE_PAD.y * text_scale
	dark.content_margin_bottom = Feel.NOTICE_PAD.y * text_scale
	return dark


## 떠오르는 중인 글자 수 (확인용)
func payout_count() -> int:
	return _payouts.size()


## 떠오르는 중인 글자들 (확인용)
func payouts() -> Array[Label]:
	return _payouts


func _set_font(l: Label, base: int) -> void:
	l.add_theme_font_size_override("font_size", maxi(1, int(roundf(base * text_scale))))
	l.add_theme_constant_override("outline_size", maxi(1, int(roundf(Feel.TEXT_OUTLINE_SIZE * text_scale))))


## 글자를 커졌다 돌아오게 (engine_tab.gd 제목, 튜닝 등급 글자에도 씀)
## pivot: 어디를 기준으로 커지나 (0.5, 0.5 = 가운데, 0, 0.5 = 왼쪽 끝에서 오른쪽으로)
static func pop(c: Control, pivot := Vector2(0.5, 0.5), k := Feel.STAR_POP_SCALE,
		seconds := Feel.STAR_POP_DURATION) -> void:
	c.pivot_offset_ratio = pivot
	# 앞의 커지기가 아직 돌고 있으면 멈춤 (두 개가 같은 크기를 서로 바꾸며 싸우지 않게: 연달아 등급업 등)
	var old: Tween = c.get_meta(&"pop_tween") if c.has_meta(&"pop_tween") else null
	if old != null and old.is_valid():
		old.kill()
	c.scale = Vector2.ONE * k
	var tw := c.create_tween().set_ignore_time_scale(true)
	tw.tween_property(c, "scale", Vector2.ONE, seconds) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	c.set_meta(&"pop_tween", tw)


## 글자 (그림 위에서도 읽히게 테두리를 두름)
static func make_label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", Feel.TEXT_OUTLINE_SIZE)
	l.add_theme_color_override("font_outline_color", Feel.COLOR_TEXT_OUTLINE)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
