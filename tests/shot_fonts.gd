## v11 U113 글꼴 후보 비교 사진 (진짜 창. 확인 목록 아님). Feel.FONT_SETS 조합마다 같은 장면:
##   <번호>_small (작은 창 1배 달리는 화면) / _drive (큰 운전 화면 2배 960×540, 왼쪽 위 판) / _enhance (정비소 [강화]) / _setting (튜닝숍 세팅) / _office (사무실)
## 글이 넘치거나 잘리는 곳 (표시만): 보이는 글 칸 (Label 줄바꿈 없음·Button) 글 폭이 칸보다 넓거나, 칸이 창 밖으로 나감 → marks.json { 사진 이름: [[x, y, w, h], …] }
## 진짜 저장·설정 파일은 안 건드림 (user://test_fonts_shot.json·_settings.cfg, 끝나면 지움)
##
## 실행:
##   <GODOT> --path <프로젝트> -s tests/shot_fonts.gd -- --out=<폴더>
extends SceneTree

const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fonts = preload("res://scripts/ui/fonts.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_fonts_shot.json"
const TEST_SETTINGS := "user://test_fonts_shot_settings.cfg"

var out_dir := ""
var m: Node
var marks := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	if out_dir == "" or DisplayServer.get_name() == "headless":
		print("[멈춤] --out=<폴더> 와 진짜 창이 필요함")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await _wait(1.0)
	var s = m.state
	s.rush_enabled = false
	s.money = 123456789
	s.company_stage = GameState.AGENCY   # 사무실이 열리게
	s.truck(0).star = 12
	Prefs.set_value("ui/guide", false)
	m.screen.set_big_scale(2)
	for i in Feel.FONT_SETS.size():
		print("조합 %d: %s" % [i, Fonts.apply(self, i)])
		m.screen.enter_small()
		await _wait(0.8)
		await _shot("%d_small" % i)
		m.screen.enter_full()
		m.show_view(m.View.DRIVE)
		await _wait(0.8)
		await _shot("%d_drive" % i)
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _wait(0.5)
		await _shot("%d_enhance" % i)
		await Walk.open_setting(self, m)
		await _wait(0.5)
		await _shot("%d_setting" % i)
		await Walk.open_building(self, m, "office")
		await _wait(0.5)
		await _shot("%d_office" % i)
		m.show_view(m.View.DRIVE)
	var f := FileAccess.open(out_dir.path_join("marks.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(marks))
	f.close()
	Fonts.apply(self, 0)
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	marks[name] = _overflow(Vector2(img.get_size()))
	print("  %s.png %s 넘침 %d" % [name, img.get_size(), marks[name].size()])


## 보이는 글 칸 중 글이 칸보다 넓거나 (줄바꿈 없는 Label·Button) 창 밖으로 나간 것
func _overflow(win: Vector2) -> Array:
	var out := []
	for c: Control in m.find_children("*", "Control", true, false):
		if not (c is Label or c is Button) or not c.is_visible_in_tree() or c.text.strip_edges() == "":
			continue
		var r := c.get_global_rect()
		var font := c.get_theme_font("font")
		var need := font.get_multiline_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
		var wraps: bool = c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF
		var pad := 0.0
		if c is Button:
			var sb := c.get_theme_stylebox("normal")
			pad = sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT) + (c as Button).get_theme_constant("h_separation") if sb != null else 0.0
			if (c as Button).icon != null:
				need += (c as Button).icon.get_width()
		if (not wraps and need + pad > r.size.x + 1.0) or r.position.x < -0.5 or r.end.x > win.x + 0.5 or r.end.y > win.y + 0.5:
			out.append([r.position.x, r.position.y, r.size.x, r.size.y])
	return out


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout
