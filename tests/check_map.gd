## v11 U28 지도 완료 기준 (docs/PROTOTYPE_V11.md "지도 > U28"). 진짜 게임 화면(main.tscn)에 진짜 클릭 (지도 칸 씰도 진짜 마우스 누름·움직임).
## 창업·1위·장거리 의뢰는 준비로만. 지도 값은 계산 쪽 Company.map_list·view_map 그대로 비교
## ① [지도] 버튼: 큰 화면 운전·마을에만 (가게·작은 창 없음), [설정] 왼쪽·캔버스 안·위 버튼과 안 겹침
## ② [지도] → 지도 창 (할 일 "지도 열어 보기" 값 1): 제목·지도 칸 (480 × 배수, 그림이 없으면 도형)·씰 4개 (시골·주택가·도시·구름, 서로 안 겹침), 처음만 말풍선 (설정 파일), [닫기]·Esc, 2·3·5배 캔버스 안.
##    그림이 있으면 1:1 (world_map 480×270 = 지도 칸, 씰 32×32 = 반지름 × 2, seal_here 16×16).
##    U30 지도 창 크게: 지도 칸 = 큰 화면 캔버스 전체 (480×270 × 캔버스 정수배 그대로 = 그림·씰 1:1), 제목·말풍선 띠와 조건 줄·[닫기] 띠가 캔버스 안,
##    처음 말풍선 글이 잘리지 않음 (줄이 다 보임), 2·3·5배에서도
## ③ 새 게임: 시골 열림·보는 동네 (트럭), 주택가 자물쇠 → 누르면 v11 U61 "주택가 / 시골 1위 하면 열려요 (지금 N위)" (C34), 시골 1위 뒤엔
##    "대리점을 차리면 열려요 (N원 / M원)" + 돈 막대, [여기로 가기] 없음,
##    도시 자물쇠 → "도시: 주택가 1위가 되면 열려요", 구름 → "다음 지역은 준비 중이에요", 씰에 마우스만 올려도 같은 줄
## ④ 창업 (주택가 열림) → 보는 동네 자동으로 주택가 → 시골 [여기로 가기] → 보는 동네 시골·창 닫힘·운전 화면·저장 파일에도 시골, 운전 장면 노선 town
##    (U30: 깔려 있던 주택가 조각도 바로 시골로 = 옆 화면 구간이 다 town) (보기만: 시간당 수입 글·순위 그대로),
##    도시 자물쇠 줄 "도시: 주택가 1위 (지금 N위)"
## ⑤ 장거리 의뢰 바퀴는 보는 동네가 시골이어도 의뢰 지역 맵 (의뢰가 먼저)
## U32 (다듬기 1): 조건·이름·[여기로 가기]는 아래 줄이 아니라 씰 바로 옆 말풍선 (③④에서 씰마다: 씰 옆 꼬리 길이 안, 씰 높이에 걸침, 캔버스 안,
##    구름은 오른쪽에 자리가 없어 왼쪽), 아래 띠는 [닫기]만, 빈 곳을 누르면 말풍선 닫힘.
##    [여기로 가기]는 사람 클릭으로 (씰에 올리기만 → 말풍선 버튼으로 옮김 → 누르고 몇 프레임 뒤 뗌: 예전엔 매 프레임 버튼을 껐다 켜서 이게 먹통) →
##    창 닫힘·시골 그림·알림 "시골로 왔어요 (보기만 바뀜)"
## ⑥ en 지도 글에 한글·키 없음
## ⑧ U36 트럭마다 보이는 동네 (Company.truck_view_map·set_truck_view_map. C25 껍데기면 2호차 바꾸기는 [보류]): 2호차를 들이면 큰 운전 화면 위쪽 탈것 고르기 (v11 U63) 줄 "내 트럭 +12" "2호차 +5",
##    2호차 줄 진짜 클릭 → 그 트럭 동네 그림, 지도 = 지금 트럭 (트럭 표시 2개), 시골 말풍선 [2호차를 시골로] 사람 클릭 → 2호차만 시골 (내 트럭 그대로)·
##    운전 장면 시골·알림 "2호차가 시골로 갔어요 (보기만 바뀜)", 내 트럭 줄 → 내 트럭 동네 그림, 지도의 "지금 여기예요"도 내 트럭 기준
## ⑦ 진짜 그림 (그림 지시 12, --import 뒤): world_map 480×270·씰 5개 32×32·seal_here 16×16이 텍스처로 읽히고 지도 창이 그 그림으로 그림 (도형 아님),
##    씰·트럭 자리 = 그림 담당 확인 그림 _reports/pixel12_map.png (3배, 위 = 처음 상태, 아래 = 다 열림): 씰 그림 칸을 ±4칸 옮겨 가며 가장 잘 맞는 곳이
##    feel.gd 자리 그대로 (옮김 0), 지도 그림도 같은 그림. 확인 그림이 없으면 (프로젝트 바깥) 자리 부분만 [보류]
## ⑨ U65 보는 동네만 바꿔도 옆 화면 땅이 초당 흐르는 칸이 같음 (이상 땅 ±5%, 문·물류센터에 맞춘 그린 땅은 동네마다 자기 이상 땅의 ±SIDE_LEG_FIT, v11 U78·U79):
##    창업 뒤 (돈 버는 노선 주택가) 내 트럭, 같은 바퀴 시계 구간을 주택가로 보기·시골로 보기 두 번. 그림은 보는 동네 것 (옆 화면 노선 city / town). 두 동네 다 문에 맞춰 선 곳은 문이 트럭 옆 (±2칸), 선 곳 수 같음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_map.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Company = preload("res://scripts/core/company.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_map.json"
const TEST_SETTINGS := "user://test_map_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }
const VIEW_STEP := 0.1      ## ⑨ 바퀴 시계를 한 프레임에 넘기는 게임 초
const VIEW_SECONDS := 30.0  ## ⑨ 잴 구간 (게임 초, 바퀴가 짧으면 바퀴 끝 전까지)
const VIEW_TOL := 0.05      ## ⑨ 두 동네 흐름 빠르기 차이 한도

