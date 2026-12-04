## v11 U113 글꼴 한 곳 + 후보 (docs/PROTOTYPE_V11.md "U113"). 진짜 게임 화면(main.tscn), 새 저장.
## ① 기본 (Feel.FONT_SET 0) = 지금 글꼴 그대로: 창 테마 기본 글꼴 없음, ThemeDB.fallback_font 그대로, 글 칸이 Godot 기본 글꼴
## ② 후보마다 파일·라이선스 (art/fonts, SIL OFL)가 있고, 픽셀 설정 (부드럽게 하기·힌팅·반 픽셀·밉맵 끔), 앞 글꼴 → 다음 글꼴로 이어짐,
##    PixeloidSans에는 한글이 없고 (글자 목록) 한글 글꼴에는 '가'·'A'가 있음, 조합마다 '가A1'을 그 조합 글꼴로 그릴 수 있음
## ③ 디버그 F10 (진짜 키 입력): 다음 조합이 게임 글 칸·직접 그리는 글꼴 (ThemeDB.fallback_font)에 들어가고 이름이 화면 위에 뜸, 끝에서 처음 (기본)으로
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_fonts.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fonts = preload("res://scripts/ui/fonts.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_fonts.json"
const TEST_SETTINGS := "user://test_fonts_settings.cfg"
const LICENSE := { "PixeloidSans": "Pixeloid", "Galmuri11": "Galmuri", "Galmuri9": "Galmuri", "Mulmaru": "Mulmaru", "neodgm": "NeoDunggeunmo" }

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	var base: Font = ThemeDB.fallback_font
	root.size = Feel.SIDE_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await _frames(3)
	var label: Label = m.town._money_label
	print("    기본: 조합 %d, 창 테마 %s, fallback 그대로 %s, 돈 글 칸 글꼴 = 기본 %s" % [Feel.FONT_SET, root.theme, ThemeDB.fallback_font == base, label.get_theme_font("font") == base])
	_check(Feel.FONT_SET == 0 and (root.theme == null or root.theme.default_font == null) and ThemeDB.fallback_font == base and label.get_theme_font("font") == base,
			"기본 조합 %d / 테마 %s / fallback %s" % [Feel.FONT_SET, root.theme, ThemeDB.fallback_font])
	_report("① 기본 = 지금 글꼴 그대로 (창 테마 기본 글꼴 없음, ThemeDB.fallback_font 그대로)")

	var rows := []
	for i in Feel.FONT_SETS.size():
		var files: Array = Feel.FONT_SETS[i]
		var font := Fonts.make(files)
		var chain := []
		var f: Font = font
		while f != null:
			chain.append(f)
			f = f.fallbacks[0] if not f.fallbacks.is_empty() else null
		var pixel := chain.all(func(x: FontFile): return x.antialiasing == TextServer.FONT_ANTIALIASING_NONE and x.hinting == TextServer.HINTING_NONE \
				and x.subpixel_positioning == TextServer.SUBPIXEL_POSITIONING_DISABLED and not x.generate_mipmaps and not x.multichannel_signed_distance_field)
		var licensed := files.all(func(n: String): return FileAccess.file_exists(Feel.FONT_DIR + LICENSE[n.get_basename()] + "_LICENSE.txt") \
				and FileAccess.get_file_as_string(Feel.FONT_DIR + LICENSE[n.get_basename()] + "_LICENSE.txt").contains("SIL Open Font License"))
		var hangul: bool = files.is_empty() or chain.any(func(x: Font): return x.has_char(0xAC00))
		var width: float = font.get_string_size("가A1", HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x if font != null else 1.0
		rows.append([i, Fonts.combo_name(i), chain.size(), pixel, licensed, hangul, width])
		_check(chain.size() == files.size() and (files.is_empty() or pixel) and licensed and hangul and width > 0.0, "조합 %d %s" % [i, rows[-1]])
	for r in rows:
		print("    [번호, 이름, 이은 글꼴 수, 픽셀 설정, 라이선스, 한글, '가A1' 폭] %s" % [r])
	var pix: FontFile = load(Feel.FONT_DIR + "PixeloidSans.ttf")
	var kor := ["Galmuri11.ttf", "Galmuri9.ttf", "Mulmaru.ttf", "neodgm.ttf"].map(func(n): return [n, (load(Feel.FONT_DIR + n) as FontFile).has_char(0xAC00), (load(Feel.FONT_DIR + n) as FontFile).has_char(0x41)])
	print("    PixeloidSans 한글 '가' %s 'A' %s / 한글 글꼴 [파일, '가', 'A'] %s" % [pix.has_char(0xAC00), pix.has_char(0x41), kor])
	_check(not pix.has_char(0xAC00) and pix.has_char(0x41) and kor.all(func(k): return k[1] and k[2]), "한글 목록 %s %s" % [pix.has_char(0xAC00), kor])
	_report("② 후보 %d개: 파일·라이선스 (SIL OFL), 픽셀 설정, 앞 → 다음 글꼴, PixeloidSans 한글 없음·한글 글꼴 '가'·'A' 있음" % Feel.FONT_SETS.size())

	Walk.tap_small(self, m)   # 큰 화면 (이름 글이 보이게)
	await _frames(3)
	var seen := []
	for i in Feel.FONT_SETS.size():
		Walk.key(self, KEY_F10)
		await _frames(2)
		var want: Font = root.theme.default_font
		seen.append([Fonts.now, m._font_tag.visible, m._font_tag.text, label.get_theme_font("font") == (want if want != null else base), ThemeDB.fallback_font == (want if want != null else base)])
		_check(Fonts.now == (i + 1) % Feel.FONT_SETS.size() and m._font_tag.visible and m._font_tag.text.contains(Fonts.combo_name(Fonts.now)) and seen[-1][3] and seen[-1][4],
				"F10 %d번째: %s" % [i + 1, seen[-1]])
	for r in seen:
		print("    F10 [조합, 이름 보임, 이름, 글 칸 글꼴 맞음, 직접 그리는 글꼴 맞음] %s" % [r])
	_check(root.theme.default_font == null and ThemeDB.fallback_font == base, "한 바퀴 뒤 기본으로 안 돌아옴")
	_report("③ 디버그 F10: 다음 조합이 글 칸·직접 그리는 글꼴에 들어가고 이름이 뜸, 끝에서 처음 (기본)으로")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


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
	_now.clear()
