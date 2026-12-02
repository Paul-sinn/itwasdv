## v10a: 창 하나가 작은 세로 창 ↔ 큰 가로 화면으로 모양만 바뀐다 (UI_PLAN 4장 [확정 2026-11-17]. 창 두 개를 동시에 안 그림).
## 창 크기·자리·항상 위·작은 창 끌기·알림 영역 아이콘은 여기(와 desktop_window.gd, tray_icon.gd)서 한다.
## 화면 내용은 main.gd가 mode_changed·창 크기를 받아 캔버스를 정수배로 다시 놓는다.
##
## 약속 (main.gd·확인 스크립트가 씀):
##   enum Mode { SMALL, FULL } / var mode / signal mode_changed(mode) / enter_full() / enter_small()
##   enum FullStyle { FULLSCREEN, WINDOWED } / var full_style (기본 WINDOWED) / signal full_style_changed(style) / set_full_style()
##   var small_scale (1·2) / set_small_scale() / signal small_scale_changed(k) / var small_pos (옮긴 자리, 없으면 null)
##   var small_canvas: 작은 창 캔버스 (v11: main이 add_child 전에 넣음. 옆 화면 480x270 / 옛 뒤 화면 180x270)
##   v11 U112: var small_width / small_size() / set_small_width(w) / signal small_width_changed(w) / resize_side(at) / is_resizing():
##     옆 화면 작은 창은 왼쪽·오른쪽 끝을 끌어 가로만 늘림 (캔버스 480 ~ 모니터 폭 ÷ 배수, 세로 그대로). 늘린 폭은 [small] width
##   small_press / small_motion / small_release: 작은 창 누르기·끌기 (main.gd가 마우스 입력을 넘김)
##   open_menu_at_mouse() / signal menu_asked / signal settings_asked (메뉴 "설정") / quit_game()
##   U25: hold_quit(on) / var quit_held: 켜 두면 창 닫기·quit_game이 안 끄고 main.gd의 WM_CLOSE_REQUEST만 (묻는 창)
##   static var settings_path: 설정 파일 위치. 확인 스크립트는 main을 만들기 전에 바꾼다 (진짜 설정을 안 건드리게)
## v10d: 초당 프레임 제한 (Engine.max_fps = DesktopWindow.frame_limit: 작은 창 30, 최소화 10, 큰 화면 0. 화면 없는 확인은 headless_fps를 켤 때만),
##   var small_on_top / set_small_on_top() ([small] on_top), var big_scale / set_big_scale() / big_scale_choices() / big_scale_now() ([screen] window_scale),
##   reset_settings() (설정 창 [기본값으로]: 큰 화면 방식·창 크기·작은 창 크기·항상 위)
## 화면 없음(headless 테스트): 창은 안 건드리고 값·신호·설정 저장만. 끌기는 small_pos만 바뀜
## (Esc는 v10c부터 main.gd: 한 단계 뒤로) 알림 영역 아이콘 → 큰 화면 (이미 큰 화면이면 앞으로 가져오기)
extends Node

const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const TrayIcon = preload("res://scripts/ui/tray_icon.gd")
const Feel = preload("res://scripts/ui/feel.gd")

const SETTINGS_SECTION := "screen"
const SETTINGS_KEY := "full_style"
const STYLE_NAMES := ["fullscreen", "windowed"]   ## 설정 파일에 쓰는 이름 (FullStyle 순서)
const SMALL_SECTION := "small"
const SCALE_KEY := "scale"
const POS_KEY := "position"
const ON_TOP_KEY := "on_top"            ## [small] 작은 창 항상 위 (v10d)
const BIG_SCALE_KEY := "window_scale"   ## [screen] 큰 화면 창 모드 크기 배수 (v10d. 없으면 처음 배수)
const WIDTH_KEY := "width"              ## [small] v11 U112 늘린 작은 창 캔버스 폭 (옆 화면만. 없으면 안 늘림)

enum Mode { SMALL, FULL }

## 큰 화면을 어떻게 띄우나 (설정에서 고름, 저장됨). 창 모드가 기본 (UI_PLAN 9.1)
enum FullStyle { FULLSCREEN, WINDOWED }

