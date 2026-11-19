## 화면 사진 찍기 (눈으로 확인용, v10a 창 틀). 게임 화면을 화면 밖 그림판(SubViewport)에 원하는 크기로 그려서 PNG로 저장.
## 진짜 저장·설정 파일은 건드리지 않는다 (user://test_shot.json, user://test_shot_settings.cfg 를 쓰고 끝나면 지움).
## 찍는 것: 작은 창 1배·2배("+돈", 급송 전화 아이콘), 큰 운전 화면 2·3·4배 + 넓은 모니터(검은 여백), 마을(말풍선·빛남),
##   가게(튜닝숍 +18 스페어 없음, 물류센터 [능력치]) 2·3배, 설정 2·3배, 퍼짐 연기
##
## 실행 (진짜 게임 창이 작은 창 → 큰 화면으로 몇 초 떴다 꺼짐. 끝에 --out= 사진 폴더):
##   <GODOT> --path <프로젝트> -s tests/shot_screens.gd -- --out=<사진 폴더>
extends SceneTree

const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_shot.json"
const TEST_SETTINGS := "user://test_shot_settings.cfg"
const BIG_SIZES := [Vector2i(960, 540), Vector2i(1440, 810), Vector2i(1920, 1080), Vector2i(2560, 1080)]

var vp: SubViewport
var m: Node
var out_dir := ""


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("[멈춤] 화면 없는 실행(--headless)에서는 사진을 못 찍음")
		quit(1)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	if out_dir == "":
		print("[멈춤] --out=<사진 폴더> 가 없음")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	vp = SubViewport.new()
	vp.size = Feel.SMALL_CANVAS
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	Save.delete_file(TEST_SAVE)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)   # 진짜 설정 파일을 안 건드리게
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	vp.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		vp.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZES[1])
	var t = m.state.truck(0)

	# 1) 작은 창 1배·2배: +12, "+금액"이 떠 있을 때
	t.star = 12
	m.state.money = 123456
	await _until(func(): return m.town.payout_count() > 0, 60.0)
	await _wait(0.25)
	await _shot("small_1x")
	m.screen.set_small_scale(2)
	vp.size = Feel.SMALL_CANVAS * 2
	m.town.show_payout(5625, "large")
	await _wait(0.3)
	await _shot("small_2x")
	m.screen.set_small_scale(1)
	vp.size = Feel.SMALL_CANVAS
	# 급송 전화 아이콘 + 스페어 엔진 +1
	m.state.rush_left = 0
	m.state.rush_next = 0.1
	await _until(func(): return m.town.rush_button.visible, 3.0)
	m.town.show_spare()
	await _wait(0.2)
	await _shot("small_rush_spare")

	# 2) 큰 운전 화면: 2배·3배·4배·넓은 모니터 (남는 곳 검정)
	m.screen.enter_full()
	for size in BIG_SIZES:
		vp.size = size
		await _wait(0.3)
		await _shot("drive_%dx%d" % [size.x, size.y])
	m.town.truck.smoke_burst(Feel.DESTROY_SMOKE_BURST)
	vp.size = BIG_SIZES[1]
	await _wait(0.3)
	await _shot("drive_smoke")

	# 3) 마을: 처음 말풍선, 튜닝숍에 마우스
	m.show_view(m.View.VILLAGE)
	await _wait(0.2)
	await _shot("village_hint")
	m.village.set_hover("tuning")
	await _wait(0.2)
	await _shot("village_hover_tuning")
	m.village.set_hover("")

	# 4) 가게 (v10c 틀): 정비소 [강화] +18 스페어 없음 (가장 길 때)·[상점], 튜닝숍, 랩핑샵, 물류센터 탭 4개, 사무실 탭 3개 (창업 뒤), 전화번호부
	t.star = 18
	m.state.spares = 0
	m.state.money = 1000000000
	m.state.company_stage = 1   # 사무실을 보려고 대리점 (진짜 저장 아님)
	for shop: Array in [["car_center", "enhance"], ["car_center", "store"], ["tuning", ""], ["wrap", ""], ["depot", "quest"], ["depot", "weekly"],
			["depot", "upgrade"], ["depot", "driver"], ["office", "trucks"], ["office", "rank"], ["office", "books"]]:
		m.open_building(shop[0])
		if shop == ["car_center", "enhance"]:   # U9 들어간 첫 화면 (잡담, 메뉴 판 없음)
			for size in BIG_SIZES.slice(0, 2):
				vp.size = size
				await _wait(0.3)
				await _shot("shop_intro_car_center_%dx%d" % [size.x, size.y])
		while m.panel.intro:   # U10 튜닝숍 처음 큐브 설명 묶음은 여러 줄
			m.panel.skip_talk()
		if shop[1] != "":
			m.panel.show_tab(shop[1])
		for size in BIG_SIZES.slice(0, 2):
			vp.size = size
			await _wait(0.3)
			await _shot("shop_%s%s_%dx%d" % [shop[0], "_" + shop[1] if shop[1] != "" else "", size.x, size.y])
	m.show_view(m.View.DRIVE)
	m._open_call()   # 전화 아이콘과 같은 길 → 전화번호부 창
	for size in BIG_SIZES.slice(0, 2):
		vp.size = size
		await _wait(0.3)
		await _shot("phone_book_%dx%d" % [size.x, size.y])
	m.phone.visible = false

	# 5) 설정 (2배·3배)
	m.show_view(m.View.DRIVE)
	m.open_settings()
	for size in BIG_SIZES.slice(0, 2):
		vp.size = size
		await _wait(0.3)
		await _shot("settings_%dx%d" % [size.x, size.y])
	m.close_settings()

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("사진 저장: ", out_dir)
	quit(0)


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("  ", name, ".png  ", img.get_size())


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _until(cond: Callable, max_seconds: float) -> void:
	var t := 0.0
	while not cond.call() and t < max_seconds:
		await process_frame
		t += 1.0 / 60.0
