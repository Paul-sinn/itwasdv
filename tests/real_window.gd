## v10a U3: 진짜 창 확인 (작은 창 ↔ 가로 큰 화면. v11 옆 화면이면 작은 창도 가로 480x270·960x540 = Feel.SMALL_CANVAS). 이름이 check_*.gd가 아닌 건 화면 없는 확인 목록(check_*.gd 규칙)에 안 섞이게.
## 진짜 창이 뜨고 깜빡인다 → tests/check_window.ps1 로 돌린다
## (ps1이 Windows 쪽 창 크기·테두리·항상 위, 메모리·GDI를 같이 잼). 화면 없는 부분(오가기 200번·저장)은 check_v10a ④.
##   1. 처음 작은 창: 1배 Feel.SMALL_CANVAS (옆 화면 480x270), 주 모니터 쓸 수 있는 영역 오른쪽 아래 (작업표시줄 위), 테두리 없음·크기 고정·항상 위·투명 아님
##   2. 작은 창 2배 (360x540, 오른쪽 아래), 다시 1배
##   3. 오가기: 작은 창을 짧게 눌러(진짜 입력) 큰 화면 → [작게] 클릭으로 작은 창. 창 모드 100번 + 전체화면 100번 + 큰 화면에서 방식 바꾸기 20번
##      큰 화면: 창 모드 = 테두리·크기 조절·최소 2배·항상 위 아님, 처음 크기 = 한 칸 작은 정수배, 전체화면 = 모니터 ±1픽셀 테두리 없음.
##      캔버스 = 창에 들어가는 가장 큰 정수배, 가운데 (남는 곳 검정). 돈·강화 단계는 이어짐
##   4. 창 모드 크기 바꾸기 → 정수배·검은 여백, 최소 크기 2배(960x540), 나갔다 와도 그 크기, 최대화·최소화 → 아이콘으로 되살림
##   5. 작은 창 끌기 (진짜 입력: 누름 → 움직임 → 뗌) → 따라옴, 자리 저장, 큰 화면 다녀와도 그 자리. 오래 누르고 떼면 아무 일 없음
##   6. 작은 창을 화면 밖으로 → WINDOW_RECHECK_SECONDS 안에 오른쪽 아래로 돌아옴
##   7. Esc → 작은 창, 알림 영역 아이콘 → 큰 화면, 오른쪽 클릭 → 메뉴 한 번 (진짜 메뉴는 안 띄움), 메뉴 고르기 (1배·2배·설정·큰 화면), 끝내기 → 저장
##   8. (v10d) 프레임·CPU: 작은 창 FPS_SMALL_SECONDS초·큰 화면 FPS_BIG_SECONDS초 동안 그린 프레임 수 → 작은 창은 Feel.SMALL_FPS ±10%,
##      ps1이 같은 동안 프로세스 CPU 시간을 잼 ("CPU 이름" ~ "CPU_END 이름 fps=…" 줄). 작은 창 항상 위 끄기/켜기, 큰 화면 창 크기 고르기.
##      4번 최소화 동안 Engine.max_fps = Feel.HIDDEN_FPS, 작은 창 SMALL_FPS, 큰 화면 0
## 진짜 저장·설정 파일은 안 건드린다 (따로 쓰고 끝나면 지움). 마우스·키보드는 안 건드린다 (입력은 게임 안으로만 넣음).
## check_window.ps1 용 줄: "PID n", "MONITOR …", "SAMPLE 이름 …", "WIN 이름 hwnd 종류 x y w h [사진 경로]" (Windows 좌표), "CPU 이름", "CPU_END 이름 fps=n"
## 오래 켜두기: 끝에 -- --soak=분 (작은 창으로 그 시간 동안 1분마다 SAMPLE, 10분마다 큰 화면 3초)
##
## 실행 (ps1이 이렇게 띄움. 혼자 돌려도 됨. 창이 뜸):
##   <GODOT_CONSOLE> --path <프로젝트> -s tests/real_window.gd [-- --soak=120]
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const Save = preload("res://scripts/core/save.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const TrayIcon = preload("res://scripts/ui/tray_icon.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Walk = preload("res://tests/ui_walk.gd")

const TEST_SAVE := "user://test_window.json"
const TEST_SETTINGS := "user://test_window_settings.cfg"
const TOP_ROWS_PNG := "user://test_window_top_rows.png"   ## 전체화면 맨 위 2줄 (ps1이 화면과 비교)
const ROUNDS := 100              ## 방식마다 몇 번 오가나
const STYLE_SWAPS := 20          ## 큰 화면에 있는 동안 방식 바꾸기 몇 번
const WARMUP_ROUNDS := 5         ## 처음 한 번만 생기는 것(글꼴 캐시 등)을 빼려고 먼저 몇 번 돌림
const SETTLE_FRAMES := 4         ## 바꾼 뒤 몇 프레임 지나서 한 번 더 확인
const WIN_EVERY := 25            ## 몇 번째마다 Windows 쪽 진짜 창 크기를 재게 하나 (ps1)
const SAMPLE_WAIT_MS := 1200     ## SAMPLE 줄을 찍고 ps1이 잴 동안 기다리는 시간
const WIN_WAIT_MS := 400         ## WIN 줄을 찍고 기다리는 시간
const DRAG_STEP := Vector2i(-8, -6)   ## 끌기 한 번에 움직이는 양 (10번 = 왼쪽 위로 80x60)
const DRAG_STEPS := 10
const FPS_SMALL_SECONDS := 60    ## 8. 작은 창 프레임·CPU 재는 시간
const FPS_BIG_SECONDS := 30      ## 8. 큰 화면 프레임·CPU 재는 시간
const FPS_TOLERANCE := 0.1       ## 8. 작은 창 초당 프레임이 제한의 ±10% 안

var m: Node
var screen: ScreenMode
var win: Window
var checks := 0
var fails := 0
var signals: Array = []
var big_expected := Rect2i()     ## 창 모드 큰 화면이 있어야 할 자리 (Godot 화면 좌표, 안쪽 크기)
var soak_minutes := 0


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		print("[멈춤] 진짜 창 확인이라 화면 없는 실행(--headless)에서는 못 돌림 (화면 없는 부분은 check_v10a ④)")
		quit(1)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--soak="):
			soak_minutes = int(a.substr(7))
	print("PID ", OS.get_process_id())
	for i in DisplayServer.get_screen_count():   # 모니터·배율 기록 (듀얼 모니터·125·150%로 다시 돌릴 때 비교용)
		var r := Rect2i(DisplayServer.screen_get_position(i), DisplayServer.screen_get_size(i))
		print("MONITOR %d%s 자리 %s 쓸 수 있는 곳 %s 배율 %.2f dpi %d" % [i, " (주)" if i == DisplayServer.get_primary_screen() else "", r,
				DisplayServer.screen_get_usable_rect(i), DisplayServer.screen_get_scale(i), DisplayServer.screen_get_dpi(i)])
	await process_frame
	Save.delete_file(TEST_SAVE)
	ScreenMode.settings_path = TEST_SETTINGS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await _frames(60)
	win = root
	screen = m.screen
	m.state.rush_enabled = false   # 급송 벨이 오가는 동안 아이콘·알림을 끼우지 않게
	if screen.tray != null:
		screen.tray.popup_enabled = false   # 진짜 메뉴를 띄우면 닫힐 때까지 멈춤 → 띄우려는지(menu_requested)만 본다
	screen.mode_changed.connect(func(md): signals.append(md))
	big_expected = DesktopWindow.big_window_first_rect(screen.big_scale_now())

	print("--- 1. 처음 작은 창")
	_check(screen.full_style == ScreenMode.FullStyle.WINDOWED, "설정 파일이 없으면 큰 화면 기본은 창 모드")
	_check(screen.small_scale == 1 and screen.small_pos == null, "처음 작은 창 1배, 옮긴 자리 없음")
	_check_small("시작")
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen())
	_check(Rect2i(win.position, win.size).end == usable.end, "처음 자리가 주 모니터 쓸 수 있는 영역 오른쪽 아래가 아님: %s / %s" % [Rect2i(win.position, win.size), usable])
	await _win("start", "small", Rect2i(win.position, win.size))

	print("--- 2. 작은 창 2배")
	screen.set_small_scale(2)
	await _settle()
	_check_small("2배")
	_check(win.size == Feel.SMALL_CANVAS * 2 and m.canvas_scale == 2, "2배인데 창 %s, 캔버스 배수 %d" % [win.size, m.canvas_scale])
	await _win("small2x", "small", Rect2i(win.position, win.size))
	screen.set_small_scale(1)
	await _settle()
	_check_small("다시 1배")

	print("--- 몸풀기 (두 방식 %d번씩)" % WARMUP_ROUNDS)
	for style in [ScreenMode.FullStyle.FULLSCREEN, ScreenMode.FullStyle.WINDOWED]:
		screen.set_full_style(style)
		for i in WARMUP_ROUNDS:
			await _round(i + 1, false)
	await _sample("warm")

	print("--- 3. 큰 화면 = 창 모드 %d번" % ROUNDS)
	for i in ROUNDS:
		await _round(i + 1, (i + 1) % WIN_EVERY == 0)
	await _sample("windowed_done")
	print("--- 3. 큰 화면 = 전체화면 %d번" % ROUNDS)
	screen.set_full_style(ScreenMode.FullStyle.FULLSCREEN)
	for i in ROUNDS:
		await _round(i + 1, (i + 1) % WIN_EVERY == 0)
	await _sample("fullscreen_done")
	print("--- 3. 큰 화면에서 방식 바꾸기 %d번" % STYLE_SWAPS)
	for i in STYLE_SWAPS:
		await _style_swap_round(i + 1)

	print("--- 4. 창 모드 크기 바꾸기·최소 크기·기억·최대화·최소화")
	await _check_resize()
	print("--- 5. 작은 창 끌기")
	await _check_drag()
	print("--- 6. 화면 밖 → 오른쪽 아래")
	await _check_offscreen()
	print("--- 7. Esc·알림 영역 아이콘·오른쪽 클릭·메뉴")
	await _check_menus()
	print("--- 8. 프레임·CPU (작은 창 %d초, 큰 화면 %d초), 항상 위 끄기, 창 크기 고르기" % [FPS_SMALL_SECONDS, FPS_BIG_SECONDS])
	await _check_fps()

	print("--- 마무리 (창 모드 %d번)" % WARMUP_ROUNDS)
	if screen.full_style != ScreenMode.FullStyle.WINDOWED:
		screen.set_full_style(ScreenMode.FullStyle.WINDOWED)
	for i in WARMUP_ROUNDS:
		await _round(i + 1, false)
	await _sample("end")
	_check_small("끝")

	if soak_minutes > 0:
		await _soak()

	# 끝내기 (메뉴 "끄기"와 같은 길): 저장하고 끝나나
	Save.delete_file(TEST_SAVE)
	if screen.tray != null:
		screen.tray.choose(TrayIcon.Item.QUIT)
	else:
		screen.quit_game()
	_check(FileAccess.file_exists(TEST_SAVE), "끝내기: 저장 파일이 안 생김 (main.gd가 WM_CLOSE_REQUEST에서 저장해야 함)")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TOP_ROWS_PNG))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)   # quit_game()이 부른 quit()보다 나중이라 이 종료 코드가 남음


