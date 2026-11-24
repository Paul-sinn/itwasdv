-- 주택가·고속도로·도시·해안·사막·설산 길 원본(1672×941, 길은 y 650~768)을 시골 길 원본(v1_road 1672×119)과 같은 모양으로 잘라 px/src_<이름>.png에
-- (PixelLab에 480×34로 넣고 manifest 길 y 185에 놓으려고. 시골 길은 원본 y 645부터라 5칸 차이는 길 재기에서 맞춤)
-- 실행: Aseprite.exe -b --script crop_roads.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local TOP, H = 650, 119
for _, n in ipairs({ "s1_road", "h1_road", "d1_road", "c1_road", "x1_road", "n1_road" }) do
  local img = Image{ fromFile = app.fs.joinPath(L.SRC, n .. ".png") }
  local out = Image(img.width, H, ColorMode.RGB)
  out:drawImage(img, Point(0, -TOP))
  out:saveAs(app.fs.joinPath(L.SIDE, "px", "src_" .. n .. ".png"))
  print(string.format("[길 자르기] %s → px/src_%s.png %dx%d (원본 y %d~%d)", n, n, out.width, out.height, TOP, TOP + H - 1))
end
