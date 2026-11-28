## v11 U63 탈것 고르기 = 위쪽 드롭다운 완료 기준 (docs/PROTOTYPE_V11.md "출시 범위·확장 방향 / U63"). 진짜 게임 화면(main.tscn)에 진짜 클릭·키.
## ① 버튼 하나: 1대면 없음, 옛 트럭 탭(town.truck_tabs)·가게 트럭 줄(panel.truck_buttons) 없음 → 대리점 + 보조 트럭 4대 (단계 12·5·18·3·0):
##    큰 운전 화면 위쪽 가운데 버튼 하나 "내 트럭 +12" + ▾ 그림, 글자 색 = 구간 색
## ② 펼침 목록: 버튼 → 줄 5개 = 이름 · +단계 (구간 색) · 시간당 (Power.of) · "강화 가능" (Enhance.block_reason NONE일 때만), 칸이 줄끼리 맞음, 지금 줄 눌림·이름 금색.
##    줄 클릭 → 그 트럭 (운전 장면에 그 트럭만, 버튼 글) + 닫힘, 다시 누르기·밖 누르기·Esc → 닫힘 (운전 화면 그대로)
## ③ 묶음 머리 (가짜 목록 자료): 묶음 둘이면 머리 둘 (아이콘 그림), 번호는 묶음 차례로 이어짐 (둘째 묶음 첫 줄 = 첫 묶음 줄 수), 묶음 하나면 머리 숨김.
##    vehicle_picker.gd 코드(주석 빼고)에 "truck"·"트럭" 없음 (탈것 종류를 박지 않음)
## ④ 가게: 정비소·튜닝숍·랩핑샵에서 같은 버튼 (운전 화면과 같은 자리·크기·글), 물류센터·사무실·마을·작은 창은 없음. 가게에서 고르면 그 가게가 그 트럭
##    (정비소 제목 "엔진 +18", 튜닝숍·랩핑샵도 그 트럭), 운전 화면으로 돌아와도 그 트럭. 운전 화면에서 고른 트럭으로 가게에 들어감
## ⑤ 키보드: 1~9 (키패드도) = 그 줄 (없는 번호는 그대로), ←/→ = 앞·뒤 (끝에서 처음으로), 가게에서도. 설정 창이 떠 있으면 안 바뀜, 작은 창은 안 바뀜
## ⑥ 자리 960×540·1440×810 × ko·en (트럭 5대, 목록·라디오 판 둘 다 연 채): 버튼·목록이 캔버스 안, 위 버튼 ([지도]·음표·[설정]·[작게]·[뒤로])·
##    왼쪽 위 판·라디오 판과 안 겹침. 가게(정비소)도 버튼이 위 버튼·메뉴 판과 안 겹침
## ⑦ en: 버튼·줄 글에 한글·키 없음 ("My truck +12", "Truck 2", "per hour", "Upgrade ready")
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_vehicle.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_vehicle.json"
const TEST_SETTINGS := "user://test_vehicle_settings.cfg"
const SIZES := [Vector2i(960, 540), Vector2i(1440, 810)]
const STARS := [12, 5, 18, 3, 0]   ## 트럭마다 단계 (구간 색·강화 가능이 섞이게)

var m: Node
var big := Vector2i(960, 540)
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	await _start()
	await _one_button()
	_report("① 1대면 없음·옛 탭/가게 트럭 줄 없음 → 5대: 큰 운전 화면 위쪽 가운데 버튼 하나 '내 트럭 +12' + ▾, 글자 색 = 구간 색")
	await _list()
	_report("② 펼침 목록 줄 5개 = 이름·+단계·시간당·강화 가능 (칸 맞춤, 지금 줄 눌림·이름 금색), 줄 클릭 → 그 트럭 + 닫힘, 다시 누르기·밖·Esc → 닫힘")
	await _groups()
	_report("③ 묶음 머리: 둘이면 머리 둘 (아이콘), 번호 이어짐, 하나면 숨김. vehicle_picker.gd에 탈것 종류를 박지 않음")
	await _shops()
	_report("④ 정비소·튜닝숍·랩핑샵에 같은 버튼 (운전 화면과 같은 자리·글), 물류센터·사무실·마을·작은 창 없음, 가게에서 고르면 그 가게·운전 화면이 그 트럭")
	await _keys()
	_report("⑤ 키보드 1~9 (키패드)·←/→ (끝에서 처음으로), 가게에서도, 설정 창이 떠 있거나 작은 창이면 안 바뀜")
	await _places()
	_report("⑥ 960×540·1440×810 × ko·en: 버튼·목록이 캔버스 안, 위 버튼·왼쪽 위 판·라디오 판과 안 겹침 (목록·라디오 둘 다 연 채), 가게도 위 버튼·메뉴 판과 안 겹침")
	await _en()
	_report("⑦ en 버튼·줄 글에 한글·키 없음")

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _start() -> void:
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else big)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0