# ---------------- 3. 오가기 ----------------

## 한 번 오가기: 작은 창을 짧게 누름 → 큰 화면 → [작게] → 작은 창 (둘 다 진짜 입력)
func _round(n: int, measure_window: bool) -> void:
	signals.clear()
	var star_before: int = m.state.truck(0).star
	var money_before: int = m.state.money
	Walk.tap_small(self, m)
	await _settle()
	_check_big("%d번째 큰 화면" % n)
	if measure_window:
		await _win_big("big%d" % n)
	Walk.click(self, m.small_button.get_global_rect().get_center())
	await _settle()
	_check_small("%d번째 작은 창" % n)
	if measure_window:
		await _win("small%d" % n, "small", Rect2i(win.position, win.size))
	_check(signals == [ScreenMode.Mode.FULL, ScreenMode.Mode.SMALL], "%d번째: 신호는 FULL, SMALL 한 번씩: %s" % [n, signals])
	_check(m.state.truck(0).star == star_before, "%d번째: 강화 단계가 바뀜 %d → %d" % [n, star_before, m.state.truck(0).star])
	_check(m.state.money >= money_before, "%d번째: 돈이 줄어듦 %s → %s" % [n, money_before, m.state.money])


## 큰 화면에서 방식 바꾸기 (창 모드 ↔ 전체화면) → 바로 바뀌나 → 작은 창으로
func _style_swap_round(n: int) -> void:
	Walk.tap_small(self, m)
	await _settle()
	var other := ScreenMode.FullStyle.FULLSCREEN if screen.full_style == ScreenMode.FullStyle.WINDOWED else ScreenMode.FullStyle.WINDOWED
	screen.set_full_style(other)
	_check(screen.mode == ScreenMode.Mode.FULL and ScreenMode.load_full_style() == other, "%d번째: 방식을 바꿨더니 큰 화면에서 나가졌거나 저장 안 됨" % n)
	await _settle()
	_check_big("%d번째 방식 바꾼 뒤" % n)
	if n <= 2:
		await _win_big("swap%d" % n)
	Walk.click(self, m.small_button.get_global_rect().get_center())
	await _settle()
	_check_small("%d번째 방식 바꾸고 작은 창" % n)