var m: Node
var checks := 0
var fails := 0
var en_texts := []
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	m = await _launch()

	await _button()
	_report("① [지도] 버튼: 큰 화면 운전·마을에만, [설정] 왼쪽·캔버스 안·위 버튼과 안 겹침")
	await _dialog()
	_report("② 지도 창 (할 일 map_open): 제목·지도 칸·씰 4개, 처음만 말풍선, [닫기]·Esc, 2·3·5배 캔버스 안")
	await _locked()
	_report("③ 새 게임: 시골 보는 중 (트럭), 주택가 조건 줄 + 돈 막대·[여기로 가기] 없음, 도시 조건, 구름 준비 중, 올리기만 해도 같은 줄")
	await _revisit()
	_report("④ 창업 → 보는 동네 주택가 (자동) → 시골 [여기로 가기] → 보기만 시골 (저장에도, 노선 town, 시간당·순위 그대로), 도시 조건 '지금 N위'")
	await _view_speed()
	_report("⑨ U65 보는 동네만 바꿔도 옆 화면 땅이 초당 흐르는 칸 같음 (±5%), 그림은 보는 동네, 문에 맞춘 곳은 문이 트럭 옆, 선 곳 수 같음")
	await _long_first()
	_report("⑤ 장거리 의뢰 바퀴는 보는 동네가 시골이어도 의뢰 지역 맵")
	await _trucks()
	_report("⑧ U36 트럭마다 보이는 동네: 탈것 고르기 '내 트럭 +12'·'2호차 +5', 2호차 → 그 동네 그림, 지도 [2호차를 시골로] → 2호차만·알림, 내 트럭 → 내 동네")
	await _en()
	var bad := en_texts.filter(func(x): return _untranslated(String(x)))
	_check(bad.is_empty() and en_texts.size() >= 8, "en 글자 %d개 중 한글·키 %s" % [en_texts.size(), bad])
	print("    en: %s" % [en_texts])
	_report("⑥ en 지도 글에 한글·키 없음")
	await _real_art()
	_report("⑦ 진짜 그림: world_map·씰이 읽히고 지도 창이 그 그림으로, 씰·트럭 자리 = _reports/pixel12_map.png")

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	main.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	return main


# ---------------- ⑨ ----------------

