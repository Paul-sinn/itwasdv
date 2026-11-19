## 운전 화면 진짜 창 녹화 (눈으로 확인용. 사용자 규칙: 화면을 바꾸면 "끝" 전에 진짜 창 10초 녹화를 보고 목표와 비교). 확인 목록(check_*.gd)이 아님.
## 진짜 게임 창을 띄워 시골 노선 운전 화면을 진짜 시간으로 달리며 every초마다 창 그림(글자 층까지 들어간 최종 화면)을 PNG로 저장.
## 진짜 저장·설정 파일은 안 건드림 (user://test_rec.json, user://test_rec_settings.cfg 를 쓰고 끝나면 지움. shot_screens.gd와 같은 방식).
## 시작 상태: 새 게임(시골), 1번 집까지 구간 한가운데 → 1배면 약 3초 뒤 첫 배달 정차, 그 뒤 약 6초마다
## 옵션 (-- 뒤에): --out=<폴더> (필수, f_0000.png …), --mode=big(기본: 큰 화면 창 모드 2배 960×540) | small(작은 창 1배),
##   --seconds=10, --every=0.2, --speed=<강화 단계 0~30> (기본 0 = ×1.0, 20 = ×3.0. 배수로는 못 줌)
## 끝나면 프레임 수·평균 fps·선 프레임 번호를 한 줄씩 찍고 종료 코드 0. 화면 없는 실행이면 "진짜 창이 필요함"을 찍고 1
##
## 실행 (진짜 게임 창이 seconds초쯤 떴다 꺼짐):
##   <GODOT> --path <프로젝트> -s tests/record_drive.gd -- --out=<폴더> [--mode=small] [--seconds=10] [--every=0.2] [--speed=20]
extends SceneTree

const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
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
	if out_dir == "" or not mode in ["big", "small"] or seconds <= 0.0 or every <= 0.0 or speed < 0:
		print("[멈춤] 옵션: --out=<폴더> (필수) --mode=big|small --seconds=<초 > 0> --every=<초 > 0> --speed=<강화 단계 ≥ 0>")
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
	if mode == "big":
		m.screen.set_big_scale(BIG_SCALE)
		m.screen.enter_full()
	await create_timer(SETTLE, true, false, true).timeout
	print("녹화: %s, 시골, 강화 +%d (×%.1f), %s초, %s초마다 → %s" % [mode, t.star, Trip.speed_mult(b, s, 0), seconds, every, out_dir])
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
		shots += 1
	var spent := (Time.get_ticks_usec() - t0) / 1000000.0
	var frames := Engine.get_frames_drawn() - drawn0
	print("프레임 %d장 (%s초마다, 창 %s)" % [shots, every, root.size])
	print("평균 fps %.1f (화면 프레임 %d / %.2f초)" % [frames / spent, frames, spent])
	print("선 프레임: %s" % [stops])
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