# ---------------- 4. 창 모드 크기 ----------------

func _check_resize() -> void:
	if screen.full_style != ScreenMode.FullStyle.WINDOWED:
		screen.set_full_style(ScreenMode.FullStyle.WINDOWED)
	screen.enter_full()
	await _settle()
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen())
	# 아무 크기 → 들어가는 가장 큰 정수배 + 검은 여백 (가로로 남는 크기, 세로로 남는 크기)
	for size: Vector2i in [Feel.BIG_CANVAS * 2 + Vector2i(150, 20), Feel.BIG_CANVAS * 2 + Vector2i(10, 160), usable.size - Vector2i(120, 120)]:
		win.size = size
		win.position = usable.position + Vector2i(40, 40)
		await _settle()
		_check_big("창 크기 %s" % size)
	# 최소 크기 2배보다 작게 → 2배에서 멈춤
	win.size = Feel.BIG_CANVAS * 2 - Vector2i(200, 100)
	await _settle()
	_check(win.size == Feel.BIG_CANVAS * Feel.BIG_MIN_SCALE, "창 모드 최소 크기: 기대 %s, 실제 %s" % [Feel.BIG_CANVAS * Feel.BIG_MIN_SCALE, win.size])
	# 기억: 바꾼 크기·자리 → 작은 창 → 다시 큰 화면도 그대로
	var moved := Rect2i(usable.position + Vector2i(60, 50), Feel.BIG_CANVAS * 3 + Vector2i(37, 21))
	win.size = moved.size
	win.position = moved.position
	await _settle()
	big_expected = Rect2i(win.position, win.size)
	_check(big_expected == moved, "창 모드 크기 바꾸기: 기대 %s, 실제 %s" % [moved, big_expected])
	screen.enter_small()
	await _settle()
	screen.enter_full()
	await _settle()
	_check_big("크기 바꾼 뒤 다시 큰 화면")
	await _win_big("remember")

	# 최대화 → 작은 창 → 다시 큰 화면은 최대화된 채로 → 풀면 기억한 크기
	win.mode = Window.MODE_MAXIMIZED
	await _settle()
	_check_canvas("최대화")
	screen.enter_small()
	await _settle()
	_check_small("최대화에서 작은 창")
	screen.enter_full()
	await _settle()
	_check(win.mode == Window.MODE_MAXIMIZED, "최대화해 두고 나갔다 오면 최대화된 채로: 창 모드 %d" % win.mode)
	win.mode = Window.MODE_WINDOWED
	await _settle()
	_check_big("최대화 풀기")

	# 최소화 → 알림 영역 아이콘 → 다시 앞으로 (v10d: 최소화 동안 초당 프레임 HIDDEN_FPS)
	win.mode = Window.MODE_MINIMIZED
	await _settle()
	_check(Engine.max_fps == Feel.HIDDEN_FPS, "최소화했는데 Engine.max_fps %d (기대 %d)" % [Engine.max_fps, Feel.HIDDEN_FPS])
	_tray_click()
	await _settle()
	_check_big("창 모드 최소화 → 아이콘 클릭")
	_check(Engine.max_fps == 0, "최소화를 풀었는데 큰 화면 Engine.max_fps %d (기대 0)" % Engine.max_fps)
	screen.set_full_style(ScreenMode.FullStyle.FULLSCREEN)
	await _settle()
	win.mode = Window.MODE_MINIMIZED
	await _settle()
	_tray_click()
	await _settle()
	_check_big("전체화면 최소화 → 아이콘 클릭")
	screen.set_full_style(ScreenMode.FullStyle.WINDOWED)
	screen.enter_small()
	await _settle()
	_check_small("크기 확인 끝")