## U65 같은 바퀴 시계 구간 [c0, c0 + w]을 보는 동네만 바꿔 두 번: 게임 시간은 멈춘 채 바퀴 시계를 VIEW_STEP초씩 넘김 (main이 매 프레임 진행도를 넣음).
## 초당 칸 = (끝 땅 − 처음 땅) ÷ w, 이상 땅 (side.ideal = 진행 × 구간 길이)·그린 땅 (side.travel = 문에 맞춘 계획) 둘 다
func _view_speed() -> void:
	var b = m.balance
	var s = m.state
	var side = m.town.side
	if side == null:
		print("[보류] ⑨ 옆 화면이 아님 (drive_view %s)" % m.drive_view)
		return
	await _drive()
	var tk = s.truck(0)
	var keep_clock: float = tk.lap_clock
	var keep_view: String = Company.truck_view_map(s, 0)
	var lap: float = Trip.lap_seconds(b, s, 0)
	var c0 := 0.0
	tk.lap_clock = c0
	while c0 < lap and Trip.phase(b, s, 0) != "drive":   # 짐 싣기 끝 = 처음 달리는 때
		c0 += VIEW_STEP
		tk.lap_clock = c0
	var w := minf(VIEW_SECONDS, lap - c0 - 1.0)
	var rows := {}
	for view: String in ["suburb", "rural"]:
		Company.set_truck_view_map(s, 0, view)
		tk.lap_clock = c0
		await _frames(3)   # 동네·시계가 바뀐 첫 프레임은 그 자리에서 다시 계획 (땅 안 더함)
		var i0: float = side.ideal
		var t0: float = side.travel
		var stops := 0
		var at_door := 0
		var door_bad := []
		var was := Trip.phase(b, s, 0)
		var c := c0
		while c < c0 + w - 0.0001:
			c = minf(c + VIEW_STEP, c0 + w)
			tk.lap_clock = c
			await _frames(1)
			var ph := Trip.phase(b, s, 0)
			var gap: bool = side.section(floori((floorf(side.travel * side._layer("row")[1]) + side.door_x()) / 480.0))[1]
			if ph == "stop" and was != "stop" and not gap:
				stops += 1
				var near := _nearest_door(side)
				if side.last_stop.size() > 5 and side.last_stop[5]:   # 문에 맞춘 계획이면 문이 트럭 옆
					if absf(near - side.door_x()) <= 2.0:
						at_door += 1
					else:
						door_bad.append("%.1f초: 트럭 옆 %.1f 문 %.1f" % [c, side.door_x(), near])
			was = ph
		rows[view] = { "ideal": (side.ideal - i0) / w, "travel": (side.travel - t0) / w, "leg": side.leg_len, "route": side.route_now,
				"stops": stops, "at_door": at_door, "door_bad": door_bad }
	var a: Dictionary = rows["suburb"]
	var r: Dictionary = rows["rural"]
	print("    ⑨ 돈 버는 노선 '%s', 바퀴 %.1f초 중 %.1f~%.1f초: 주택가로 보기 %s / 시골로 보기 %s" % [Trip.route_id(s, 0, b), lap, c0, c0 + w, a, r])
	_check(Trip.route_id(s, 0, b) == "city" and a["route"] == "city" and r["route"] == "town",
			"준비: 돈 버는 노선 '%s' (기대 city), 옆 화면 그림 주택가 '%s' 시골 '%s'" % [Trip.route_id(s, 0, b), a["route"], r["route"]])
	# 흐름 빠르기 자체 (이상 땅)는 두 동네가 ±VIEW_TOL
	_check(a["ideal"] > 0.0 and absf(r["ideal"] / a["ideal"] - 1.0) <= VIEW_TOL,
			"초당 흐르는 칸 (ideal): 주택가로 보기 %.2f, 시골로 보기 %.2f (%.0f%%, 한도 ±%.0f%%)" % [a["ideal"], r["ideal"], (r["ideal"] / maxf(a["ideal"], 0.0001) - 1.0) * 100.0, VIEW_TOL * 100.0])
	# v11 U78·U79: 그린 땅(travel)은 서는 곳 문·바퀴 끝 물류센터 셔터에 맞추느라 구간마다 이상 땅의 ±SIDE_LEG_FIT까지 늘고 줄어 (보는 동네 집 줄 조각에 맞춰져서) 동네마다 다름
	# → 동네마다 자기 이상 땅의 ±SIDE_LEG_FIT (두 동네끼리 견주면 오차가 겹쳐 −14% vs +2% = −16%가 나옴)
	for v: Dictionary in [a, r]:
		_check(v["ideal"] > 0.0 and absf(v["travel"] / v["ideal"] - 1.0) <= Feel.SIDE_LEG_FIT + 0.005,
				"초당 흐르는 칸 (travel, %s로 보기): 그린 땅 %.2f, 이상 땅 %.2f (%.0f%%, 한도 ±%.0f%%)" % [v["route"], v["travel"], v["ideal"], (v["travel"] / v["ideal"] - 1.0) * 100.0, Feel.SIDE_LEG_FIT * 100.0])
	# 문에 맞춘 계획이면 문이 트럭 옆 (주택가 노선은 서는 곳이 촘촘해 (구간 68칸) 문 사이보다 짧아서 주택가로 볼 때도 문 앞에 서는 곳이 드묾 → 몇 곳인지는 찍기만)
	_check(a["door_bad"].is_empty() and r["door_bad"].is_empty() and r["stops"] == a["stops"] and r["stops"] > 0,
			"문에 맞춘 곳 어긋남: 주택가로 보기 %s, 시골로 보기 %s (마을에서 선 곳 %d / %d)" % [a["door_bad"], r["door_bad"], a["stops"], r["stops"]])
	Company.set_truck_view_map(s, 0, keep_view)
	tk.lap_clock = keep_clock
	await _frames(3)


## 화면 속 문 중 트럭 옆(door_x)에 가장 가까운 x (없으면 −1000)
func _nearest_door(side) -> float:
	var best := -1000.0
	for d: Vector2 in side.doors_shown:
		if absf(d.x - side.door_x()) < absf(best - side.door_x()):
			best = d.x
	return best


# ---------------- ① ----------------

func _button() -> void:
	var mb: Button = m.map_button
	_check(m.screen.mode == ScreenMode.Mode.SMALL and not mb.is_visible_in_tree(), "작은 창에 [지도]가 보임")
	await _drive()
	_check(not mb.is_visible_in_tree(), "U41 새 게임 (갈 동네 하나, 할 일이 지도 차례 아님)인데 [지도]가 보임")
	while m.state.quest_index < m.balance.quests.size() and m.balance.quests[m.state.quest_index]["id"] != "map_open":   # U41 할 일이 지도 차례 → [지도] 나타남
		m.state.quest_index += 1
	await _frames(2)
	await create_timer(Feel.STAR_POP_DURATION + 0.1, true, false, true).timeout   # 처음 보일 때 톡이 끝난 뒤 자리를 잼
	_check(m.unlock_pops.has("map"), "U41 [지도]가 나타날 때 톡이 없음 %s" % [m.unlock_pops])
	var r := mb.get_global_rect()
	_check(mb.is_visible_in_tree() and mb.text == "지도" and m.canvas_rect.encloses(r) and r.end.x <= m.settings_button.get_global_rect().position.x
			and not r.intersects(m.settings_button.get_global_rect()) and not r.intersects(m.small_button.get_global_rect()),
			"운전 화면 [지도] %s '%s' %s / [설정] %s" % [mb.is_visible_in_tree(), mb.text, r, m.settings_button.get_global_rect()])
	for icon in [m.town.letter_button, m.town.rush_button, m.town.box_button]:
		if icon.is_visible_in_tree() and icon.get_global_rect().intersects(r):
			_check(false, "[지도]가 아이콘 %s와 겹침" % icon.kind)
	await Walk.to_village(self, m)
	_check(mb.is_visible_in_tree(), "마을에 [지도]가 없음")
	await Walk.open_building(self, m, "depot")
	_check(not mb.is_visible_in_tree(), "가게에 [지도]가 보임")


