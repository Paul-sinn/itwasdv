-- 지도 원본(1672×941)을 2×2로 잘라 px/src_map_q<n>.png에 (비교용 960×540: PixelLab 결과는 한 장 최대 512칸이라 480×270 넷을 이어 붙임)
-- 실행: Aseprite.exe -b --script crop_map.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local img = Image{ fromFile = app.fs.joinPath(L.SRC, "target_world_map.png") }
local W2, H2 = img.width // 2, img.height // 2   -- 836, 470 (아래 칸은 471)
for k, q in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
  local x0, y0 = q[1] * W2, q[2] * H2
  local w, h = (q[1] == 0) and W2 or img.width - W2, (q[2] == 0) and H2 or img.height - H2
  local out = Image(w, h, ColorMode.RGB)
  out:drawImage(img, Point(-x0, -y0))
  out:saveAs(app.fs.joinPath(L.SIDE, "px", "src_map_q" .. k .. ".png"))
  print(string.format("[지도 자르기] q%d x %d~%d y %d~%d (%dx%d)", k, x0, x0 + w - 1, y0, y0 + h - 1, w, h))
end