# ---------------- 5. 끌기 ----------------

## 진짜 입력처럼: 누름 → 움직임 DRAG_STEPS번 (창이 따라 움직이니 창 안 좌표는 매번 지금 창 기준) → 뗌
func _check_drag() -> void:
	var start := win.position
	var press_local := Vector2i(Feel.SMALL_CANVAS / 2)
	var press_screen := start + press_local
	_mouse_button(MOUSE_BUTTON_LEFT, press_local, true)
	await process_frame
	var target := press_screen
	for i in DRAG_STEPS:
		target += DRAG_STEP
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.position = Vector2(target - win.position)
		e.global_position = e.position
		root.push_input(e)
		await process_frame
	_mouse_button(MOUSE_BUTTON_LEFT, target - win.position, false)
	await _settle()
	var want := start + DRAG_STEP * DRAG_STEPS
	_check(screen.mode == ScreenMode.Mode.SMALL, "끌었는데 큰 화면이 열림")
	_check(win.position == want, "끌기: 창 자리 기대 %s, 실제 %s" % [want, win.position])
	_check(screen.small_pos == want and ScreenMode.load_small_pos() == want, "끌기: 자리 저장 %s / 설정 파일 %s (기대 %s)" % [screen.small_pos, ScreenMode.load_small_pos(), want])
	_check_small("끈 뒤")
	await _win("dragged", "small", Rect2i(want, win.size))
	screen.enter_full()
	await _settle()
	screen.enter_small()
	await _settle()
	_check(win.position == want, "큰 화면 다녀온 뒤 끈 자리로 안 돌아옴: %s (기대 %s)" % [win.position, want])
	# 오래 누르고 떼면 아무 일 없음
	signals.clear()
	_mouse_button(MOUSE_BUTTON_LEFT, press_local, true)
	await _wait_ms(int(Feel.TAP_MAX_SECONDS * 1000.0) + 300)
	_mouse_button(MOUSE_BUTTON_LEFT, press_local, false)
	await _settle()
	_check(screen.mode == ScreenMode.Mode.SMALL and signals.is_empty() and win.position == want, "오래 누르고 뗐는데 큰 화면이 열렸거나 창이 움직임")


