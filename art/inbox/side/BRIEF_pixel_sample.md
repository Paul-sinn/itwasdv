# 변환 견본 2장 먼저 (사용자 지시 2026-11-19) — 전체 변환은 사용자 확인 뒤

앞서 준 `BRIEF_pixel.md`의 전체 변환은 **멈춘다.** 방법이 바뀌었다: **변환 = PixelLab MCP, 다듬기 = Aseprite 명령줄(-b) + Lua 스크립트** (파이썬으로 다듬지 않는다. 파이썬은 견본 그림을 나란히 붙이는 데만).
Aseprite: `C:\Program Files (x86)\Steam\steamapps\common\Aseprite\Aseprite.exe` (`-b`로 실행하면 pixellab 확장의 `handle-pose.lua` 오류 줄이 찍히는데 무시해도 됨. `--script`, `--script-param`, `--palette`, `--color-mode indexed`, `--dithering-algorithm none` 지원).

## 이번에 할 것: `v1_row_1.png`(집 줄)와 `v1_front_1.png`(앞쪽) 두 장만
1. **줄이기 = PixelLab `image_to_pixelart`**: 원본 한 화면 틀 1672×941 → **480×270** (배율 0.287, 약 1/3.48). 투명은 PixelLab 결과에 원본 알파를 480×270으로 줄여 씌움 (이 단계의 알파 처리는 최소한으로, 정리는 Aseprite에서)
2. **Aseprite Lua 스크립트** (`art/inbox/side/tools/`에 저장, 나중에 전체 조각에 그대로 씀):
   - `make_palette.lua`: **하나의 공통 팔레트.** 모든 원본 조각(마을 3개·사이 구간·길·하늘·낱개)을 480 기준으로 줄여 한 장에 모은 그림에서 `ColorQuantization`으로 **64색** 팔레트를 뽑아 `art/style/side/side_palette.png`(+ `.gpl`)로 저장. (전체를 PixelLab으로 변환하기 전이라, 이번 팔레트는 원본을 Aseprite에서 그냥 줄인 모음으로 뽑는다 — 크레딧 0. 전체 변환 때는 변환된 조각 모음으로 다시 뽑음)
   - `finish_piece.lua` (조각 하나에): ① 색 모드를 공통 팔레트 indexed로 (디더링 없음, 가장 가까운 색) ② **투명 가장자리 정리**: 알파는 0/255만, 가장자리에 남은 외톨이 점(이웃 불투명 칸이 1개 이하)·반투명 테두리 지움 ③ 내용이 있는 가로 띠만 남기고 위아래 빈 줄 자르기 (폭 480 유지), 캔버스에서의 맨 위 y를 찍음 ④ **크기 확인** (폭 480, 높이·y 출력) 뒤 PNG로 내보내기 → `art/style/side/`
   - `check_seams.lua`: 조각 왼쪽 끝 4칸과 오른쪽 끝 4칸을 비교(불투명 윤곽 높이 차이, 평균 색 차이). 이번엔 `v1_row_1` 자기 왼끝↔오른끝, `v1_front_1` 자기 왼끝↔오른끝만. 기준을 넘으면 **표시**: 결과 줄 `[안 맞음] <조각> <어디> 높이 차 n칸 / 색 차 d` + 이음새 자리에 빨간 줄을 그은 확인용 그림. 기준 숫자는 [초안]으로 정하고 보고에
3. **팔레트 색 수 비교**: 같은 두 조각을 48색·64색·96색으로도 만들어 나란히 (사용자가 고름. 기본 제안 64)

## 보여 줄 그림 (`art/inbox/side/`)
- `sample_row.png`: v1_row_1 — 왼쪽 원본(같은 화면 크기로 맞춰), 오른쪽 변환·다듬은 것, 둘 다 **게임 크기의 2배**(nearest)
- `sample_front.png`: v1_front_1 같은 방식
- `sample_colors.png`: 48 / 64 / 96색 비교 (집 줄 조각의 가운데 부분을 4배로)
- `sample_screen.png`: 변환한 두 조각을 나머지 층(이번엔 원본을 그냥 줄인 것)·길·트럭과 겹친 게임 화면 2배 (바퀴 규칙: 길은 캔버스 y 185부터, 트럭 바퀴 바닥 213, 앞쪽 층 맨 위 = 길 그림 아래 끝 219)
- 직접 Read로 보고 이상하면 고친 뒤 보고: 바깥 `_reports/pixel_sample.md` (쓴 크레딧, 팔레트 뽑은 방법, 스크립트 실행 명령, 이음새 결과 줄, PixelLab 변환에서 원본과 달라진 점)
- git 커밋 금지. 다른 조각은 변환하지 마라