# ---------------- ① ----------------

func _one_button() -> void:
	var p = m.picker
	await _drive()
	_check(m.state.trucks.size() == 1 and not p.button.is_visible_in_tree() and not "truck_tabs" in m.town and not "truck_buttons" in m.panel,
			"1대: 탈것 고르기 %s, 옛 탭 %s, 가게 트럭 줄 %s" % [p.button.is_visible_in_tree(), "truck_tabs" in m.town, "truck_buttons" in m.panel])
	var b = m.balance
	var s = m.state
	s.money = 1000000000000
	s.company_stage = GameState.AGENCY
	b.chapters[s.company_stage]["helpers"] = maxi(b.chapters[s.company_stage]["helpers"], 4)   # 준비: 보조 트럭 4대 (도시 장과 같은 수, 메모리에서만)
	while s.trucks.size() < 5 and Company.buy_helper(b, s):
		pass
	for k in s.trucks.size():
		s.truck(k).star = STARS[k]
	s.money = Economy.enhance_cost(b, 5, s) + Enhance.insure_fee(s, b, 1) + 1000   # +5 강화는 되고 +12는 안 되게
	m._pick_vehicle(0)
	await _frames(3)
	var r: Rect2 = p.button.get_global_rect()
	var tier_c := Power.tier_color(Power.tier(12))
	_check(s.trucks.size() == 5 and p.button.is_visible_in_tree() and p.button.text == "내 트럭 +12" and p.button.icon != null and p.button.icon.get_height() >= 3
			and absf(r.get_center().x - m.canvas_rect.get_center().x) <= 1.0 and is_equal_approx(r.position.y, m.small_button.get_global_rect().position.y)
			and p.button.get_theme_color("font_color") == tier_c and not p.list.visible,
			"5대: 버튼 '%s' ▾ %s 자리 %s (캔버스 가운데 %.0f, 위 버튼 y %.0f) 색 %s (기대 %s) 목록 %s" % [p.button.text, p.button.icon, r, m.canvas_rect.get_center().x,
			m.small_button.get_global_rect().position.y, p.button.get_theme_color("font_color"), tier_c, p.list.visible])


# ---------------- ② ----------------

