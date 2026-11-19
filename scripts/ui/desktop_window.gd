## v10a 창 틀: 창 하나가 작은 창(캔버스 × 1·2배) ↔ 큰 가로 화면(캔버스 480x270 × 정수배)으로 모양만 바뀐다.
## v11: 작은 창 캔버스 = 옆 화면이면 가로 480x270 (Feel.SMALL_CANVAS), 옛 뒤 화면이면 세로 180x270 (Feel.BACK_SMALL_CANVAS). screen_mode.small_canvas
## screen_mode.gd가 부른다. 위쪽 static 함수는 화면 없이 시험하는 순수 계산 (tests/check_v10a.gd),
## 진짜 창에 넣는 곳(apply_small / apply_big)은 얇게.
##
## 작은 창: 테두리 없음, 네모(투명 안 씀), 항상 위. 처음 자리 = 주 모니터 쓸 수 있는 영역(작업표시줄 뺀 곳) 오른쪽 아래.
##   옮긴 자리는 설정 파일에. 다음에 켜면 그 자리. 해상도·모니터가 바뀌어 화면 밖이면 오른쪽 아래로.
## 큰 화면 (UI_PLAN 9.1): 그림은 정수배로만 키우고 남는 곳은 검정 (main.gd가 캔버스를 가운데에).
##   창 모드(기본): 처음 크기 = 모니터에 들어가는 가장 큰 정수배보다 한 칸 작게, 가장 작게 2배.
##   전체화면: 테두리 없는 보통 창을 모니터보다 위아래 1픽셀씩 크게 (full_window_rect: MODE_FULLSCREEN은 맨 위 2줄이 비고,
##   모니터와 똑같은 크기는 독점 전체 화면으로 바뀌어 다시 안 작아짐. 4.6.3 Windows에서 v1 때 확인)
##
## Godot 4.6.3 문서로 확인한 것 (v10a 기술 확인, --doctool):
##   - Window.content_scale_size / content_scale_mode / content_scale_stretch(INTEGER)는 실행 중에 바꿀 수 있다.
##     하지만 글자까지 같이 키워서 [확정] "글자는 원래 해상도"를 못 지킴 → 안 씀.
##   - 그림은 SubViewport(size를 실행 중에 180x270 ↔ 480x270)에 그리고 TextureRect(NEAREST)로 정수배로 붙인다 (main.gd).
##   - DisplayServer.window_start_drag()도 있지만 Windows가 끌기를 가져가 떼는 순간을 못 받음 → 끌기는 직접 (screen_mode.gd)
extends RefCounted

const Feel = preload("res://scripts/ui/feel.gd")


# ---------------- 순수 계산 (화면 없이 시험) ----------------

## area 안에 canvas가 정수배로 몇 배까지 들어가나 (0 = 1배도 안 들어감)
static func fit_scale(area: Vector2i, canvas: Vector2i) -> int:
	return maxi(0, mini(area.x / canvas.x, area.y / canvas.y))


## 큰 화면 정수배: 창(또는 모니터)에 들어가는 가장 큰 배수. 가장 작게 BIG_MIN_SCALE (UI_PLAN 9.1 표)
static func big_scale(area: Vector2i) -> int:
	return maxi(Feel.BIG_MIN_SCALE, fit_scale(area, Feel.BIG_CANVAS))


## 큰 화면 창 모드 처음 배수: 모니터에 들어가는 가장 큰 정수배보다 한 칸 작게, 가장 작게 BIG_MIN_SCALE (1080p → 3배, 1366x768 → 2배)
static func big_default_scale(monitor: Vector2i) -> int:
	return maxi(Feel.BIG_MIN_SCALE, fit_scale(monitor, Feel.BIG_CANVAS) - 1)


## 캔버스를 area 가운데에 k배로 놓은 사각형 (밖은 검은 여백). 여백이 홀수면 왼쪽·위가 1 작음
static func canvas_rect(area: Vector2i, canvas: Vector2i, k: int) -> Rect2i:
	var size := canvas * k
	return Rect2i((area - size) / 2, size)


## v10d 큰 화면 창 모드 크기로 고를 수 있는 배수: 2배부터 모니터 쓸 수 있는 영역(작업표시줄 뺀 곳)에 들어가는 것까지 (1080p → 2·3배).
## shortcut: 창 제목 줄 높이는 안 뺌 (쓸 수 있는 높이가 정수배보다 31픽셀도 안 남는 모니터에서만 살짝 넘침), 그런 모니터가 나오면 빼기
static func big_scales(usable: Vector2i) -> Array:
	return range(Feel.BIG_MIN_SCALE, maxi(Feel.BIG_MIN_SCALE, fit_scale(usable, Feel.BIG_CANVAS)) + 1)


## v10d 초당 프레임 제한 (Engine.max_fps 값, 0 = 제한 없음): 최소화 HIDDEN_FPS, 작은 창 SMALL_FPS, 큰 화면 0 (모니터 주사율·수직 동기 그대로)
static func frame_limit(small: bool, hidden: bool) -> int:
	if hidden:
		return Feel.HIDDEN_FPS
	return Feel.SMALL_FPS if small else 0


