## v6a U1 완료 기준 자동 확인 → v10a 창 틀: 마을 화면의 건물 클릭 + 큰 화면 건물 화면 (튜닝숍·랩핑샵·물류센터·카센터).
## 진짜 게임 화면(main.tscn)에 진짜 클릭·마우스 이동·오른쪽 클릭·키를 넣어서 확인한다. 화면 사이는 tests/ui_walk.gd로 걷는다.
## ① 마을 건물 네 개가 큰 화면 4가지(3배 이상)에서 캔버스 안, 서로·구석 줄·위 버튼과 안 겹침, 간판은 캔버스 안·그림과 안 겹침
## ② 마우스를 올리면 빛남 + 이름표(캔버스 안), 벗어나거나 창 밖으로 나가면 꺼짐   ③ 건물을 누르면 그 건물 화면, [뒤로] → 마을
## ⑤ 마을 길·빈 땅·돈 표시·알림을 눌러도 마을 그대로   ⑥ (v10c) 정비소 탭 줄 [강화] [상점]: 고른 탭만 눌림, 나갔다 와도 마지막 탭
## ⑦ 정비소 [강화] / 튜닝숍 부품 탭·세팅 / 물류센터 레벨·다음 할 일·창고·야간팀 / 정비소 [상점] 스페어 개수·가격·[사기]
## ⑧ [상점]에서 사면 돈 −Economy.spare_price·개수 +1·직후 저장, 모자라면 버튼 꺼짐 + 모자란 금액
## ⑨ +18 스페어 0개면 [강화]에 이유 글 + [상점으로] → [상점]   ⑩ 고르다 만 세팅이 있으면 켤 때 튜닝숍 그 부품 탭
## ⑪ [작게] 뒤 다시 마을에서 건물을 누르면 그 가게, Esc = 한 단계 뒤로 (가게 → 마을 → 운전 → 작은 창), 알림 영역 아이콘 → 큰 운전 화면
## ⑫ en에서도 건물 이름·NPC 인사말에 한글·키 없음 (ko는 "차고"라는 말이 안 보임)   ⑬ 작은 창 어디를 오른쪽 클릭해도 메뉴
## v6-bal U1 ④ 처음 말풍선: 새 설정이면 마을 화면에 뜸(캔버스 안, 작은 창·운전 화면엔 없음) → 길·말풍선 클릭엔 그대로
##   → 건물 클릭 뒤 사라짐 → 다시 켜도 안 뜸 (settings.cfg). en 글자에 한글 없음
## (v10a에서 지움: 띠 전용 — 작은 화면 크기 3가지·보이는 곳 사각형·집·꼬불길 위 트럭·할 일 줄과의 자리, 띠의 작은 버튼 [강화] ④)
## 확인하는 동안 게임 시간을 멈춘다. 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_buildings.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Village = preload("res://scripts/ui/village.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Main = preload("res://scripts/ui/main.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_town_buildings.json"
const TEST_SETTINGS := "user://test_buildings_settings.cfg"
const RICH := 1000000000
const BIG_SIZE := Vector2i(1600, 900)
const NAMES_KO := { "car_center": "정비소", "tuning": "튜닝숍", "wrap": "랩핑샵", "depot": "물류센터" }
const SHOP_OF := { "car_center": "car_center", "tuning": "tuning", "wrap": "wrap", "depot": "depot" }   ## 마을 건물 → 가게 (v10c: 랩핑샵도 따로)
const FULL_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(3440, 1440)]   ## 큰 화면 3배 이상

