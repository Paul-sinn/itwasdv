## v11 다듬기 6 U55 회사 로고 고르기 + 라이벌 돌려쓰기, 다듬기 8 U57 로고 갈아 끼우기 완료 기준 (docs/PROTOTYPE_V11.md). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 내 로고 = GameState.logo (C31). 그림 = 그림 담당 A4 (art/style/logos/logo_NN.png 24칸만. 48칸 그림은 안 씀: 사용자 "선이 너무 얇다")
## ① 그림 15 × 24칸 = art/inbox/logos_v3 A4 그림 그대로, 48칸 그림·코드 없음, 옛 번호 그림 64장은 art/inbox/logos_old (art/style에 없음)
## ② 라이벌 순서표: 내 로고 0~14 어느 것이든 시골 10·주택가 5·도시 8이 장 안에서 안 겹치고 내 것이 없음 (내 것을 뺀 14개만)
## ③ 새 게임: 큰 화면을 열면 "우리 회사 로고를 고르세요" (15칸 = 24칸 그림 정수배·칸 가운데, [이걸로 시작]만, Esc로 안 닫힘) → 진짜 클릭 7번 → 미리보기 트럭에 7번 →
##    [이걸로 시작] → GameState.logo 7·저장·설정 파일 logo_picked, 다시 안 뜸, 운전 화면 우리 트럭 옆면 = 7번, 시골 라이벌 트럭 ≠ 7번.
##    시험 저장(logo_ask −1)이면 안 뜸 (다른 확인들이 그대로)
## ④ [설정] 회사 로고 줄 = 지금 로고 + [바꾸기] → 같은 창 ([이걸로 바꾸기]·[닫기]) → 3번 → 트럭·설정 줄 3번, [닫기]면 그대로
## ⑤ 사무실 [순위] (주택가·도시): 줄마다 로고, 내 줄 = 내 로고, 라이벌 = Logos.rival (안 겹침, 내 것 없음)
## ⑥ 다시 켜기: 로고 그대로, 고르는 창 안 뜸
## ⑦ en 글에 한글·키 없음, 고르는 창이 960×540·1440×810 캔버스 안
## ⑧ U57 로고가 트럭 짐칸 옆면 한가운데 (로고 보이는 칸 가운데 = 짐칸 옆면 가운데 ±1칸, 판 안): Feel.SIDE_TRUCK_PANEL이 트럭 그림의 판과 맞나 (판 색 90%↑, 바로 바깥
##    갈빗대·테 줄은 60%↑ 다른 색), 로고 15개 × 우리 트럭·보조 트럭(뒤집음)·장 라이벌 트럭 + 시골 라이벌 트럭, 고르는 화면 미리보기 15개, 그림 없는 도형 트럭 셋 (짐칸 가운데)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_logo.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_logo.json"
const TEST_SETTINGS := "user://test_logo_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const SIZES := { "rural": 10, "suburb": 5, "downtown": 8 }

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")
var _big := BIG_SIZE


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)

	_files()
	_report("① 로고 그림 15 × 24칸 = A4 그림 (logos_v3), 48칸 그림·코드 없음, 옛 번호 그림 64장은 art/inbox/logos_old")
	_tables()
	_report("② 내 로고가 무엇이든 시골 10·주택가 5·도시 8 라이벌 로고가 장 안에서 안 겹치고 내 것이 없음")
	await _start(1)
	await _first()
	_report("③ 새 게임 큰 화면 → 고르는 창 (24칸 정수배, [이걸로 시작]만, Esc로 안 닫힘) → 7번 진짜 클릭·미리보기 → 시작 → GameState.logo·저장·다시 안 뜸·트럭 7번·시골 라이벌 ≠ 7, 시험 저장이면 안 뜸")
	await _centers()
	_report("⑧ 로고가 짐칸 옆면 한가운데 (±1칸): 판 자리 = 트럭 그림, 15개 × 우리·보조·라이벌 트럭, 미리보기 15개, 도형 트럭 셋")
	await _settings()
	_report("④ [설정] 회사 로고 줄 = 지금 로고 + [바꾸기] → [이걸로 바꾸기] 3번 → 트럭·설정 줄 3번, [닫기]면 그대로")
	await _rank()
	_report("⑤ 사무실 [순위] 주택가·도시: 줄마다 로고, 내 줄 = 내 로고, 라이벌 로고 안 겹침·내 것 없음")
	await _restart()
	_report("⑥ 다시 켜기: 로고 3번 그대로, 고르는 창 안 뜸")
	await _en_fit()
	_report("⑦ en 고르는 창 글에 한글·키 없음, 창이 960×540·1440×810 캔버스 안")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 게임 켜기 (ask = main.logo_ask)
