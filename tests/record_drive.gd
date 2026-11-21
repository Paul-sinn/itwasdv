## 운전 화면 진짜 창 녹화 (눈으로 확인용. 사용자 규칙: 화면을 바꾸면 "끝" 전에 진짜 창 10초 녹화를 보고 목표와 비교). 확인 목록(check_*.gd)이 아님.
## 진짜 게임 창을 띄워 시골 노선 운전 화면을 진짜 시간으로 달리며 every초마다 창 그림(글자 층까지 들어간 최종 화면)을 PNG로 저장.
## 진짜 저장·설정 파일은 안 건드림 (user://test_rec.json, user://test_rec_settings.cfg 를 쓰고 끝나면 지움. shot_screens.gd와 같은 방식).
## 시작 상태: 새 게임(시골), 1번 집까지 구간 한가운데 → 1배면 약 3초 뒤 첫 배달 정차, 그 뒤 약 6초마다
## 옵션 (-- 뒤에): --out=<폴더> (필수, f_0000.png …), --mode=big(기본: 큰 화면 창 모드 2배 960×540) | small(작은 창 1배. v11 옆 화면이면 가로 480×270),
##   --seconds=10, --every=0.2, --speed=<강화 단계 0~30> (기본 0 = ×1.0, 20 = ×3.0. 배수로는 못 줌)
## v11 옆 화면 (Feel.DRIVE_VIEW "side"): --village=1|2|3 = 그 마을 첫 조각이 화면 왼쪽 끝에서 시작 (그 뒤는 게임 진행대로 달림),
##   --gap = 그 마을(없으면 1번) 뒤 사이 구간이 오른쪽 끝에서 들어와 녹화 시간 안에 다 지나가게 — 녹화 동안 진행 대신 일정한 빠르기로 달림
##   (side_view.cruise. 사이 구간 2조각 + 화면 한 장 = 땅 1,800칸 ÷ 녹화 초 → 10초면 약 190칸/초 = 1배의 약 6배, 서지 않음)
##   --depot (U10) = 마지막 서는 곳 뒤 복귀 길에서 시작해 녹화 40%쯤에 바퀴가 끝나고 물류센터 앞에서 "짐 싣는 중" (땅을 그 물류센터 셔터가 바퀴 끝에 트럭 옆으로 오게 옮김)
## 끝나면 프레임 수·평균 fps·선 프레임 번호를 한 줄씩 찍고 종료 코드 0. 화면 없는 실행이면 "진짜 창이 필요함"을 찍고 1
## 녹화 중엔 마우스·키·알림 영역 아이콘을 안 받음 (창을 눌러도 큰 화면이 안 열림). 그래도 화면 모드가 바뀌면 되돌리고 "[주의]" 줄을 찍음 (= 게임 버그)
##
## 실행 (진짜 게임 창이 seconds초쯤 떴다 꺼짐):
##   <GODOT> --path <프로젝트> -s tests/record_drive.gd -- --out=<폴더> [--mode=small] [--seconds=10] [--every=0.2] [--speed=20] [--village=2] [--gap] [--depot]
extends SceneTree

const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_rec.json"
const TEST_SETTINGS := "user://test_rec_settings.cfg"
const BIG_SCALE := 2      ## 큰 화면 창 모드 배수 (960×540)
const SETTLE := 0.5       ## 창이 자리 잡을 때까지 기다리는 초 (녹화 전)