var fails := PackedStringArray()
var checks := 0
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")   # 아래에서 한국어 글자를 비교함 (OS 언어와 상관없이)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))   # 처음 켠 것처럼 (말풍선이 뜸)
	Save.delete_file(TEST_SAVE)
	var b := Balance.load_file()

	var m := await _launch()
	var village = m.village
	var p = m.panel
	await Walk.to_village(self, m)

	# ① 건물 네 개: 캔버스 안, 서로·구석 줄·위 버튼과 안 겹침, 간판은 캔버스 안·그림과 안 겹침
	await _check_layout(m, "ko")

	# ② 마우스 올림 → 빛남 + 이름표, 벗어나면 꺼짐, 창 밖으로 나가면 꺼짐
	var hover_ok := true
	var tags := []
	for id: String in Village.BUILDINGS:
		_move(village.building_rects()[id].get_center())
		await _frames(1)
		var tag: Label = village._name_tag
		hover_ok = hover_ok and village.hovered == id and tag.visible and tag.text == NAMES_KO[id] and m.canvas_rect.encloses(tag.get_global_rect())
		tags.append(tag.text)
		_move(_empty_spot(m))
		await _frames(1)
		hover_ok = hover_ok and village.hovered == "" and not tag.visible
	_move(village.building_rects()["depot"].get_center())
	await _frames(1)
	m.notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	await _frames(1)
	hover_ok = hover_ok and village.hovered == "" and not village._name_tag.visible
	_report(hover_ok and m.view == m.View.VILLAGE, "② 마을 건물에 마우스를 올리면 빛남 + 이름표 %s (캔버스 안), 벗어나거나 창 밖으로 나가면 꺼짐" % [tags])

	# ⑤ 길·빈 땅·돈 표시·알림을 눌러도 마을 그대로
	m.state.quest_index = Quest.count(b)   # 아래 돈 비교에 할 일 보상이 섞이지 않게
	m.town.notify("TEST")
	await _frames(2)
	var spots := {
		"길": village.to_view(Feel.VILLAGE_ROAD.get_center()),
		"빈 땅": _empty_spot(m),
		"돈 표시": m.town._money_label.get_global_rect().get_center(),
		"알림": m.town._notice.get_global_rect().get_center(),
	}
	var stayed := []
	var moved := []
	for what: String in spots:
		var at: Vector2 = spots[what]
		if village.building_at(at) != "":
			moved.append("%s 자리가 건물 위" % what)
			continue
		_click(at)
		await _frames(2)
		if m.view != m.View.VILLAGE or not m.is_full():
			moved.append(what)
			await Walk.to_village(self, m)
		else:
			stayed.append(what)
	_report(moved.is_empty() and m.view == m.View.VILLAGE and m.town._notice.visible, "⑤ 눌러도 마을 그대로: %s %s" % [stayed, moved])

	# ③ 건물마다 누르면 그 건물 화면, [뒤로] → 마을
	var opened := []
	var open_ok := true
	for id: String in Village.BUILDINGS:
		_click(village.building_rects()[id].get_center())
		await _frames(3)
		await Walk.skip_talk(self, m)   # U9 잡담 → 메뉴 판
		open_ok = open_ok and m.is_full() and m.view == m.View.SHOP and p.visible and p.building == SHOP_OF[id] and _shown(p) == id
		opened.append("%s → %s" % [NAMES_KO[id], p._npc_name.text])
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
		open_ok = open_ok and m.view == m.View.VILLAGE and not p.visible
	_report(open_ok, "③ 마을 건물을 누르면 그 건물 화면 %s, [뒤로] → 마을" % [opened])
	# ⑥ (v10c) 정비소 탭 줄: 고른 탭만 눌림, 다른 가게에 갔다 와도 마지막 탭
	var row_ok := true
	var row := []
	for tab: String in ["store", "enhance", "store"]:
		await Walk.open_tab(self, m, "car_center", tab)
		row_ok = row_ok and p.current_tab() == tab and p.engine._car_box.is_visible_in_tree() == (tab == "store")
		for other: String in ["enhance", "store"]:
			row_ok = row_ok and p.tab_buttons[other].button_pressed == (other == tab)
		row.append(p.tab_buttons[tab].text)
	await Walk.open_building(self, m, "tuning")
	await Walk.open_building(self, m, "car_center")
	row_ok = row_ok and p.current_tab() == "store" and p.engine._car_box.is_visible_in_tree() and p.tab_buttons["store"].button_pressed
	_report(row_ok and m.is_full(), "⑥ 정비소 탭 줄 %s 로 오감, 고른 탭만 눌림, 튜닝숍에 갔다 와도 마지막 탭 [상점]" % [row])

	# ⑦ 가게마다 내용
	await Walk.open_tab(self, m, "car_center", "enhance")
	var tuning_ok: bool = p.engine._enhance_button.is_visible_in_tree() and not p.setting.is_visible_in_tree()
	await Walk.open_building(self, m, "tuning")
	tuning_ok = tuning_ok and p.setting.is_visible_in_tree() and p.setting.roll_button.is_visible_in_tree() and not p.engine.is_visible_in_tree() \
			and p.tab_buttons["cargo_box"].is_visible_in_tree()
	var d = p.driver
	await Walk.open_tab(self, m, "depot", "quest")   # v10c U2: 할 일 [퀘스트], 창고·야간팀 [업그레이드], 레벨 [기사]
	var depot_ok: bool = d._quest_name.is_visible_in_tree()
	await Walk.open_tab(self, m, "depot", "upgrade")
	depot_ok = depot_ok and d._titles["warehouse"].is_visible_in_tree() and d._titles["night"].is_visible_in_tree()
	await Walk.open_tab(self, m, "depot", "driver")
	depot_ok = depot_ok and d._level.is_visible_in_tree()
	m.state.spares = 2
	await Walk.open_tab(self, m, "car_center", "store")
	var price := Economy.spare_price(b)
	var car_ok: bool = p.engine._car_spares.is_visible_in_tree() and p.engine._car_spares.text == "스페어 엔진 2개" \
			and p.engine._spare_button.is_visible_in_tree() and p.engine._spare_button.text == "스페어 엔진 사기 (%s원)" % Fmt.money(price) \
			and p.engine._car_note.text.begins_with("+")
	_report(tuning_ok and depot_ok and car_ok,
			"⑦ 정비소 [%s] [%s], 튜닝숍 부품 탭 [%s], 물류센터 '%s' · '%s' · '%s' · '%s', [상점] '%s' [%s] '%s'" % [
			p.tab_buttons["enhance"].text, p.tab_buttons["store"].text, p.tab_buttons["cargo_box"].text, d._level.text, d._quest_name.text, d._titles["warehouse"].text,
			d._titles["night"].text, p.engine._car_spares.text, p.engine._spare_button.text, p.engine._car_note.text])

	# ⑧ 정비소 [상점]에서 사기: 돈 −spare_price, 개수 +1, 직후 저장 / 모자라면 꺼짐 + 모자란 금액
	m.state.money = price + 777
	await _frames(2)
	_click(p.engine._spare_button.get_global_rect().get_center())
	var bought_ok: bool = m.state.money == 777 and m.state.spares == 3
	var saved = _saved_state(b)
	await _frames(2)
	m.state.money = price - 1234
	await _frames(2)
	var short_ok: bool = p.engine._spare_button.disabled and p.engine._car_wait.visible and p.engine._car_wait.text.begins_with("1,234원 모자람")
	var short_text: String = p.engine._car_wait.text
	_click(p.engine._spare_button.get_global_rect().get_center())
	short_ok = short_ok and m.state.money == price - 1234 and m.state.spares == 3
	_report(bought_ok and saved != null and saved.spares == 3 and p.engine._car_result.text.contains("3") and short_ok,
			"⑧ [상점] [사기] → 돈 −%s원, 스페어 2 → 3개, 저장 파일 %s개, '%s' / 모자라면 꺼짐 '%s'" % [
			Fmt.money(price), saved.spares if saved != null else -1, p.engine._car_result.text, short_text])

	# ⑨ +18 스페어 0개: [강화]에 이유 글 + [상점으로] → [상점]
	m.state.master_unlocked = true   # 준비: 명장이 열린 채로 (v6b~v8: +10을 넘길 때 요일 고르기 창이 버튼을 가려서. v9는 창 없이 전화 아이콘만, 난수 순서가 그대로이게 둠)
	m.state.truck(0).star = 18
	m.state.spares = 0
	m.state.money = RICH
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(1)
	var block_ok: bool = p.engine._wait.visible and p.engine._wait.text == tr("GARAGE_NEED_SPARE") and p.engine.to_car_button.is_visible_in_tree() and p.engine._enhance_button.disabled
	var wait_text: String = p.engine._wait.text
	_click(p.engine.to_car_button.get_global_rect().get_center())
	await _frames(2)
	_report(block_ok and p.building == "car_center" and _shown(p) == "car_center" and p.current_tab() == "store" and p.engine._car_box.is_visible_in_tree(),
			"⑨ +18 스페어 0개: '%s' + [%s] → [%s] 탭" % [wait_text, p.engine.to_car_button.text, p.tab_buttons[p.current_tab()].text])

	# ⑪ [작게] 뒤 다시 마을에서 건물 → 그 가게. Esc = 한 단계 뒤로 (가게 → 마을 → 운전 → 작은 창). 알림 영역 아이콘 → 큰 운전 화면
	_click(m.small_button.get_global_rect().get_center())
	await _frames(2)
	var after_small: bool = not m.is_full() and not p.visible
	await Walk.open_building(self, m, "depot")
	var depot_again: bool = m.is_full() and m.view == m.View.SHOP and p.building == "depot"
	_key(KEY_ESCAPE)
	await _frames(2)
	var esc_steps: bool = m.is_full() and m.view == m.View.VILLAGE
	_key(KEY_ESCAPE)
	await _frames(2)
	esc_steps = esc_steps and m.is_full() and m.view == m.View.DRIVE
	_key(KEY_ESCAPE)
	await _frames(2)
	var after_esc: bool = esc_steps and not m.is_full()
	m.screen._on_tray_full()   # 알림 영역 아이콘 왼쪽 클릭 (화면 없는 실행에는 아이콘이 없어 그 함수를 부름)
	await _frames(2)
	var tray_drive: bool = m.is_full() and m.view == m.View.DRIVE and not p.visible and m.to_village_button.is_visible_in_tree()
	await Walk.open_building(self, m, "car_center")
	var car_again: bool = m.is_full() and m.view == m.View.SHOP and p.building == "car_center"
	_key(KEY_ESCAPE)
	await _frames(2)
	_report(after_small and depot_again and after_esc and tray_drive and car_again,
			"⑪ [작게] 뒤 마을 물류센터 → 물류센터, Esc 세 번 = 마을 → 운전 → 작은 창 %s, 알림 영역 아이콘 → 큰 운전 화면, 마을 정비소 → 정비소" % esc_steps)
	await _close(m)

	# ⑬ 작은 창 길·트럭·돈 표시 어디를 오른쪽 클릭해도 메뉴 (작은 창 그대로)
	m = await _launch()
	var town = m.town
	var asks := [0]
	m.screen.menu_asked.connect(func(): asks[0] += 1)
	var right_spots := [m.canvas_rect.position + m.canvas_rect.size * Vector2(0.5, 0.6), town.to_view(town.truck.body_rect().get_center()),
			town._money_label.get_global_rect().get_center()]
	for at: Vector2 in right_spots:
		_mouse(MOUSE_BUTTON_RIGHT, at, true)
		_mouse(MOUSE_BUTTON_RIGHT, at, false)
		await _frames(1)
	_report(asks[0] == right_spots.size() and not m.is_full(),
			"⑬ 작은 창 오른쪽 클릭 (길 + 트럭 + 돈 표시) → 메뉴 %d번 / %d번, 작은 창 그대로" % [asks[0], right_spots.size()])
	await _close(m)

	# U1 ④ 처음 말풍선: 새 설정 → 마을에 뜸 (작은 창·운전 화면엔 없음) → 길·말풍선 클릭엔 그대로
	#   → 건물 클릭 → 사라짐·설정 저장 → 다시 켜도 안 뜸
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	m = await _launch()
	village = m.village
	var not_small: bool = not village.hint.is_visible_in_tree()
	await Walk.to_drive(self, m)
	var not_drive: bool = m.view == m.View.DRIVE and not village.hint.is_visible_in_tree()
	await Walk.to_village(self, m)
	var hint_bad: Array = await _check_hint(m)
	var hint_first: bool = village.hint.is_visible_in_tree()
	var hint_text: String = village.hint.text
	for at: Vector2 in [village.to_view(Feel.VILLAGE_ROAD.get_center()), village.hint.get_global_rect().get_center()]:
		if village.building_at(at) != "":
			hint_bad.append("%s 자리가 건물 위" % at)
		_click(at)
		await _frames(2)
	var after_road: bool = village.hint.visible and m.view == m.View.VILLAGE
	_click(village.building_rects()["car_center"].get_center())
	await _frames(3)
	var gone_shop: bool = m.view == m.View.SHOP and not village.hint.visible
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	var gone_village: bool = m.view == m.View.VILLAGE and not village.hint.visible
	var hint_saved: bool = ScreenMode.load_value(Main.HINT_SECTION, Main.HINT_KEY, false) == true
	await _close(m)
	m = await _launch()
	await Walk.to_village(self, m)
	var not_again: bool = m.view == m.View.VILLAGE and not m.village.hint.visible
	await _close(m)
	_report(hint_first and hint_text == "건물을 눌러보세요" and hint_bad.is_empty() and not_small and not_drive and after_road and gone_shop
			and gone_village and hint_saved and not_again,
			"U1 ④ 말풍선 '%s': 새 설정이면 마을에 뜸 (작은 창 %s·운전 화면 %s엔 없음, 큰 화면 %d가지 캔버스 안, 건물·구석 줄·위 버튼과 안 겹침) %s, 길·말풍선 클릭엔 그대로 %s, 카센터 클릭 → 사라짐 %s·마을로 돌아와도 없음 %s·설정 파일에 저장 %s, 다시 켜도 안 뜸 %s" % [
			hint_text, not_small, not_drive, FULL_SIZES.size(), hint_bad, after_road, gone_shop, gone_village, hint_saved, not_again])

	# ⑩ 고르다 만 세팅이 있는 저장으로 켬 → 튜닝숍 세팅 칸 (건물을 누르면 그 고르는 화면)
	var s := GameState.new_game()
	s.money = RICH
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	Setting.try_roll(s, b, 0, "cargo_box", rng)
	Save.delete_file(TEST_SAVE)
	Save.write_file(TEST_SAVE, s, int(Time.get_unix_time_from_system()))
	m = await _launch()
	p = m.panel
	var pending_set: bool = p.building == "tuning" and p.current_tab() == "cargo_box"
	await Walk.open_building(self, m, "tuning")
	_report(s.truck(0).part("cargo_box")["pending"] != null and pending_set and m.is_full() and p.setting.is_visible_in_tree()
			and p.setting._choose.visible and p.setting.selected == "cargo_box",
			"⑩ 고르다 만 세팅(적재함)이 있으면 켤 때 튜닝숍 [%s] 탭, 마을 튜닝숍을 누르면 고르는 화면" % p.tab_buttons["cargo_box"].text)
	var ko_texts := []
	for id: String in ["tuning", "depot", "car_center"]:
		await Walk.open_building(self, m, id)
		ko_texts.append_array(_visible_texts(m))
	await _close(m)

	# ⑫ en: 마을 간판·이름표·말풍선, 건물 화면 위쪽 줄·NPC 이름·인사말. ko는 "차고"가 안 보임
	TranslationServer.set_locale("en")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))   # en 말풍선도 보이게
	m = await _launch()
	village = m.village
	p = m.panel
	await Walk.to_village(self, m)
	await _check_layout(m, "en")
	var en_hint_bad: Array = await _check_hint(m)
	_report(village.hint.visible and village.hint.text == "Click a building" and not _untranslated(village.hint.text) and en_hint_bad.is_empty(),
			"U1 ④ en 말풍선 '%s' 한글·키 없음, 큰 화면 %d가지 캔버스 안·건물·구석 줄·위 버튼과 안 겹침 %s" % [village.hint.text, FULL_SIZES.size(), en_hint_bad])
	var en_texts := [village.hint.text]
	for id: String in Village.BUILDINGS:
		en_texts.append(village._signs[id].text)
		_move(village.building_rects()[id].get_center())
		await _frames(1)
		en_texts.append(village._name_tag.text)
	_move(_empty_spot(m))
	for id: String in Village.BUILDINGS:
		await Walk.open_building(self, m, id)
		en_texts.append_array(_visible_texts(m))
		_key(KEY_ESCAPE)
		await _frames(2)
	var bad := en_texts.filter(_untranslated)
	var garage_ko := ko_texts.filter(func(x): return String(x).contains("차고"))
	_report(bad.is_empty() and garage_ko.is_empty() and village._signs["car_center"].text == "Garage"
			and village._signs["tuning"].text == "Tuning Shop",
			"⑫ en 마을·건물·NPC 글자 %d개에 한글·키 없음 %s, ko 보이는 글자 %d개에 '차고' 없음 %s" % [
			en_texts.size(), bad, ko_texts.size(), garage_ko])
	print("    en: %s" % [en_texts.slice(0, 9)])
	await _close(m)

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## ① 큰 화면 크기 4가지 (마을 화면에서): 건물이 캔버스 안, 서로·구석 줄·위 버튼([뒤로] [설정] [작게])과 안 겹침,
##   간판은 캔버스 안·어느 건물 그림과도 안 겹침 (v10c U3: 간판은 그림 아래. 예전엔 건물 네모 안)
func _check_layout(m: Node, tag: String) -> void:
	var village = m.village
	var bad := []
	for size: Vector2i in FULL_SIZES:
		root.size = size
		await _frames(3)
		var rects: Dictionary = village.building_rects()
		var others: Array = [["구석 줄", m.town._hud.get_global_rect()], ["[뒤로]", m.back_button.get_global_rect()],
				["[설정]", m.settings_button.get_global_rect()], ["[작게]", m.small_button.get_global_rect()]]
		for id: String in rects:
			var r: Rect2 = rects[id]
			var sign_r: Rect2 = village._signs[id].get_global_rect()
			if not m.canvas_rect.encloses(r):
				bad.append("%s %s 캔버스 밖" % [size, id])
			if not m.canvas_rect.encloses(sign_r):
				bad.append("%s %s 간판 '%s'이 캔버스 밖" % [size, id, village._signs[id].text])
			for id2: String in rects:
				if sign_r.intersects(rects[id2]):
					bad.append("%s %s 간판 '%s'이 %s 그림과 겹침" % [size, id, village._signs[id].text, id2])
			for o in others:
				if r.intersects(o[1]):
					bad.append("%s %s ↔ %s" % [size, id, o[0]])
			for id2: String in rects:
				if id2 > id and r.intersects(rects[id2]):
					bad.append("%s %s ↔ %s" % [size, id, id2])
	root.size = BIG_SIZE
	await _frames(3)
	_report(bad.is_empty() and m.view == m.View.VILLAGE, "① %s 큰 화면 %d가지(3배 이상) 마을: 건물 %d개가 캔버스 안, 서로·구석 줄·위 버튼과 안 겹침, 간판은 캔버스 안·그림과 안 겹침 %s" % [
			tag, FULL_SIZES.size(), village.building_rects().size(), bad])