## 화면이 바뀐 뒤에 보냄 (진짜 창이면 창 크기도 이미 바뀐 상태)
signal mode_changed(mode: Mode)
## 큰 화면 띄우는 방식이 바뀐 뒤에 보냄
signal full_style_changed(style: FullStyle)
## 작은 창 크기(1배·2배)가 바뀐 뒤에 보냄
signal small_scale_changed(k: int)
## v11 U112 작은 창 캔버스 폭이 바뀜 (끌어 늘리는 동안 매번)
signal small_width_changed(w: int)
## open_menu_at_mouse()가 불림 (화면 없는 테스트에서는 아이콘이 없어 이것만)
signal menu_asked
## 메뉴 "설정" (main.gd가 큰 화면 + 설정 창)
signal settings_asked

## 설정 파일 위치 (큰 화면 방식, 작은 창 크기·자리, 처음 말풍선, Prefs). 확인 스크립트는 main을 만들기 전에 바꾼다.
static var settings_path := "user://settings.cfg"
## 화면 없는 확인에서도 Engine.max_fps를 바꿈 (check_v10d ②만 켬. 다른 확인이 작은 창 30fps로 느려지지 않게)
static var headless_fps := false

var mode: Mode = Mode.SMALL
var full_style: FullStyle = FullStyle.WINDOWED
var small_scale := 1
var small_canvas := Feel.SMALL_CANVAS   ## 작은 창 캔버스 (1배 = 창 크기). main.small_canvas()
var small_pos: Variant = null   ## 사용자가 옮겨 둔 작은 창 왼쪽 위 (Godot 화면 좌표, Vector2i). 없으면 null = 오른쪽 아래
var small_on_top := true       ## 작은 창 항상 위 (설정 창에서 끌 수 있음)
var small_width := 0           ## v11 U112 늘린 작은 창 캔버스 폭 (0 = 안 늘림. 쓰는 값은 small_size)
var _resizing := 0             ## U112 끌어 늘리는 중: −1 왼쪽 끝, 1 오른쪽 끝, 0 아님
var _press_size := Vector2i()  ## 누를 때 작은 창 크기 (화면 픽셀)
var big_scale := 0             ## 큰 화면 창 모드 크기로 고른 배수 (0 = 안 고름. 쓰는 값은 big_scale_now)
var quit_held := false         ## U25 끄기를 붙잡음 (hold_quit. main.gd가 장거리 의뢰 중에 켬)
var hidden := false            ## 창이 최소화됨 (진짜 창만 앎. 가려짐은 Godot 4.6.3이 안 알려 줌)

var tray: TrayIcon             ## 알림 영역 아이콘 (화면 없는 테스트에서는 null)

var _real := false             ## 진짜 창 (headless 아님)
var _big_rect := Rect2i()      ## 창 모드 큰 화면의 마지막 자리 (없으면 크기 0)
var _big_maximized := false
var _pressing := false         ## 작은 창을 누르고 있음
var _dragging := false         ## 누른 채 옮기는 중
var _press_at := Vector2i()    ## 누른 곳 (화면 좌표)
var _press_win := Vector2i()   ## 누를 때 창 왼쪽 위
var _press_usec := 0
var _next_recheck_usec := 0


func _ready() -> void:
	# 게임을 멈춰도(get_tree().paused) 창 다루기·Esc·아이콘은 계속 동작
	process_mode = Node.PROCESS_MODE_ALWAYS
	full_style = load_full_style()
	small_scale = load_small_scale()
	small_pos = load_small_pos()
	small_on_top = load_small_on_top()
	small_width = load_small_width()
	big_scale = load_big_scale()
	_real = DisplayServer.get_name() != "headless"
	_apply_fps()
	if not _real:
		return
	_apply_small()
	if TrayIcon.supported():
		tray = TrayIcon.new()
		tray.full_pressed.connect(_on_tray_full)
		tray.scale_picked.connect(set_small_scale)
		tray.settings_pressed.connect(func(): settings_asked.emit())
		tray.quit_pressed.connect(quit_game)
		add_child(tray)
		_sync_menu()


func enter_full() -> void:
	if mode == Mode.FULL:
		return
	mode = Mode.FULL
	_pressing = false
	_dragging = false
	if _real:
		_apply_big()
	_apply_fps()
	mode_changed.emit(mode)


