## v10b 가짜 3D 운전 화면 완료 기준 (docs/PROTOTYPE_V10B.md "화면 없는 확인"). 진짜 게임 화면(main.tscn) + 순수 함수(road.gd).
## ① 투영: 멀수록 작고 지평선 쪽, 가까울수록 크고 아래 (단조), 180·480 둘 다 캔버스 안
## ② 흐름 속도: 배수 1·2·3·12에서 1·2·3·3배 (+ 게임 화면: 달리면 흐르고 싣는 중엔 멈춤)
## ③ 배수 글자 (v11 U12: 소수 둘째 자리): 3.64 → "×3.64", 24.8 → "×24" (+ 게임 화면 작은 창·큰 화면 글자 = Trip.speed_mult, 오버부스트 바퀴는 2배 + 반짝임)
## ④ 속도 단계 경계 (2·5·12) (+ 게임 화면: 단계 2면 잔상·터보 불꽃·속도선)
## ⑤ 배달 단계 경계 (70·40·15%) (+ 섰을 때 흐름 0·0·0.35·1배, 게임 화면 기본 = 서서 기사가 내림, 계산 시간은 그대로)
## ⑥ 맵: town·city·long 다른 길가 묶음, long은 길가에 집·창고 0이고 설 때만 창고 (+ 게임 화면 맵이 노선대로)
## ⑦ 돌발 2종(갓길 타이어 교체 / 휴게소 + 말풍선 "잠깐 쉬어갈게요")·연속 배송(옆집까지 뛰어감)이 걸린 상태에서 그 그림이 보임
## ⑧ 트럭 그림: 파일이 있으면 그림 (64x64 바닥 가운데, 안 늘림), 없으면 도형 (둘 다)
## ⑨ 그림 층(캔버스 SubViewport)에 글자 0 (말풍선도 원래 해상도 층)
## ⑩ 작은 창 ↔ 큰 화면 200번 (진짜 클릭), 노선 바꾸기 100번 뒤에도 오류 0
## ⑪ 기존 확인 전부는 이 파일 밖 (run_tests + check_*.gd)
## U4 (사용자 답 8): ⑫ 커브: 세기 0이면 U2와 같은 자리, 세기가 있으면 먼 줄일수록 더 밀리고 트럭 줄·캔버스 아래 끝은 안 밀림,
##   길가 물체가 길과 같이 밀림, 직선이 대부분 (+ 게임 화면 커브 세기 = Road.curve)
## ⑬ 하늘 띠: 밀림 = 지금 커브 세기 × 숫자, ±20 안, 직선에서 0, 그림 폭만큼만 (+ 게임 화면 480·180)
## ⑭ 지평선 숫자를 100·120으로 바꿔도 투영 ①이 통과
## ⑮ 그림 파일: 있는 것은 그림, 없는 것은 도형 (파일마다. 하늘 띠·길가 6종·트럭. v10c U2: 주택가·고속도로는 하늘 띠만 그림)
## ⑯ 기존 확인 전부는 이 파일 밖 (run_tests + check_*.gd)
## U6 (배달할 곳이 다가오게 + 길가 다듬기): ⑰ 구간 진행 0 → 1에서 서는 곳 거리가 단조로 줄어 1에서 트럭 깊이(U14), 화면 자리도 지평선 → 트럭 옆으로 단조
##   (U14b: 거리 = 트럭 깊이 + (곳 − 진행) × 구간 길이, 거리에 고르게. 게임 화면: 다음 곳도 미리, 섰다 떠나면 땅과 같이 뒤로)
## ⑱ phase가 stop(돌발은 incident)이 된 프레임에 서는 곳이 서는 자리(U14: 트럭 깊이 = 보이는 바퀴 바닥 줄)에: 시골 집·고속도로 창고·휴게소·주택가 연속 배송 옆집 (옆집은 다가올 때도 같이)
## ⑲ (U8로 바꿈) 시골 레일(가드레일·울타리·돌담): 이웃 구간이 맞닿고 안 겹침 (틈·겹침 0~1칸), 구간 길이 = 그림 폭/높이 × EDGE_DEPTH (±5%),
##   가까운 끝~지평선까지 이어짐 (180·480, 커브 −1·0·1)
## ⑳ (U14로 바꿈) ㉙ 참고
## ㉑ 기존 확인 전부는 이 파일 밖 (run_tests + check_*.gd)
## U8: ㉒ 시골 같은 쪽 길가 물체 그림 네모끼리 안 겹침 + 레일과도 안 겹침 (물체는 레일 바깥). U14: 지평선까지 (ROADSIDE_FAR_Z 없앰)
##   (달린 거리 0 ~ 한 바퀴 = 길가·레일 무늬가 되풀이되는 거리, 180·480, 커브 −1·0·1. 서는 집은 길가 위 층이라 뺌)
## v10c U12 (길가가 떠 보이지 않게): ㉒ 겹침은 묶음끼리만 ㉓ 그림자 (길가 물건·서는 곳·트럭) ㉔ 길 어깨 ㉕ 집 묶음 ㉖ 지평선 나무 줄 ㉗ 땅 무늬 ㉘ 그림 층 글자 0
## v10c U14 (길가 물건이 다가오는 방식): ㉙ 물건 하나를 지평선 → 화면 밖까지 0.05씩: 크기가 단조롭게 커지고 한 걸음에 크게 안 뜀,
##   트럭 깊이에서 = 원본 크기 ±1, 그린 크기 ÷ 그 줄 길 폭 = 일정 (180·480) ㉚ 바탕 그림 = 바로 위 단계 (25/50/원본) ㉛ 묶음·그림자도 제 거리 비율
## ㉜ 설 때 서는 집 발밑 y = 보이는 트럭 바닥 y ±2 (180·480) ㉝ 풀·길 줄무늬가 달린 거리만큼 흐르고 설 때 멈춤, 두 색 차이가 보임
## v10c U14b: ㉞ 땅 거리 = (끝낸 구간 + 진행) × 구간 길이 하나로 줄무늬·길가 물건·서는 집이 같이 옴, 구간·바퀴가 바뀔 때 안 튐, 설 때 다 멈춤
## 게임 상태는 Engine.time_scale = 0으로 멈추고 lap_clock을 Trip.phase가 원하는 값이 되는 곳에 놓음 (그림만 보는 확인)
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1)
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v10b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Walk = preload("res://tests/ui_walk.gd")
const Save = preload("res://scripts/core/save.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Road = preload("res://scripts/ui/road.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const MAIN_SCENE := "res://scenes/main.tscn"
const TEST_SAVE := "user://test_v10b.json"
const TEST_SETTINGS := "user://test_v10b_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const FAR_TINY_PX := 8.0   ## ㉒ U14: 먼 쪽 물건 그린 높이가 이보다 작으면 겹침 확인에서 뺌 (지평선 쪽 가려짐)
const STEP_RATIO := 1.12   ## ㉙ U14: 길가 물건이 거리 0.05 다가올 때 그린 높이가 한 번에 이 배수(또는 +1칸)까지만 커짐 (예전 단계 바꾸기 = 2배·4배)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _canvas_texts := []   ## ⑨ 말풍선이 떠 있을 때 캔버스 안에서 찾은 글자 노드


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	_projection(Feel.HORIZON_Y)
	_road_share()
	_report("① 투영: 멀수록 작고 지평선 쪽, 가까울수록 크고 아래 (단조), 지평선~트럭 바닥 줄은 180·480 캔버스 안 (그 아래는 작은 창 밖 허용, 480은 끝까지 안)")
	for h: float in [100.0, 120.0]:
		_projection(h)
	_report("⑭ 지평선 100·120에서도 투영 ① 통과 (지금 HORIZON_Y %s)" % Feel.HORIZON_Y)
	_curve_pure()
	_report("⑫ 커브 (순수): 세기 0 = U2 자리, 먼 줄일수록 더 밀림, 트럭 줄·아래 끝 0, 길가 물체가 길과 같이, 직선이 대부분")
	_sky_pure()
	_report("⑬ 하늘 띠 (순수): 밀림 = 커브 세기 × %s, ±%s 안, 직선 0, 그림 폭만큼만" % [Feel.SKY_CURVE_SHIFT, Feel.SKY_SHIFT_MAX])

	# 진짜 게임 화면 (진짜 저장·설정 파일은 안 건드림. 저장은 창 닫기 때만이라 quit()로 끝내면 안 생김)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.BACK_SMALL_CANVAS
	m = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE
	m.drive_view = "back"   # v11: 이 확인은 뒤에서 보는 옛 운전 화면 (옆 화면은 check_v11)
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	await _frames(3)
	var pic = m.town.picture
	var b = m.balance
	var s = m.state

	for pair: Array in [[1.0, 1.0], [2.0, 2.0], [3.0, 3.0], [12.0, 3.0]]:
		_check(is_equal_approx(Road.flow_mult(pair[0]), pair[1]), "배수 %s → 흐름 %s배 (기대 %s)" % [pair[0], Road.flow_mult(pair[0]), pair[1]])
	Engine.time_scale = 0.0
	await _put("load")
	var before: float = pic.travel
	Engine.time_scale = 1.0
	await _frames(5)
	Engine.time_scale = 0.0
	_check(is_equal_approx(pic.travel, before), "싣는 중인데 길이 흐름 (%s → %s)" % [before, pic.travel])
	await _put("drive")
	before = pic.travel
	Engine.time_scale = 1.0
	await _frames(10)
	Engine.time_scale = 0.0
	_check(pic.travel > before, "달리는 중인데 길이 안 흐름 (%s → %s)" % [before, pic.travel])
	_report("② 흐름 속도: 배수 1·2·3·12 → 1·2·3·3배, 게임 화면은 달리면 흐르고 싣는 중엔 멈춤")

	for pair: Array in [[3.64, "3.64"], [24.8, "24"], [1.0, "1.00"], [1.05, "1.05"], [9.997, "9.99"], [10.0, "10"], [2.0, "2.00"], [12.4, "12"]]:
		_check(Road.mult_text(pair[0]) == pair[1], "배수 %s → '%s' (기대 '%s')" % [pair[0], Road.mult_text(pair[0]), pair[1]])
	_check(tr("DRIVE_SPEED") % Road.mult_text(3.64) == "×3.64" and tr("DRIVE_SPEED") % Road.mult_text(24.8) == "×24", "앞에 ×가 안 붙음")
	await _speed_text("작은 창")
	await Walk.to_drive(self, m)
	await _speed_text("큰 화면")
	s.truck(0).star = 20   # 준비: +20 = 3배
	await _frames(2)
	var plain: String = m.town._speed_label.text
	s.truck(0).boost_lap = true
	var lit := false
	for k in 20:
		await process_frame
		lit = lit or m.town._speed_label.modulate != Color.WHITE
	var boosted: String = m.town._speed_label.text
	_check(plain == tr("DRIVE_SPEED_HUD") % "3.00" and boosted == tr("DRIVE_SPEED_HUD") % "6.00", "+20 '%s' → 오버부스트 바퀴 '%s' (기대 속도 ×3.00 → ×6.00)" % [plain, boosted])   # v11 U49 "속도 ×N"
	_check(lit, "오버부스트 바퀴인데 배수 글자가 안 반짝임")
	s.truck(0).boost_lap = false
	await _frames(2)
	_check(m.town._speed_label.modulate == Color.WHITE, "오버부스트가 끝났는데 글자가 계속 반짝임")
	_report("③ 배수 글자: 3.64 → ×3.6, 24.8 → ×24, 작은 창·큰 화면 = Trip.speed_mult, 오버부스트 바퀴 2배 + 반짝임")

	for pair: Array in [[1.0, 0], [1.99, 0], [2.0, 1], [4.99, 1], [5.0, 2], [11.99, 2], [12.0, 3], [24.8, 3]]:
		_check(Road.speed_stage(pair[0]) == pair[1], "배수 %s → 단계 %d (기대 %d)" % [pair[0], Road.speed_stage(pair[0]), pair[1]])
	var stage_acts := {}
	for k in 4:
		stage_acts[k] = Road.acts([1.0, 2.0, 5.0, 12.0][k], "drive", 0, "", "town", false)
	_check(stage_acts[0] == ["exhaust"], "단계 0은 배기 연기만이어야: %s" % [stage_acts[0]])
	_check(stage_acts[1].has("wind") and not stage_acts[1].has("afterimage"), "단계 1 = 바람선: %s" % [stage_acts[1]])
	_check(stage_acts[2].has("wind") and stage_acts[2].has("afterimage") and stage_acts[2].has("turbo") and stage_acts[2].has("speed_lines")
			and not stage_acts[2].has("light_streak"), "단계 2 = 바람선 + 잔상·터보·속도선: %s" % [stage_acts[2]])
	_check(stage_acts[3].has("light_streak") and stage_acts[3].has("afterimage"), "단계 3 = 앞 단계 + 빛줄기: %s" % [stage_acts[3]])
	s.truck(0).boost_lap = true   # +20 오버부스트 = 6배 → 단계 2
	await _put("drive")
	_check(pic.acts.has("afterimage") and pic.acts.has("speed_lines") and m.town.truck.flaming(),
			"+20 오버부스트(6배) 달리는 중인데 단계 2 효과가 없음: %s, 불꽃 %s" % [pic.acts, m.town.truck.flaming()])
	s.truck(0).boost_lap = false
	await _frames(2)
	_check(not m.town.truck.flaming(), "3배로 돌아왔는데 터보 불꽃이 남음")
	_report("④ 속도 단계 경계 2·5·12, 게임 화면 6배에서 잔상·터보 불꽃·속도선")

	for pair: Array in [[1.0, 0], [0.70, 0], [0.69, 1], [0.40, 1], [0.39, 2], [0.15, 2], [0.149, 3], [0.0, 3]]:
		_check(Road.delivery_stage(pair[0]) == pair[1], "남는 몫 %s → 배달 모습 %d (기대 %d)" % [pair[0], Road.delivery_stage(pair[0]), pair[1]])
	for d in 4:
		_check(is_equal_approx(Road.flow(1.0, "stop", d), [0.0, 0.0, 0.35, 1.0][d]), "배달 모습 %d: 섰을 때 흐름 %s" % [d, Road.flow(1.0, "stop", d)])
		_check(Road.acts(1.0, "stop", d, "", "town", false).has(["walk", "throw", "throw", "fly"][d]), "배달 모습 %d 그림 이름이 없음" % d)
	_check(Road.flow(3.0, "load", 0) == 0.0 and Road.flow(3.0, "incident", 3) == 0.0, "싣는 중·돌발인데 흐름이 0이 아님")
	var lap_before: float = Trip.lap_seconds(b, s, 0)
	await _put("stop")
	await _frames(10)
	_check(pic.acts.has("walk") and pic.acts.has("house"), "처음(남는 몫 %s) 집 앞인데 서서 내리는 기사가 없음: %s" % [Trip.unload_left(b, s, 0), pic.acts])
	_check(is_equal_approx(Trip.lap_seconds(b, s, 0), lap_before), "그림이 계산 시간을 바꿈: %s → %s" % [lap_before, Trip.lap_seconds(b, s, 0)])
	_report("⑤ 배달 단계 경계 70·40·15%, 섰을 때 흐름 0·0·0.35·1배, 게임 화면 서서 기사가 내림, 계산 시간 그대로")

	await _maps()
	_report("⑥ 맵: town·city·long 다른 길가 묶음, long은 길가 집·창고 0이고 설 때만 창고, 게임 화면 맵이 노선대로, 길 자리 300곳 그려도 오류 0")

	await _incidents()
	_report("⑦ 돌발: 갓길 타이어 교체 / 휴게소 + 말풍선 '잠깐 쉬어갈게요', 주택가 연속 배송: 기사가 옆집까지 뛰어감")
	_check(_canvas_texts.is_empty(), "캔버스 안에 글자·버튼: %s" % [_canvas_texts])
	_canvas_texts = _no_text_in_canvas()
	_check(_canvas_texts.is_empty(), "(끝날 때) 캔버스 안에 글자·버튼: %s" % [_canvas_texts])
	_report("⑨ 그림 층에 글자 0 (말풍선이 떠 있을 때도, 지금도)")

	var truck := Truck.new()
	_check((truck.art != null) == ResourceLoader.exists(Truck.ART_PATH), "트럭 그림 파일 있음 %s인데 그림 %s" % [ResourceLoader.exists(Truck.ART_PATH), truck.art])
	_check(truck.art == null or truck.art.get_size() == Vector2(64, 64), "트럭 그림이 64x64가 아님: %s" % [truck.art.get_size() if truck.art else null])
	_check(Truck.load_art("res://art/style/없는_그림.png") == null, "없는 파일인데 null이 아님")
	truck.art = null   # 파일이 없을 때 = 도형
	_check(truck.body_rect() == Rect2(Truck.rear_box().position, Vector2(Feel.TRUCK_REAR_SIZE.x, Feel.TRUCK_REAR_SIZE.y + Feel.WHEEL_RADIUS * 1.2)),
			"그림 없을 때 도형 자리가 v10a와 다름: %s" % truck.body_rect())
	truck.position = Vector2(90, Feel.TRUCK_REAR_BOTTOM)
	truck.art = ImageTexture.create_from_image(Image.create(64, 64, false, Image.FORMAT_RGBA8))
	_check(truck.body_rect() == Rect2(90 - 32, Feel.TRUCK_REAR_BOTTOM - 64, 64, 64), "그림 64x64가 바닥 가운데·그대로 크기가 아님: %s" % truck.body_rect())
	truck.free()
	var real_art: Texture2D = m.town.truck.art
	m.town.truck.art = ImageTexture.create_from_image(Image.create(64, 64, false, Image.FORMAT_RGBA8))
	await _frames(3)   # 그림으로 그려도 오류 없음 (ErrorWatch)
	m.town.truck.art = null
	await _frames(3)
	m.town.truck.art = real_art
	_report("⑧ 트럭 그림: 파일 있으면 64x64 바닥 가운데 그대로, 없으면 도형 (둘 다 그려짐)")

	await _curve_game()
	_report("⑫ 커브 (게임 화면): 그림의 커브 세기 = Road.curve(달린 거리), 굽는 곳·직선 모두 그려도 오류 0")
	await _sky_game()
	_report("⑬ 하늘 띠 (게임 화면): 큰 화면 480·작은 창 180 둘 다 커브 세기만큼 밀리고 직선에서 0")
	await _art_files()
	_report("⑮ 그림 파일: 있는 것은 그림, 없는 것은 도형 (하늘 띠·길가 6종·트럭, 파일마다. 주택가·고속도로는 하늘 띠만)")

	_stops_pure()
	await _stops_game()
	_report("⑰ (U14b) 서는 곳 거리 = 트럭 깊이 %.3f + (곳 − 진행) × 구간 길이: 거리에 고르게 줄어 진행 1에서 트럭 깊이, 다음 곳은 구간 길이 뒤에 미리, 떠나면 땅과 같이 뒤로. 구간 길이 = lap ÷ (곳 + 1), 땅 빠르기 1·2·3·3·3배 (움직임 줄이기 1배)" % m.town.picture.near_z())
	await _arrivals()
	_report("⑱ 섰을 때 그 프레임에 서는 곳이 트럭 깊이: 시골 집·고속도로 창고·휴게소(졸음운전)·주택가 연속 배송 옆집 (트럭 깊이 + CHAIN_GAP, 다가올 때도 같이)")
	_edges()
	_report("⑲ 시골 레일: 이웃 구간이 맞닿고 안 겹침 (틈·겹침 0~1칸), 구간 길이 = 그림 폭/높이 × EDGE_DEPTH ±5%, 가까운 끝~지평선 (180·480, 커브 −1·0·1)")
	print("[참고] ⑳ (U14로 바꿈: 원래 크기 거리 구간 → ㉙ 트럭 깊이에서 원래 크기)")
	print("[참고] ㉑ 기존 확인(run_tests + check_*.gd)은 이 파일 밖에서 따로 돌림")
	_no_overlap()
	_report("㉒ 시골 같은 쪽 길가 물체 네모끼리(U12: 묶음끼리)·레일과 안 겹침, 물체는 지평선까지, 먼 쪽이 %s칸 아래인 쌍은 뺌 (U14, 달린 거리 0 ~ 한 바퀴, 180·480, 커브 −1·0·1)" % FAR_TINY_PX)
	await _shadows()
	_report("㉓ (U12) 길가 물건·서는 곳마다 그림자: 그림보다 아래 층, 발밑 y = 그림 아래 끝, 폭 = 그림 폭 × %s (180·480, 커브 지나며). 트럭 그림자 = 보이는 바퀴 밑 (큰 화면·작은 창)" % Feel.SHADOW_WIDTH)
	await _shoulder()
	_report("㉔ (U12) 길 어깨 (흰 줄 → 흙 → 짙은 풀): 길과 같은 투영·가까울수록 넓음·양쪽, 레일 줄은 흙 띠 위")
	await _groups()
	_report("㉕ (U12) 집 묶음 = 나무 ≥ 1 → 집 → 덤불 (뒤가 먼저 그려짐), 서는 집도 묶음 (U14: 크기는 제 거리로 = ㉛). 묶음끼리 안 겹침은 ㉒")
	await _tree_line()
	_report("㉖ (U12) 지평선 나무 줄: 짙은 띠가 길 끝만 빼고 가로 전체, 작은 초록 나무(_25)가 지평선 ~ +%s에 줄지어 (180·480)" % Feel.TREE_LINE_DROP)
	await _ground()
	_report("㉗ (U12) 땅 무늬: 밭 조각이 길과 같은 투영으로 다가옴, 발밑 풀 자리가 그림자보다 넓음 (U14: 풀 줄무늬 세기는 ㉝)")
	await _smooth_size()
	_report("㉙ (U14) 길가 물건 하나를 지평선 → 화면 밖까지 0.05씩: 크기 단조·한 걸음 ≤ ×%s 또는 +1칸, 트럭 깊이에서 원본 ±1, 크기 ÷ 그 줄 길 폭 = 일정 (180·480, 그림 4종·도형)" % STEP_RATIO)
	await _tiers()
	_report("㉚ (U14) 바탕 그림 = 바로 위 단계: 필요 배율 ≤ 25%% → _25, ≤ 50%% → _50, 그보다 크면 원본 (순수 + 게임 화면 그린 파일)")
	await _group_scale()
	_report("㉛ (U14) 묶음 물건·서는 곳 묶음도 제 거리 비율 (원래 크기 × 트럭 깊이 ÷ 거리 ±0.5), 그림자 = 그림 폭 × %s (㉓)" % Feel.SHADOW_WIDTH)
	await _stop_foot()
	_report("㉜ (U14) 설 때 서는 집 발밑 y = 보이는 트럭 바닥 y ±2, 그때 집 = 원본 크기 (180·480)")
	await _stripes()
	_report("㉝ (U14) 풀·길 줄무늬: 달린 거리만큼 같이 다가옴 (짝수 띠 = 밝은 풀, 띠마다 회색 두 가지), 설 때 멈추고 달리면 흐름, 풀 두 색 차이 0.04~0.07")
	await _one_ground()
	_report("㉞ (U14b) 땅 거리 하나: 줄무늬·길가 물건·서는 집이 같은 만큼 옴 (±2%), 구간·바퀴가 바뀔 때 안 튐, 섰을 때 다음 집이 구간 길이 뒤에 미리, 정차 동안 다 그대로, 가장 빠를 때 한 프레임 < 줄무늬 띠 반")
	_check(_no_text_in_canvas().is_empty(), "캔버스 안에 글자·버튼: %s" % [_no_text_in_canvas()])
	_report("㉘ (U12) 그림 층에 글자 0 (그림자·어깨·나무 줄 들어간 뒤)")

	await _round_trips()
	_report("⑩ 작은 창 ↔ 큰 화면 200번 (진짜 클릭), 노선 바꾸기 100번 → 오류 0, 맵 = 노선")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


# ---------------- ① 순수 계산 ----------------

## horizon = 지평선 (⑭: 100·120으로 바꿔서도)
func _projection(horizon: float) -> void:
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		_check(is_equal_approx(Road.row_y(1.0, canvas.y, horizon), canvas.y), "z=1이 캔버스 아래 끝이 아님 (%s, 지평선 %s)" % [canvas, horizon])
		_check(is_equal_approx(Road.row_y(Road.far(), canvas.y, horizon), horizon), "가장 먼 곳이 지평선이 아님 (%s, 지평선 %s)" % [canvas, horizon])
		var last_y := INF
		var last_w := INF
		var z := 1.0
		while z <= Road.far():
			var y := Road.row_y(z, canvas.y, horizon)
			var edge := Road.project(z, Feel.ROAD_RUMBLE, canvas)
			_check(y < last_y and Road.half_width(z) < last_w, "z=%.2f: 멀어졌는데 위로·작게 안 감 (지평선 %s)" % [z, horizon])
			# 지평선~트럭 바닥 줄은 캔버스 안, 그 아래는 작은 창 밖 허용 (사용자 답: 길 폭 = 목표 그림). 큰 화면 480은 아래 끝까지 안
			_check(y >= horizon and y <= canvas.y and (y > Feel.TRUCK_REAR_BOTTOM and canvas.x == Feel.BACK_SMALL_CANVAS.x
					or edge.x <= canvas.x and Road.project(z, -Feel.ROAD_RUMBLE, canvas).x >= 0.0),
					"z=%.2f y=%.1f: 길이 캔버스 %s 밖 (%s, 지평선 %s)" % [z, y, canvas, edge, horizon])
			last_y = y
			last_w = Road.half_width(z)
			z += 0.05
	# 480 캔버스는 같은 길을 넓게: 가운데 180칸이 작은 창과 같은 자리
	var off := (Feel.BIG_CANVAS.x - Feel.BACK_SMALL_CANVAS.x) / 2.0
	_check(is_equal_approx(Road.project(3.0, 1.0, Vector2(Feel.BIG_CANVAS)).x - off, Road.project(3.0, 1.0, Vector2(Feel.BACK_SMALL_CANVAS)).x),
			"큰 화면 가운데 180칸이 작은 창 길과 안 맞음")
	# 띠는 먼 것부터, 달리면 다가옴
	var b0: Array = Road.bands(0.0)
	_check(b0.size() > 1 and b0[0][0] > b0[-1][0], "띠가 먼 것부터가 아님")
	_check(Road.bands(0.1)[-1][0] < b0[-1][0] or Road.bands(0.1)[-1][2] != b0[-1][2], "달려도 띠가 안 다가옴")
	# U14 서는 곳(도형 집): 트럭 깊이에서 원래 크기, 발밑 = 트럭 바닥 줄, 안쪽 끝 = 흰 줄 바로 바깥 (STOP_SIDE, 오른쪽으로 뻗음), 큰 화면 480 안.
	# (U6의 "작은 창 안" 줄은 뺌: 트럭 줄에서 길이 작은 창을 거의 다 채워서 트럭 옆 집은 작은 창 오른쪽 밖. 보고에)
	var near := Road.truck_z(Feel.TRUCK_REAR_BOTTOM)
	var house := Road.item_rect(near, Feel.STOP_SIDE, 1.0, Road.item_size(Feel.ROAD_ITEM_SIZE["house"], near, near), Vector2(Feel.BIG_CANVAS))
	_check(house.end.x <= Feel.BIG_CANVAS.x and absf(house.end.y - Feel.TRUCK_REAR_BOTTOM) <= 1.0 and house.size == Feel.ROAD_ITEM_SIZE["house"]
			and house.position.x >= Road.project(near, Feel.ROAD_RUMBLE, Vector2(Feel.BIG_CANVAS)).x - 1.0,
			"서는 집 %s이 큰 화면 밖이거나 흰 줄 안쪽이거나 발밑이 트럭 바닥(%s)이 아님" % [house, Feel.TRUCK_REAR_BOTTOM])


## 큰 화면 480에서 길이 어색하지 않은지 숫자로: 길(흰 줄 포함)이 캔버스에서 차지하는 몫·양옆 풀, 트럭 줄에서 트럭이 길에서 차지하는 몫.
## 기준 [초안]: 480 아래 끝 길 35~65% (양옆 풀이 남고 길이 화면을 다 덮지 않음), 트럭 줄에서 트럭 그림 폭이 길의 25~50% (작은 창과 같음)
func _road_share() -> void:
	var truck_z := 1.0
	while Road.row_y(truck_z, 270.0) > Feel.TRUCK_REAR_BOTTOM:
		truck_z += 0.001
	var big := float(Feel.BIG_CANVAS.x)
	var bottom := Feel.ROAD_BOTTOM_WIDTH * Feel.ROAD_RUMBLE
	var at_truck := Road.half_width(truck_z) * 2.0 * Feel.ROAD_RUMBLE
	var small_cut := maxf(0.0, (bottom - Feel.BACK_SMALL_CANVAS.x) / 2.0)
	var art := Truck.load_art(Truck.ART_PATH)
	var truck_w: float = art.get_width() if art else Feel.TRUCK_REAR_SIZE.x
	print("[참고] 길 폭 (흰 줄 포함): 아래 끝 %.0f칸 = 큰 화면 480의 %.0f%% (양옆 풀 %.0f칸씩), 작은 창은 양옆 %.0f칸씩 밖 / 트럭 줄 %.0f칸 = 480의 %.0f%%, 180의 %.0f%%, 트럭 %.0f칸은 길의 %.0f%%"
			% [bottom, bottom / big * 100.0, (big - bottom) / 2.0, small_cut, at_truck, at_truck / big * 100.0, at_truck / Feel.BACK_SMALL_CANVAS.x * 100.0, truck_w, truck_w / at_truck * 100.0])
	_check(bottom / big >= 0.35 and bottom / big <= 0.65, "큰 화면 아래 끝 길이 480의 %.0f%% (35~65%%여야)" % (bottom / big * 100.0))
	_check(truck_w / at_truck >= 0.25 and truck_w / at_truck <= 0.5, "트럭 줄에서 트럭이 길의 %.0f%% (25~50%%여야)" % (truck_w / at_truck * 100.0))
	_check(at_truck <= Feel.BACK_SMALL_CANVAS.x, "트럭 줄에서 길이 작은 창보다 넓음 (%.0f)" % at_truck)


# ---------------- ⑫⑬ 커브·하늘 띠 (순수) ----------------

func _curve_pure() -> void:
	var truck_z := 0.0   # 트럭 바닥 줄의 거리
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		var z := 0.5
		while z <= Road.far():
			for side: float in [-2.6, -1.0, 0.0, 1.3]:
				var u2 := Vector2(canvas.x / 2.0 + side * Road.half_width(z), Road.row_y(z, canvas.y))   # U2 식 그대로
				_check(Road.project(z, side, canvas, 0.0).is_equal_approx(u2) and Road.project(z, side, canvas).is_equal_approx(u2),
						"세기 0인데 U2와 자리가 다름: z=%.2f 옆 %s → %s (U2 %s)" % [z, side, Road.project(z, side, canvas, 0.0), u2])
			z += 0.05
		for bend: float in [1.0, -1.0, 0.4]:
			var last := 0.0
			z = 0.5
			while z <= Road.far():
				var dx := Road.project(z, 0.0, canvas, bend).x - canvas.x / 2.0
				var y := Road.row_y(z, canvas.y)
				_check(absf(dx) >= absf(last) - 0.0001 and (dx == 0.0 or signf(dx) == signf(bend)), "세기 %s z=%.2f: 먼 줄일수록 더 밀려야 (%s → %s)" % [bend, z, last, dx])
				if y >= Feel.TRUCK_REAR_BOTTOM:
					_check(dx == 0.0, "세기 %s: 트럭 줄(%s)·그 아래 y %.1f가 밀림 %s" % [bend, Feel.TRUCK_REAR_BOTTOM, y, dx])
					truck_z = z
				for side: float in [-3.5, -1.25, 1.75, 2.6]:   # 길가 물체 = 길과 같이 밀림
					_check(absf(Road.project(z, side, canvas, bend).x - Road.project(z, side, canvas, 0.0).x - dx) < 0.001,   # Vector2는 float32
							"세기 %s z=%.2f 옆 %s: 길가 물체가 길과 다르게 밀림" % [bend, z, side])
				_check(z < 1.0 or y > Feel.TRUCK_REAR_BOTTOM and canvas.x == Feel.BACK_SMALL_CANVAS.x   # ①과 같이: 작은 창은 트럭 줄 아래 밖 허용
						or (Road.project(z, Feel.ROAD_RUMBLE, canvas, bend).x <= canvas.x and Road.project(z, -Feel.ROAD_RUMBLE, canvas, bend).x >= 0.0),
						"세기 %s z=%.2f: 굽은 길이 캔버스 %s 밖" % [bend, z, canvas])
				last = dx
				z += 0.05
			_check(is_equal_approx(Road.project(Road.far(), 0.0, canvas, bend).x - canvas.x / 2.0, bend * Feel.ROAD_CURVE_PX),
					"세기 %s: 지평선 밀림이 세기 × ROAD_CURVE_PX(%s)가 아님" % [bend, Feel.ROAD_CURVE_PX])
		_check(Road.project(1.0, 0.0, canvas, 1.0).x == canvas.x / 2.0, "캔버스 아래 끝이 밀림 (%s)" % canvas)
	_check(truck_z >= 1.0, "트럭 줄 아래를 못 봄")
	# 커브 세기: −1~1, 직선이 대부분 (완만하게, 가끔), 양쪽 다, 갑자기 안 튐
	var curvy := 0
	var n := 0
	var prev := Road.curve(0.0)
	var both := {}
	var t := 0.0
	while t < 300.0:
		var c := Road.curve(t)
		_check(absf(c) <= 1.0 and absf(c - prev) < 0.05, "달린 거리 %.2f: 커브 세기 %s (앞 %s)" % [t, c, prev])
		if c != 0.0:
			curvy += 1
			both[signf(c)] = true
		n += 1
		prev = c
		t += 0.01
	_check(Road.curve(0.0) == 0.0, "처음부터 굽음")
	_check(curvy > 0 and curvy * 2 < n and both.size() == 2, "직선이 대부분·양쪽 커브여야: 굽은 곳 %d / %d, 쪽 %s" % [curvy, n, both.keys()])


func _sky_pure() -> void:
	for b: float in [-1.0, -0.5, 0.0, 0.3, 1.0]:
		var want := clampf(-b * Feel.SKY_CURVE_SHIFT, -Feel.SKY_SHIFT_MAX, Feel.SKY_SHIFT_MAX)
		_check(is_equal_approx(Road.sky_shift(b, 20.0), want) and is_equal_approx(Road.sky_shift(b, 170.0), want),
				"세기 %s: 하늘 밀림 %s / %s (기대 %s)" % [b, Road.sky_shift(b, 20.0), Road.sky_shift(b, 170.0), want])
	_check(Road.sky_shift(0.0, 170.0) == 0.0, "직선인데 하늘이 밀림")
	_check(is_equal_approx(Road.sky_shift(1.0, 5.0), -5.0) and Road.sky_shift(1.0, -12.0) == 0.0, "그림 폭보다 더 밀림 (남는 폭 5 → %s, 그림이 더 작음 → %s)" % [Road.sky_shift(1.0, 5.0), Road.sky_shift(1.0, -12.0)])
	var t := 0.0
	while t < 300.0:
		var c := Road.curve(t)
		var dx := Road.sky_shift(c, (520.0 - Feel.BIG_CANVAS.x) / 2.0)
		_check(absf(dx) <= 20.0 and (c != 0.0 or dx == 0.0), "달린 거리 %.2f: 커브 %s, 하늘 밀림 %s (±20 안, 직선 0)" % [t, c, dx])
		t += 0.05


# ---------------- ⑫⑬⑮ 게임 화면 ----------------

## 커브 한가운데(세기 +1)의 달린 거리
func _curve_peak() -> float:
	return Feel.ROAD_CURVE_EVERY - Feel.ROAD_CURVE_LENGTH / 2.0


## 달린 거리 t에 멈춰 그리게 (_process가 travel을 안 더하게)
func _draw_at(pic, t: float) -> void:
	pic.set_process(false)
	pic.travel = t
	pic.queue_redraw()
	await _frames(2)


func _curve_game() -> void:
	var pic = m.town.picture
	for t: float in [0.0, _curve_peak(), _curve_peak() + Feel.ROAD_CURVE_EVERY, Feel.ROAD_CURVE_EVERY - Feel.ROAD_CURVE_LENGTH + 0.3]:
		for route: String in ["town", "city", "long"]:
			await _route(route)
			await _draw_at(pic, t)
			_check(is_equal_approx(pic.bend, Road.curve(t)), "%s 달린 거리 %s: 그림 커브 세기 %s (기대 %s)" % [route, t, pic.bend, Road.curve(t)])
	_check(is_equal_approx(pic.bend, Road.curve(Feel.ROAD_CURVE_EVERY - Feel.ROAD_CURVE_LENGTH + 0.3)) and pic.bend != 0.0, "굽는 곳인데 세기 0")
	pic.set_process(true)


func _sky_game() -> void:
	var pic = m.town.picture
	var sky: Texture2D = pic.tex(Feel.ROAD_MAPS["town"]["sky_art"])
	_check(sky == null or sky.get_size() == Vector2(520, 100), "하늘 띠 그림이 520x100이 아님: %s" % [sky.get_size() if sky else null])
	await _route("town")
	await Walk.to_small(self, m)
	for where: String in ["작은 창", "큰 화면"]:
		if where == "큰 화면":
			await Walk.to_drive(self, m)
		var room: float = (sky.get_width() - pic.canvas.x) / 2.0 if sky else Feel.SKY_SHIFT_MAX
		await _draw_at(pic, _curve_peak())
		var peak: float = pic.sky_dx
		await _draw_at(pic, 1.0)
		_check(is_equal_approx(peak, Road.sky_shift(1.0, room)) and absf(peak) > 0.0 and absf(peak) <= Feel.SKY_SHIFT_MAX and pic.sky_dx == 0.0,
				"%s (캔버스 %s): 커브 한가운데 하늘 밀림 %s (기대 %s), 직선 %s" % [where, pic.canvas.x, peak, Road.sky_shift(1.0, room), pic.sky_dx])
	await Walk.to_small(self, m)
	pic.set_process(true)


func _art_files() -> void:
	var pic = m.town.picture
	var town: Dictionary = Feel.ROAD_MAPS["town"]
	var arts: Dictionary = town["art"]
	for path: String in [town["sky_art"], Truck.ART_PATH] + _all_paths(arts):
		_check((pic.tex(path) != null) == ResourceLoader.exists(path), "%s: 파일 있음 %s인데 그림 %s" % [path, ResourceLoader.exists(path), pic.tex(path)])
	_check(pic.tex("res://art/style/없는_그림.png") == null, "없는 그림 파일인데 null이 아님")
	await _route("town")
	var seen := await _drawn_over(pic)
	for kind: String in arts:
		for path: String in arts[kind]:
			if ResourceLoader.exists(path):
				_check(seen.has(path), "시골 %s: 그림 파일이 있는데 안 씀 (%s)" % [kind, path])
		_check(seen.has("shape:" + kind) == not _any_exists(arts[kind]), "시골 %s: 그림/도형이 파일과 안 맞음 (도형 %s)" % [kind, seen.has("shape:" + kind)])
	_check(seen.has(town["sky_art"]) == ResourceLoader.exists(town["sky_art"]) and seen.has("shape:sky") != ResourceLoader.exists(town["sky_art"]), "시골 하늘 띠: 그림/도형이 파일과 안 맞음")
	# 파일마다 따로: 한 종류만 없앤 척하면 그것만 도형, 나머지는 그림 그대로
	for kind: String in arts.keys() + ["sky"]:
		var gone: Array = [town["sky_art"]] if kind == "sky" else arts[kind]
		var keep := {}
		for path: String in gone:
			keep[path] = pic.tex(path)
			pic._tex[path] = null
		seen = await _drawn_over(pic)
		_check(seen.has("shape:" + kind), "%s 그림 파일이 없는 척했는데 도형이 아님" % kind)
		for other: String in arts:
			if other != kind and _any_exists(arts[other]):
				_check(not seen.has("shape:" + other), "%s만 없앴는데 %s도 도형이 됨" % [kind, other])
		for path: String in keep:
			pic._tex[path] = keep[path]
	# 주택가·고속도로: 하늘 띠만 그림 (파일이 있으면 그림, 없으면 도형), 길가는 도형 (v10c U2)
	for route: String in ["city", "long"]:
		var sky_art: String = Feel.ROAD_MAPS[route]["sky_art"]
		await _route(route)
		seen = await _drawn_over(pic)
		_check(seen.keys().all(func(k): return str(k).begins_with("shape:") or k == sky_art), "%s에서 하늘 띠 말고 그림 파일을 씀: %s" % [route, seen.keys()])
		_check(seen.has(sky_art) == ResourceLoader.exists(sky_art) and seen.has("shape:sky") != ResourceLoader.exists(sky_art),
				"%s 하늘 띠: 그림/도형이 파일(%s 있음 %s)과 안 맞음" % [route, sky_art, ResourceLoader.exists(sky_art)])
	await _route("city")   # 앞 확인(⑥⑦)이 끝난 상태로 (대리점)
	pic.set_process(true)


## 보이는 트럭 노선을 게임 상태로 바꿈 (main이 매 프레임 Trip.route_id를 그림에 넣어서): 시골 = 개인 기사, 주택가 = 대리점, 고속도로 = 장거리 바퀴
func _route(route: String) -> void:
	m.state.company_stage = GameState.SOLO if route == "town" else GameState.AGENCY
	m.state.truck(0).lap_route = "long" if route == "long" else ""
	await _frames(2)
	_check(m.town.picture.route == route, "노선 %s로 못 바꿈: %s" % [route, m.town.picture.route])


## 달린 거리 여러 곳에서 그린 것 모두 (그림 경로·"shape:종류")
func _drawn_over(pic) -> Dictionary:
	var seen := {}
	for t: float in [0.0, 2.3, 4.7, 7.1, 9.9, 12.4, 15.0, 17.2]:
		await _draw_at(pic, t)
		seen.merge(pic.drawn)
	return seen


func _all_paths(arts: Dictionary) -> Array:
	var out := []
	for kind: String in arts:
		out.append_array(arts[kind])
	return out


func _any_exists(paths: Array) -> bool:
	return paths.any(func(p): return ResourceLoader.exists(p))


# ---------------- ③ 게임 화면 배수 글자 ----------------

func _speed_text(where: String) -> void:
	await _frames(2)
	var want: String = tr("DRIVE_SPEED_HUD") % Road.mult_text(Trip.speed_mult(m.balance, m.state, m.town.view_truck))   # v11 U49 "속도 ×N" (위 "×N배"와 헷갈리지 않게)
	_check(m.town._speed_label.is_visible_in_tree() and m.town._speed_label.text == want,
			"%s 배수 글자 '%s' (기대 '%s', 보임 %s)" % [where, m.town._speed_label.text, want, m.town._speed_label.is_visible_in_tree()])


# ---------------- ⑥ 맵 ----------------

func _maps() -> void:
	var b = m.balance
	var s = m.state
	var pic = m.town.picture
	var kinds := {}
	for route: String in ["town", "city", "long"]:
		var seen := {}
		for t: float in [0.0, 37.0, 50.0, 300.0]:
			for item: Array in Road.roadside(route, t):
				seen[item[0]] = true
				_check(item[1] >= Feel.ROAD_NEAR_CLIP and item[1] <= Road.far(), "%s: 길가 물체 거리 %s가 보이는 곳 밖" % [route, item[1]])
		kinds[route] = seen.keys()
	_check(Feel.ROAD_MAPS["town"]["sides"] != Feel.ROAD_MAPS["city"]["sides"], "시골·주택가 길가 묶음이 같음")
	_check(not kinds["long"].has("house") and not kinds["long"].has("warehouse"), "고속도로 길가에 집·창고가 있음: %s" % [kinds["long"]])
	_check(Road.acts(1.0, "stop", 0, "", "long", false).has("warehouse") and Road.acts(1.0, "stop", 0, "", "city", false).has("house"),
			"고속도로는 창고에, 주택가는 집에 서야 함")
	_check(Road.map("모르는_노선") == Feel.ROAD_MAPS["town"], "모르는 노선이 시골로 안 감")

	s.truck(0).star = 10   # 준비: 장거리가 열리는 단계
	_check(pic.route == "town", "처음(개인 기사) 맵이 시골(town)이 아님: %s" % pic.route)
	await _sweep(pic)
	s.company_stage = GameState.AGENCY
	await _frames(2)
	_check(pic.route == "city", "대리점 맵이 주택가(city)가 아님: %s" % pic.route)
	await _sweep(pic)
	s.truck(0).lap_route = "long"
	await _frames(2)
	_check(pic.route == "long", "장거리 바퀴 맵이 고속도로(long)가 아님: %s" % pic.route)
	await _sweep(pic)
	await _put("stop")
	_check(pic.acts.has("warehouse") and not pic.acts.has("house"), "고속도로에서 섰는데 창고가 아님: %s" % [pic.acts])


## 길을 여러 자리로 옮겨 가며 그림 (오류는 ErrorWatch가 잡음). 먼저 지평선·아래 끝에 0.001칸도 안 되는 띠가 생기는 자리
## (draw_colored_polygon이면 "triangulation failed"였던 곳), 그다음 고르게 300곳
func _sweep(pic) -> void:
	var seg := Feel.ROAD_SEGMENT
	var horizon := ceilf(Road.far() / seg) * seg - Road.far() + 0.0002
	var spots: Array[float] = [horizon, horizon + seg, 2.0 * seg - 1.0 - 0.0002, 3.0 * seg - 1.0 - 0.0002]
	for k in 300:
		spots.append(k * 0.0137)
	pic.set_process(false)   # 그 자리 그대로 그리게 (_process가 travel을 더하지 않게)
	for t in spots:
		pic.travel = t
		pic.queue_redraw()
		await process_frame
	pic.set_process(true)


# ---------------- ⑦ 돌발·연속 배송 ----------------

func _incidents() -> void:
	var b = m.balance
	var s = m.state
	var pic = m.town.picture
	var t = s.truck(0)
	# 장거리 바퀴 + 돌발 500초 (준비. 종류는 그 바퀴 incident 이벤트 대신 main.incident_kinds에 넣음)
	t.lap_route = "long"
	t.lap_delay = 500.0
	m.incident_kinds[0] = "flat"
	await _put("incident")
	var x: float = m.town.truck.position.x
	_check(pic.acts.has("flat") and is_equal_approx(x, pic.canvas.x / 2.0 + Feel.INCIDENT_TRUCK_SHIFT),
			"펑크 돌발인데 갓길 그림이 없거나 트럭이 안 비킴: %s, x %s" % [pic.acts, x])
	_check(not m.town._bubble.visible, "펑크인데 휴게소 말풍선이 보임")
	m.incident_kinds[0] = "drowsy"
	await _put("drive")
	await _put("incident")
	var bubble: Label = m.town._bubble
	var rest_now: Array = pic.stops_shown.filter(func(x): return x[0] == "rest" and x[2] == "stop")
	_check(pic.acts.has("rest") and rest_now.size() == 1, "졸음운전 돌발인데 휴게소 그림이 없음: %s / %s" % [pic.acts, pic.stops_shown])
	_check(bubble.is_visible_in_tree() and bubble.text == "잠깐 쉬어갈게요" and m.canvas_rect.encloses(bubble.get_global_rect()),
			"휴게소 말풍선 '%s' 보임 %s, 캔버스 안 %s" % [bubble.text, bubble.is_visible_in_tree(), m.canvas_rect.encloses(bubble.get_global_rect())])
	_canvas_texts = _no_text_in_canvas()
	await _put("drive")
	_check(not bubble.visible and is_equal_approx(m.town.truck.position.x, pic.canvas.x / 2.0), "돌발이 끝났는데 말풍선·비킨 자리가 남음")
	t.lap_delay = 0.0
	t.lap_route = ""

	# 주택가 연속 배송: 1번 집 앞에 섰다가 끝나는 순간 2번 집도 같이 (chain 이벤트) → 기사가 옆집까지
	var n: int = Trip.stops(b, s, 0)
	t.lap_chain = PackedByteArray()
	t.lap_chain.resize(n)
	t.lap_chain.fill(0)
	t.lap_chain[1] = 1   # 2번 집은 1번 집에서 같이
	var stop_end := -1.0
	var c := 0.0
	var seen_stop := false
	while c < Trip.lap_seconds(b, s, 0):   # 1번 집 앞에 서 있다가 다시 달리는 때
		t.lap_clock = c
		var here: String = Trip.phase(b, s, 0)
		if here == "stop" and is_equal_approx(Trip.lap_stop_progress(b, s, 0), 1.0):
			seen_stop = true
		elif seen_stop:
			stop_end = c
			break
		c += 0.01
	_check(stop_end > 0.0, "1번 집 앞에 서는 때를 못 찾음")
	t.lap_clock = stop_end - 0.02
	t.lap_delivered = 0
	Engine.time_scale = 1.0
	var ran := false
	for k in 3000:
		await process_frame
		if pic.acts.has("chain"):
			ran = true
			break
	Engine.time_scale = 0.0
	_check(ran and pic._chain_left > 0.0, "연속 배송이 걸렸는데 옆집까지 뛰어가는 그림이 없음: %s" % [pic.acts])


## 캔버스(SubViewport) 안의 글자·버튼 노드 이름들
func _no_text_in_canvas() -> Array:
	var texts := []
	for node in m.stage.find_children("*", "", true, false):
		if node is Label or node is Button or node is RichTextLabel or node is LineEdit:
			texts.append(node.name)
	return texts


# ---------------- ⑩ 200번·100번 ----------------

func _round_trips() -> void:
	var b = m.balance
	var s = m.state
	Engine.time_scale = 1.0
	var bad := 0
	for i in 200:
		await Walk.to_drive(self, m)   # 진짜 누르기
		var big_ok: bool = m.screen.mode == ScreenMode.Mode.FULL and m.town.view == "drive" and m.town._speed_label.is_visible_in_tree()
		await Walk.to_small(self, m)   # 진짜 [작게]
		var small_ok: bool = m.screen.mode == ScreenMode.Mode.SMALL and m.town.view == "small" and m.town._speed_label.is_visible_in_tree()
		if not (big_ok and small_ok):
			bad += 1
			if bad <= 3:
				_check(false, "%d번째: 큰 화면 %s / 작은 창 %s" % [i + 1, big_ok, small_ok])
	_check(bad == 0, "200번 중 %d번 상태가 틀림" % bad)
	var wrong := 0
	for i in 100:
		s.truck(0).lap_route = "long" if i % 2 == 0 else ""
		await _frames(2)
		wrong += 0 if m.town.picture.route == Trip.route_id(s, 0) else 1
	_check(wrong == 0, "노선 바꾸기 100번 중 %d번 맵이 노선과 다름" % wrong)
	Engine.time_scale = 0.0


# ---------------- ⑰⑱⑲⑳ U6 ----------------

func _stops_pure() -> void:
	var lap: float = Feel.ROAD_MAPS["town"]["lap"]
	# U14b 구간 길이 = lap ÷ (서는 곳 + 1), 진짜 배수가 화면 배수(3배 상한, 움직임 줄이기 1배)를 넘으면 그만큼 짧게
	_check(is_equal_approx(Road.leg_length(lap, 20, 1.0, 1.0), lap / 21.0) and is_equal_approx(Road.leg_length(lap, 20, 3.0, 3.0), lap / 21.0)
			and is_equal_approx(Road.leg_length(lap, 20, 6.0, 6.0), lap / 42.0) and is_equal_approx(Road.leg_length(lap, 20, 1.0, 3.0), lap / 63.0)
			and is_equal_approx(Road.leg_length(lap, 40, 1.0, 1.0), lap / 41.0), "구간 길이 %s / %s / %s / %s" % [Road.leg_length(lap, 20, 1.0, 1.0),
			Road.leg_length(lap, 20, 3.0, 3.0), Road.leg_length(lap, 20, 6.0, 6.0), Road.leg_length(lap, 20, 1.0, 3.0)])
	# 땅 빠르기 = 구간 길이 ÷ 구간 초, 구간 초 ∝ 1 ÷ 진짜 배수 → 구간 길이 × 진짜 배수 ∝ 1·2·3·3·3배 (UI_PLAN 3.4), 움직임 줄이기면 늘 1배
	for mult: float in [1.0, 2.0, 3.0, 6.0, 24.8]:
		var base := Road.leg_length(lap, 20, 1.0, 1.0)
		_check(is_equal_approx(Road.leg_length(lap, 20, mult, mult) * mult / base, minf(mult, 3.0))
				and is_equal_approx(Road.leg_length(lap, 20, minf(mult, 1.0), mult) * mult / base, 1.0),
				"배수 %s: 땅 빠르기 %s배 (기대 %s), 움직임 줄이기 %s배" % [mult, Road.leg_length(lap, 20, mult, mult) * mult / base, minf(mult, 3.0),
				Road.leg_length(lap, 20, minf(mult, 1.0), mult) * mult / base])
	# 서는 곳 목록: 연속 배송 곳은 빼고 앞 곳에 옆집, 졸음운전 바퀴 휴게소 n + 0.5, 복귀 길에서 다음 바퀴 곳 미리, 싣는 중(진행 0)에 1·2번 곳
	var chain := PackedByteArray([0, 1, 0, 0])   # 곳 2는 곳 1에서 같이
	var a := Road.stop_places(0.3, 4, chain, false, 0.5, 3.0)
	_check(a == [[1.0, "stop", true], [3.0, "stop", false]], "연속 배송 곳을 안 건너뜀: %s" % [a])
	var r := Road.stop_places(4.2, 4, chain, true, 0.5, 3.0)
	_check(r == [[4.0, "stop", false], [4.5, "rest", false], [6.0, "stop", false], [7.0, "stop", false]], "복귀 길 휴게소·다음 바퀴 곳이 틀림: %s" % [r])
	_check(Road.stop_places(4.2, 4, chain, false, 0.5, 3.0) == [[4.0, "stop", false], [6.0, "stop", false], [7.0, "stop", false]], "졸음운전 아닌데 휴게소")
	_check(Road.stop_places(0.0, 4, PackedByteArray(), false, 0.5, 2.0) == [[1.0, "stop", false], [2.0, "stop", false]], "싣는 중에 1·2번 곳이 안 보임")
	_check(Road.stop_places(2.6, 4, PackedByteArray(), false, 0.5, 0.3).is_empty(), "범위 밖 곳이 보임: %s" % [Road.stop_places(2.6, 4, PackedByteArray(), false, 0.5, 0.3)])


## 게임 화면 (U14b): 시골 1번 집으로 가는 구간 여러 곳에서 다가오는 집 = 트럭 깊이 + (1 − 진행 몫) × 구간 길이 (거리에 고르게),
## 2번 집은 구간 길이만큼 뒤에 미리, 떠나면 1번 집은 땅과 같이 뒤로 흘러 사라짐
func _stops_game() -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var pic = m.town.picture
	await _route("town")
	t.lap_chain = PackedByteArray()
	t.lap_delay = 0.0
	var start := _first("drive")
	var arrive := _first("stop", start)
	var last := INF
	for f: float in [0.05, 0.3, 0.6, 0.9, 0.99]:
		t.lap_clock = lerpf(start, arrive, f)
		await _frames(2)
		var p: float = Trip.lap_stop_progress(b, s, 0)
		var want: float = pic.near_z() + (1.0 - (p - floorf(p))) * pic.leg_len
		var shown: Array = pic.stops_shown.filter(func(x): return x[2] == "ahead").map(func(x): return x[1])
		shown.sort()
		_check(Trip.phase(b, s, 0) == "drive" and shown.size() >= 2 and is_equal_approx(shown[0], want) and is_equal_approx(shown[1] - shown[0], pic.leg_len)
				and want < last, "구간 %.2f (진행 %.3f): 다가오는 집 %s (기대 %s, 다음 집 + %s, 앞 %s)" % [f, p, shown, want, pic.leg_len, last])
		last = want
	# 떠나면 1번 집은 땅과 같이 뒤로 (트럭 깊이 − 지난 몫 × 구간 길이), 트럭 깊이 − 0.5보다 가까우면 사라짐
	var leave := _first("drive", arrive)
	var next := _first("stop", leave)
	for f: float in [0.05, 0.3]:
		t.lap_clock = lerpf(leave, next, f)
		await _frames(2)
		var p: float = Trip.lap_stop_progress(b, s, 0)
		var gone: Array = pic.stops_shown.filter(func(x): return x[2] == "stop")
		var want: float = pic.near_z() - (p - 1.0) * pic.leg_len
		if want >= Feel.ROAD_NEAR_CLIP:
			_check(gone.size() == 1 and is_equal_approx(gone[0][1], want), "떠난 뒤 진행 %.3f: 1번 집 %s (기대 %s)" % [p, gone, want])
		else:
			_check(gone.is_empty(), "한참 지나도 1번 집이 남음: %s" % [gone])


## ⑱ 노선·돌발별로 서는 프레임: 바로 앞 프레임은 다가오는 중(트럭 깊이 바로 뒤), 선 프레임은 트럭 깊이 (U14: 보이는 바퀴 바닥 줄)
func _arrivals() -> void:
	var s = m.state
	var t = s.truck(0)
	await _route("town")
	t.lap_chain = PackedByteArray()
	await _arrive("stop", "house", "시골 집")
	t.lap_route = "long"
	await _frames(2)
	await _arrive("stop", "warehouse", "고속도로 창고")
	t.lap_delay = 500.0
	m.incident_kinds[0] = "drowsy"
	await _arrive("incident", "rest", "휴게소 (졸음운전)")
	t.lap_delay = 0.0
	m.incident_kinds.erase(0)
	t.lap_route = ""
	await _route("city")
	var n: int = Trip.stops(m.balance, s, 0)
	t.lap_chain = PackedByteArray()
	t.lap_chain.resize(n)
	t.lap_chain.fill(0)
	t.lap_chain[1] = 1   # 2번 집은 1번 집에서 같이
	t.lap_delivered = 0
	await _arrive("stop", "house", "주택가 연속 배송", true)
	t.lap_chain = PackedByteArray()


func _arrive(want: String, kind: String, what: String, chain := false) -> void:
	var t = m.state.truck(0)
	var pic = m.town.picture
	var c := _first(want, _first("drive"))
	_check(c > 0.0, "%s: phase '%s'인 때를 못 찾음" % [what, want])
	t.lap_clock = c - 0.01
	await _frames(2)
	var before: Array = pic.stops_shown.duplicate(true)
	var near_ahead: Array = before.filter(func(x): return x[2] == "ahead" and x[0] == kind).map(func(x): return x[1])
	var ahead: float = near_ahead.min() if not near_ahead.is_empty() else INF
	var gap: float = minf(Feel.CHAIN_GAP, pic.leg_len / 2.0)
	t.lap_clock = c
	await _frames(1)
	var here: Array = pic.stops_shown.duplicate(true)
	var at: Array = here.filter(func(x): return x[2] == "stop")
	var near: float = pic.near_z()
	_check(at.size() == 1 and at[0][0] == kind and is_equal_approx(at[0][1], near),
			"%s: 선 프레임에 서는 곳 %s (기대 %s가 트럭 깊이 %s)" % [what, here, kind, near])
	_check(ahead > near and ahead < near + 0.05 and before.any(func(x): return x[2] == "ahead" and x[0] == kind),
			"%s: 바로 앞 프레임 다가오는 곳 %s / %s (트럭 깊이 바로 뒤여야)" % [what, ahead, before])
	if chain:
		var side_now: Array = here.filter(func(x): return x[2] == "chain")
		var side_before: Array = before.filter(func(x): return x[2] == "chain")
		_check(side_now.size() == 1 and is_equal_approx(side_now[0][1], near + gap), "%s: 선 프레임 옆집 %s (기대 트럭 깊이 + 옆집 간격)" % [what, side_now])
		_check(side_before.size() == 1 and is_equal_approx(side_before[0][1], ahead + gap), "%s: 다가올 때 옆집이 같이 안 옴 %s" % [what, before])


## ⑲ 레일: 줄마다 가까운 구간부터 이웃끼리 앞 구간 먼 바닥 ↔ 뒤 구간 가까운 바닥 거리 (틈이든 겹침이든) ≤ 1칸, 거리 순서가 안 뒤집힘
func _edges() -> void:
	var m_town: Dictionary = Feel.ROAD_MAPS["town"]
	for kind: String in ["guardrail", "fence", "wall"]:
		var art: Texture2D = Truck.load_art(m_town["art"][kind][0])
		var size: Vector2 = Feel.ROAD_ITEM_SIZE[kind]
		_check(art == null or art.get_size() == size, "%s 그림 %s ≠ ROAD_ITEM_SIZE %s (레일 높이·구간 길이를 이걸로 잡음)" % [kind, art.get_size() if art else null, size])
		var want := size.x / size.y * Feel.EDGE_DEPTH
		var got := Feel.EDGE_SECTION / Road.rail_count(kind)
		_check(absf(got / want - 1.0) <= 0.05, "%s 구간 길이 %.3f가 그림 비율대로(%.3f)가 아님 (늘어지거나 눌림)" % [kind, got, want])
	var worst := 0.0
	var pairs := 0
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		for bend: float in [-1.0, 0.0, 1.0]:
			var t := 0.0
			while t < 40.0:
				for row: Array in m_town["edges"]:
					var segs: Array = Road.rail(row[1], t)
					_check(segs.size() > 1 and segs[0][1] <= Feel.ROAD_NEAR_CLIP and segs[-1][2] >= Road.far(),
							"달린 거리 %.2f 줄 %s: 레일이 가까운 끝(%s)~지평선(%s)을 다 못 덮음 (%s ~ %s)" % [t, row[0], Feel.ROAD_NEAR_CLIP, Road.far(), segs[0][1], segs[-1][2]])
					for i in range(1, segs.size()):
						var a: Array = segs[i - 1]
						var b: Array = segs[i]
						var gap: float = (Road.rail_quad(b[0], b[1], b[2], row[0], canvas, bend)[0] - Road.rail_quad(a[0], a[1], a[2], row[0], canvas, bend)[1]).length()
						worst = maxf(worst, gap)
						pairs += 1
						if gap > 1.0 or b[1] < a[2] - 0.0001:
							_check(false, "캔버스 %s 커브 %s 달린 거리 %.2f 줄 %s: 구간 %s(z %.3f~%.3f)와 앞 구간(%.3f~%.3f) 틈·겹침 %.2f칸" % [canvas.x, bend, t, row[0], b[0], b[1], b[2], a[1], a[2], gap])
				t += 0.37
	print("    이웃 구간 %d쌍, 가장 큰 틈·겹침 %.4f칸" % [pairs, worst])


## ㉙ U14 크기 (그림이 쓰는 pic._item_rect 그대로): 시골 길가 그림 4종 + 도형 창고를 지평선 → 화면 밖까지 거리 0.05씩 (= 달린 거리 0.05).
## 그린 높이가 줄지 않고 한 걸음에 STEP_RATIO배 또는 +1칸보다 크게 안 뜀, 트럭 깊이에서 원본 ±1, 높이 ÷ 그 줄 길 폭 = 원본 높이 ÷ 트럭 줄 길 폭 (±1칸)
func _smooth_size() -> void:
	var pic = m.town.picture
	var keep: Array = [pic.canvas, pic.bend]
	var md: Dictionary = Feel.ROAD_MAPS["town"]
	var near: float = pic.near_z()
	var road_near := Road.half_width(near) * 2.0
	var bad := []
	var steps := 0
	var worst := 1.0
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		pic.canvas = canvas
		pic.bend = 0.0
		var screen := Rect2(Vector2.ZERO, canvas)
		for item: Array in [["house", -1.8, 0], ["tree", -1.8, 0], ["tree", 1.8, 1], ["bush", 1.8, 0], ["warehouse", 1.6, 0]]:
			var tx: Texture2D = pic._item_tex(md, item[0], item[2])
			var full: Vector2 = Vector2(tx.get_size()) if tx != null else Feel.ROAD_ITEM_SIZE[item[0]]
			var at_near: Rect2 = pic._item_rect(md, item[0], near, item[1], item[2], signf(item[1]))
			if absf(at_near.size.x - full.x) > 1.0 or absf(at_near.size.y - full.y) > 1.0:
				bad.append("%s %s: 트럭 깊이 크기 %s (원본 %s)" % [canvas.x, item, at_near.size, full])
			var z := Road.far()
			var last := 0.0
			while z >= Feel.ROAD_NEAR_CLIP:
				var r: Rect2 = pic._item_rect(md, item[0], z, item[1], item[2], signf(item[1]))
				if z < near and not r.intersects(screen):
					break   # 화면 밖으로 나감
				var h := r.size.y
				var want := full.y * Road.half_width(z) * 2.0 / road_near
				if h < last or (last > 0.0 and h > maxf(last * STEP_RATIO, last + 1.0)) or absf(h - want) > 1.0:
					bad.append("%s %s z %.2f: 높이 %s (앞 %s, 길 폭 비율로 %.1f)" % [canvas.x, item, z, h, last, want])
				if last > 0.0:
					worst = maxf(worst, h / last)
				last = h
				steps += 1
				z -= 0.05
	pic.canvas = keep[0]
	pic.bend = keep[1]
	print("    트럭 깊이 %.3f (보이는 바퀴 바닥 y %s), %d걸음, 한 걸음 가장 큰 배수 %.3f" % [near, pic.truck_ground.end.y, steps, worst])
	_check(bad.is_empty() and steps > 500, "틀림 %d개: %s" % [bad.size(), bad.slice(0, 5)])


## ㉚ 바탕 그림 = 바로 위 단계: 순수 (배율 → 25/50/100) + 게임 화면 (길가 물건마다 그 네모에 그린 그림 = 그 거리 배율의 단계 그림, 파일이 없으면 원본)
func _tiers() -> void:
	for pair: Array in [[0.05, 25], [0.25, 25], [0.2501, 50], [0.5, 50], [0.5001, 100], [1.0, 100], [2.5, 100]]:
		_check(Road.art_tier(pair[0]) == pair[1], "배율 %s → %d (기대 %d)" % [pair[0], Road.art_tier(pair[0]), pair[1]])
	var pic = m.town.picture
	var keep: Vector2 = pic.canvas
	var md: Dictionary = Feel.ROAD_MAPS["town"]
	var bad := []
	var seen := {}
	await _route("town")
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		pic.canvas = canvas
		for t: float in [0.0, 2.4, 5.0, 8.6]:
			pic.log = []
			await _draw_at(pic, t)
			var ops: Array = pic.log
			pic.log = null
			for it: Array in Road.roadside("town", t):
				var r: Rect2 = pic._item_rect(md, it[0], it[1], it[2], it[3], it[4])
				var path: String = pic._item_path(md, it[0], it[3])
				var tier := Road.art_tier(Road.item_scale(it[1], pic.near_z()))
				var want := Road.tier_path(path, tier)
				if pic.tex(want) == null:
					want = path
				var tx: Texture2D = pic.tex(want)
				if not ops.any(func(o): return o[0] == "uv" and o[1][0] == r.position and o[1][2] == r.end and o[3] == tx):
					bad.append("%s 거리 %s %s z %.2f: %s를 그 네모 %s에 안 그림" % [canvas.x, t, it[0], it[1], want.get_file(), r])
				seen[tier if want != path else 100] = true
	pic.canvas = keep
	pic.set_process(true)
	await _frames(2)
	_check(bad.is_empty() and seen.has(25) and seen.has(50) and seen.has(100), "단계 %s, 틀림 %s" % [seen.keys(), bad.slice(0, 5)])


## ㉛ 묶음 물건(나무·덤불)도 기준 물체 거리가 아니라 제 거리로: 그린 크기 = 원래 크기 × 트럭 깊이 ÷ 제 거리 (반올림 ±0.5). 한 바퀴 0.25씩.
## 서는 곳 묶음도 같은 그리기(_draw_stop → _draw_item). 그림자는 그림 폭 × SHADOW_WIDTH (㉓)
func _group_scale() -> void:
	var pic = m.town.picture
	var md: Dictionary = Feel.ROAD_MAPS["town"]
	var near: float = pic.near_z()
	var bad := []
	var members := 0
	var t := 0.0
	while t < _loop(md):
		for it: Array in Road.roadside("town", t):
			var tx: Texture2D = pic._item_tex(md, it[0], it[3])
			var full: Vector2 = Vector2(tx.get_size()) if tx != null else Feel.ROAD_ITEM_SIZE[it[0]]
			var r: Rect2 = pic._item_rect(md, it[0], it[1], it[2], it[3], it[4])
			var want: Vector2 = full * near / it[1]
			if absf(r.size.x - want.x) > 0.5001 or absf(r.size.y - want.y) > 0.5001:
				bad.append("거리 %.2f %s z %.2f 묶음 %s: %s (기대 %s)" % [t, it[0], it[1], it[5], r.size, want])
			if str(it[5]).contains(":") and Road.roadside("town", t).any(func(o): return o[5] == it[5] and o[1] != it[1]):
				members += 1
		t += 0.25
	_check(bad.is_empty() and members > 0, "묶음 물건 %d개, 틀림 %s" % [members, bad.slice(0, 5)])


## ㉜ 설 때: 서는 집 발밑 y = 보이는 트럭 바닥 y ±2, 그때 집 = 원본 크기 ±1 (180·480). 작은 창에서 보이는 폭은 [참고]로
func _stop_foot() -> void:
	var pic = m.town.picture
	var t = m.state.truck(0)
	await _route("town")
	t.lap_chain = PackedByteArray()
	t.lap_delay = 0.0
	var arrive := _first("stop", _first("drive"))
	t.lap_clock = arrive - 0.01
	await _frames(2)
	t.lap_clock = arrive
	await _frames(2)
	var keep: Vector2 = pic.canvas
	var ground: float = pic.truck_ground.end.y
	var tx: Texture2D = pic._item_tex(Feel.ROAD_MAPS["town"], "house", 0)
	var full: Vector2 = Vector2(tx.get_size()) if tx != null else Feel.ROAD_ITEM_SIZE["house"]
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		pic.canvas = canvas
		await _draw_at(pic, pic.travel)
		var house: Array = pic.marks.filter(func(mk): return mk[5] == "stop:stop" and mk[0] == "house")
		_check(house.size() == 1 and absf(house[0][1].end.y - ground) <= 2.0 and absf(house[0][1].size.x - full.x) <= 1.0 and absf(house[0][1].size.y - full.y) <= 1.0,
				"캔버스 %s: 서는 집 %s, 트럭 바닥 y %s, 원본 %s" % [canvas.x, house.map(func(mk): return mk[1]), ground, full])
		if not house.is_empty():
			var r: Rect2 = house[0][1]
			print("    캔버스 %d: 서는 집 %s, 발밑 y %s (트럭 바닥 %s), 캔버스 안에 보이는 폭 %s칸" % [canvas.x, r, r.end.y, ground, maxf(0.0, minf(r.end.x, canvas.x) - maxf(r.position.x, 0.0))])
	pic.canvas = keep
	pic.set_process(true)
	await _frames(2)


## ㉝ 풀·길 줄무늬: 두 색 차이가 보임 (풀 0.04~0.07, 견본 영상 오른쪽 약 0.05), 달린 거리 d만큼 띠가 d만큼 다가옴 (순수),
## 게임 화면은 띠마다 길 회색(짝/홀)이 그 띠 사다리꼴·짝수 띠는 밝은 풀이 그 띠 y 그대로 (180·480), 설 때(배달 모습 0) 멈추고 달리면 흐름
func _stripes() -> void:
	var md: Dictionary = Feel.ROAD_MAPS["town"]
	var g: Array = md["grass"]
	var rd: Array = md["road"]
	var diff := maxf(absf(g[0].r - g[1].r), maxf(absf(g[0].g - g[1].g), absf(g[0].b - g[1].b)))
	var road_diff := maxf(absf(rd[0].r - rd[1].r), maxf(absf(rd[0].g - rd[1].g), absf(rd[0].b - rd[1].b)))
	_check(diff >= 0.04 and diff <= 0.07 and road_diff >= 0.02, "풀 두 색 차이 %.3f (0.04~0.07), 길 %.3f (0.02 이상)" % [diff, road_diff])
	var d := 0.13
	for t: float in [0.0, 0.37, 5.2, 11.9]:
		var later: Array = Road.bands(t + d)
		for b: Array in Road.bands(t):
			if b[1] - d < 1.0 or b[0] >= Road.far() - 0.0001:   # 아래 끝·지평선에서 잘린 띠
				continue
			_check(later.any(func(c): return is_equal_approx(c[0], b[0] - d) and is_equal_approx(c[1], b[1] - d) and c[2] == b[2]),
					"달린 거리 %s → +%s: 띠 %s가 같은 만큼 안 다가옴" % [t, d, b])
	var pic = m.town.picture
	var keep: Vector2 = pic.canvas
	var bad := []
	var n := 0
	await _route("town")
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		pic.canvas = canvas
		for t: float in [2.0, 2.13]:
			pic.log = []
			await _draw_at(pic, t)
			var ops: Array = pic.log
			pic.log = null
			for b: Array in Road.bands(t):
				var q := PackedVector2Array([Road.project(b[0], -1.0, canvas, pic.bend), Road.project(b[0], 1.0, canvas, pic.bend),
						Road.project(b[1], 1.0, canvas, pic.bend), Road.project(b[1], -1.0, canvas, pic.bend)])
				var road_ok: bool = ops.any(func(o): return o[0] == "poly" and o[2] == rd[0 if b[2] else 1] and o[1] == q)
				var y0 := Road.row_y(b[0], canvas.y)
				var y1 := Road.row_y(b[1], canvas.y)
				var grass_ok: bool = not b[2] or ops.any(func(o): return o[0] == "poly" and o[2] == g[0] and is_equal_approx(o[1][0].y, y0) and is_equal_approx(o[1][2].y, y1))
				n += 1
				if not road_ok or not grass_ok:
					bad.append("캔버스 %s 거리 %s 띠 %s: 길 %s 풀 %s" % [canvas.x, t, b, road_ok, grass_ok])
	pic.canvas = keep
	pic.set_process(true)
	_check(bad.is_empty() and n > 20, "띠 %d개 봄, 틀림 %s" % [n, bad.slice(0, 5)])
	# U14b: 땅은 진행도로만 흐름 → 서 있는 동안(lap_clock이 가도) 안 흐르고 달리면 흐름
	var tk = m.state.truck(0)
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	var arrive := _first("stop", _first("drive"))
	tk.lap_clock = arrive
	await _frames(2)
	var at: float = pic.travel
	tk.lap_clock = arrive + 0.2 * Trip.unload_left(m.balance, m.state, 0)   # 정차 0.5초 × 남는 몫 안
	await _frames(2)
	_check(Trip.phase(m.balance, m.state, 0) == "stop" and pic.travel == at, "섰는데 줄무늬가 흐름 (달린 거리 %s → %s)" % [at, pic.travel])
	tk.lap_clock = _first("drive", arrive) + 0.3
	await _frames(2)
	_check(pic.travel > at, "달리는데 줄무늬가 안 흐름 (달린 거리 %s → %s)" % [at, pic.travel])


## ㉞ U14b 한 땅 거리 (시골, 게임 시간은 멈추고 lap_clock만 놓음):
## 1번 집으로 가는 구간 다섯 곳에서 땅 거리(= 줄무늬·점선·어깨·밭은 이 거리의 함수, ㉝)·길가 물건(같은 물건)·1번 집이 같은 만큼 옴 (비율 1 ±0.02),
## 섬 → 떠남 앞뒤와 바퀴가 바뀌는 앞뒤(복귀 길 끝 → 싣기)에 땅 거리·서는 집이 안 튐 (그 사이 진행만큼만), 섰을 때 다음 집이 구간 길이 뒤에 미리,
## 정차 동안 땅·서는 집 그대로. 가장 빠를 때(3배 상한) 한 프레임(작은 창 SMALL_FPS)에 줄무늬가 가는 몫은 띠 반보다 작음 ([참고]로 칸 수)
func _one_ground() -> void:
	var b = m.balance
	var s = m.state
	var tk = s.truck(0)
	var pic = m.town.picture
	await _route("town")
	tk.lap_chain = PackedByteArray()
	tk.lap_delay = 0.0
	var start := _first("drive")
	var arrive := _first("stop", start)
	var bad := []
	var prev := []   # [땅 거리, 1번 집 거리, {길가 물건: 거리}]
	for f: float in [0.1, 0.3, 0.5, 0.7, 0.9]:
		tk.lap_clock = lerpf(start, arrive, f)
		await _frames(2)
		var houses: Array = pic.stops_shown.filter(func(x): return x[2] == "ahead").map(func(x): return x[1])
		houses.sort()
		var items := {}
		for it: Array in Road.roadside("town", pic.travel):
			items["%s:%s:%s" % [it[5], it[0], it[2]]] = it[1]
		var cur := [pic.travel, houses[0] if not houses.is_empty() else INF, items]
		if not prev.is_empty():
			var ground: float = cur[0] - prev[0]
			var came: float = prev[1] - cur[1]
			var same := 0
			for key: String in cur[2]:
				if prev[2].has(key):
					same += 1
					if absf((prev[2][key] - cur[2][key]) / ground - 1.0) > 0.02:
						bad.append("구간 %.1f 물건 %s: %.4f 옴 (땅 %.4f)" % [f, key, prev[2][key] - cur[2][key], ground])
			if ground <= 0.0 or absf(came / ground - 1.0) > 0.02 or same == 0:
				bad.append("구간 %.1f: 땅 %.4f, 1번 집 %.4f 옴, 같은 물건 %d개" % [f, ground, came, same])
		prev = cur
	_check(bad.is_empty(), "같은 땅 거리가 아님: %s" % [bad.slice(0, 5)])
	# 섬 → 떠남 앞뒤: 땅 거리는 그 사이 진행 × 구간 길이만큼만, 1번 집 = 트럭 깊이 + (1 − 진행) × 구간 길이 (선 프레임 = 트럭 깊이)
	var leave := _first("drive", arrive)
	var leg_s := arrive - start
	var last := []
	for c: float in [arrive - 0.01, arrive, arrive + 0.2 * Trip.unload_left(b, s, 0), leave, leave + 0.01]:
		tk.lap_clock = c
		await _frames(2)
		var p: float = Trip.lap_stop_progress(b, s, 0)
		var want: float = pic.near_z() + (1.0 - p) * pic.leg_len
		var one: Array = pic.stops_shown.filter(func(x): return x[0] == "house" and x[2] != "chain" and absf(x[1] - want) < 0.0001)
		if one.size() != 1:
			bad.append("lap_clock %.3f (진행 %.4f): 1번 집 %s 아님 (%s)" % [c, p, want, pic.stops_shown])
		if not last.is_empty():
			var step: float = pic.travel - last[0]
			var allow: float = maxf(0.0, (c - last[1]) / leg_s) * pic.leg_len + 0.0001
			if step < 0.0 or step > allow:
				bad.append("lap_clock %.3f → %.3f: 땅 거리 %.4f 뜀 (허용 %.4f)" % [last[1], c, step, allow])
		if Trip.phase(b, s, 0) == "stop":
			var shown: Array = pic.stops_shown.filter(func(x): return x[2] == "ahead").map(func(x): return x[1])
			if last.size() > 3 and last[3] == "stop" and (pic.travel != last[0] or pic.stops_shown != last[2]):
				bad.append("정차 동안 땅·서는 집이 움직임: %s → %s" % [last[2], pic.stops_shown])
			if not shown.any(func(z): return is_equal_approx(z, pic.near_z() + pic.leg_len)):
				bad.append("섰을 때 다음 집이 구간 길이(%s) 뒤에 없음: %s" % [pic.leg_len, shown])
		last = [pic.travel, c, pic.stops_shown.duplicate(true), Trip.phase(b, s, 0)]
	_check(bad.is_empty(), "구간이 바뀔 때·설 때 틀림: %s" % [bad.slice(0, 5)])
	# 바퀴가 바뀌는 앞뒤: 복귀 길 끝 → 다음 바퀴 싣기 (진행 n + 1 → 0). 땅 거리·다음 바퀴 1번 집이 그 사이 진행만큼만
	var lap: float = Trip.lap_seconds(b, s, 0)
	tk.lap_clock = lap - 0.01
	await _frames(2)
	var t0: float = pic.travel
	var z0: Array = pic.stops_shown.filter(func(x): return x[2] == "ahead").map(func(x): return x[1])
	tk.lap_clock = 0.0
	await _frames(2)
	var z1: Array = pic.stops_shown.filter(func(x): return x[2] == "ahead").map(func(x): return x[1])
	var allow: float = 0.01 / leg_s * pic.leg_len * 1.5 + 0.0001
	_check(Trip.phase(b, s, 0) == "load" and not z0.is_empty() and not z1.is_empty() and pic.travel - t0 >= 0.0 and pic.travel - t0 <= allow
			and absf(z0.min() - z1.min()) <= allow, "바퀴가 바뀔 때 땅 거리 %.4f·1번 집 %s → %s 뜀 (허용 %.4f)" % [pic.travel - t0, z0, z1, allow])
	# 가장 빠를 때: 3배 상한이라 노선·배수와 상관없이 땅 빠르기 = lap × 3 ÷ (1배 한 바퀴 달리는 초). 지금 바퀴(+20 = 3배)로 잼
	tk.star = 20
	await _frames(2)
	start = _first("drive")
	arrive = _first("stop", start)
	tk.lap_clock = lerpf(start, arrive, 0.5)
	await _frames(2)
	var speed: float = pic.leg_len / (arrive - start)
	var per_frame: float = speed / Feel.SMALL_FPS
	var near: float = pic.near_z()
	var px_bottom: float = per_frame * (270.0 - Feel.HORIZON_Y) / (1.0 - 1.0 / Road.far())   # 캔버스 아래 끝(거리 1) 줄이 움직이는 칸
	print("    가장 빠를 때 (배수 %.1f, 3배 상한): 땅 %.2f 거리/초, %d fps 한 프레임 %.3f 거리 = 줄무늬 띠(%s)의 %.0f%%, 캔버스 아래 끝 %.1f칸·트럭 줄 %.1f칸"
			% [Trip.speed_mult(b, s, 0), speed, Feel.SMALL_FPS, per_frame, Feel.ROAD_SEGMENT, per_frame / Feel.ROAD_SEGMENT * 100.0, px_bottom, px_bottom / (near * near)])
	_check(per_frame < Feel.ROAD_SEGMENT / 2.0, "가장 빠를 때 한 프레임에 줄무늬 띠 반 넘게 감 (%.3f / %s)" % [per_frame, Feel.ROAD_SEGMENT])


## ㉒ 같은 쪽 길가 물체 그림 네모(캔버스 안 부분)끼리 겹침 0, 레일 사다리꼴과 겹친 넓이 0.5칸² 이하. 네모는 그림이 쓰는 것 그대로 (pic._item_rect)
## U14: 지평선까지 그려서, 먼 쪽 물건이 FAR_TINY_PX보다 작으면(지평선 쪽, 커브 때 먼 줄이 옆으로 밀려 가까운 물건 뒤로 감) 원근으로 가려지는 것이라 뺌 (먼 것부터 그려 뒤에 가려짐)
func _no_overlap() -> void:
	var m_town: Dictionary = Feel.ROAD_MAPS["town"]
	var pic = m.town.picture
	var keep: Array = [pic.canvas, pic.bend]
	var loop := _loop(m_town)
	var bad := 0
	var pairs := 0
	var rail_pairs := 0
	var tiny := 0
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		var screen := Rect2(Vector2.ZERO, canvas)
		for bend: float in [-1.0, 0.0, 1.0]:
			pic.canvas = canvas
			pic.bend = bend
			var t := 0.0
			while t < loop:
				var boxes := []   # [옆 부호, 캔버스 안 네모, 이름]
				for it: Array in Road.roadside("town", t):
					_check(it[1] <= Road.far(), "달린 거리 %.2f: %s가 지평선보다 멂 (z %.2f)" % [t, it[0], it[1]])
					var r: Rect2 = pic._item_rect(m_town, it[0], it[1], it[2], it[3], it[4]).intersection(screen)
					if r.has_area():
						boxes.append([signf(it[2]), r, "%s(옆 %s, z %.2f, 묶음 %s)" % [it[0], it[2], it[1], it[5]], it[5],
								pic._item_rect(m_town, it[0], it[1], it[2], it[3], it[4]).size.y])
				var quads := []   # [옆 부호, 사다리꼴, 둘레 네모]
				for row: Array in m_town["edges"]:
					for seg: Array in Road.rail(row[1], t):
						var q := Road.rail_quad(seg[0], seg[1], seg[2], row[0], canvas, bend)
						quads.append([signf(row[0]), q, Rect2(q[0], Vector2.ZERO).expand(q[1]).expand(q[2]).expand(q[3])])
				for i in boxes.size():
					var a: Array = boxes[i]
					for j in range(i + 1, boxes.size()):
						if boxes[j][0] == a[0] and boxes[j][3] != a[3]:   # U12: 묶음 안 겹침은 일부러 (깊이). 묶음끼리만
							if a[4] < FAR_TINY_PX:   # U14: a가 먼 쪽 (roadside는 먼 것부터)
								tiny += 1
								continue
							pairs += 1
							if a[1].intersects(boxes[j][1]):   # 맞닿기만 하면 안 겹침
								bad += 1
								_check(bad > 5, "캔버스 %s 커브 %s 달린 거리 %.2f: %s %s ↔ %s %s 겹침" % [canvas.x, bend, t, a[2], a[1], boxes[j][2], boxes[j][1]])
					var poly := PackedVector2Array([a[1].position, Vector2(a[1].end.x, a[1].position.y), a[1].end, Vector2(a[1].position.x, a[1].end.y)])
					for q: Array in quads:
						if q[0] != a[0] or not q[2].intersects(a[1]):
							continue
						rail_pairs += 1
						var area := 0.0
						for p: PackedVector2Array in Geometry2D.intersect_polygons(poly, q[1]):
							area += _area(p)
						if area > 0.5:
							bad += 1
							_check(bad > 5, "캔버스 %s 커브 %s 달린 거리 %.2f: %s %s가 레일 %s와 %.1f칸² 겹침" % [canvas.x, bend, t, a[2], a[1], q[1], area])
				t += 0.05
	pic.canvas = keep[0]
	pic.bend = keep[1]
	print("    한 바퀴 %s, 같은 쪽 물체 쌍 %d개·물체와 레일 가까운 쌍 %d개 봄, 겹침 %d번 (먼 쪽이 %s칸 아래라 뺀 쌍 %d개)" % [loop, pairs, rail_pairs, bad, FAR_TINY_PX, tiny])
	_check(bad == 0 and pairs > 0 and rail_pairs > 0, "겹침 %d번 (같은 쪽 쌍 %d, 레일 쌍 %d)" % [bad, pairs, rail_pairs])


## 길가·레일 무늬가 되풀이되는 거리: 길가 줄 간격들과 레일 (구역 × 종류 수)의 최소공배수 (0.1 단위)
func _loop(md: Dictionary) -> float:
	var periods := []
	for row: Array in md["sides"]:
		periods.append(row[2])
	for row: Array in md["edges"]:
		periods.append(Feel.EDGE_SECTION * row[1].size())
	var out := 1
	for p: float in periods:
		var n := roundi(p * 10.0)
		var g := out
		var h := n
		while h != 0:
			var r := g % h
			g = h
			h = r
		out = out / g * n
	return out / 10.0


func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	return absf(s) / 2.0


## lap_clock을 from부터 0.01초씩 앞으로 (계산만, 프레임 없이) 훑어 Trip.phase가 want인 첫 때. 못 찾으면 −1
func _first(want: String, from := 0.0) -> float:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var keep: float = t.lap_clock
	var c := from
	var out := -1.0
	while c < Trip.lap_seconds(b, s, 0):
		t.lap_clock = c
		if Trip.phase(b, s, 0) == want:
			out = c
			break
		c += 0.01
	t.lap_clock = keep
	return out


# ---------------- 도우미 ----------------

## 내 트럭 lap_clock을 Trip.phase가 want인 곳에 놓고 (게임 시간은 멈춘 채) 그림이 따라오게 몇 프레임
func _put(want: String) -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var found := false
	var c := 0.0
	while c < Trip.lap_seconds(b, s, 0):
		t.lap_clock = c
		if Trip.phase(b, s, 0) == want:
			found = true
			break
		c += 0.05
	_check(found, "phase '%s'인 때를 못 찾음" % want)
	await _frames(3)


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


# ---------------- ㉓~㉘ (v10c U12) 길가가 떠 보이지 않게 ----------------

## 시골 길을 180·480 캔버스에서 달린 거리 0 ~ 커브 두 번(ROAD_CURVE_EVERY × 2)까지 커브 한 번의 1/60씩 그리며 frame(pic, t)를 부름 (그림만. 커브 −1~1이 다 지나감)
func _sweep_town(frame: Callable) -> void:
	var pic = m.town.picture
	var keep: Vector2 = pic.canvas
	await _route("town")
	for canvas: Vector2 in [Vector2(Feel.BACK_SMALL_CANVAS), Vector2(Feel.BIG_CANVAS)]:
		pic.canvas = canvas
		var t := 0.0
		while t < Feel.ROAD_CURVE_EVERY * 2.0:
			await _draw_at(pic, t)
			frame.call(pic, t)
			t += Feel.ROAD_CURVE_EVERY / 60.0
	pic.canvas = keep
	pic.set_process(true)
	await _frames(2)


## ㉓ 길가 물건·서는 곳마다 그림자: 그림보다 먼저(아래 층), 가운데 = 그림 바닥 가운데 (발밑 y = 그림 아래 끝), 폭 = 그림 폭 × SHADOW_WIDTH.
## 길가 물건 수 = Road.roadside 수. 트럭 그림자: 보이는 바퀴 밑(그림 아래 투명 줄 뺌), 트럭 가운데
func _shadows() -> void:
	var bad := []
	var seen := {"n": 0, "kinds": {}}
	var frame := func(pic, t) -> void:
		var road_marks: Array = pic.marks.filter(func(mk): return not str(mk[5]).begins_with("stop:"))
		var md: Dictionary = Feel.ROAD_MAPS["town"]
		var shown: Array = Road.roadside("town", t).filter(func(it): return pic._item_rect(md, it[0], it[1], it[2], it[3], it[4]).size.y >= Feel.ROADSIDE_MIN_PX)   # U14: 아주 작은 것은 안 그림
		if road_marks.size() != shown.size():
			bad.append("캔버스 %s 거리 %.2f: 그림자 %d개 ≠ 그린 길가 물건 %d개" % [pic.canvas.x, t, road_marks.size(), shown.size()])
		for mk: Array in pic.marks:
			var r: Rect2 = mk[1]
			var sh: Array = mk[2]
			seen["n"] += 1
			seen["kinds"][mk[0]] = true
			if sh[0] != Vector2(r.get_center().x, r.end.y) or not is_equal_approx(sh[1], r.size.x * Feel.SHADOW_WIDTH / 2.0) or mk[3] >= mk[4]:
				bad.append("캔버스 %s 거리 %.2f %s %s: 그림자 %s (순서 %d, 그림 %d)" % [pic.canvas.x, t, mk[0], r, sh, mk[3], mk[4]])
	await _sweep_town(frame)
	_check(bad.is_empty() and seen["n"] > 100 and seen["kinds"].has("house") and seen["kinds"].has("tree") and seen["kinds"].has("bush"),
			"그림자 %d개 봄 (종류 %s), 틀림 %s" % [seen["n"], seen["kinds"].keys(), bad.slice(0, 5)])
	# 트럭 (진짜 게임 화면: 큰 화면·작은 창)
	for where: String in ["큰 화면", "작은 창"]:
		if where == "작은 창":
			await Walk.to_small(self, m)
		else:
			await Walk.to_drive(self, m)
		await _frames(3)
		var pic = m.town.picture
		var tr_node = m.town.trucks[m.town.view_truck]
		var g: Rect2 = tr_node.ground_rect()
		var sh: Array = pic.truck_shadow
		var lift: float = tr_node.body_rect().end.y - g.end.y
		_check(not sh.is_empty() and sh[0] == Vector2(g.get_center().x, g.end.y) and is_equal_approx(sh[1], g.size.x * Feel.TRUCK_SHADOW_WIDTH / 2.0)
				and absf(sh[0].x - pic.canvas.x / 2.0) <= 1.0 and (tr_node.art == null or lift == tr_node.art.get_height() - tr_node.art.get_image().get_used_rect().end.y),
				"%s 트럭 그림자 %s, 보이는 트럭 %s (그림 아래 투명 줄 %s칸 뺌)" % [where, sh, g, lift])
	await Walk.to_drive(self, m)


## ㉔ 길 어깨: 띠마다 흰 줄 바깥 (안쪽 = ROAD_RUMBLE부터 이어짐), 길과 같은 투영 (네 점 = Road.project), 가까울수록 넓음, 양쪽.
## 레일 줄은 흙 띠 위
func _shoulder() -> void:
	var sh: Array = Feel.ROAD_MAPS["town"]["shoulder"]
	_check(is_equal_approx(sh[0][0], Feel.ROAD_RUMBLE) and sh[0][1] == sh[1][0], "어깨가 흰 줄 바깥부터 이어지지 않음: %s" % [sh])
	for row: Array in Feel.ROAD_MAPS["town"]["edges"]:
		_check(absf(row[0]) > sh[0][0] and absf(row[0]) < sh[0][1], "레일 줄 %s가 흙 띠 %s~%s 위가 아님" % [row[0], sh[0][0], sh[0][1]])
	var bad := []
	var n := [0]
	var frame := func(pic, t) -> void:
		var bands: Array = Road.bands(t)
		if pic.strips.size() != bands.size() * sh.size() * 2:
			bad.append("거리 %.2f: 어깨 띠 %d개 (줄무늬 %d × %d × 양쪽)" % [t, pic.strips.size(), bands.size(), sh.size()])
		for s: Array in pic.strips:
			n[0] += 1
			var q: PackedVector2Array = s[4]
			var want := PackedVector2Array([Road.project(s[2], s[0], pic.canvas, pic.bend), Road.project(s[2], s[1], pic.canvas, pic.bend),
					Road.project(s[3], s[1], pic.canvas, pic.bend), Road.project(s[3], s[0], pic.canvas, pic.bend)])
			var far_w := (q[1] - q[0]).length()
			var near_w := (q[2] - q[3]).length()
			if q != want or near_w <= far_w or signf(s[0]) != signf(s[1]):
				bad.append("캔버스 %s 거리 %.2f 띠 %s~%s z %.2f~%.2f: 먼 폭 %.2f 가까운 폭 %.2f" % [pic.canvas.x, t, s[0], s[1], s[2], s[3], far_w, near_w])
	await _sweep_town(frame)
	_check(bad.is_empty() and n[0] > 0, "어깨 띠 %d개 봄, 틀림 %s" % [n[0], bad.slice(0, 5)])


## ㉕ 집 묶음 (순수): 집이 보이고 묶음 전체가 보이는 거리에 있으면 집 + 나무 ≥ 1 + 덤불, 그리는 순서 = 나무 → 집 → 덤불 (뒤가 먼저),
## (U14: 크기는 제 거리로 = ㉛). 서는 집도 묶음 (진짜 게임 화면에서 섰을 때)
func _groups() -> void:
	var md: Dictionary = Feel.ROAD_MAPS["town"]
	var full := 0
	var bad := []
	var t := 0.0
	while t < _loop(md):
		var list := Road.roadside("town", t)
		var by := {}
		for i in list.size():
			var it: Array = list[i]
			if not by.has(it[5]):
				by[it[5]] = []
			by[it[5]].append([i, it])
		for key: String in by:
			var g: Array = by[key]
			var houses: Array = g.filter(func(e): return e[1][0] == "house")
			if houses.is_empty():
				continue
			var hi: int = houses[0][0]
			var hz: float = houses[0][1][1]
			if hz - 0.5 < Feel.ROAD_NEAR_CLIP or hz + Feel.GROUP_REACH > Road.far():   # 묶음 일부가 막 나타나거나 사라지는 중
				continue
			full += 1
			var trees: Array = g.filter(func(e): return e[1][0] == "tree")
			var bushes: Array = g.filter(func(e): return e[1][0] == "bush")
			if trees.is_empty() or bushes.is_empty() or not trees.all(func(e): return e[0] < hi) or not bushes.all(func(e): return e[0] > hi):
				bad.append("거리 %.2f 묶음 %s: %s" % [t, key, g.map(func(e): return [e[0], e[1][0], snappedf(e[1][1], 0.01)])])
		t += 0.05
	_check(bad.is_empty() and full > 0, "온전한 집 묶음 %d번 봄, 틀림 %s" % [full, bad.slice(0, 3)])
	# 서는 집 (진짜 게임 화면): 섰을 때 그 자리 묶음에 나무·덤불
	await _route("town")
	await _put("stop")
	await _frames(3)
	var kinds: Array = m.town.picture.marks.filter(func(mk): return mk[5] == "stop:stop").map(func(mk): return mk[0])
	_check(kinds.has("house") and kinds.has("tree") and kinds.has("bush"), "섰을 때 서는 집 묶음: %s" % [kinds])
	await _put("drive")


## ㉖ 지평선 나무 줄: 지평선 바로 아래 짙은 띠가 길 끝 자리만 빼고 캔버스 가로 전체, 작은 초록 나무(_25)가 그 위에 줄지어
## (바닥 = 지평선 ~ +TREE_LINE_DROP, 길 끝 양옆은 비움)
func _tree_line() -> void:
	var t25 := Road.tier_path(Feel.ROAD_MAPS["town"]["art"]["tree"][0], Feel.ROAD_ART_TIERS[0])
	var bad := []
	var counts := {}
	var frame := func(pic, t) -> void:
		var end := Road.project(Road.far(), 0.0, pic.canvas, pic.bend)
		var gap := Feel.ROAD_TOP_WIDTH / 2.0 + Feel.TREE_LINE_ROAD_GAP
		var bands: Array = pic.tree_line.filter(func(e): return e[0] == "band").map(func(e): return e[1])
		var trees: Array = pic.tree_line.filter(func(e): return e[0] == "tree").map(func(e): return e[1])
		var cover := 0.0
		for r: Rect2 in bands:
			cover += r.size.x
			if r.position.y != Feel.HORIZON_Y or r.size.y != Feel.TREE_LINE_BAND or (r.end.x > end.x - gap + 0.01 and r.position.x < end.x + gap - 0.01):
				bad.append("캔버스 %s 거리 %.2f: 띠 %s" % [pic.canvas.x, t, r])
		if absf(cover - (pic.canvas.x - gap * 2.0)) > 0.01:
			bad.append("캔버스 %s 거리 %.2f: 띠 폭 합 %.1f (기대 %.1f)" % [pic.canvas.x, t, cover, pic.canvas.x - gap * 2.0])
		for r: Rect2 in trees:
			if r.end.y < Feel.HORIZON_Y or r.end.y > Feel.HORIZON_Y + Feel.TREE_LINE_DROP or (r.end.x > end.x - gap and r.position.x < end.x + gap):
				bad.append("캔버스 %s 거리 %.2f: 나무 %s" % [pic.canvas.x, t, r])
		counts[pic.canvas.x] = mini(counts.get(pic.canvas.x, 999), trees.size())
		if ResourceLoader.exists(t25) and trees.size() < pic.canvas.x / Feel.TREE_LINE_STEP - 4:
			bad.append("캔버스 %s 거리 %.2f: 나무 %d그루뿐" % [pic.canvas.x, t, trees.size()])
		if ResourceLoader.exists(t25) and not pic.drawn.has(t25):
			bad.append("작은 나무 그림 %s을 안 씀" % t25)
	await _sweep_town(frame)
	_check(bad.is_empty(), "지평선 나무 줄 (가장 적은 나무 수 %s): 틀림 %s" % [counts, bad.slice(0, 5)])


## ㉗ 땅 무늬: 밭 조각이 길과 같은 투영으로 그려지고 달리면 다가옴 (Road.pieces), 물건 발밑 짙은 풀 자리가 그림자보다 넓음
func _ground() -> void:
	_check(Feel.FOOT_WIDTH > Feel.SHADOW_WIDTH, "발밑 풀 자리(%s)가 그림자(%s)보다 넓어야" % [Feel.FOOT_WIDTH, Feel.SHADOW_WIDTH])
	var a := Road.pieces(1.0, 3.4, 12.0, 0.0, 1.0, Road.far())
	var b := Road.pieces(1.0, 3.4, 12.0, 0.5, 1.0, Road.far())
	_check(a.size() > 0 and a.size() == b.size() and is_equal_approx(b[0].x, a[0].x - 0.5) and Road.pieces(1.0, 3.4, 12.0, 0.0, 5.0, 6.0).is_empty()
			and Road.pieces(1.0, 3.4, 12.0, 0.0, 2.0, 3.0) == [Vector2(3.0, 2.0)], "밭 조각 순수 함수: %s → %s" % [a, b])
	var bad := []
	var n := [0]
	var frame := func(pic, t) -> void:
		for f: Array in pic.fields_shown:
			n[0] += 1
			var q: PackedVector2Array = f[4]
			if q != PackedVector2Array([Road.project(f[2], f[0], pic.canvas, pic.bend), Road.project(f[2], f[1], pic.canvas, pic.bend),
					Road.project(f[3], f[1], pic.canvas, pic.bend), Road.project(f[3], f[0], pic.canvas, pic.bend)]) or f[2] < f[3]:
				bad.append("캔버스 %s 거리 %.2f 밭 %s" % [pic.canvas.x, t, f.slice(0, 4)])
	await _sweep_town(frame)
	_check(bad.is_empty() and n[0] > 0, "밭 조각 %d개 봄, 틀림 %s" % [n[0], bad.slice(0, 3)])