func _list() -> void:
	var p = m.picker
	var b = m.balance
	var s = m.state
	Walk.click(self, p.button.get_global_rect().get_center())
	await _frames(2)
	var rows := []
	var bad := []
	var readies := []
	for i in p.rows.size():
		var c: Array = p.cells[i]
		var name: String = "내 트럭" if i == 0 else "%d호차" % (i + 1)
		var n := Power.tier(STARS[i])
		var ready: bool = Enhance.block_reason(s, b, i) == Enhance.Block.NONE
		readies.append(ready)
		var want := [name, "+%d" % STARS[i], "시간당 +%s" % Fmt.money(Power.of(b, s, i)), "강화 가능" if ready else ""]
		var got := c.map(func(l): return l.text)
		rows.append(got)
		if got != want:
			bad.append("줄 %d %s (기대 %s)" % [i, got, want])
		if n > 0 and c[1].get_theme_color("font_color") != Power.tier_color(n):
			bad.append("줄 %d 단계 색 %s" % [i, c[1].get_theme_color("font_color")])
		for j in 4:   # 칸이 줄끼리 맞음
			if absf(c[j].get_global_rect().position.x - p.cells[0][j].get_global_rect().position.x) > 0.5:
				bad.append("줄 %d 칸 %d x %.1f (첫 줄 %.1f)" % [i, j, c[j].get_global_rect().position.x, p.cells[0][j].get_global_rect().position.x])
		if p.rows[i].button_pressed != (i == 0) or c[0].get_theme_color("font_color") != (Feel.COLOR_STAR if i == 0 else Feel.COLOR_TEXT):
			bad.append("줄 %d 눌림 %s 이름 색 %s" % [i, p.rows[i].button_pressed, c[0].get_theme_color("font_color")])
		if not p.list.get_global_rect().encloses(p.rows[i].get_global_rect()):
			bad.append("줄 %d 목록 밖" % i)
	print("    줄: %s" % [rows])
	_check(p.list.visible and p.rows.size() == 5 and bad.is_empty() and readies.has(true) and readies.has(false) and p.heads.size() == 1 and not p.heads[0].visible,
			"목록 %s 줄 %d 머리 %s, 강화 가능 %s, %s" % [p.list.visible, p.rows.size(), p.heads.map(func(h): return h.visible), readies, bad])
	# 줄 클릭 → 3호차 + 닫힘
	Walk.click(self, p.rows[2].get_global_rect().get_center())
	await _frames(3)
	_check(m.town.view_truck == 2 and m.panel.truck == 2 and _drawn() == [2] and p.button.text == "3호차 +18" and not p.list.visible and p.current == 2 and m.view == m.View.DRIVE,
			"3호차 줄 → 보는 트럭 %d 가게 트럭 %d 그림 %s 버튼 '%s' 목록 %s" % [m.town.view_truck, m.panel.truck, _drawn(), p.button.text, p.list.visible])
	# 닫기: 다시 누르기 / 밖 / Esc
	var closed := []
	for how in ["다시 누르기", "밖", "Esc"]:
		Walk.click(self, p.button.get_global_rect().get_center())
		await _frames(2)
		var opened: bool = p.list.visible
		match how:
			"다시 누르기": Walk.click(self, p.button.get_global_rect().get_center())
			"밖": Walk.click(self, m.canvas_rect.position + m.canvas_rect.size * Vector2(0.5, 0.7))
			"Esc": Walk.key(self, KEY_ESCAPE)
		await _frames(2)
		closed.append([how, opened, not p.list.visible])
	_check(closed.all(func(x): return x[1] and x[2]) and m.view == m.View.DRIVE and m.is_full() and m.town.view_truck == 2,
			"닫기 [방법, 열림, 닫힘] %s, 화면 %s 큰 화면 %s 트럭 %d" % [closed, m.view, m.is_full(), m.town.view_truck])


# ---------------- ③ ----------------

func _groups() -> void:
	var p = m.picker
	var icon := ImageTexture.create_from_image(Image.create_empty(8, 8, false, Image.FORMAT_RGBA8))
	var fake := [
		{ "name": "A", "icon": null, "items": [{ "name": "a1", "star": 1, "color": null, "hourly": 10, "ready": false }, { "name": "a2", "star": 2, "color": null, "hourly": 20, "ready": true }] },
		{ "name": "B", "icon": icon, "items": [{ "name": "b1", "star": 3, "color": Color.RED, "hourly": 30, "ready": false }] },
	]
	p.set_list(fake, 2)   # main이 다음 프레임에 진짜 자료로 되돌림 → 이 프레임 안에서만 봄
	var got := []
	p.picked.connect(func(i): got.append(i), CONNECT_ONE_SHOT)
	var heads_ok: bool = p.heads.size() == 2 and p.heads.all(func(h): return h.visible) and p.heads[1].get_child(0) is TextureRect \
			and p.heads[1].get_child(0).texture == icon and p.heads[0].get_child(0) is Label and p.heads[0].get_child(0).text == "A"
	var order_ok: bool = p.count() == 3 and p.item(2)["name"] == "b1" and p.button.text == "b1 +3" and p.rows[2].button_pressed
	var tree: Array = p._box.get_children()
	var layout_ok: bool = tree.find(p.heads[0]) < tree.find(p.rows[0]) and tree.find(p.rows[1]) < tree.find(p.heads[1]) and tree.find(p.heads[1]) < tree.find(p.rows[2])
	p.pick(2)
	var keep: int = m.town.view_truck
	_check(heads_ok and order_ok and layout_ok and got == [2], "두 묶음: 머리 %s 줄 %d 셋째 '%s' 버튼 '%s' 차례 %s 고른 번호 %s" % [p.heads.map(func(h): return h.visible), p.count(),
			p.item(2).get("name"), p.button.text, layout_ok, got])
	p.set_list([fake[0]], 0)
	_check(p.heads.size() == 1 and not p.heads[0].visible and p.count() == 2, "한 묶음: 머리 %s 줄 %d" % [p.heads.map(func(h): return h.visible), p.count()])
	await _frames(2)
	_check(p.count() == 5 and p.button.text == "3호차 +18" and keep == 2, "진짜 자료로 돌아옴: 줄 %d 버튼 '%s'" % [p.count(), p.button.text])
	# 코드(주석 빼고)에 탈것 종류 없음
	var code := []
	for line: String in FileAccess.get_file_as_string("res://scripts/ui/vehicle_picker.gd").split("\n"):
		var c := line.split("#")[0].to_lower()
		if c.contains("truck") or c.contains("트럭"):
			code.append(line.strip_edges())
	_check(code.is_empty(), "vehicle_picker.gd에 트럭이 박힘 %s" % [code])