func enter_small() -> void:
	if mode == Mode.SMALL:
		return
	if _real:
		_remember_big()
	mode = Mode.SMALL
	if _real:
		_apply_small()
	_apply_fps()
	mode_changed.emit(mode)


## v11 U112 지금 작은 창 캔버스: 옆 화면이면 가로를 늘린 폭 (small_canvas 폭 ~ 창이 있는 모니터 폭 ÷ 배수), 세로는 그대로. 옛 뒤 화면은 small_canvas 그대로
func small_size() -> Vector2i:
	if small_canvas.x < Feel.SIDE_SMALL_CANVAS.x:
		return small_canvas
	return Vector2i(clampi(small_width, small_canvas.x, maxi(small_canvas.x, _usable_width() / small_scale)), small_canvas.y)


## U112 작은 창 캔버스 폭 바꾸기 (save = 설정에 저장. 끄는 동안은 안 하고 뗄 때). 작은 창이면 창 크기도 바로
func set_small_width(w: int, save := true) -> void:
	var before := small_size().x
	small_width = w
	small_width = small_size().x if w > 0 else 0
	if save:
		save_value(SMALL_SECTION, WIDTH_KEY, small_width if small_width > small_canvas.x else null)
	if small_size().x == before:
		return
	if mode == Mode.SMALL and _real:
		var win := get_window()
		var x := win.position.x + win.size.x - small_size().x * small_scale if _resizing < 0 else win.position.x   # 왼쪽 끝을 끌면 오른쪽 끝을 그대로
		DesktopWindow.apply_small(win, Rect2i(Vector2i(x, win.position.y), small_size() * small_scale), small_on_top)
	small_width_changed.emit(small_size().x)


## U112 at (화면 좌표)이 작은 창 왼쪽 (−1)·오른쪽 (1) 끝 SMALL_RESIZE_EDGE칸 안인가 (0 = 아님, 옛 뒤 화면도 0)
func resize_side(at: Vector2i) -> int:
	if mode != Mode.SMALL or small_canvas.x < Feel.SIDE_SMALL_CANVAS.x:
		return 0
	var r := Rect2i(_small_origin(), small_size() * small_scale)
	if not r.has_point(at):
		return 0
	if at.x < r.position.x + Feel.SMALL_RESIZE_EDGE:
		return -1
	return 1 if at.x >= r.end.x - Feel.SMALL_RESIZE_EDGE else 0


func is_resizing() -> bool:
	return _resizing != 0


## 창이 있는 모니터 (화면 없으면 Feel.HEADLESS_USABLE)의 쓸 수 있는 폭
func _usable_width() -> int:
	if not _real:
		return Feel.HEADLESS_USABLE.x
	return DisplayServer.screen_get_usable_rect(get_window().current_screen).size.x


## 큰 화면 띄우는 방식 바꾸기 (설정 화면에서 부름). 저장하고, 큰 화면에 있으면 바로 바꾼다.
func set_full_style(style: FullStyle) -> void:
	if style == full_style:
		return
	if mode == Mode.FULL and _real:
		_remember_big()
		if style == FullStyle.WINDOWED:
			# 전체화면에서 바로 테두리 있는 창으로 바꾸면 안쪽 높이가 4픽셀씩 모자람 (v1 때 4.6.3 Windows에서 확인).
			# 작은 창 모양을 한 번 거쳐 간다 (같은 프레임이라 안 보임)
			_apply_small()
	full_style = style
	save_value(SETTINGS_SECTION, SETTINGS_KEY, STYLE_NAMES[style])
	if mode == Mode.FULL and _real:
		_apply_big()
	full_style_changed.emit(full_style)


## 작은 창 크기 (Feel.SMALL_SCALES 중 하나). 저장하고, 작은 창이면 바로 바꿈 (자리는 같은 규칙으로 다시)
func set_small_scale(k: int) -> void:
	if not Feel.SMALL_SCALES.has(k) or k == small_scale:
		return
	small_scale = k
	save_value(SMALL_SECTION, SCALE_KEY, k)
	if mode == Mode.SMALL and _real:
		_apply_small()
	_sync_menu()
	small_scale_changed.emit(k)