# ---------------- ② ----------------

func _dialog() -> void:
	var d = m.map_dialog
	await _drive()
	_click(m.map_button.get_global_rect().get_center())
	await _frames(3)
	_check(d.visible and d._title.text == "지도" and d.hint.visible and d.hint.text == "도장에 마우스를 올리면 바로 옆에 설명이 떠요. 연 동네는 언제든 다시 갈 수 있어요."
			and d.map.size.x > 0.0 and is_equal_approx(d.map.size.x / d.map.size.y, Feel.MAP_CANVAS.x / Feel.MAP_CANVAS.y) and not d.bubble.visible,
			"지도 창 %s '%s' 말풍선 %s '%s' 칸 %s 씰 말풍선 %s" % [d.visible, d._title.text, d.hint.visible, d.hint.text, d.map.size, d.bubble.visible])
	_check(Quest.value_of(m.state, { "kind": "map_open" }) == 1, "지도를 열었는데 할 일 '지도 열어 보기' 값 %d" % Quest.value_of(m.state, { "kind": "map_open" }))
	_full_map(d, "3배")
	for id: String in Feel.MAP_SEALS:
		_check(d.map.get_global_rect().has_point(d.seal_global(id)), "씰 %s가 지도 칸 밖" % id)
		for other: String in Feel.MAP_SEALS:
			if other != id and Feel.MAP_SEALS[id].distance_to(Feel.MAP_SEALS[other]) <= Feel.MAP_SEAL_RADIUS * 2.0:
				_check(false, "씰 %s·%s가 겹침" % [id, other])
	var art: Texture2D = d._art(Feel.MAP_ART)
	var seal: Texture2D = d._art(Feel.MAP_SEAL_DIR + "seal_rural.png")
	var here: Texture2D = d._art(Feel.MAP_SEAL_DIR + "seal_here.png")
	_check((art == null or Vector2(art.get_size()) == Feel.MAP_CANVAS) and (seal == null or Vector2(seal.get_size()) == Vector2.ONE * Feel.MAP_SEAL_RADIUS * 2.0)
			and (here == null or Vector2(here.get_size()) == Feel.MAP_HERE_SIZE),
			"그림이 1:1이 아님: 지도 %s 씰 %s 트럭 %s" % [art.get_size() if art else null, seal.get_size() if seal else null, here.get_size() if here else null])
	print("    그림: 지도 %s, 씰 %s, 트럭 %s (없으면 도형)" % [art != null, seal != null, here != null])
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		_check(d.visible and m.canvas_rect.encloses(d.get_global_rect()), "지도 창 %d배 %s 캔버스 %s" % [k, d.get_global_rect(), m.canvas_rect])
		_full_map(d, "%d배" % k)
	root.size = BIG_SIZE
	await _frames(2)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(not d.visible and m.view == m.View.DRIVE, "Esc 뒤 창 %s 화면 %s" % [d.visible, m.view])
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_check(d.visible and not d.hint.visible, "두 번째 열 때도 말풍선 (%s)" % d.hint.visible)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not d.visible, "[닫기] 뒤에도 창이 보임")


## U30: 지도 칸 = 캔버스 전체 1:1 (정수배), 띠·버튼·말풍선이 캔버스 안, 말풍선 줄이 다 보임
func _full_map(d, at: String) -> void:
	var mr: Rect2 = d.map.get_global_rect()
	var k: int = m.canvas_scale
	_check(mr.position.is_equal_approx(m.canvas_rect.position) and mr.size.is_equal_approx(Feel.MAP_CANVAS * k) and is_equal_approx(d._k(), float(k)),
			"%s 지도 칸 %s ≠ 캔버스 %s (배수 %s, 캔버스 %d배)" % [at, mr, m.canvas_rect, d._k(), k])
	for c: Control in [d._top, d._bottom, d.close_button]:
		_check(m.canvas_rect.encloses(c.get_global_rect()), "%s %s %s가 캔버스 밖" % [at, c.name, c.get_global_rect()])
	_check(d._bottom.get_children() == [d.close_button], "%s 아래 띠에 [닫기] 말고 %s" % [at, d._bottom.get_children()])   # U32
	var top: Rect2 = d._top.get_global_rect()   # 왼쪽 위 띠는 글 높이만큼 (지도를 덮지 않게: 캔버스 높이의 1/3 아래)
	_check(top.size.y <= m.canvas_rect.size.y / 3.0 and top.end.x <= m.canvas_rect.position.x + m.canvas_rect.size.x * 0.7,
			"%s 왼쪽 위 띠가 큼 %s (캔버스 %s)" % [at, top, m.canvas_rect])
	if d.hint.visible:
		_check(d.hint.get_visible_line_count() >= d.hint.get_line_count() and m.canvas_rect.encloses(d.hint.get_global_rect()),
				"%s 말풍선 잘림: 줄 %d 중 %d 보임, %s" % [at, d.hint.get_line_count(), d.hint.get_visible_line_count(), d.hint.get_global_rect()])