# ---------------- ④ ----------------

func _shops() -> void:
	var p = m.picker
	m._pick_vehicle(1)   # 운전 화면에서 2호차를 보고 가게로
	await _frames(2)
	var drive_rect: Rect2 = p.button.get_global_rect()
	var seen := {}
	for id: String in ["car_center", "tuning", "wrap", "depot", "office"]:
		await Walk.open_building(self, m, id)
		await _frames(2)
		seen[id] = [p.button.is_visible_in_tree(), m.panel.truck, p.button.text, p.button.get_global_rect().is_equal_approx(drive_rect) if p.button.is_visible_in_tree() else false]
	var want := { "car_center": [true, 1, "2호차 +5", true], "tuning": [true, 1, "2호차 +5", true], "wrap": [true, 1, "2호차 +5", true], "depot": [false, 1, "2호차 +5", false], "office": [false, 1, "2호차 +5", false] }
	print("    가게 [보임, 가게 트럭, 글, 운전 화면과 같은 자리]: %s" % [seen])
	_check(seen == want, "가게마다 %s (기대 %s)" % [seen, want])
	await Walk.to_village(self, m)
	await _frames(2)
	var village_hidden: bool = m.view == m.View.VILLAGE and not p.button.is_visible_in_tree()
	# 정비소에서 3호차 → 제목, 튜닝숍·랩핑샵도 3호차, 운전 화면도 3호차
	await Walk.open_tab(self, m, "car_center", "enhance")
	await Walk.pick_vehicle(self, m, 2)
	var title: String = m.panel.engine._title.text
	await Walk.open_building(self, m, "tuning")
	var tuning_truck: int = m.panel.setting.truck
	await Walk.open_building(self, m, "wrap")
	await _frames(2)
	var wrap_truck: int = m.panel.wrap._truck
	await _drive()
	_check(village_hidden and title == "엔진 +18" and tuning_truck == 2 and wrap_truck == 2 and m.town.view_truck == 2 and _drawn() == [2],
			"마을 숨김 %s, 정비소 3호차 '%s', 튜닝숍 %d, 랩핑샵 %d, 운전 화면 %d 그림 %s" % [village_hidden, title, tuning_truck, wrap_truck, m.town.view_truck, _drawn()])
	await Walk.to_small(self, m)
	_check(not p.button.is_visible_in_tree() and not p.list.visible, "작은 창에 탈것 고르기가 보임")
	await _drive()


# ---------------- ⑤ ----------------

func _keys() -> void:
	var p = m.picker
	await _drive()
	m._pick_vehicle(0)
	await _frames(2)
	var seq := []
	for k: Key in [KEY_3, KEY_4, KEY_9, KEY_RIGHT, KEY_RIGHT, KEY_LEFT, KEY_KP_2, KEY_1, KEY_LEFT]:
		Walk.key(self, k)
		await _frames(2)
		seq.append(m.town.view_truck)
	var want := [2, 3, 3, 4, 0, 4, 1, 0, 4]
	_check(seq == want and p.button.text == "5호차 +0", "운전 화면 키 3·4·9·→·→·←·키패드 2·1·← → 트럭 %s (기대 %s) 버튼 '%s'" % [seq, want, p.button.text])
	await Walk.open_tab(self, m, "car_center", "enhance")
	Walk.key(self, KEY_2)
	await _frames(2)
	var shop2: Array = [m.panel.truck, m.panel.engine._title.text]
	Walk.key(self, KEY_RIGHT)
	await _frames(2)
	var shop3: Array = [m.panel.truck, m.panel.engine._title.text]
	_check(shop2 == [1, "엔진 +5"] and shop3 == [2, "엔진 +18"] and m.view == m.View.SHOP, "정비소 키 2 → %s, → → %s" % [shop2, shop3])
	await _drive()
	m.open_settings()
	await _frames(2)
	var before: int = m.town.view_truck
	Walk.key(self, KEY_1)
	Walk.key(self, KEY_LEFT)
	await _frames(2)
	var with_settings: int = m.town.view_truck
	m.close_settings()
	await _frames(2)
	await Walk.to_small(self, m)
	Walk.key(self, KEY_1)
	await _frames(2)
	var small_view: int = m.panel.truck
	await _drive()
	_check(with_settings == before and small_view == before, "설정 창이 떠 있을 때 %d (그대로 %d), 작은 창 키 1 → 가게 트럭 %d" % [with_settings, before, small_view])