## 작은 창 항상 위 켜기/끄기. 저장하고, 작은 창이면 바로
func set_small_on_top(on: bool) -> void:
	if on == small_on_top:
		return
	small_on_top = on
	save_value(SMALL_SECTION, ON_TOP_KEY, on)
	if mode == Mode.SMALL and _real:
		get_window().always_on_top = on


## 큰 화면 창 모드 크기 (big_scale_choices 중 하나). 저장하고, 창 모드 큰 화면이면 바로 그 크기로 (주 모니터 가운데, 최대화 풂).
## 지금 크기와 같아도 다시 맞춤 (마우스로 바꾼 크기를 되돌리는 길)
func set_big_scale(k: int) -> void:
	if not big_scale_choices().has(k):
		return
	big_scale = k
	save_value(SETTINGS_SECTION, BIG_SCALE_KEY, k)
	_big_rect = Rect2i()   # 기억한 크기 대신 고른 크기로 (_apply_big)
	_big_maximized = false
	if mode == Mode.FULL and full_style == FullStyle.WINDOWED and _real:
		_apply_big()


## 큰 화면 창 모드 크기로 고를 수 있는 배수 (주 모니터 쓸 수 있는 영역에 들어가는 것만)
func big_scale_choices() -> Array:
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen()).size if _real else Feel.HEADLESS_USABLE
	return DesktopWindow.big_scales(usable)


## 큰 화면 창 모드 크기 배수: 고른 값이 이 모니터에 들어가면 그 값, 아니면(안 골랐거나 틀린 값·작은 모니터) 처음 배수
func big_scale_now() -> int:
	var c := big_scale_choices()
	if c.has(big_scale):
		return big_scale
	var monitor := DesktopWindow.monitor_rect().size if _real else Feel.HEADLESS_USABLE
	return clampi(DesktopWindow.big_default_scale(monitor), c.front(), c.back())


## 설정 창 [기본값으로]: 큰 화면 = 창 모드·처음 크기, 작은 창 = 1배·항상 위 (옮긴 자리는 그대로. 지금 큰 화면 창 크기는 다음에 열 때부터)
func reset_settings() -> void:
	set_full_style(FullStyle.WINDOWED)
	set_small_scale(1)
	set_small_on_top(true)
	set_small_width(0)
	big_scale = 0
	save_value(SETTINGS_SECTION, BIG_SCALE_KEY, null)   # null = 파일에서 지움


## 초당 프레임 제한 (DesktopWindow.frame_limit). 화면 없는 확인은 headless_fps를 켰을 때만
func _apply_fps() -> void:
	if _real or headless_fps:
		Engine.max_fps = DesktopWindow.frame_limit(mode == Mode.SMALL, hidden)


# ---------------- 작은 창 누르기 · 끌기 ----------------
# at = 화면 좌표 (main.gd: 창 왼쪽 위 + 창 안 마우스 자리. 창이 따라 움직여도 화면 좌표라 안 흔들림)

func small_press(at: Vector2i) -> void:
	if mode != Mode.SMALL:
		return
	_pressing = true
	_dragging = false
	_press_at = at
	_press_win = _small_origin()
	_press_usec = Time.get_ticks_usec()
	_resizing = resize_side(at)   # U112 끝을 누르면 옮기기 대신 가로 늘리기
	_press_size = small_size() * small_scale


func small_motion(at: Vector2i) -> void:
	if not _pressing:
		return
	if _resizing != 0:
		set_small_width(roundi((_press_size.x + (at.x - _press_at.x) * _resizing) / float(small_scale)), false)
		return
	if not _dragging and DesktopWindow.press_kind(_moved(at), _held(), false) == "drag":
		_dragging = true
	if _dragging:
		_move_small(_press_win + at - _press_at)


## 뗐을 때. true = 짧게 누름 → 큰 화면 (main.gd가 enter_full). 옮겼으면 그 자리를 저장하고 false
func small_release(at: Vector2i) -> bool:
	if not _pressing:
		return false
	_pressing = false
	if _resizing != 0:   # U112 다 늘림: 폭과 (왼쪽 끝이면 옮겨진) 자리를 저장
		set_small_width(roundi((_press_size.x + (at.x - _press_at.x) * _resizing) / float(small_scale)))
		_resizing = 0
		if _real and get_window().position != _press_win:
			small_pos = get_window().position
			save_value(SMALL_SECTION, POS_KEY, small_pos)
		return false
	var kind := "drag" if _dragging else DesktopWindow.press_kind(_moved(at), _held(), true)
	_dragging = false
	if kind != "drag":
		return kind == "tap"
	var pos := _press_win + at - _press_at
	_move_small(pos)
	small_pos = pos
	save_value(SMALL_SECTION, POS_KEY, pos)
	return false


