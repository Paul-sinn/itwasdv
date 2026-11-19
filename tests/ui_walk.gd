## v10a 확인 스크립트 공용: 진짜 클릭으로 화면 사이를 걷는다 (check_*.gd가 preload). 확인 스크립트가 아니라 도우미.
##   작은 창 → (짧게 누름) 큰 운전 화면 → [마을로 가기] → 마을 → 건물 → 건물 화면, [뒤로], [작게]
## 클릭은 root.push_input (InputEventMouseButton 누름 + 뗌). 화면이 바뀐 뒤 몇 프레임 기다림
extends RefCounted

const ScreenMode = preload("res://scripts/ui/screen_mode.gd")


## 마을 건물을 눌러 그 건물 화면으로 ("car_center" / "tuning" / "wrap" / "depot" / "office"). 지금 어느 화면이든. 잡담은 넘김 (U9)
static func open_building(tree: SceneTree, m: Node, id: String) -> void:
	await to_village(tree, m)
	click(tree, m.village.building_rects()[id].get_center())
	await frames(tree, 3)
	await skip_talk(tree, m)


## U9 가게 잡담 넘기기: Enter 키 → 용건 멘트 + 메뉴 판. 튀어나오는 움직임은 끝까지 감아서 (판 자리·크기가 바로 제자리)
## U10: 대사 묶음(튜닝숍 처음 큐브 설명)은 끝날 때까지 Enter
static func skip_talk(tree: SceneTree, m: Node) -> void:
	for i in 10:
		if m.view != m.View.SHOP or not m.panel.intro:
			break
		key(tree, KEY_ENTER)
		await frames(tree, 1)
	if m.view != m.View.SHOP:
		return
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	await frames(tree, 2)


## 가게 탭 누르기 (v10c. tab = 정비소 "enhance"/"store", 튜닝숍 부품 id/"visit"). 다른 화면이면 마을을 거쳐 그 가게부터
static func open_tab(tree: SceneTree, m: Node, id: String, tab: String) -> void:
	if m.screen.mode != ScreenMode.Mode.FULL or m.view != m.View.SHOP or m.panel.building != id:
		await open_building(tree, m, id)
	click(tree, m.panel.tab_buttons[tab].get_global_rect().get_center())
	await frames(tree, 2)


## 튜닝숍 세팅 (마지막 부품 탭)
static func open_setting(tree: SceneTree, m: Node) -> void:
	if m.screen.mode != ScreenMode.Mode.FULL or m.view != m.View.SHOP or m.panel.building != "tuning":
		await open_building(tree, m, "tuning")


## 전화번호부 창 (v10c U2): 가게면 [뒤로] 마을, 작은 창이면 큰 운전 화면에서 전화 아이콘을 누름 (급송 벨이 울리면 급송을 받으니 주의)
static func open_phone(tree: SceneTree, m: Node) -> void:
	if m.phone.visible:
		return
	await to_drive(tree, m)
	click(tree, m.town.rush_button.get_global_rect().get_center())
	await frames(tree, 3)


## 마을 화면으로 (작은 창이면 누르기 → 운전 → [마을로 가기], 가게면 [뒤로])
static func to_village(tree: SceneTree, m: Node) -> void:
	await to_drive(tree, m)
	if m.view == m.View.DRIVE:
		click(tree, m.to_village_button.get_global_rect().get_center())
		await frames(tree, 2)


## 큰 운전 화면으로 (작은 창이면 짧게 누름, 마을·가게면 [뒤로]). 가게에서 마을로 갈 땐 운전까지 안 감
static func to_drive(tree: SceneTree, m: Node) -> void:
	if m.screen.mode == ScreenMode.Mode.SMALL:
		tap_small(tree, m)
		await frames(tree, 3)
	if m.view == m.View.SHOP:
		click(tree, m.back_button.get_global_rect().get_center())
		await frames(tree, 2)


## 작은 창으로 ([작게] 클릭)
static func to_small(tree: SceneTree, m: Node) -> void:
	if m.screen.mode == ScreenMode.Mode.FULL:
		click(tree, m.small_button.get_global_rect().get_center())
		await frames(tree, 3)


## 작은 창 길 쪽을 짧게 누름 (아이콘·글자가 없는 곳)
static func tap_small(tree: SceneTree, m: Node) -> void:
	var at: Vector2 = m.canvas_rect.position + m.canvas_rect.size * Vector2(0.5, 0.6)
	click(tree, at)


static func click(tree: SceneTree, pos: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = button
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		tree.root.push_input(e)


static func key(tree: SceneTree, code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		tree.root.push_input(e)


static func frames(tree: SceneTree, n: int) -> void:
	for i in n:
		await tree.process_frame