## 작은 창 사각형 (Godot 화면 좌표). usables = 모니터마다 쓸 수 있는 영역(작업표시줄 뺀 곳), primary = 주 모니터 번호,
## saved = 저장된 왼쪽 위 (Vector2i, 없으면 null), k = 1배·2배, canvas = 작은 창 캔버스 (옆 화면 480x270 / 옛 뒤 화면 180x270).
## 저장된 자리의 가운데가 어느 모니터 영역 안이면 그 영역 안으로 당겨서, 아니면(모니터를 뺐거나 해상도가 줄어 밖) 주 모니터 오른쪽 아래
static func small_rect(usables: Array, primary: int, saved: Variant, k: int, canvas := Feel.SMALL_CANVAS) -> Rect2i:
	var size := canvas * k
	if saved is Vector2i:
		var want := Rect2i(saved, size)
		for u: Rect2i in usables:
			if u.has_point(want.get_center()):
				return Rect2i(_clamp_into(want.position, size, u), size)
	if usables.is_empty():
		return Rect2i(Vector2i.ZERO, size)
	var area: Rect2i = usables[clampi(primary, 0, usables.size() - 1)]
	return Rect2i(area.end - size, size)


## 왼쪽 위 pos인 size 사각형이 area 안에 들어오게 (area보다 크면 왼쪽 위에 맞춤)
static func _clamp_into(pos: Vector2i, size: Vector2i, area: Rect2i) -> Vector2i:
	return Vector2i(clampi(pos.x, area.position.x, maxi(area.position.x, area.end.x - size.x)),
			clampi(pos.y, area.position.y, maxi(area.position.y, area.end.y - size.y)))


## 작은 창을 누른 것: 끌기인가 누르기인가. moved = 누른 곳에서 움직인 거리(화면 픽셀), held = 누른 초, released = 뗐나.
## "drag" = 옮기기 (DRAG_START_PX 이상 움직임), 뗐을 때 "tap" = 큰 화면 (TAP_MAX_SECONDS 안), "none" = 오래 누르고 뗌,
## 안 뗐고 아직 모름 = "wait"
static func press_kind(moved: float, held: float, released: bool) -> String:
	if moved >= Feel.DRAG_START_PX:
		return "drag"
	if not released:
		return "wait"
	return "tap" if held <= Feel.TAP_MAX_SECONDS else "none"


# ---------------- 진짜 창 (얇게) ----------------

## 지금 연결된 모니터들의 쓸 수 있는 영역
static func usable_rects() -> Array:
	var out := []
	for s in DisplayServer.get_screen_count():
		out.append(DisplayServer.screen_get_usable_rect(s))
	return out


## 큰 화면을 띄울 모니터 사각형 (Godot 화면 좌표): 주 모니터
static func monitor_rect() -> Rect2i:
	var s := DisplayServer.get_primary_screen()
	return Rect2i(DisplayServer.screen_get_position(s), DisplayServer.screen_get_size(s))


## 전체화면 창의 실제 자리: 주 모니터보다 위아래 1픽셀씩 큼 (맨 위 설명)
static func full_window_rect() -> Rect2i:
	var r := monitor_rect()
	return Rect2i(r.position - Vector2i(0, 1), r.size + Vector2i(0, 2))


## 창 모드 큰 화면 처음 자리: 주 모니터 쓸 수 있는 영역 가운데, k배 크기 (0 = 처음 배수 big_default_scale)
static func big_window_first_rect(k := 0) -> Rect2i:
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen())
	var size := Feel.BIG_CANVAS * (k if k > 0 else big_default_scale(monitor_rect().size))
	return Rect2i(usable.position + (usable.size - size) / 2, size)


## 작은 창으로: 테두리 없음, 크기 고정, 항상 위(설정에서 끌 수 있음, v10d), rect 자리 (screen_mode가 small_rect로 정함)
static func apply_small(win: Window, rect: Rect2i, on_top := true) -> void:
	if win.mode != Window.MODE_WINDOWED:
		win.mode = Window.MODE_WINDOWED
	win.borderless = true          # 크기를 맞추기 전에 (테두리가 있으면 안쪽 크기가 달라짐)
	win.unresizable = true
	win.min_size = Vector2i.ZERO   # 큰 화면 창 모드 최소 크기가 남아 있으면 작아지지 않음
	win.always_on_top = on_top
	win.size = rect.size
	win.position = rect.position


## 큰 화면으로. windowed: 테두리 있는 창 (크기 조절, 가장 작게 2배), 아니면 전체화면. rect = 창 모드 자리 (기억한 자리 또는 처음 자리).
## 항상 위는 끈다: 켜 두면 Alt+Tab으로 다른 창을 골라도 그 창이 이 화면 뒤로 숨는다
static func apply_big(win: Window, windowed: bool, rect: Rect2i, maximized: bool) -> void:
	win.always_on_top = false
	if win.mode != Window.MODE_WINDOWED:
		win.mode = Window.MODE_WINDOWED
	if windowed:
		win.borderless = false
		win.unresizable = false
		win.min_size = Feel.BIG_CANVAS * Feel.BIG_MIN_SCALE
		win.size = rect.size
		win.position = rect.position
		if maximized:
			win.mode = Window.MODE_MAXIMIZED
	else:
		win.min_size = Vector2i.ZERO
		win.borderless = true
		win.unresizable = true
		var r := full_window_rect()
		win.size = r.size
		win.position = r.position
	win.grab_focus()


## 기억한 창 모드 자리가 아직 어느 화면 위에 있나 (모니터를 뺐으면 처음 자리로)
static func on_some_screen(r: Rect2i) -> bool:
	for u: Rect2i in usable_rects():
		if u.has_point(r.get_center()):
			return true
	return false