# ---------------- ③ ----------------

func _locked() -> void:
	var b = m.balance
	var s = m.state
	var d = m.map_dialog
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_check(d.entry("rural").get("viewing", false) and d.entry("rural").get("unlocked", false) and not d.entry("suburb").get("unlocked", true), "처음 목록 %s" % [d.entries])
	_click(d.seal_global("suburb"))
	await _frames(2)
	var want := "주택가\n시골 1위 하면 열려요 (지금 %d위)" % Company.rank(b, s)   # v11 U61 시골 1위 전 (C34 rank1)
	_check(d.picked == "suburb" and d.info.text == want and not d.bar.is_visible_in_tree() and not d.go_button.visible,
			"주택가 '%s' (기대 '%s') 막대 %s [여기로 가기] %s" % [d.info.text, want, d.bar.visible, d.go_button.visible])
	_bubble_ok(d, "suburb")
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: 시골 1위 뒤 → 대리점 돈 막대
	await _frames(2)
	_click(d.seal_global("suburb"))
	await _frames(2)
	var want_money := "주택가\n대리점을 차리면 열려요\n(%s / %s)" % [Fmt.money(s.money), Fmt.money(Company.agency_price(b))]
	_check(d.info.text == want_money and d.bar.is_visible_in_tree() and is_equal_approx(d.bar.value, minf(s.money, Company.agency_price(b))) and not d.go_button.visible,
			"시골 1위 뒤 주택가 '%s' (기대 '%s') 막대 %s %s" % [d.info.text, want_money, d.bar.visible, d.bar.value])
	s.chapter_firsts.erase(1)
	await _frames(2)
	_click(d.seal_global("downtown"))
	await _frames(2)
	_check(d.info.text == "도시\n주택가 1위 하면 열려요" and not d.bar.visible and not d.go_button.visible, "도시 '%s'" % d.info.text)
	_bubble_ok(d, "downtown")
	_click(d.seal_global("unknown"))
	await _frames(2)
	_check(d.info.text == "아직 알 수 없는 곳" and not d.go_button.visible, "구름 '%s'" % d.info.text)
	_bubble_ok(d, "unknown")
	_click(d.map.get_global_rect().position + Vector2(60, 200) * d._k())   # 빈 곳 → 닫힘
	await _frames(2)
	_check(not d.bubble.visible and d.picked == "", "빈 곳을 눌렀는데 말풍선 %s ('%s')" % [d.bubble.visible, d.picked])
	_move(d.seal_global("suburb"))   # 마우스만 올려도
	await _frames(2)
	_check(d.hovered == "suburb" and d.info.text == want, "올렸을 때 '%s'" % d.info.text)
	_bubble_ok(d, "suburb")
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ④ ----------------

func _revisit() -> void:
	var b = m.balance
	var s = m.state
	var d = m.map_dialog
	s.money = Company.agency_price(b)   # 준비: 창업 (클릭은 check_chapter)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(b, s)
	await _frames(3)
	await create_timer(Feel.POWER_ROLL_SECONDS + 0.1, true, false, true).timeout   # v11 U83 창업으로 회사 합이 오르면 드르륵 (벽시계) → 다 오른 뒤 글
	var hourly_text: String = m.town._hourly_label.text
	var hourly_all: int = m.company_hourly()
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_check(d.entry("suburb").get("viewing", false) and d.entry("suburb").get("current", false), "창업 뒤 보는 동네가 주택가가 아님 %s" % [d.entries])
	_check(not d.bubble.visible, "창업 뒤 처음부터 말풍선 '%s'" % d.info.text)
	_click(d.seal_global("downtown"))
	await _frames(2)
	var rank := Company.rank(b, s)
	_check(d.info.text == "도시\n주택가 1위 하면 열려요 (지금 %d위)" % rank, "도시 '%s' (지금 %d위)" % [d.info.text, rank])
	_bubble_ok(d, "downtown")
	_move(d.seal_global("rural"))   # 올리기만 (사람이 하듯)
	await _frames(2)
	_check(d.info.text == "시골\n보기만 바뀌어요 (돈·순위는 그대로)" and d.go_button.is_visible_in_tree() and d.go_button.text == "여기로 가기"
			and d.bubble.get_global_rect().encloses(d.go_button.get_global_rect()), "시골 '%s' [%s] %s" % [d.info.text, d.go_button.text, d.go_button.visible])
	_bubble_ok(d, "rural")
	Save.delete_file(TEST_SAVE)
	var log0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	await _click_held(d.go_button.get_global_rect().get_center())   # 말풍선 버튼으로 옮겨 누르고 몇 프레임 뒤 뗌
	await _frames(3)
	var notes: Array = (m.town.notices_shown + m.town._notice_queue).slice(log0)
	_check(notes.has("시골로 왔어요 (보기만 바뀜)"), "[여기로 가기] 뒤 알림 %s" % [notes])
	var side = m.town.side
	_check(not d.visible and m.view == m.View.DRIVE and Company.view_map(s) == "rural" and m.town.picture.route == "town"
			and (side == null or (side.route_now == "town" and side.segs.all(func(sg): return sg[1] == "town"))) and Trip.route_id(s, 0, b) == "city",
			"[여기로 가기] 뒤 창 %s 화면 %s 보는 동네 '%s' 맵 '%s' 옆 화면 '%s' (돈 버는 노선 '%s')" % [d.visible, m.view, Company.view_map(s), m.town.picture.route,
			side.route_now if side else "-", Trip.route_id(s, 0, b)])
	var saved := Save.read_file(TEST_SAVE, b)
	_check(saved["status"] == Save.Status.OK and saved["state"].view_map == "rural", "[여기로 가기] 뒤 저장 파일 %s 보는 동네 '%s'" % [
			saved["status"], saved["state"].view_map if saved["state"] else "-"])
	_check(m.town._hourly_label.text == hourly_text and m.company_hourly() == hourly_all and m.town._rank_label.text.contains("%d" % rank),
			"보기만인데 글이 바뀜: 시간당 '%s' → '%s' (회사 합 %d → %d), 순위 '%s'" % [hourly_text, m.town._hourly_label.text, hourly_all, m.company_hourly(), m.town._rank_label.text])
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_click(d.seal_global("rural"))
	await _frames(2)
	_check(d.entry("rural").get("viewing", false) and d.info.text == "시골\n지금 여기예요" and not d.go_button.visible and d.bubble.visible, "다시 연 시골 '%s'" % d.info.text)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ⑤ ----------------