# ---------------- 6. 화면 밖 ----------------

func _check_offscreen() -> void:
	var monitor := DesktopWindow.monitor_rect()
	var away := Rect2i()
	for r: Rect2i in DesktopWindow.usable_rects():
		away = away.merge(r) if away.has_area() else r
	win.position = away.end + Vector2i(300, 300)   # 어느 모니터에도 없는 곳 (해상도가 바뀌어 화면 밖이 된 것처럼)
	await _wait_ms(int(Feel.WINDOW_RECHECK_SECONDS * 1000.0) + 700)
	await _settle()
	var want := DesktopWindow.small_rect(DesktopWindow.usable_rects(), DisplayServer.get_primary_screen(), null, screen.small_scale)
	_check(Rect2i(win.position, win.size) == want, "화면 밖 작은 창이 %.0f초 안에 오른쪽 아래로 안 돌아옴: %s (기대 %s, 모니터 %s)" % [
			Feel.WINDOW_RECHECK_SECONDS, Rect2i(win.position, win.size), want, monitor])
	await _win("offscreen", "small", want)
	# 저장한 자리(끈 자리)는 그대로 → 큰 화면 다녀오면 다시 그 자리 (모니터를 다시 꽂은 것처럼)
	screen.enter_full()
	await _settle()
	screen.enter_small()
	await _settle()
	_check(win.position == screen.small_pos, "화면 밖 되돌림 뒤 저장한 자리가 바뀜: %s / %s" % [win.position, screen.small_pos])


# ---------------- 7. 메뉴 ----------------