# ---------------- ⑥ ----------------

func _places() -> void:
	var p = m.picker
	var bad := []
	for size: Vector2i in SIZES:
		big = size
		root.size = size
		await _frames(3)
		for loc in ["ko", "en"]:
			TranslationServer.set_locale(loc)
			await _drive()
			await _frames(2)
			if not p.list.visible:
				Walk.click(self, p.button.get_global_rect().get_center())
				await _frames(2)
			m.radio.visible = true   # 함수로 (누르면 목록이 닫힘)
			await _frames(2)
			var br: Rect2 = p.button.get_global_rect()
			var lr: Rect2 = p.list.get_global_rect()
			var where := "%s %s 운전" % [size, loc]
			if not p.list.visible or not m.radio.visible or p.count() != 5:
				bad.append("%s 목록 %s 라디오 %s 줄 %d" % [where, p.list.visible, m.radio.visible, p.count()])
			for r: Rect2 in [br, lr]:
				if not m.canvas_rect.encloses(r):
					bad.append("%s %s 캔버스 %s 밖" % [where, r, m.canvas_rect])
			for x in [["[지도]", m.map_button], ["음표", m.music_button], ["[설정]", m.settings_button], ["[작게]", m.small_button], ["왼쪽 위 판", m.town.hud_plate], ["라디오 판", m.radio]]:
				if x[1].is_visible_in_tree() and (br.intersects(x[1].get_global_rect()) or lr.intersects(x[1].get_global_rect())):
					bad.append("%s %s ↔ 버튼 %s 목록 %s" % [where, x[0], x[1].get_global_rect(), [br, lr]])
			print("    %s: 버튼 %s 목록 %s 라디오 %s 판 %s" % [where, br, lr, m.radio.get_global_rect(), m.town.hud_plate.get_global_rect()])
			m.radio.visible = false
			p.list.visible = false
			await Walk.open_tab(self, m, "car_center", "enhance")
			await _frames(2)
			br = p.button.get_global_rect()
			var pr: Rect2 = m.panel.get_global_rect()
			for x in [["[뒤로]", m.back_button], ["음표", m.music_button], ["[설정]", m.settings_button], ["[작게]", m.small_button]]:
				if br.intersects(x[1].get_global_rect()):
					bad.append("%s %s 가게 ↔ %s %s" % [size, loc, x[0], x[1].get_global_rect()])
			if not p.button.is_visible_in_tree() or not m.canvas_rect.encloses(br) or br.intersects(pr):
				bad.append("%s %s 가게 버튼 %s 메뉴 판 %s" % [size, loc, br, pr])
	TranslationServer.set_locale("ko")
	big = SIZES[0]
	root.size = big
	await _drive()
	_check(bad.is_empty(), "%s" % [bad])


# ---------------- ⑦ ----------------

func _en() -> void:
	var p = m.picker
	TranslationServer.set_locale("en")
	await _drive()
	m._pick_vehicle(0)
	await _frames(3)
	var texts: Array = [p.button.text]
	for c: Array in p.cells:
		texts.append_array(c.map(func(l): return l.text).filter(func(t): return t != ""))
	print("    en: %s" % [texts])
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	_check(texts.all(func(x): return not _hangul.search(x) and not key.search(x)) and texts.has("My truck +12") and texts.has("Truck 2")
			and texts.any(func(x): return x.ends_with("per hour")) and texts.has("Upgrade ready"), "en %s" % [texts])
	TranslationServer.set_locale("ko")
	await _frames(2)


# ---------------- 도우미 ----------------

## 큰 운전 화면으로 (가게 → 마을 → 운전)
func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(1)


## 운전 장면에 그려진 트럭 번호들
func _drawn() -> Array:
	var out := []
	for i in m.town.trucks.size():
		if m.town.trucks[i].visible:
			out.append(i)
	return out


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