func _long_first() -> void:
	var b = m.balance
	var s = m.state
	s.truck(0).star = b.routes["long"]["unlock_star"]   # 준비: 장거리 의뢰 열림
	await _frames(2)
	_check(await Walk.take_long(self, m), "의뢰를 못 받음")
	s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0)   # 준비: 이번 바퀴를 끝냄 → 장거리
	Trip.advance(s, b, 0, 0.001, m.rng)
	await _frames(3)
	var key: String = Feel.SIDE_LONG_JOBS.get(LongJob.job_id(s), "long")
	var side = m.town.side
	_check(Company.view_map(s) == "rural" and m.town.picture.route == "long" and (side == null or side.route_now == key),
			"의뢰 바퀴: 보는 동네 '%s' 맵 '%s' 옆 화면 '%s' (기대 '%s')" % [Company.view_map(s), m.town.picture.route, side.route_now if side else "-", key])
	LongJob.fail(s, b, "leave")   # 되돌림
	s.take_events()


# ---------------- ⑧ U36 ----------------

func _trucks() -> void:
	var b = m.balance
	var s = m.state
	var d = m.map_dialog
	var town = m.town
	s.money = 1000000000000
	_check(Company.buy_helper(b, s), "준비: 2호차를 못 들임")
	s.truck(0).star = 12
	s.truck(1).star = 5
	Company.set_truck_view_map(s, 0, "suburb")   # 준비: 내 트럭은 주택가
	await _drive()
	await _frames(3)
	var tabs: Array = Walk.vehicle_names(m)
	_check(tabs == ["내 트럭 +12", "2호차 +5"] and m.picker.button.is_visible_in_tree() and m.picker.button.text == "내 트럭 +12", "탈것 고르기 %s '%s'" % [tabs, m.picker.button.text])
	await Walk.pick_vehicle(self, m, 1)
	await _frames(1)
	_check(town.view_truck == 1 and town.picture.route == Feel.MAP_VIEW_ROUTES[Company.truck_view_map(s, 1)],
			"2호차 고르기: 보는 트럭 %d 그림 '%s' (2호차 동네 '%s')" % [town.view_truck, town.picture.route, Company.truck_view_map(s, 1)])
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	var shown_nums: Array = d.nums.filter(func(l): return l.visible).map(func(l): return l.text)
	print("    트럭 번호: %s" % [d.nums.map(func(l): return [l.text, l.get_global_rect(), l.get_theme_font_size("font_size"), l.is_visible_in_tree(), l.get_parent().name])])
	_check(d.truck == 1 and d.truck_maps.size() == 2 and d.truck_marks().size() == 2 and shown_nums == ["1", "2"]
			and d.nums.all(func(l): return not l.visible or d.map.get_global_rect().encloses(l.get_global_rect())),
			"지도 트럭 %d 동네 %s 표시 %s 번호 %s" % [d.truck, d.truck_maps, d.truck_marks(), shown_nums])
	_move(d.seal_global("rural"))
	await _frames(2)
	_check(d.go_button.is_visible_in_tree() and d.go_button.text == "2호차를 시골로", "2호차 말풍선 버튼 '%s' %s" % [d.go_button.text, d.go_button.visible])
	if not Company.set_truck_view_map(s, 1, Company.truck_view_map(s, 1)):   # C25 껍데기: 보조 트럭 동네는 아직 못 바꿈 (그대로 두는 같은 값으로 물어봄)
		print("[보류] ⑧ 2호차 동네 바꾸기: C25 껍데기 (보조 트럭은 계산 다음 커밋). 탭·지도 트럭 표시·버튼 글까지만")
		_click(d.close_button.get_global_rect().get_center())
		await _frames(2)
		return
	var log0: int = town.notices_shown.size() + town._notice_queue.size()
	await _click_held(d.go_button.get_global_rect().get_center())
	await _frames(3)
	var notes: Array = (town.notices_shown + town._notice_queue).slice(log0)
	_check(not d.visible and Company.truck_view_map(s, 1) == "rural" and Company.truck_view_map(s, 0) == "suburb" and town.picture.route == "town"
			and notes.has("2호차가 시골로 갔어요 (보기만 바뀜)"),
			"[2호차를 시골로] 뒤 창 %s 동네 %s/%s 그림 '%s' 알림 %s" % [d.visible, Company.truck_view_map(s, 0), Company.truck_view_map(s, 1), town.picture.route, notes])
	await Walk.pick_vehicle(self, m, 0)
	await _frames(1)
	var want0 := "long" if Trip.route_id(s, 0, b) == "long" else "city"   # 장거리 바퀴면 의뢰 지역이 먼저 (⑤에서 연 장거리)
	_check(town.view_truck == 0 and town.picture.route == want0, "내 트럭 고르기: 보는 트럭 %d 그림 '%s' (기대 '%s')" % [town.view_truck, town.picture.route, want0])
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_move(d.seal_global("suburb"))
	await _frames(2)
	_check(d.truck == 0 and d.info.text == "주택가\n지금 여기예요" and not d.go_button.visible, "내 트럭 지도 주택가 '%s'" % d.info.text)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ⑥ ----------------