func _start(ask: int) -> void:
	Engine.time_scale = 1.0
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	m.logo_ask = ask
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else _big)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0


# ---------------- ① ----------------

func _files() -> void:
	var bad := []
	for n in GameState.LOGO_COUNT:
		var p := Logos.path(n)
		var t: Texture2D = load(p) as Texture2D if ResourceLoader.exists(p) else null
		if t == null or t.get_width() != 24 or t.get_height() != 24 or FileAccess.get_file_as_bytes(p) != FileAccess.get_file_as_bytes("res://art/inbox/logos_v3/logo_%02d.png" % (n + 1)):
			bad.append(p)
	var big_files := Array(DirAccess.get_files_at(Feel.LOGO_DIR)).filter(func(f: String): return f.contains("_48"))
	var big_code := Array(DirAccess.get_files_at("res://scripts/ui")).filter(func(f: String): return f.ends_with(".gd") and FileAccess.get_file_as_string("res://scripts/ui/" + f).contains("_48"))
	var old_left := []
	for i in 64:
		if FileAccess.file_exists("res://art/style/logos/%d.png" % i):
			old_left.append(i)
	var moved := DirAccess.get_files_at("res://art/inbox/logos_old").size()
	_check(bad.is_empty() and big_files.is_empty() and big_code.is_empty() and old_left.is_empty() and moved >= 64 and Logos.path(GameState.LOGO_COUNT) == "" and Logos.path(-1) == "",
			"없거나 크기·A4 그림과 다른 그림 %s, 남은 48칸 그림 %s·코드 %s, art/style에 남은 옛 그림 %s, inbox로 옮긴 것 %d" % [bad, big_files, big_code, old_left, moved])


# ---------------- ② ----------------

func _tables() -> void:
	var bad := []
	for mine in GameState.LOGO_COUNT:
		for ch: String in SIZES:
			var list := Logos.of_chapter(ch, mine)
			var uniq := {}
			for n in list:
				uniq[n] = true
			if list.size() != SIZES[ch] or uniq.size() != list.size() or list.has(mine) or list.any(func(n): return n < 0 or n >= GameState.LOGO_COUNT):
				bad.append("%s 내 것 %d → %s" % [ch, mine, list])
			if not Feel.RIVAL_LOGOS[ch].has(mine) and list != Array(Feel.RIVAL_LOGOS[ch]):
				bad.append("%s 내 것 %d이 표에 없는데 바뀜 %s" % [ch, mine, list])
	_check(bad.is_empty(), "순서표 %s" % [bad.slice(0, 4)])
	print("    표: 시골 %s / 주택가 %s / 도시 %s" % [Feel.RIVAL_LOGOS["rural"], Feel.RIVAL_LOGOS["suburb"], Feel.RIVAL_LOGOS["downtown"]])


# ---------------- ③ ----------------

