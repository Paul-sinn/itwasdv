## v11 U38 새 게임 첫 10분 진짜 창 사진 (눈으로 보는 도구, 확인 목록 아님). 큰 운전 화면을 게임 시간 0초·30초·3분·10분에 찍고,
## 돈이 처음 (강화 비용 + 보험료)만큼 되면 "첫 강화 직전"을 찍은 뒤 진짜 클릭으로 운전 → 정비소 [강화] → 운전 (클릭 수를 셈) → "직후" 0.5초·3초.
## 두 번째 강화 돈이 처음 되면 그 순간도 찍음 (운전 화면에서 알 수 있나 보려고, 누르지는 않음). 사진마다 화면에 보이는 글·버튼·막대를 줄로 찍음.
## 시간은 Engine.time_scale로 빨리 (게임 F2 배속과 같은 길: 배송·돈은 배속, 켜 둔 시간 통계는 진짜 초). 강화하러 가는 동안만 1배.
## 진짜 저장·설정 파일은 안 건드림 (record_drive와 같은 시험 파일, 끝나면 지움). 녹화 중 마우스를 게임 창 위에 두지 말 것.
## 실행: <GODOT> --path <프로젝트> -s tests/shot_tour.gd -- --out=<폴더> [--scale=4] [--minutes=10]
extends SceneTree

const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_rec.json"
const TEST_SETTINGS := "user://test_rec_settings.cfg"
const AT := [[0.0, "0s"], [30.0, "30s"], [180.0, "3m"]]   ## [게임 초, 이름] (끝 = minutes)
const STEP := 1.0      ## 강화하러 가는 클릭 사이 진짜 초
const HOLD_FRAMES := 6

var out_dir := ""
var scale := 4.0
var minutes := 10.0
var game_t := 0.0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--scale="):
			scale = a.trim_prefix("--scale=").to_float()
		elif a.begins_with("--minutes="):
			minutes = a.trim_prefix("--minutes=").to_float()
	if out_dir == "" or scale <= 0.0 or minutes <= 0.0 or DisplayServer.get_name() == "headless":
		print("[멈춤] --out=<폴더> 필수, 진짜 창 필요")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	Save.delete_file(TEST_SAVE)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.set_big_scale(2)
	m.screen.enter_full()
	if m.screen.tray != null:
		m.screen.tray.queue_free()
		m.screen.tray = null
	var b = m.balance
	var s = m.state
	await create_timer(0.5, true, false, true).timeout
	print("새 게임 큰 운전 화면 (창 %s), 게임 시간 %s배, %s분" % [root.size, scale, minutes])
	var todo := AT.duplicate()
	todo.append([minutes * 60.0, "%dm" % int(minutes)])
	var enhanced := false
	var ready2 := false
	Engine.time_scale = scale
	while not todo.is_empty():
		await process_frame
		game_t += root.get_process_delta_time()
		if game_t >= todo[0][0]:
			await _shot(m, todo.pop_front()[1])
		var t = s.truck(0)
		var cost: int = Economy.enhance_cost(b, t.star, s) + Enhance.insure_fee(s, b, 0)
		if not enhanced and s.money >= cost:
			enhanced = true
			await _first_enhance(m)
		elif enhanced and not ready2 and t.star >= 1 and s.money >= cost:
			ready2 = true
			await _shot(m, "ready2")
	Engine.time_scale = 1.0
	_finish(m)


