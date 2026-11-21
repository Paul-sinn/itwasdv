# 변환 4 — 고속도로(h1)·주택가(s1) 층 그림 (PixelLab image_to_pixelart → Aseprite Lua, 지금까지와 같은 방법)

먼저 `.claude/agents` 없이 일하던 방식 그대로: `_reports/pixel_side.md`·`pixel_side2.md`·`pixel_side3.md`와 `art/inbox/side/tools/`(build_side.lua, side_lib.lua, manifest_hand.lua, make_checks.lua)를 읽어라. 약속은 `docs/PROTOTYPE_V11.md` 맨 아래 "U15" 절의 표 (파일 이름·접두어). 원본은 `art/inbox/side/src/`, 결과는 `art/style/side/` + `manifest.json`. 팔레트는 지금 96색 그대로 (주택가 집 색·고속도로 표지판 초록이 뭉개지면 고정 색을 몇 개 더하는 안을 보고에 적되, 기존 그림 색이 바뀌면 안 됨 — 새 색은 뒤에 붙이기만).

1차 (지금 바로): 고속도로 전부 — `h1_sky h1_mountain h1_far h1_mid h1_row_1~4 h1_stop_1~2 h1_front_1~2 h1_road h_depot_row h_gas_row`. 주택가 중 집 줄이 아닌 것 — `s1_sky s1_mountain s1_far s1_front_1~2 s1_road sgap_row_1~2 s_depot_row s_gas_row`.
2차 (Codex가 다시 뽑는 중, `src/_join_s1.png`이 새로 바뀌면): `s1_row_1~5`, `s1_mid`.

manifest: 시골과 같은 키. `h1_row_*`는 `doors: []` (안 섬), `h1_stop_*`는 트럭이 설 자리 `doors` 1개, 집 줄 `s1_row_*`는 집마다 문 `doors`, 물류센터 `dock`, 주유소 `pump`, `ends`(주택가 = "grass", 고속도로 = "rail" 새 종류). 길 숫자(road)는 시골과 같아야 한다 — 다르면 맞춰라 (바퀴 규칙: 앞쪽 층은 길 아래 끝 위로 못 올라옴).
이음새 검사 + 확인 그림 `art/inbox/side/px4_h1.png`, `px4_s1.png` (게임 크기 2배 띠: 조각 여러 장 + 트럭) 을 직접 보고 고친 뒤 보고 `_reports/pixel_side4.md`. Godot 실행·git 금지. 1차가 끝나면 보고를 먼저 쓰고 2차를 이어서 해라.