## 처음 말풍선 자리 (마을 화면에서): 큰 화면 크기 4가지에서 보이고, 캔버스 안, 건물·구석 줄·위 버튼과 안 겹침.
## 문제 목록을 돌려줌 (끝나면 큰 화면 기본 크기로)
func _check_hint(m: Node) -> Array:
	var village = m.village
	var bad := []
	for size: Vector2i in FULL_SIZES:
		root.size = size
		await _frames(3)
		var r: Rect2 = village.hint.get_global_rect()
		if not village.hint.is_visible_in_tree():
			bad.append("%s 안 보임" % size)
		if not m.canvas_rect.encloses(r):
			bad.append("%s 캔버스 밖" % size)
		var others: Array = [["구석 줄", m.town._hud.get_global_rect()], ["[뒤로]", m.back_button.get_global_rect()],
				["[설정]", m.settings_button.get_global_rect()]]
		for id: String in Village.BUILDINGS:
			others.append([id, village.building_rects()[id]])
		for o in others:
			if r.intersects(o[1]):
				bad.append("%s ↔ %s" % [size, o[0]])
	root.size = BIG_SIZE
	await _frames(3)
	return bad


## 지금 보이는 가게 id (p.building과 상관없이 실제로 보이는 내용으로 판단)
func _shown(p) -> String:
	if p.wrap.is_visible_in_tree():
		return "wrap"
	if p.setting.is_visible_in_tree():
		return "tuning"
	if p.driver.is_visible_in_tree():
		return "depot"
	if p.engine.is_visible_in_tree():
		return "car_center"
	return ""