func _first() -> void:
	var d = m.logo_dialog
	_check(not d.visible, "작은 창인데 고르는 창이 뜸")
	await Walk.to_drive(self, m)
	await _frames(3)
	var k: int = d._logo_k()   # U57 24칸 그림 정수배, 버튼 가운데
	var icons: int = d.icons.filter(func(i): return _icon_ok(i, k)).size()
	_check(d.is_visible_in_tree() and d.first and d._title.text == "우리 회사 로고를 고르세요" and d.ok_button.text == "이걸로 시작" and not d.close_button.visible
			and d.buttons.size() == GameState.LOGO_COUNT and icons == GameState.LOGO_COUNT and m.canvas_rect.encloses(d.get_global_rect()),
			"새 게임 큰 화면: 창 %s 처음 %s 제목 '%s' 버튼 '%s' 닫기 %s 로고 칸 %d (24칸 ×%d 가운데 %d) 자리 %s" % [
			d.is_visible_in_tree(), d.first, d._title.text, d.ok_button.text, d.close_button.visible, d.buttons.size(), k, icons, d.get_global_rect()])
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(d.is_visible_in_tree() and m.is_full(), "Esc로 처음 고르는 창이 닫힘 (또는 작은 창으로)")
	await _click_held(d.buttons[7].get_global_rect().get_center())
	await _frames(2)
	var pv: Dictionary = d.preview_shown
	_check(d.choice == 7 and d.buttons[7].button_pressed and d.buttons.filter(func(x): return x.button_pressed).size() == 1 and pv.get("logo", "") == Logos.path(7) and pv.get("truck", false)
			and d.preview.get_global_rect().encloses(pv["at"]) and m.state.logo == 0,
			"7번 클릭: 고름 %d 눌림 %s 미리보기 %s (아직 저장 전 logo %d)" % [d.choice, d.buttons[7].button_pressed, pv, m.state.logo])
	await _click_held(d.ok_button.get_global_rect().get_center())
	await _frames(3)
	var saved: Dictionary = Save.read_file(TEST_SAVE, m.balance)
	var st = saved.get("state")
	var cfg := ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	_check(not d.visible and m.state.logo == 7 and st != null and st.logo == 7 and cfg.get_value("first_run", "logo_picked", false) == true and m.logo_picked,
			"[이걸로 시작]: 창 %s logo %d 저장 %s 설정 파일 %s" % [d.visible, m.state.logo, st.logo if st != null else null, cfg.get_value("first_run", "logo_picked", null)])
	await _frames(5)
	_check(not d.visible, "고른 뒤에 또 뜸")
	# 운전 화면: 우리 트럭 옆면 = 7번, 시골 라이벌 트럭 ≠ 7번
	var side = m.town.side
	if side:
		await _frames(2)
		var mine: Array = side.logos_shown.filter(func(l): return l[0] == -1 and side.truck_drawn.encloses(l[1]))
		_check(mine.size() == 1 and mine[0][2] == Logos.path(7), "트럭 옆면 로고 %s (기대 %s)" % [mine, Logos.path(7)])
		side.passer = {}
		side.spawn_passer("rival_truck")
		side.passer["x"] = 200.0
		await _frames(2)
		var rival: Array = side.logos_shown.filter(func(l): return l[0] == -2 or l[0] == Feel.SIDE_RIVAL)   # v11 U61 시골도 순위 → 길 라이벌 = 바로 위 회사 (-2 = main이 정한 로고)
		var want_rival := Logos.path(side.road_rival.get("logo", Logos.rival("rural", Feel.SIDE_RIVAL, 7)))
		_check(not rival.is_empty() and rival[0][2] == want_rival and want_rival != Logos.path(7), "시골 라이벌 트럭 로고 %s (기대 %s, 내 것 %s)" % [rival, want_rival, Logos.path(7)])
		side.passer = {}
	# 시험 저장이면 안 뜸 (logo_ask −1: 진짜 저장일 때만)
	var keep: bool = m.logo_picked
	m.logo_picked = false
	m.logo_ask = -1
	_check(not m._logo_wanted(), "시험 저장(logo_ask −1)인데 고르는 창을 띄우려 함")
	m.logo_ask = 1
	m.logo_picked = keep


# ---------------- ⑧ ----------------

