## v11 U64 배경음 (다듬기 13·더함 2). 방송(Prefs audio/bgm_station)의 곡 목록 Feel.BGM_MAPS를 차례로 틀고, 끝나기 BGM_FADE초 전에 다음 곡으로
## 겹쳐 넘김 (한 곡뿐이면 같은 곡을 처음부터 겹쳐). "auto" 방송 = 보고 있는 맵(map_id, main이 매 프레임 Company.truck_view_map) 곡 목록.
## 방송·맵이 바뀌어 지금 곡이 새 목록에 없으면 새 목록 첫 곡으로 겹쳐 넘김. skip = 라디오 오른쪽 손잡이·다음 곡 단추 (지금 방송 안 앞·뒤 곡).
## 크기·켜짐은 Prefs (audio/bgm_volume 0~100, audio/bgm_on): 설정 창·라디오가 바꾸면 다음 프레임부터. 효과음(sfx)도 같은 크기.
## 시계는 진짜 초 (F2 배속·게임 멈춤과 상관없음), 소리 빠르기(pitch)는 늘 1. 작은 창·최소화·가게에서도 그대로 이어짐 (main 아래 한 노드)
extends Node

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

var map_id := "rural"     ## 보고 있는 맵 (main이 넣음)
var track := ""           ## 지금 트는 곡 id ("" = 안 틂)
var players: Array[AudioStreamPlayer] = []   ## [0] = 지금 곡, [1] = 흐려지며 나가는 곡
var sfx_player: AudioStreamPlayer
var sfx_log: Array = []   ## v11 U95 부른 효과음 [이름, 높이] (확인용, 파일이 없어도 셈)
var fade := 1.0           ## 넘기는 정도 0 → 1 (지금 곡 커짐, 나가는 곡 작아짐)
var _streams := {}        ## 파일 → AudioStream
var _ms := 0              ## 지난 프레임 벽시계


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 3:
		var p := AudioStreamPlayer.new()
		add_child(p)
		if i < 2:
			players.append(p)
		else:
			sfx_player = p
	_ms = Time.get_ticks_msec()


## 켜짐이고 크기 > 0
static func is_on() -> bool:
	return Prefs.get_value("audio/bgm_on") and Prefs.get_value("audio/bgm_volume") > 0


## 곡 파일 (art/style/bgm/<id>.mp3)
static func path(id: String) -> String:
	return Feel.BGM_DIR + id + ".mp3"


## 지금 방송의 맵 id ("auto"면 보는 맵, 모르는 맵이면 첫 맵)
func station_map() -> String:
	var st: String = Prefs.get_value("audio/bgm_station")
	var id := map_id if st == "auto" else st
	return id if Feel.BGM_MAPS.has(id) else Feel.BGM_MAPS.keys()[0]


## 지금 방송 곡 목록 (파일이 있는 것만)
func playlist() -> Array:
	return Feel.BGM_MAPS[station_map()].filter(func(id): return ResourceLoader.exists(path(id)))


## 지금 방송 안 d칸 앞·뒤 곡으로 (끝에서 처음으로). 꺼져 있으면 그대로
func skip(d: int) -> void:
	var list := playlist()
	if not is_on() or list.is_empty():
		return
	_switch(list[(list.find(track) + d + list.size()) % list.size()])


## 효과음 한 번 (art/style/sfx/<name>.wav, 배경음 크기 × Feel.SFX_GAIN. 켜짐과 상관없음 = 끄는 딸깍도 들림). v11 U95 pitch = 높이 배 (묶음 배송 이어짐)
func sfx(name: String, pitch := 1.0) -> void:
	sfx_log.append([name, pitch])
	var p := Feel.SFX_DIR + name + ".wav"
	var v: float = Prefs.get_value("audio/bgm_volume") / 100.0 * Feel.SFX_GAIN.get(name, 1.0)
	if v <= 0.0 or not ResourceLoader.exists(p):
		return
	sfx_player.stream = _load(p)
	sfx_player.volume_db = linear_to_db(v)
	sfx_player.pitch_scale = pitch
	sfx_player.play()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	var dt := (now - _ms) / 1000.0
	_ms = now
	var list := playlist()
	if not is_on() or list.is_empty():
		if track != "":
			for p: AudioStreamPlayer in players:
				p.stop()
			track = ""
		return
	if not list.has(track):
		_switch(list[0])
	elif not players[0].playing or near_end():   # 끝나기 BGM_FADE초 전 → 다음 곡 (한 곡이면 같은 곡 처음부터)
		_switch(list[(list.find(track) + 1) % list.size()])
	fade = minf(1.0, fade + dt / Feel.BGM_FADE)
	var v: float = Prefs.get_value("audio/bgm_volume") / 100.0
	players[0].volume_db = linear_to_db(v * fade)
	players[1].volume_db = linear_to_db(v * (1.0 - fade))
	if fade >= 1.0 and players[1].playing:
		players[1].stop()


## 지금 곡이 끝나기 BGM_FADE초 전 안
func near_end() -> bool:
	var p := players[0]
	return p.playing and p.stream != null and p.get_playback_position() >= p.stream.get_length() - Feel.BGM_FADE


## id 곡을 처음부터, 지금 곡은 나가는 자리로 (BGM_FADE초 겹쳐 넘김. 처음 켤 때는 작게 시작해 커짐)
func _switch(id: String) -> void:
	players.reverse()
	if track == "":
		players[1].stop()
	players[0].stream = _load(path(id))
	players[0].play()
	track = id
	fade = 0.0


func _load(p: String) -> AudioStream:
	if not _streams.has(p):
		_streams[p] = load(p)
	return _streams[p]
