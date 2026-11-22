# 변환 5 — 도시(d1): 시내 노선 두 번째 동네 (변환 4와 같은 방법: PixelLab image_to_pixelart → Aseprite Lua)

약속: `docs/PROTOTYPE_V11.md` 맨 아래 "U16" 절. 원본 `art/inbox/side/src/`: `d1_sky d1_mountain d1_far d1_mid d1_row_1~5 d1_front_1~2 d1_road sgap_mid_to_d1 sgap_mid_from_d1 d_depot_row d_gas_row` (확인용 `_stack_d1.png`, `_join_d1.png`, 목표 `target_side_city.png`).
- 주택가(s1) 묶음과 같은 길 숫자·보도 높이·끝 색에 맞춰라 (도시 조각이 주택가 `sgap_row_*`와 이어짐). `ends`는 "grass" 대신 보도면 새 종류 "walk"를 써도 되지만, `sgap_row_*`와 이음새 색 차가 크면 사이 구간 쪽 끝을 맞추지 말고 도시 조각 끝 8칸을 맞춰라 (커밋된 s 조각은 되도록 안 바꿈).
- 팔레트: 102색 안에서 먼저. 벽돌·줄무늬 차양·유리 고층이 뭉개지면 103번부터 뒤에 붙이기만 (시골 96·h·s 102 결과가 바뀌면 안 됨).
- manifest: `d1_row_*` 건물마다 문 `doors`, `d_depot_row` `dock`, `d_gas_row` `pump`, 전환 바탕 2장은 시골 `gap_mid_to_v2` 항목과 같은 모양.
- 확인 그림 `art/inbox/side/px5_d1.png` (주택가 → 공원 → 도시 여러 조각 → 물류센터·주유소 → 공원 → 주택가, 트럭 포함)을 직접 보고 고친 뒤 보고 `_reports/pixel_side5.md`. Godot 실행·git 금지. 묻지 말고 끝까지.