func _centers() -> void:
	var side = m.town.side
	var d = m.logo_dialog
	for img: String in Feel.SIDE_TRUCK_PANEL:
		var why := _panel_fits(img)
		_check(why == "", "%s 짐칸 옆면 %s가 그림과 안 맞음: %s" % [img, Feel.SIDE_TRUCK_PANEL[img], why])
	var keep: int = m.state.logo
	var bad := []
	for shape: bool in [false, true]:
		if shape:
			side.use_dir("res://art/style/side_none/")   # 그림 없는 폴더 → 트럭 전부 도형 (check_v11 ⑧과 같은 방법)
		var box := Rect2(Vector2.ZERO, Vector2(Feel.TRUCK_SIZE.x * (1.0 - Truck.CAB_RATIO), Feel.TRUCK_SIZE.y) * Feel.SIDE_TRUCK_SHAPE_SCALE)   # 도형 짐칸
		var mine_panel: Rect2 = box if shape else Feel.SIDE_TRUCK_PANEL[Feel.SIDE_TRUCK]
		var rival_panel: Rect2 = box if shape else Feel.SIDE_TRUCK_PANEL["rival_truck"]
		var tag := "도형 " if shape else ""
		for n in GameState.LOGO_COUNT:
			m.state.logo = n   # main이 매 프레임 town.set_logo
			side.passer = {}
			await _frames(2)
			bad.append_array(_off("%s우리 트럭 %d" % [tag, n], side, side.truck_drawn, mine_panel, false))
			side.spawn_passer(Feel.SIDE_TRUCK, true)   # 보조 트럭 (반대 차선, 뒤집은 그림 + 우리 로고)
			side.passer["x"] = 200.0
			await _frames(2)
			bad.append_array(_off("%s보조 트럭 %d" % [tag, n], side, side.passers_shown[-1][1], mine_panel, true))
			side.passer = {}
			side.spawn_passer("rival_truck")
			side.passer["x"] = 200.0
			side.passer["logo"] = n   # U48 장 라이벌 = 그 회사 로고
			await _frames(2)
			bad.append_array(_off("%s장 라이벌 트럭 %d" % [tag, n], side, side.passers_shown[-1][1], rival_panel, false))
		side.passer.erase("logo")   # 시골 라이벌 (SIDE_RIVAL)
		await _frames(2)
		bad.append_array(_off("%s시골 라이벌 트럭" % tag, side, side.passers_shown[-1][1], rival_panel, false))
		side.passer = {}
		if shape:
			side.use_dir(Feel.SIDE_DIR)
	_check(bad.is_empty(), "트럭 로고가 짐칸 옆면 가운데에서 1칸 넘게 비낌 (또는 판 밖) %s" % [bad.slice(0, 6)])
	# 고르는 화면 미리보기 (트럭 그림 정수배 tk: 1칸 = tk 화면 칸)
	d.open(keep, false)
	await _frames(2)
	var tk := float(d._truck_k())
	var want: Vector2 = d.preview.global_position + Feel.SIDE_TRUCK_PANEL[Feel.SIDE_TRUCK].get_center() * tk
	var off := []
	for n in GameState.LOGO_COUNT:
		d._pick(n)
		await _frames(1)
		var at: Rect2 = d.preview_shown.get("at", Rect2())
		var dv := (at.get_center() - want) / tk
		if absf(dv.x) > 1.0 or absf(dv.y) > 1.0 or d.preview_shown.get("logo", "") != Logos.path(n):
			off.append("%d: %s %s" % [n, dv, d.preview_shown])
	_check(off.is_empty(), "미리보기 로고가 짐칸 옆면 가운데에서 1칸 넘게 %s" % [off])
	d.visible = false
	m.state.logo = keep
	await _frames(2)
	print("    가운데: 판 %s, 트럭·보조·라이벌 × 15 × (그림·도형), 미리보기 15 (×%d)" % [Feel.SIDE_TRUCK_PANEL, tk])


## 고르는 칸 그림: 24칸 그림을 정확히 k배, 버튼 가운데 (±1)
func _icon_ok(i: TextureRect, k: int) -> bool:
	return i.texture != null and i.texture.get_width() == 24 and i.size == Vector2.ONE * 24.0 * k \
			and i.get_global_rect().get_center().distance_to(i.get_parent().get_global_rect().get_center()) <= 1.0


## r(캔버스, 그 트럭)에 그린 로고 하나의 보이는 칸 가운데가 판(그림 안 panel, flip이면 좌우로) 가운데 ±1칸이고 판 안인가. 아니면 [틀린 것]
func _off(what: String, side: Node, r: Rect2, panel: Rect2, flip: bool) -> Array:
	var logos: Array = side.logos_shown.filter(func(l): return r.encloses(l[1]))
	if logos.size() != 1:
		return ["%s: 로고 %d개 %s (트럭 %s)" % [what, logos.size(), side.logos_shown, r]]
	var want := Rect2(r.position + Vector2(r.size.x - panel.end.x if flip else panel.position.x, panel.position.y), panel.size)
	var seen: Rect2 = logos[0][1]
	var dv := seen.get_center() - want.get_center()
	if absf(dv.x) > 1.0 or absf(dv.y) > 1.0 or not want.grow(0.01).encloses(seen):
		return ["%s: 로고 %s ↔ 판 %s (차이 %s)" % [what, seen, want, dv]]
	return []