func is_dragging() -> bool:
	return _dragging


func _moved(at: Vector2i) -> float:
	return Vector2(at - _press_at).length()


func _held() -> float:
	return (Time.get_ticks_usec() - _press_usec) / 1e6


## 지금 작은 창 왼쪽 위 (진짜 창이면 창 자리, 화면 없으면 계산한 자리)
func _small_origin() -> Vector2i:
	if _real:
		return get_window().position
	return _small_rect().position


func _move_small(pos: Vector2i) -> void:
	if _real:
		get_window().position = pos


func _small_rect() -> Rect2i:
	return DesktopWindow.small_rect(DesktopWindow.usable_rects(), DisplayServer.get_primary_screen(), small_pos, small_scale, small_size())


# ---------------- 진짜 창 ----------------

func _apply_small() -> void:
	DesktopWindow.apply_small(get_window(), _small_rect(), small_on_top)


func _apply_big() -> void:
	var r := _big_rect if _big_rect.has_area() and DesktopWindow.on_some_screen(_big_rect) else DesktopWindow.big_window_first_rect(big_scale_now())
	DesktopWindow.apply_big(get_window(), full_style == FullStyle.WINDOWED, r, _big_maximized)


## 창 모드 큰 화면의 지금 크기·위치·최대화를 기억 (게임을 켜 둔 동안 다음에 그대로). 나갈 때 + 큰 화면 동안 매 프레임 (_process).
## 매 프레임인 까닭 (v10b U4 진짜 창 실패): 나갈 때만 기억하면, 최대화로 들어와 큰 화면 안에서 최대화를 풀고 최소화한 뒤
## 아이콘을 누르면 낡은 "최대화"로 되살아났고, 그 뒤로 계속 최대화 (전체화면 방식이면 테두리 없는 창이 최대화돼 자리가 어긋남)
func _remember_big() -> void:
	if mode != Mode.FULL or full_style != FullStyle.WINDOWED:
		return
	var win := get_window()
	note_big(win.mode, Rect2i(win.position, win.size))


## 창 모드 큰 화면 모양 하나 기억: 최소화 중이면 전에 기억한 대로 (최소화 직전 모양으로 되살림). 확인 스크립트도 부름
func note_big(win_mode: Window.Mode, rect: Rect2i) -> void:
	if win_mode == Window.MODE_WINDOWED or win_mode == Window.MODE_MAXIMIZED:
		_big_maximized = win_mode == Window.MODE_MAXIMIZED
	if win_mode == Window.MODE_WINDOWED:
		_big_rect = rect


func _process(_delta: float) -> void:
	if _real and (get_window().mode == Window.MODE_MINIMIZED) != hidden:
		hidden = not hidden
		_apply_fps()
	if mode == Mode.FULL:
		_remember_big()   # 최소화 직전 모양을 알아야 아이콘으로 되살릴 때 맞음 (화면 없는 확인도 이 길을 탐: 창은 안 건드림)
		return
	if not _real or _pressing:
		return
	var now := Time.get_ticks_usec()   # 배속(F2)과 상관없는 진짜 시간
	if now < _next_recheck_usec:
		return
	_next_recheck_usec = now + int(Feel.WINDOW_RECHECK_SECONDS * 1e6)
	# 해상도·모니터가 바뀌어 창이 화면 밖이면 오른쪽 아래로 (지금 자리 기준. 저장된 자리는 그대로 둠: 모니터를 다시 꽂으면 돌아감)
	var win := get_window()
	var want := DesktopWindow.small_rect(DesktopWindow.usable_rects(), DisplayServer.get_primary_screen(), win.position, small_scale, small_size())
	if want != Rect2i(win.position, win.size):
		DesktopWindow.apply_small(win, want, small_on_top)


# ---------------- 설정 파일 ----------------