## 마을의 아무것도 없는 땅 (건물·길 아래)
func _empty_spot(m: Node) -> Vector2:
	return m.village.to_view(Vector2(240, 263))   # 길 아래 땅


## en 화면에 한글이나 번역 키가 그대로 보이나
func _untranslated(x: String) -> bool:
	for prefix in ["BUILDING_", "NPC_", "CAR_", "TOWN_", "GARAGE_"]:
		if x.begins_with(prefix):
			return true
	return _hangul.search(x) != null


## 저장 파일의 상태 (없으면 null)
func _saved_state(b: Balance):
	var r := Save.read_file(TEST_SAVE, b)
	return r["state"] if r["status"] == Save.Status.OK else null


## main 아래 보이는 Label·Button 글자 전부
func _visible_texts(m: Node) -> Array:
	var out := []
	for n in m.find_children("*", "", true, false):
		if (n is Label or n is Button) and n.is_visible_in_tree() and n.text != "":
			out.append(n.text)
	return out


## 작은 창 크기로 띄움 (게임 시간은 멈춤)
func _launch() -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	Engine.time_scale = 0.0
	await _frames(3)
	return m


func _close(m: Node) -> void:
	root.remove_child(m)
	m.queue_free()
	await process_frame


func _click(pos: Vector2) -> void:
	_mouse(MOUSE_BUTTON_LEFT, pos, true)
	_mouse(MOUSE_BUTTON_LEFT, pos, false)


func _mouse(button: MouseButton, pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	_check(ok, text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])


func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails.append(what)