func _check_menus() -> void:
	signals.clear()
	screen.enter_full()
	await _settle()
	_press_esc()
	await _settle()
	_check_small("Esc")
	_check(signals == [ScreenMode.Mode.FULL, ScreenMode.Mode.SMALL], "Esc: 신호 %s" % [signals])
	_press_esc()
	await _settle()
	_check_small("작은 창에서 Esc (그대로)")

	# 작은 창 오른쪽 클릭: 뗄 때 메뉴 한 번, 창은 그대로
	var asks := [0]
	var on_ask := func(): asks[0] += 1
	screen.menu_asked.connect(on_ask)
	var spot := Vector2i(Feel.SMALL_CANVAS / 2)
	_mouse_button(MOUSE_BUTTON_RIGHT, spot, true)
	_check(asks[0] == 0, "작은 창 오른쪽 버튼을 누르기만 했는데 메뉴를 띄우려 함")
	_mouse_button(MOUSE_BUTTON_RIGHT, spot, false)
	await _settle()
	_check(asks[0] == 1, "작은 창 오른쪽 클릭: 메뉴를 한 번 띄우려 해야 함 (%d번)" % asks[0])
	_check_small("오른쪽 클릭 (그대로)")
	screen.menu_asked.disconnect(on_ask)
	if screen.tray == null:
		_check(false, "알림 영역 아이콘이 없음 (TrayIcon.supported() 거짓)")
		return

	signals.clear()
	_tray_click()
	await _settle()
	_check_big("아이콘 클릭")
	_tray_click()
	await _settle()
	_check_big("큰 화면에서 아이콘 또 클릭 (그대로)")
	_check(signals == [ScreenMode.Mode.FULL], "아이콘 클릭: 신호는 FULL 한 번: %s" % [signals])
	# 아이콘 오른쪽 클릭: 버튼을 뗄 시간(TRAY_MENU_DELAY) 뒤에 한 번만
	var menu_asks := [0]
	screen.tray.menu_requested.connect(func(): menu_asks[0] += 1)
	screen.tray.indicator.pressed.emit(MOUSE_BUTTON_RIGHT, Vector2i.ZERO)
	screen.tray.indicator.pressed.emit(MOUSE_BUTTON_RIGHT, Vector2i.ZERO)   # 빨리 두 번 눌러도 메뉴는 한 번
	_check(menu_asks[0] == 0, "아이콘 오른쪽 클릭: 버튼을 떼기 전(바로)에는 메뉴를 띄우면 안 됨")
	await _wait_ms(int(Feel.TRAY_MENU_DELAY * 1000.0) + 300)
	_check(menu_asks[0] == 1, "아이콘 오른쪽 클릭: 메뉴를 한 번 띄우려 해야 함 (%d번)" % menu_asks[0])
	if screen.tray.indicator.get_rect().has_area():   # 아이콘이 ^ 숨김 칸에 있으면 자리를 모름 (그땐 마우스 자리)
		var mp: Vector2i = screen.tray.menu_position()
		var prim := DisplayServer.screen_get_size(DisplayServer.get_primary_screen())
		_check(Rect2i(Vector2i.ZERO, prim).has_point(mp), "메뉴 자리가 주 모니터 밖 (Windows 좌표 %s)" % mp)

	# 메뉴 고르기: 1배·2배는 작은 창 크기 (작은 창일 때 바로), 설정 → 큰 화면 + 설정 창, 큰 화면 열기
	_press_esc()
	await _settle()
	screen.tray.choose(TrayIcon.Item.SCALE_2)
	await _settle()
	_check(screen.small_scale == 2 and screen.tray.small_scale == 2 and win.size == Feel.SMALL_CANVAS * 2, "메뉴 \"작은 창 2배\": 창 %s" % win.size)
	_check_small("메뉴 2배")
	screen.tray.choose(TrayIcon.Item.SCALE_1)
	await _settle()
	_check(screen.small_scale == 1 and win.size == Feel.SMALL_CANVAS, "메뉴 \"작은 창 1배\": 창 %s" % win.size)
	screen.tray.choose(TrayIcon.Item.SETTINGS)
	await _settle()
	_check(screen.mode == ScreenMode.Mode.FULL and m.settings.visible, "메뉴 \"설정\": 큰 화면 + 설정 창이어야 함 (큰 화면 %s, 설정 %s)" % [screen.mode == ScreenMode.Mode.FULL, m.settings.visible])
	m.close_settings()
	_press_esc()
	await _settle()
	screen.tray.choose(TrayIcon.Item.FULL)
	await _settle()
	_check_big("메뉴 \"큰 화면 열기\"")
	# 큰 화면 오른쪽 클릭은 메뉴 없음
	var big_asks := [0]
	var on_big := func(): big_asks[0] += 1
	screen.menu_asked.connect(on_big)
	_mouse_button(MOUSE_BUTTON_RIGHT, Vector2i(m.canvas_rect.get_center()), true)
	_mouse_button(MOUSE_BUTTON_RIGHT, Vector2i(m.canvas_rect.get_center()), false)
	await _settle()
	_check(big_asks[0] == 0, "큰 화면 오른쪽 클릭: 메뉴를 띄우면 안 됨 (%d번)" % big_asks[0])
	screen.menu_asked.disconnect(on_big)
	screen.enter_small()
	await _settle()


# ---------------- 8. 프레임·CPU ----------------

func _check_fps() -> void:
	screen.enter_small()
	await _settle()
	# 항상 위 끄기 → 켜기 (설정 창 [작은 창] 줄과 같은 함수)
	screen.set_small_on_top(false)
	await _settle()
	_check(not win.always_on_top and ScreenMode.load_small_on_top() == false, "작은 창 항상 위 끄기: 창 항상 위 %s" % win.always_on_top)
	screen.set_small_on_top(true)
	await _settle()
	_check_small("항상 위 다시 켬")
	_check(Engine.max_fps == Feel.SMALL_FPS, "작은 창 Engine.max_fps %d (기대 %d)" % [Engine.max_fps, Feel.SMALL_FPS])
	var fps := await _measure("small", FPS_SMALL_SECONDS)
	_check(absf(fps - Feel.SMALL_FPS) <= Feel.SMALL_FPS * FPS_TOLERANCE, "작은 창 초당 프레임 %.1f (기대 %d ±%d%%)" % [fps, Feel.SMALL_FPS, roundi(FPS_TOLERANCE * 100)])
	Walk.tap_small(self, m)
	await _settle()
	_check(Engine.max_fps == 0, "큰 화면 Engine.max_fps %d (기대 0 = 제한 없음)" % Engine.max_fps)
	await _measure("big", FPS_BIG_SECONDS)
	# 큰 화면 창 크기 고르기 (설정 창 [큰 화면] 줄과 같은 함수): 고를 수 있는 것마다 그 크기, 주 모니터 가운데
	if screen.full_style == ScreenMode.FullStyle.WINDOWED:
		for k: int in screen.big_scale_choices():
			screen.set_big_scale(k)
			await _settle()
			big_expected = DesktopWindow.big_window_first_rect(k)
			_check_big("창 크기 %d배 고름" % k)
	Walk.click(self, m.small_button.get_global_rect().get_center())
	await _settle()
	_check_small("프레임·CPU 끝")