func _en() -> void:
	TranslationServer.set_locale("en")
	await _frames(2)
	var d = m.map_dialog
	await _drive()
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	en_texts.append_array([m.map_button.text, d._title.text, d.hint.text, d.info.text, d.close_button.text])
	for id: String in ["suburb", "downtown", "unknown", "rural"]:
		_click(d.seal_global(id))
		await _frames(2)
		en_texts.append(d.info.text)
	en_texts.append(d.go_button.text)
	en_texts.append(tr("NOTICE_MAP_GO") % tr("CHAPTER_RURAL"))
	en_texts.append(tr("NOTICE_MAP_GO_TRUCK") % [tr("TRUCK_TAB_HELPER") % 2, tr("CHAPTER_RURAL")])
	en_texts.append(tr("MAP_GO_TRUCK") % [tr("TRUCK_TAB_HELPER") % 2, tr("CHAPTER_RURAL")])
	en_texts.append_array(Walk.vehicle_names(m) + [m.picker.button.text])   # v11 U63 탈것 고르기
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	TranslationServer.set_locale("ko")


# ---------------- ⑦ ----------------

const REF_IMAGE := "../_reports/pixel12_map.png"   ## 프로젝트 폴더 기준 (그림 담당 확인 그림, 3배)
const REF_ZOOM := 3
const REF_GAP := 24                                 ## 위 그림과 아래 그림 사이 (build_map.lua)
const REF_SEARCH := 4                               ## 씰 자리를 ±몇 칸까지 옮겨 보나

func _real_art() -> void:
	var d = m.map_dialog
	var paths := [Feel.MAP_ART]
	var sizes := [Feel.MAP_CANVAS]
	for key: String in ["rural", "suburb", "downtown", "locked", "unknown"]:
		paths.append(Feel.MAP_SEAL_DIR + "seal_" + key + ".png")
		sizes.append(Vector2.ONE * Feel.MAP_SEAL_RADIUS * 2.0)
	paths.append(Feel.MAP_SEAL_DIR + "seal_here.png")
	sizes.append(Feel.MAP_HERE_SIZE)
	for i in paths.size():
		var t := load(paths[i]) as Texture2D if ResourceLoader.exists(paths[i]) else null
		_check(t != null and Vector2(t.get_size()) == sizes[i], "%s 텍스처 %s (기대 %s)" % [paths[i], t.get_size() if t else "없음", sizes[i]])
	# 지도 창이 실제로 그 그림으로 그렸나 (그린 그림은 d._tex에 남음): 지금 상태 = 시골·주택가 열림, 도시 자물쇠, 구름, 트럭
	d._tex.clear()
	await _drive()
	_click(m.map_button.get_global_rect().get_center())
	await _frames(3)
	for key: String in ["rural", "suburb", "locked", "unknown", "here"]:
		var path: String = Feel.MAP_SEAL_DIR + "seal_" + key + ".png"
		_check(d._tex.get(path) != null, "지도 창이 %s를 안 그림 (그린 것 %s)" % [path, d._tex.keys()])
	_check(d._tex.get(Feel.MAP_ART) != null, "지도 창이 world_map을 안 그림 (도형?)")
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	# 자리: 확인 그림과 비교
	var ref_path := ProjectSettings.globalize_path("res://").path_join(REF_IMAGE).simplify_path()
	if not FileAccess.file_exists(ref_path):
		print("[보류] ⑦ 자리 — 확인 그림 %s 없음" % ref_path)
		return
	var ref := Image.load_from_file(ref_path)
	var panel_b := int(Feel.MAP_CANVAS.y) * REF_ZOOM + REF_GAP
	var here_tl: Vector2 = Feel.MAP_SEALS["rural"] + Vector2(-Feel.MAP_HERE_SIZE.x / 2.0, -Feel.MAP_SEAL_RADIUS - Feel.MAP_HERE_SIZE.y + Feel.MAP_HERE_LIFT)
	var r := Vector2.ONE * Feel.MAP_SEAL_RADIUS
	var spots := [   # [확인 그림 위·아래, 그림 이름, 왼쪽 위 (지도 칸)]
		[0, "rural", Feel.MAP_SEALS["rural"] - r], [0, "locked", Feel.MAP_SEALS["suburb"] - r], [0, "locked", Feel.MAP_SEALS["downtown"] - r],
		[0, "unknown", Feel.MAP_SEALS["unknown"] - r], [0, "here", here_tl],
		[panel_b, "suburb", Feel.MAP_SEALS["suburb"] - r], [panel_b, "downtown", Feel.MAP_SEALS["downtown"] - r], [panel_b, "here", here_tl]]
	var found := []
	for sp: Array in spots:
		var img := Image.load_from_file(ProjectSettings.globalize_path(Feel.MAP_SEAL_DIR + "seal_" + sp[1] + ".png"))
		var best := Vector2i.ZERO
		var best_diff := INF
		for dy in range(-REF_SEARCH, REF_SEARCH + 1):
			for dx in range(-REF_SEARCH, REF_SEARCH + 1):
				var diff := _ref_diff(ref, img, Vector2i(sp[2]) + Vector2i(dx, dy), sp[0])
				if diff < best_diff:
					best_diff = diff
					best = Vector2i(dx, dy)
		found.append("%s %s%s %.3f" % [sp[1], sp[2], best, best_diff])
		_check(best == Vector2i.ZERO and best_diff < 0.05, "씰 %s 자리 %s: 확인 그림과 가장 잘 맞는 곳이 %s 옮긴 곳 (차이 %.3f)" % [sp[1], sp[2], best, best_diff])
	# 지도 그림: 씰 밖 칸을 듬성듬성 비교
	var map_img := Image.load_from_file(ProjectSettings.globalize_path(Feel.MAP_ART))
	var map_diff := 0.0
	var n := 0
	for y in range(0, map_img.get_height(), 5):
		for x in range(0, map_img.get_width(), 5):
			var near := false
			for id: String in Feel.MAP_SEALS:
				near = near or Vector2(x, y).distance_to(Feel.MAP_SEALS[id]) < Feel.MAP_SEAL_RADIUS + Feel.MAP_HERE_SIZE.y + 2.0
			if near:
				continue
			var a := map_img.get_pixel(x, y)
			var b := ref.get_pixel(x * REF_ZOOM + 1, y * REF_ZOOM + 1)
			map_diff += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
			n += 1
	map_diff /= maxi(n, 1)
	_check(map_diff < 0.02, "world_map이 확인 그림 바탕과 다름 (평균 차이 %.3f)" % map_diff)
	print("    씰 자리 (그림, 왼쪽 위, 가장 잘 맞게 옮긴 칸, 차이): %s / 지도 바탕 차이 %.4f" % [found, map_diff])