## 설정 파일에서 full_style 읽기. 없거나 이상하면 기본(창 모드)
static func load_full_style() -> FullStyle:
	var i := STYLE_NAMES.find(str(load_value(SETTINGS_SECTION, SETTINGS_KEY, "")))
	return FullStyle.FULLSCREEN if i == FullStyle.FULLSCREEN else FullStyle.WINDOWED


## 작은 창 배수. 없거나 고를 수 없는 값이면 1
static func load_small_scale() -> int:
	var v: Variant = load_value(SMALL_SECTION, SCALE_KEY, 1)
	return v if v is int and Feel.SMALL_SCALES.has(v) else 1


## 작은 창 항상 위. 없거나 켜기/끄기가 아니면 켬
static func load_small_on_top() -> bool:
	var v: Variant = load_value(SMALL_SECTION, ON_TOP_KEY, true)
	return v if v is bool else true


## 큰 화면 창 크기 배수. 없거나 2보다 작은 수가 아니면 0 (모니터에 들어가는지는 big_scale_now가 봄)
static func load_big_scale() -> int:
	var v: Variant = load_value(SETTINGS_SECTION, BIG_SCALE_KEY, 0)
	return v if v is int and v >= Feel.BIG_MIN_SCALE else 0


## v11 U112 늘린 작은 창 캔버스 폭. 없거나 이상하면 0 (안 늘림)
static func load_small_width() -> int:
	var v: Variant = load_value(SMALL_SECTION, WIDTH_KEY, 0)
	return v if v is int and v > 0 else 0


## 옮겨 둔 작은 창 자리. 없거나 이상하면 null

static func load_small_pos() -> Variant:
	var v: Variant = load_value(SMALL_SECTION, POS_KEY, null)
	return v if v is Vector2i else null


## 설정 파일의 값 하나 읽기. 파일이나 값이 없으면 default (main.gd 처음 말풍선도 씀)
static func load_value(section: String, key: String, default: Variant) -> Variant:
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) != OK or not cfg.has_section_key(section, key):   # 기본값 null을 주면 Godot이 오류를 찍어서
		return default
	return cfg.get_value(section, key)


## 설정 파일에 값 하나 쓰기 (파일의 다른 설정은 그대로 둠)
static func save_value(section: String, key: String, value: Variant) -> void:
	var cfg := ConfigFile.new()
	cfg.load(settings_path)   # 없으면 빈 채로
	cfg.set_value(section, key, value)
	var err := cfg.save(settings_path)
	if err != OK:
		push_warning("설정 저장 실패 (오류 %d): %s" % [err, settings_path])


## 저장하고 끝내기. main.gd가 WM_CLOSE_REQUEST에서 저장한다 (U25: 끄기를 붙잡았으면 main이 묻는 창만 띄우고 안 끔)
func quit_game() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	if not quit_held:
		get_tree().quit()


## U25 끄기 붙잡기 (main.gd가 매 프레임: 장거리 의뢰 중). 붙잡으면 창 닫기·메뉴 [끝내기]가 바로 안 끔
func hold_quit(on: bool) -> void:
	if quit_held == on:
		return
	quit_held = on
	get_tree().set_auto_accept_quit(not on)


## 작은 창 오른쪽 클릭 (main.gd가 버튼을 뗄 때 부름): 알림 영역 아이콘과 같은 메뉴를 마우스 자리에.
## 메뉴가 닫힐 때까지 여기서 멈춘다. 아이콘이 없으면(화면 없는 테스트) menu_asked만 보냄
func open_menu_at_mouse() -> void:
	menu_asked.emit()
	if tray != null:
		tray.open_menu_at_mouse()


## 메뉴 크기 줄에 지금 배수 점
func _sync_menu() -> void:
	if tray != null:
		tray.small_scale = small_scale


## 알림 영역 아이콘 클릭: 큰 화면으로. 이미 큰 화면이면 앞으로 가져오기
func _on_tray_full() -> void:
	if mode == Mode.FULL:
		var win := get_window()
		if win.mode == Window.MODE_MINIMIZED:
			_apply_big()   # 들어올 때와 같은 길: 창 모드 = 최소화 직전 자리·최대화, 전체화면 = 모니터 ±1픽셀 (최대화 안 씀)
		win.grab_focus()
		return
	enter_full()

