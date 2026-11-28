## v11 U55 회사 로고 15개 (그림 담당 A3): art/style/logos/logo_NN.png 24칸 (트럭·게시판·순위표), logo_NN_48.png 48칸 (고르는 화면), NN = 번호 + 1.
## 내 로고 = GameState.logo (0~14, C31). 라이벌은 내 것을 뺀 14개를 장마다 정해진 순서로 (Feel.RIVAL_LOGOS): 표 그대로 쓰되
## 내 것과 같은 칸 하나만 그 장에서 안 쓰는 번호 중 가장 앞 것으로 → 같은 순위표(장) 안에서는 안 겹침, 장이 다르면 겹쳐도 됨
extends RefCounted

const Feel = preload("res://scripts/ui/feel.gd")
const GameState = preload("res://scripts/core/game_state.gd")


## 로고 n 그림 경로 (big = 48칸). 범위 밖이면 ""
static func path(n: int, big := false) -> String:
	if n < 0 or n >= GameState.LOGO_COUNT:
		return ""
	return Feel.LOGO_DIR + ("logo_%02d_48.png" if big else "logo_%02d.png") % (n + 1)


## 장 chapter ("rural" = 시골 라이벌 RIVAL_0~9, "suburb", "downtown" = json rival_names 순서) 라이벌 로고 전부 (mine = 내 로고)
static func of_chapter(chapter: String, mine: int) -> Array[int]:
	var list: Array[int] = []
	list.assign(Feel.RIVAL_LOGOS.get(chapter, []))
	var i := list.find(mine)
	if i >= 0:
		for n in GameState.LOGO_COUNT:
			if n != mine and not list.has(n):
				list[i] = n
				break
	return list


## 그 장 라이벌 k의 로고 (표에 없으면 −1 = 로고 없이)
static func rival(chapter: String, k: int, mine: int) -> int:
	var list := of_chapter(chapter, mine)
	return list[k] if k >= 0 and k < list.size() else -1