## 씰 그림 img를 지도 칸 tl에 놓았을 때 확인 그림(y0 = 위·아래 그림 시작)과의 평균 색 차이 (불투명 칸만)
func _ref_diff(ref: Image, img: Image, tl: Vector2i, y0: int) -> float:
	var sum := 0.0
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var px := (tl.x + x) * REF_ZOOM + 1
			var py := y0 + (tl.y + y) * REF_ZOOM + 1
			if px < 0 or py < 0 or px >= ref.get_width() or py >= ref.get_height():
				return INF
			var o := ref.get_pixel(px, py)
			sum += (absf(c.r - o.r) + absf(c.g - o.g) + absf(c.b - o.b)) / 3.0
			n += 1
	return sum / maxi(n, 1)


# ---------------- 도우미 ----------------

## 큰 운전 화면으로 (Walk.to_drive는 가게에서 마을까지만 → 마을이면 [뒤로] 한 번 더)
func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)


## U32 씰 옆 말풍선: 씰 오른쪽 (자리 없으면 왼쪽) 꼬리 길이 안, 씰 높이에 걸침, 캔버스 안. 구름은 오른쪽 끝이라 늘 왼쪽
func _bubble_ok(d, id: String) -> void:
	var br: Rect2 = d.bubble.get_global_rect()
	var c: Vector2 = d.seal_global(id)
	var r: float = Feel.MAP_SEAL_RADIUS * d._k()
	var gap: float = (Feel.MAP_BUBBLE_GAP + 1.0) * d._k()
	var beside: bool = (br.end.x <= c.x - r and br.end.x >= c.x - r - gap) if d.bubble_left else (br.position.x >= c.x + r and br.position.x <= c.x + r + gap)
	_check(d.bubble.visible and d.picked == id and beside and br.position.y <= c.y + r and br.end.y >= c.y - r and m.canvas_rect.encloses(br)
			and (id != "unknown" or d.bubble_left), "%s 말풍선 %s 왼쪽 %s / 씰 %s 반지름 %s 캔버스 %s" % [id, br, d.bubble_left, c, r, m.canvas_rect])


## 사람 클릭: pos로 옮김 → 누름 → 몇 프레임 뒤 뗌 (화면이 그 사이에 몇 번 그려짐)
func _click_held(pos: Vector2) -> void:
	_move(pos)
	await _frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)
		if pressed:
			await _frames(6)


## 마우스만 움직임 (누르지 않음)
func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _untranslated(x: String) -> bool:
	for prefix in ["MAP_", "CHAPTER_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(ok: bool, what: String) -> void:
	if not ok:
		_now.append(what)


func _report(name: String) -> void:
	checks += 1
	if _now.is_empty():
		print("[통과] " + name)
	else:
		fails += 1
		print("[실패] " + name)
		for f in _now:
			print("      - " + f)
	_now = []
