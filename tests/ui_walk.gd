## v10a 확인 스크립트 공용: 진짜 클릭으로 화면 사이를 걷는다 (check_*.gd가 preload). 확인 스크립트가 아니라 도우미.
##   작은 창 → (짧게 누름) 큰 운전 화면 → [마을로 가기] → 마을 → 건물 → 건물 화면, [뒤로], [작게]
## 클릭은 root.push_input (InputEventMouseButton 누름 + 뗌). 화면이 바뀐 뒤 몇 프레임 기다림
extends RefCounted

const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Minigame = preload("res://scripts/core/minigame.gd")
const LongJob = preload("res://scripts/core/long_job.gd")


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


## v11 U63 위쪽 탈것 고르기로 탈것 i (진짜 클릭: 버튼 → 펼친 목록의 줄 i). 고르기가 안 보이면 아무것도 안 함
static func pick_vehicle(tree: SceneTree, m: Node, i: int) -> void:
	var p = m.picker
	if not p.button.is_visible_in_tree():
		return
	if not p.list.visible:
		click(tree, p.button.get_global_rect().get_center())
		await frames(tree, 2)
	if i < p.rows.size():
		click(tree, p.rows[i].get_global_rect().get_center())
		await frames(tree, 2)


## v11 U63 탈것 고르기 목록 줄 글 ["내 트럭 +7", "2호차 +3", …] (이름 + 단계 칸)
static func vehicle_names(m: Node) -> Array:
	return m.picker.cells.map(func(c): return "%s %s" % [c[0].text, c[1].text])


static func frames(tree: SceneTree, n: int) -> void:
	for i in n:
		await tree.process_frame


## v11 U25 준비: 장거리 의뢰 전화가 울릴 때까지 켜 둔 시간을 돌림 (LongJob.tick을 벨 시간의 1/4씩 끊어서, 길어야 every_hours 최대까지).
## 알림은 계산 쪽이 state에 넣어 main이 다음 프레임에 띄움. 울리면 true
static func ring_long(m: Node) -> bool:
	var b = m.balance
	var step: float = b.long_ring_seconds / 4.0
	var t := 0.0
	while not LongJob.ringing(m.state) and t <= b.long_every_max_hours * 3600.0 + step:
		LongJob.tick(m.state, b, step, m.rng)
		t += step
	return LongJob.ringing(m.state)


## v11 U25: 장거리 의뢰를 받은 상태로. 벨이 울리게 한 뒤 진짜 클릭 (전화 아이콘 → 묻는 창 [받기]). 운전·마을·작은 창에서 부름
## (가게 화면은 전화 아이콘이 없음). 의뢰가 시작됐으면 true. 내 트럭은 다음 바퀴부터 장거리
static func take_long(tree: SceneTree, m: Node) -> bool:
	if not ring_long(m):
		return false
	await frames(tree, 2)
	click(tree, m.town.rush_button.get_global_rect().get_center())
	await frames(tree, 3)
	if not m.ask.visible:
		return false
	click(tree, m.ask.yes_button.get_global_rect().get_center())
	await frames(tree, 2)
	return LongJob.active(m.state)


## v11 미니게임 (check_minigame·record_drive): 짐 싣기 판을 딱 채우는 자리 { 조각 번호: 왼쪽 위 칸 } (돌리기 없음).
## 빈 칸 중 맨 위·왼쪽을 덮는 조각을 차례로 넣어 봄. 못 채우면 {}
static func solve_load(p: Dictionary) -> Dictionary:
	var out := {}
	if p.get("pieces", []).is_empty() or not _fill(p, {}, out):
		return {}
	return out


static func _fill(p: Dictionary, taken: Dictionary, out: Dictionary) -> bool:
	var empty := Vector2i(-1, -1)
	for y in int(p["h"]):
		for x in int(p["w"]):
			if empty.x < 0 and not taken.has(Vector2i(x, y)):
				empty = Vector2i(x, y)
	if empty.x < 0:
		return out.size() == p["pieces"].size()
	for i in p["pieces"].size():
		if out.has(i):
			continue
		var cells: Array = p["pieces"][i]
		var first: Vector2i = cells[0]
		for c: Vector2i in cells:
			if c.y < first.y or (c.y == first.y and c.x < first.x):
				first = c
		var at := empty - first
		var ok := true
		for c: Vector2i in cells:
			var q := at + c
			ok = ok and q.x >= 0 and q.y >= 0 and q.x < int(p["w"]) and q.y < int(p["h"]) and not taken.has(q)
		if not ok:
			continue
		for c: Vector2i in cells:
			taken[at + c] = true
		out[i] = at
		if _fill(p, taken, out):
			return true
		for c: Vector2i in cells:
			taken.erase(at + c)
		out.erase(i)
	return false


## 지름길: Minigame.route_len이 가장 짧은 집 순서 (집 수가 적어 전부 따져 봄)
static func best_route(p: Dictionary) -> Array:
	var best := []
	var best_len := -1
	for perm: Array in _perms(range(p.get("points", []).size())):
		var l := Minigame.route_len(p, perm)
		if best_len < 0 or l < best_len:
			best_len = l
			best = perm
	return best


static func _perms(a: Array) -> Array:
	if a.size() <= 1:
		return [a]
	var out := []
	for i in a.size():
		var rest := a.duplicate()
		rest.remove_at(i)
		for r: Array in _perms(rest):
			out.append([a[i]] + r)
	return out