## 트럭 그림 img에서 Feel.SIDE_TRUCK_PANEL 자리가 짐칸 옆면 판인가 ("" = 맞음): 판 가운데 색이 판의 90%↑, 바로 바깥 네 줄(갈빗대·테)은 60%↑ 다른 색
func _panel_fits(img: String) -> String:
	var t: Texture2D = load(Feel.SIDE_DIR + img + ".png") as Texture2D if ResourceLoader.exists(Feel.SIDE_DIR + img + ".png") else null
	if t == null:
		return "그림 없음"
	var im := t.get_image()
	var p := Rect2i(Feel.SIDE_TRUCK_PANEL[img])
	var c := im.get_pixelv(p.get_center())
	var same := 0
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			same += 1 if im.get_pixel(x, y) == c else 0
	var out := []
	if same < 0.9 * p.get_area():
		out.append("판 안 같은 색 %d / %d" % [same, p.get_area()])
	var sides := { "왼": [Vector2i(p.position.x - 1, p.position.y), Vector2i(0, 1), p.size.y], "오른": [Vector2i(p.end.x, p.position.y), Vector2i(0, 1), p.size.y],
			"위": [Vector2i(p.position.x, p.position.y - 1), Vector2i(1, 0), p.size.x], "아래": [Vector2i(p.position.x, p.end.y), Vector2i(1, 0), p.size.x] }
	for s: String in sides:
		var diff := 0
		for i in sides[s][2]:
			diff += 1 if im.get_pixelv(sides[s][0] + sides[s][1] * i) != c else 0
		if diff < 0.6 * sides[s][2]:
			out.append("%s 줄 다른 색 %d / %d" % [s, diff, sides[s][2]])
	return ", ".join(out)


# ---------------- ④ ----------------

func _settings() -> void:
	var d = m.logo_dialog
	var st = m.settings
	m.open_settings()
	await _frames(3)
	_check(st.is_visible_in_tree() and st.logo_icon.texture != null and st.logo_icon.texture.resource_path == Logos.path(7) and st.logo_button.text == "바꾸기",
			"[설정] 회사 로고 줄: 그림 %s 버튼 '%s'" % [st.logo_icon.texture.resource_path if st.logo_icon.texture else null, st.logo_button.text])
	await _click_held(st.logo_button.get_global_rect().get_center())
	await _frames(3)
	_check(d.is_visible_in_tree() and not d.first and d.ok_button.text == "이걸로 바꾸기" and d.close_button.is_visible_in_tree() and d.choice == 7 and d.buttons[7].button_pressed
			and d.buttons.filter(func(x): return x.button_pressed).size() == 1,
			"[바꾸기] → 창 %s 처음 %s 버튼 '%s' 닫기 %s 고름 %d" % [d.is_visible_in_tree(), d.first, d.ok_button.text, d.close_button.visible, d.choice])
	await _click_held(d.buttons[3].get_global_rect().get_center())
	await _click_held(d.ok_button.get_global_rect().get_center())
	await _frames(3)
	_check(not d.visible and m.state.logo == 3 and st.logo_icon.texture != null and st.logo_icon.texture.resource_path == Logos.path(3),
			"3번으로 바꿈: 창 %s logo %d 설정 줄 %s" % [d.visible, m.state.logo, st.logo_icon.texture.resource_path if st.logo_icon.texture else null])
	# [닫기]면 그대로
	await _click_held(st.logo_button.get_global_rect().get_center())
	await _click_held(d.buttons[11].get_global_rect().get_center())
	await _click_held(d.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not d.visible and m.state.logo == 3, "[닫기] 뒤 logo %d (그대로 3이어야)" % m.state.logo)
	m.settings.visible = false
	await _frames(2)
	var side = m.town.side
	if side:
		var mine: Array = side.logos_shown.filter(func(l): return l[0] == -1 and side.truck_drawn.encloses(l[1]))
		_check(mine.size() == 1 and mine[0][2] == Logos.path(3), "바꾼 뒤 트럭 옆면 로고 %s" % [mine])