## tag 동안 seconds초: 그린 프레임 수 ÷ 지난 시간 (게임이 셈). 앞뒤로 "CPU tag" / "CPU_END tag fps=n" 줄 → ps1이 그 사이 프로세스 CPU 시간을 잼
func _measure(tag: String, seconds: int) -> float:
	await _wait_ms(2000)   # 바뀐 뒤 자리 잡기
	var f0 := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_usec()
	print("CPU %s" % tag)
	await _wait_ms(seconds * 1000)
	var fps := (Engine.get_frames_drawn() - f0) / ((Time.get_ticks_usec() - t0) / 1e6)
	print("CPU_END %s fps=%.1f" % [tag, fps])
	await _wait_ms(WIN_WAIT_MS)   # ps1이 읽을 동안
	return fps


# ---------------- 오래 켜두기 ----------------

## 작은 창으로 soak_minutes분. 1분마다 SAMPLE, 10분마다 큰 화면 3초 (ps1이 처음·끝을 비교)
func _soak() -> void:
	print("--- 오래 켜두기 %d분 (작은 창, 10분마다 큰 화면 3초)" % soak_minutes)
	await _sample("soak_0")
	for minute in range(1, soak_minutes + 1):
		await _wait_ms(60000 - SAMPLE_WAIT_MS)
		if minute % 10 == 0:
			Walk.tap_small(self, m)
			await _wait_ms(3000)
			Walk.click(self, m.small_button.get_global_rect().get_center())
			await _settle()
			_check_small("오래 켜두기 %d분" % minute)
		await _sample("soak_%d" % minute)
	await _sample("soak_end")


# ---------------- 확인 ----------------

## 작은 창: 1배·2배 크기, 저장된 자리(없으면 오른쪽 아래), 테두리 없음·크기 고정·항상 위·투명 아님, 그림 = 운전 장면 캔버스 Feel.SMALL_CANVAS (옆 화면 480x270) × 배수
func _check_small(tag: String) -> void:
	var k := screen.small_scale
	var want := DesktopWindow.small_rect(DesktopWindow.usable_rects(), DisplayServer.get_primary_screen(), screen.small_pos, k)
	_check(screen.mode == ScreenMode.Mode.SMALL, tag + ": mode가 SMALL이 아님")
	_check(win.mode == Window.MODE_WINDOWED and win.borderless and win.unresizable and win.always_on_top,
			tag + ": 작은 창은 테두리 없음·크기 고정·항상 위 (창 모드 %d, 테두리 없음 %s, 크기 고정 %s, 항상 위 %s)" % [win.mode, win.borderless, win.unresizable, win.always_on_top])
	_check(not win.transparent and not win.transparent_bg, tag + ": 작은 창이 투명함 (v10a: 네모, 투명 안 씀)")
	_check(Rect2i(win.position, win.size) == want and DisplayServer.window_get_size() == want.size and DisplayServer.window_get_position() == want.position,
			tag + ": 작은 창 기대 %s, 실제 %s / %s %s" % [want, Rect2i(win.position, win.size), DisplayServer.window_get_position(), DisplayServer.window_get_size()])
	_check(m.canvas_scale == k and Rect2i(m.canvas_rect) == Rect2i(Vector2i.ZERO, Feel.SMALL_CANVAS * k) and m.stage.size == Feel.SMALL_CANVAS \
			and m.view == m.View.DRIVE, tag + ": 작은 창 캔버스 %s × %d, 그림판 %s, 화면 %s" % [m.canvas_rect, m.canvas_scale, m.stage.size, m.view])