## 첫 강화: 1배로 → 직전 사진 → 진짜 클릭 [마을로 가기] → 정비소 → 대화 → [강화] → [뒤로] ×2 → 직후 사진 0.5초·3초
func _first_enhance(m: Node) -> void:
	Engine.time_scale = 1.0
	await _shot(m, "before")
	var clicks := []
	await _click(m.to_village_button, "마을로 가기", clicks)
	await _wait(STEP)
	await _tap_held(m.village.building_rects()["car_center"].get_center())
	clicks.append("정비소 건물")
	await _wait(STEP)
	var talk := 0
	while m.panel.intro and talk < 12:
		talk += 1
		print("  대화 %d: '%s' (건너뛰기 %s)" % [talk, m.panel._talk.text, m.panel.skip_button.is_visible_in_tree()])
		await _tap_held(m.canvas_rect.get_center())
		await _wait(0.6)
	if talk > 0:
		clicks.append("대화 넘기기 %d번 (또는 [건너뛰기] 1번)" % talk)
	if m.panel.current_tab() != "enhance":
		await _click(m.panel.tab_buttons["enhance"], "강화 탭", clicks)
		await _wait(0.5)
	var star0: int = m.state.truck(0).star
	var gain: float = Enhance.preview(m.state, m.balance, 0)["income_gain"]
	await _shot(m, "garage")
	await _click(m.panel.engine._enhance_button, "강화", clicks)
	while m.enhancing:
		await process_frame
	print("강화 결과 +%d → +%d (시간당 %+.1f%% 예상)" % [star0, m.state.truck(0).star, gain * 100.0])
	await _wait(1.5)
	await _click(m.back_button, "뒤로 (가게 → 마을)", clicks)
	await _wait(0.6)
	await _click(m.back_button, "뒤로 (마을 → 운전)", clicks)
	print("운전 화면 → [강화]까지 클릭 %d번, 운전 화면으로 돌아오기까지 %d번: %s" % [clicks.find("강화") + 1, clicks.size(), clicks])
	await _wait(0.5)
	await _shot(m, "after")
	await _wait(2.5)
	await _shot(m, "after3s")
	Engine.time_scale = scale


func _click(c: Control, what: String, clicks: Array) -> void:
	if not c.is_visible_in_tree():
		print("[주의] '%s' 버튼이 안 보임" % what)
	await _tap_held(c.get_global_rect().get_center())
	clicks.append(what)


## 사진 + 보이는 글·버튼·막대 목록
func _shot(m: Node, name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir.path_join("%s.png" % name))
	var s = m.state
	var t = s.truck(0)
	print("== %s (게임 %.0f초): 돈 %s, +%d ×%.2f, 시간당 %s, 배달 %d, 화면 %s" % [name, game_t, Fmt.money(s.money), t.star, Trip.speed_mult(m.balance, s, 0),
			Fmt.money(roundi(Trip.hourly_net(m.balance, s, 0))), s.parcels_total, ["drive", "village", "shop"][m.view] if m.view < 3 else str(m.view)])
	for line in _visible(m):
		print("   " + line)


func _visible(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is CanvasItem and not c.visible:
			continue
		if c is Control and c.is_visible_in_tree() and _alpha(c) > 0.05:
			var r: Rect2 = c.get_global_rect()
			var txt := ""
			if c is Button:
				txt = "[버튼] '%s'" % c.text if c.text != "" else "[버튼 그림] %s" % c.name
			elif c is Label and c.text.strip_edges() != "":
				txt = "[글] '%s'" % c.text.replace("\n", " / ")
			elif c is RichTextLabel and c.text.strip_edges() != "":
				txt = "[글] '%s'" % c.get_parsed_text().replace("\n", " / ")
			elif c is Range:
				txt = "[막대] %s %.0f/%.0f" % [c.name, c.value, c.max_value]
			if txt != "" and r.size.x > 0 and Rect2(Vector2.ZERO, root.size).intersects(r):
				out.append("%s @ (%d,%d %dx%d)" % [txt, r.position.x, r.position.y, r.size.x, r.size.y])
		out.append_array(_visible(c))
	return out


func _alpha(c: CanvasItem) -> float:
	var a := 1.0
	var p: Node = c
	while p is CanvasItem:
		a *= (p as CanvasItem).modulate.a * (p as CanvasItem).self_modulate.a if p == c else (p as CanvasItem).modulate.a
		p = p.get_parent()
	return a


func _tap_held(at: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = at
	mm.global_position = at
	root.push_input(mm)
	await process_frame
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		e.global_position = at
		root.push_input(e)
		if pressed:
			for i in HOLD_FRAMES:
				await process_frame


func _wait(secs: float) -> void:
	await create_timer(secs, true, false, true).timeout


func _finish(m: Node) -> void:
	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit(0)
