"""v11 U108 밤 창문 불빛 그림 만들기 (화면 담당 도구, 게임은 결과 PNG만 읽음).

art/style/side/<마을>_row_*.png · *_join_row.png · *depot_row · *gas_row 마다 창문 유리 칸만 따뜻한 색으로 칠한 투명 PNG를
art/style/side/night/<같은 이름>.png 로 쓴다 (창문이 없으면 안 씀). 옆 화면이 밤에 그 조각 자리에 더하기로 겹쳐 그림.
가로등 머리 자리는 night/lamps.json { 조각 이름: [[x, y], …] } (아래 lamps()).

창문 = 파란 유리 색 (b가 r보다 60 이상 크고 g보다 크거나 같음) 덩어리 중
  - 칸 수 3~90, 폭·높이 16 이하, 네모에 가까움 (채움 0.45 이상), 가는 세로 막대 (셔터) 아님
  - 그림 아래 28% (수국·화분·차) 위, 하늘 (투명 칸)에 안 닿음 (지붕 끝·눈 덮인 나무 그늘·크레인·방음벽)
파란 벽처럼 큰 덩어리는 빠짐 (그 집 창문도 같이 빠질 수 있음: 보고에 적음).

실행: python -I -X utf8 tools/night_lights.py [--check <겹친 그림.png>]
"""
import json
import os
import sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SIDE = os.path.join(HERE, "..", "art", "style", "side")
OUT = os.path.join(SIDE, "night")
WARM = (255, 196, 110)
NO_HOUSES = ("gap_", "sgap_", "h1_row", "n1_row", "x1_row")   # 사이 구간·고속도로·설산·사막 길가 (창문 없음, 가드레일·눈 그늘이 잡힘)   # 창문 불빛 (게임에서 밤 정도·색을 곱함)


def is_glass(p):
    r, g, b, a = p
    return a > 200 and b - r >= 60 and b >= g and b >= 110


def windows(im):
    """창문 칸 목록 [(x, y), …] (덩어리 조건을 넘은 것만)"""
    w, h = im.size
    px = im.load()
    seen = bytearray(w * h)
    lit = []
    for y0 in range(h):
        for x0 in range(w):
            if seen[y0 * w + x0] or not is_glass(px[x0, y0]):
                continue
            stack = [(x0, y0)]
            seen[y0 * w + x0] = 1
            comp = []
            while stack:
                x, y = stack.pop()
                comp.append((x, y))
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx] and is_glass(px[nx, ny]):
                        seen[ny * w + nx] = 1
                        stack.append((nx, ny))
            xs = [c[0] for c in comp]
            ys = [c[1] for c in comp]
            bw = max(xs) - min(xs) + 1
            bh = max(ys) - min(ys) + 1
            fill = len(comp) / float(bw * bh)
            shutter = bw <= 3 and bh >= 3 * bw
            low = min(ys) > h * 0.72
            edge = any(px[min(max(x + dx, 0), w - 1), min(max(y + dy, 0), h - 1)][3] <= 200
                       for x, y in comp for dx in (-1, 0, 1) for dy in (-1, 0, 1))   # 하늘에 닿음 = 지붕 끝·나무 그늘·크레인·방음벽
            if 3 <= len(comp) <= 90 and bw <= 16 and bh <= 16 and fill >= 0.45 and not shutter and not low and not edge:
                lit.extend(comp)
    return lit


def lum(p):
    return 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]


def lamps(im):
    """가로등 머리 [[x, y], …]: 밝은 따뜻한 색 작은 덩어리 (4~30칸, 7칸 안)가 양옆으로 하늘 (투명)에 닿고 위아래가 어두운 틀,
    그림 높이 40% 아래 (위쪽은 굴뚝·지붕 장식이 잡힘). 건물 앞에 선 가로등은 못 찾음 (보고에 적음)"""
    w, h = im.size
    px = im.load()

    def warm(p):
        return p[3] > 200 and lum(p) > 170 and p[0] >= 200 and p[2] <= 200

    seen = set()
    found = []
    for y0 in range(int(h * 0.4), h):
        for x0 in range(w):
            if (x0, y0) in seen or not warm(px[x0, y0]):
                continue
            stack = [(x0, y0)]
            seen.add((x0, y0))
            comp = []
            while stack:
                x, y = stack.pop()
                comp.append((x, y))
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and warm(px[nx, ny]):
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            xs = [c[0] for c in comp]
            ys = [c[1] for c in comp]
            x1, x2, y1, y2 = min(xs), max(xs), min(ys), max(ys)
            if not (4 <= len(comp) <= 30 and x2 - x1 <= 6 and y2 - y1 <= 6):
                continue
            cy = (y1 + y2) // 2
            sky = lambda xr: any(0 <= x < w and px[x, cy][3] <= 200 for x in xr)
            dark_up = any(y1 - k >= 0 and px[x, y1 - k][3] > 200 and lum(px[x, y1 - k]) < 80 for x in range(x1, x2 + 1) for k in (1, 2, 3))
            dark_down = any(y2 + k < h and px[x, y2 + k][3] > 200 and lum(px[x, y2 + k]) < 110 for x in range(x1, x2 + 1) for k in (1, 2, 3))
            if sky(range(x1 - 3, x1)) and sky(range(x2 + 1, x2 + 4)) and dark_up and dark_down:
                found.append([(x1 + x2) // 2, cy])
    return found


def pieces():
    for f in sorted(os.listdir(SIDE)):
        if f.endswith(".png") and ("_row" in f) and not f.startswith(NO_HOUSES):
            yield f


def main():
    check = sys.argv[sys.argv.index("--check") + 1] if "--check" in sys.argv else ""
    os.makedirs(OUT, exist_ok=True)
    made = []
    sheets = []
    lamp_list = {}
    for f in pieces():
        im = Image.open(os.path.join(SIDE, f)).convert("RGBA")
        found = lamps(im)
        if found:
            lamp_list[f[:-4]] = found
        lit = windows(im)
        dst = os.path.join(OUT, f)
        if not lit:
            if os.path.exists(dst):
                os.remove(dst)
            continue
        mask = Image.new("RGBA", im.size, (0, 0, 0, 0))
        mp = mask.load()
        for x, y in lit:
            mp[x, y] = WARM + (255,)
        mask.save(dst)
        made.append((f, len(lit)))
        if check:
            ov = im.copy()
            ov.alpha_composite(Image.new("RGBA", im.size, (0, 0, 40, 170)))
            ov.alpha_composite(mask)
            sheets.append(ov)
    with open(os.path.join(OUT, "lamps.json"), "w", encoding="utf-8") as fh:
        json.dump(lamp_list, fh, ensure_ascii=False, indent=1, sort_keys=True)
    for f, n in made:
        print("%s %d칸" % (f, n))
    print("가로등 %d개 (%d조각) → lamps.json" % (sum(len(v) for v in lamp_list.values()), len(lamp_list)))
    print("창문 그림 %d장 → %s" % (len(made), os.path.normpath(OUT)))
    if check and sheets:
        W = max(s.width for s in sheets)
        cols = 2
        rows = (len(sheets) + cols - 1) // cols
        H = max(s.height for s in sheets)
        sheet = Image.new("RGBA", (W * cols, H * rows), (20, 20, 20, 255))
        for i, s in enumerate(sheets):
            sheet.paste(s, ((i % cols) * W, (i // cols) * H))
        sheet.save(check)
        print("겹친 그림 %s (%d×%d)" % (check, sheet.width, sheet.height))


if __name__ == "__main__":
    main()