## 큰 화면: 창 모드(기억한 자리·크기, 테두리·크기 조절·최소 2배) / 전체화면(모니터 ±1픽셀, 테두리 없음), 항상 위 아님 + 캔버스
func _check_big(tag: String) -> void:
	_check(screen.mode == ScreenMode.Mode.FULL, tag + ": mode가 FULL이 아님")
	_check(not win.always_on_top, tag + ": 큰 화면인데 항상 위가 켜져 있음")
	if screen.full_style == ScreenMode.FullStyle.WINDOWED:
		_check(win.mode == Window.MODE_WINDOWED, tag + ": 창 모드인데 창 모드가 MODE_WINDOWED가 아님 (%d)" % win.mode)
		_check(not win.borderless and not win.unresizable, tag + ": 창 모드인데 테두리가 없거나 크기 조절이 막힘")
		_check(win.min_size == Feel.BIG_CANVAS * Feel.BIG_MIN_SCALE, tag + ": 최소 크기 기대 %s, 실제 %s" % [Feel.BIG_CANVAS * Feel.BIG_MIN_SCALE, win.min_size])
		if not tag.begins_with("창 크기"):   # 크기를 바꾸는 중에는 big_expected가 아직 안 바뀜
			_check(Rect2i(win.position, win.size) == big_expected, tag + ": 창 모드 자리 기대 %s, 실제 %s" % [big_expected, Rect2i(win.position, win.size)])
	else:
		var r := DesktopWindow.full_window_rect()
		_check(win.mode == Window.MODE_WINDOWED and win.borderless, tag + ": 전체화면 = 테두리 없는 보통 창이어야 함 (창 모드 %d, 테두리 없음 %s)" % [win.mode, win.borderless])
		_check(Rect2i(win.position, win.size) == r and DisplayServer.window_get_size() == r.size and DisplayServer.window_get_position() == r.position,
				tag + ": 전체화면 기대 %s, 실제 %s" % [r, Rect2i(win.position, win.size)])
	_check_canvas(tag)


## 캔버스 = 창(화면) 크기에 들어가는 가장 큰 정수배(최소 2배), 가운데. 그림판 480x270, 붙인 그림 = 캔버스 자리
func _check_canvas(tag: String) -> void:
	var area := Vector2i(m.get_viewport_rect().size)
	var k := DesktopWindow.big_scale(area)
	var want := DesktopWindow.canvas_rect(area, Feel.BIG_CANVAS, k)
	_check(area == win.size, tag + ": 화면 크기 %s가 창 %s와 다름" % [area, win.size])
	_check(m.canvas_scale == k and Rect2i(m.canvas_rect) == want and m.stage.size == Feel.BIG_CANVAS and Rect2i(m.stage_rect.get_global_rect()) == want,
			tag + ": 캔버스 기대 %s (%d배), 실제 %s (%d배), 그림판 %s, 붙인 그림 %s" % [want, k, m.canvas_rect, m.canvas_scale, m.stage.size, m.stage_rect.get_global_rect()])


func _check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("[실패] " + text)


# ---------------- ps1 줄 ----------------

## SAMPLE: ps1이 메모리·GDI·USER·핸들을 재는 동안 기다림
func _sample(tag: String) -> void:
	print("SAMPLE %s static_mb=%.1f objects=%d nodes=%d orphans=%d" % [tag, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
			Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	await _wait_ms(SAMPLE_WAIT_MS)


## WIN: ps1이 Windows에 진짜 창 크기·테두리·항상 위를 물어봄. rect = Godot 화면 좌표 (안쪽) → Windows 좌표로 찍음
func _win(tag: String, what: String, rect: Rect2i, png := "") -> void:
	await RenderingServer.frame_post_draw
	var hwnd := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, 0)
	var p := TrayIcon.to_windows(rect.position)
	print("WIN %s %d %s %d %d %d %d %s" % [tag, hwnd, what, p.x, p.y, rect.size.x, rect.size.y, png])
	await _wait_ms(WIN_WAIT_MS)


## 큰 화면 WIN: 창 모드는 "window", 전체화면은 "full" + 게임이 그린 맨 위 2줄 사진 (모니터 맨 위 2줄 = 창 1~2번째 줄. ps1이 화면과 비교)
func _win_big(tag: String) -> void:
	if screen.full_style == ScreenMode.FullStyle.WINDOWED:
		await _win(tag, "window", Rect2i(win.position, win.size))
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.get_region(Rect2i(0, 1, img.get_width(), 2)).save_png(TOP_ROWS_PNG)
	await _win(tag, "full", Rect2i(win.position, win.size), ProjectSettings.globalize_path(TOP_ROWS_PNG))


# ---------------- 입력 ----------------

func _mouse_button(button: MouseButton, pos: Vector2i, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = Vector2(pos)
	e.global_position = Vector2(pos)
	root.push_input(e)


## 아이콘 왼쪽 클릭 (Windows가 알려 주면 StatusIndicator가 보내는 신호와 같은 것)
func _tray_click() -> void:
	if screen.tray != null:
		screen.tray.indicator.pressed.emit(MOUSE_BUTTON_LEFT, Vector2i.ZERO)


func _press_esc() -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.physical_keycode = KEY_ESCAPE
	ev.pressed = true
	root.push_input(ev)
	var up := ev.duplicate()
	up.pressed = false
	root.push_input(up)


func _settle() -> void:
	await _frames(SETTLE_FRAMES)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait_ms(ms: int) -> void:
	await create_timer(ms / 1000.0, true, false, true).timeout