# ---------------- ⑤ ----------------

func _rank() -> void:
	var s = m.state
	var b = m.balance
	for stage: int in [GameState.AGENCY, GameState.AGENCY + 1]:
		s.company_stage = stage   # 준비: 장 (주택가 · 도시)
		await _frames(2)
		await Walk.open_tab(self, m, "office", "rank")
		await _frames(3)
		var o = m.panel.office
		var ch: String = Company.chapter_id(b, s)
		var rank: int = Company.rank(b, s)
		var shown := []
		var bad := []
		for row in o.rank_rows.size():
			if not o.rank_rows[row].is_visible_in_tree():
				continue
			var icon: TextureRect = o.rank_logos[row]
			var p: String = icon.texture.resource_path if icon.texture != null else ""
			shown.append(p)
			if not icon.is_visible_in_tree() or icon.get_global_rect().end.x > o.rank_rows[row].get_global_rect().position.x + 1.0:
				bad.append("줄 %d 로고 자리 %s" % [row, icon.get_global_rect()])
			if row == rank - 1 and p != Logos.path(3):
				bad.append("내 줄 %d 로고 %s" % [row, p])
		var rivals := shown.duplicate()
		if rank >= 1 and rank <= rivals.size():
			rivals.remove_at(rank - 1)
		var uniq := {}
		for p in rivals:
			uniq[p] = true
		var want := Logos.of_chapter(ch, 3).map(func(n): return Logos.path(n))
		_check(bad.is_empty() and shown.size() == SIZES[ch] + 1 and uniq.size() == rivals.size() and not rivals.has(Logos.path(3)) and not rivals.has("")
				and rivals.all(func(p): return want.has(p)),
				"%s 순위 (내 자리 %d): 로고 %s, 문제 %s" % [ch, rank, shown.map(func(p): return p.get_file()), bad])
		print("    %s 순위 로고 (내 자리 %d): %s" % [ch, rank, shown.map(func(p): return p.get_file())])
	s.company_stage = GameState.SOLO
	await _frames(2)
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)


# ---------------- ⑥ ----------------

func _restart() -> void:
	m._save()
	root.remove_child(m)
	m.queue_free()
	await _frames(2)
	await _start(1)
	_check(m.state.logo == 3 and m.logo_picked, "다시 켠 뒤 logo %d 골랐음 %s" % [m.state.logo, m.logo_picked])
	await Walk.to_drive(self, m)
	await _frames(3)
	_check(not m.logo_dialog.visible, "다시 켠 큰 화면에 고르는 창이 또 뜸")


# ---------------- ⑦ ----------------

func _en_fit() -> void:
	var d = m.logo_dialog
	var bad := []
	for loc in ["en", "ko"]:
		TranslationServer.set_locale(loc)
		for size: Vector2i in [Vector2i(960, 540), Vector2i(1440, 810)]:
			_big = size
			root.size = size
			await _frames(3)
			d.open(m.state.logo, true)
			m._fit(d)
			await _frames(3)
			var r: Rect2 = d.get_global_rect()
			if not m.canvas_rect.encloses(r):
				bad.append("%s %s 창 %s 캔버스 %s" % [loc, size, r, m.canvas_rect])
			if loc == "en":
				for t: String in [d._title.text, d._sub.text, d.ok_button.text, m.settings.logo_button.text]:
					if _hangul.search(t) != null or t.contains("LOGO_") or t.contains("SETTINGS_"):
						bad.append("en '%s'" % t)
			print("    %s %s 고르는 창 %s" % [loc, size, r.size])
			d.visible = false
	m.logo_picked = true
	_check(bad.is_empty(), "%s" % [bad])
	_big = BIG_SIZE
	root.size = BIG_SIZE


# ---------------- 도구 ----------------

func _click_held(pos: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	root.push_input(mm)
	await _frames(2)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		root.push_input(ev)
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