var out_dir := ""
var mode := "big"
var seconds := 10.0
var every := 0.2
var speed := 0
var village := 0   ## v11: 1~3 (0 = 그대로)
var gap := false   ## v11: 사이 구간을 녹화 시간 안에
var depot := false   ## U10: 녹화 시간 안에 바퀴 끝 물류센터 짐 싣기


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("[멈춤] 진짜 창이 필요함 (--headless로는 녹화 못 함)")
		quit(1)
		return
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--mode="):
			mode = a.trim_prefix("--mode=")
		elif a.begins_with("--seconds="):
			seconds = a.trim_prefix("--seconds=").to_float()
		elif a.begins_with("--every="):
			every = a.trim_prefix("--every=").to_float()
		elif a.begins_with("--speed="):
			speed = a.trim_prefix("--speed=").to_int()
		elif a.begins_with("--village="):
			village = a.trim_prefix("--village=").to_int()
		elif a == "--gap":
			gap = true
		elif a == "--depot":
			depot = true
	if out_dir == "" or not mode in ["big", "small"] or seconds <= 0.0 or every <= 0.0 or speed < 0 or village < 0 or village > Feel.SIDE_VILLAGES.size() or (gap and depot):
		print("[멈춤] 옵션: --out=<폴더> (필수) --mode=big|small --seconds=<초 > 0> --every=<초 > 0> --speed=<강화 단계 ≥ 0> --village=1|2|3 --gap 또는 --depot")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	Save.delete_file(TEST_SAVE)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)   # 진짜 설정 파일을 안 건드리게
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await process_frame
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	t.star = speed
	# 1번 집까지 구간 한가운데에서 시작 (곧 배달 정차가 들어옴)
	var start := _first(m, "drive", 0.0)
	t.lap_clock = (start + _first(m, "stop", start)) / 2.0
	var side = m.town.side
	var where := ""
	if (village > 0 or gap) and side == null:
		print("[주의] 옆 화면이 아니라 (DRIVE_VIEW \"back\") --village·--gap은 무시")
	elif village > 0 or gap:
		var v := maxi(village, 1) - 1
		var row: Array = side._layer("row")
		var w: float = side._piece_w(row)
		if gap:   # 사이 구간 첫 조각이 화면 오른쪽 끝 → 마지막 조각이 왼쪽 끝을 빠져나갈 때까지 = 녹화 시간 × 0.95
			side.travel = side.travel_at(v, true) - Feel.BIG_CANVAS.x / row[1]
			side.cruise = (w * Feel.SIDE_GAP_PIECES + Feel.BIG_CANVAS.x) / row[1] / (seconds * 0.95)
			where = ", %d번 마을 뒤 사이 구간 (진행 대신 땅 %.0f칸/초로)" % [v + 1, side.cruise]
		else:
			side.travel = side.travel_at(v)
			where = ", %d번 마을 처음부터" % (v + 1)
		side.plan = []
	if depot and side == null:
		print("[주의] 옆 화면이 아니라 (DRIVE_VIEW \"back\") --depot은 무시")
	elif depot:   # 바퀴 끝 = 창이 자리 잡은 뒤 녹화 40%쯤, 마지막 서는 곳보다 뒤 (남은 정차 없음 → 옮긴 땅 그대로 물류센터에 닿음)
		var lap: float = Trip.lap_seconds(b, s, 0)
		var c := lap - 0.01
		t.lap_clock = c
		while c > 0.0 and Trip.phase(b, s, 0) == "drive":
			c -= 0.01
			t.lap_clock = c
		t.lap_clock = maxf(c + 0.02, lap - SETTLE - seconds * 0.4)
		await process_frame   # main이 그 자리까지 계획 (바퀴 끝 물류센터는 떠날 때 화면 밖 앞에 정해 둠)
		side.travel = side._depot_t - (side._depot_g - side._g) * side.leg_len   # 그 셔터가 바퀴 끝에 트럭 옆
		side.plan = side._plan_from(side._g, side.travel, Feel.ROAD_FLOW_CAP / minf(side.mult, Feel.ROAD_FLOW_CAP), 1.0)
		where += ", 바퀴 끝 %.1f초 전부터 (물류센터 짐 싣기)" % (lap - t.lap_clock)
	if mode == "big":
		m.screen.set_big_scale(BIG_SCALE)
		m.screen.enter_full()
	# 녹화 중엔 마우스·키·알림 영역 아이콘을 안 받음. 작은 창은 오른쪽 아래에 늘 위라, 그 밑 터미널 등을 누르면
	# 게임 규칙대로 "작은 창 짧게 누름 = 큰 화면"이 됨 (2026-11-19 첫 rec_small: 프레임 10부터 큰 화면)
	m.set_process_unhandled_input(false)   # 작은 창 누르기·끌기·오른쪽 클릭 메뉴·Esc·치트 키
	root.gui_disable_input = true          # 버튼·아이콘
	if m.screen.tray != null:              # 알림 영역 아이콘 클릭·메뉴 (큰 화면·설정)
		m.screen.tray.queue_free()
		m.screen.tray = null
	var want: ScreenMode.Mode = ScreenMode.Mode.FULL if mode == "big" else ScreenMode.Mode.SMALL
	var switched: Array[int] = []   # 그래도 화면 모드가 바뀐 프레임 (입력을 막았으니 게임이 스스로 바꾼 것 → 게임 버그. 되돌리고 계속)
	await create_timer(SETTLE, true, false, true).timeout
	print("녹화: %s (창 %s), 시골%s, 강화 +%d (×%.1f), %s초, %s초마다 → %s" % [mode, root.size, where, t.star, Trip.speed_mult(b, s, 0), seconds, every, out_dir])
	var stops: Array[int] = []
	var shots := 0
	var drawn0 := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_usec()
	var end := t0 + int(seconds * 1000000.0)
	while true:
		var next := t0 + int(shots * every * 1000000.0)
		if next >= end:
			break
		while Time.get_ticks_usec() < next:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("f_%04d.png" % shots))
		if Trip.phase(b, s, 0) == "stop":
			stops.append(shots)
		if m.screen.mode != want:
			switched.append(shots)
			if want == ScreenMode.Mode.SMALL:
				m.screen.enter_small()
			else:
				m.screen.enter_full()
		shots += 1
	var spent := (Time.get_ticks_usec() - t0) / 1000000.0
	var frames := Engine.get_frames_drawn() - drawn0
	print("프레임 %d장 (%s초마다, 창 %s)" % [shots, every, root.size])
	print("평균 fps %.1f (화면 프레임 %d / %.2f초)" % [frames / spent, frames, spent])
	print("선 프레임: %s" % [stops])
	if not switched.is_empty():
		print("[주의] 입력을 막았는데 화면 모드가 바뀜 (되돌림): 프레임 %s → 게임 버그로 보고" % [switched])
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit(0)


## lap_clock을 from부터 0.01초씩 (계산만) 훑어 Trip.phase가 want인 첫 때 (못 찾으면 from)
func _first(m: Node, want: String, from: float) -> float:
	var t = m.state.truck(0)
	var keep: float = t.lap_clock
	var c := from
	var out := from
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) == want:
			out = c
			break
		c += 0.01
	t.lap_clock = keep
	return out
