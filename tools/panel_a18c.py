"""v11 U111 A18c 강화 판 조각 → 게임 그림 (화면 담당 도구, 게임은 결과 PNG·manifest만 읽음).

<원본>/<rural|suburb|city>/*.png (그림 담당 A18c, 캔버스 자리에 겹쳐 놓게 잘린 조각) 을 art/style/panel/<같은 이름>/ 로 옮기며
늘려 쓰는 조각 (탭·정보판·게이지·확률 칸·버튼·줄 판) 은 가장자리 부스러기 (빈 줄 바깥의 옆 판 테두리 토막) 를 잘라 낸다.
게이지 찬 칸은 빈 칸과 같은 네모로 자르고, manifest gauge.cells (캔버스 x) 를 자른 그림 안 x 로 바꾼 gauge.cells_local 을 더한다.
manifest expand = { 조각: [위, 아래] }: 자른 조각이 layout.json 자리 (rect) 보다 위·아래로 넘치는 칸 (0 이상). 목업은 조각을 자리보다 크게 놓아
이웃과 살짝 겹침 → 게임은 줄 높이 = 자리 높이, 그림만 이만큼 넘쳐 그림 (StyleBox expand_margin).
테두리 (frame_9)·아래 장식은 그대로. 위 띠 (top_strip) 는 게임이 안 써서 안 옮김.

실행: python -I -X utf8 tools/panel_a18c.py <원본 폴더 (panel_a18c)>
"""
import json
import os
import shutil
import sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "art", "style", "panel")
EDGE = 7   # 가장자리에서 부스러기를 찾는 줄 수 (7: 시골 스위치 줄 아래 6줄이 다음 조각 토막)
RECT_OF = {"tab_on": "tab1", "tab_off": "tab2", "info": "info", "caption": "caption", "prob_success": "prob1", "prob_keep": "prob2",
           "prob_destroy": "prob3", "gain": "gain", "button_normal": "button", "button_pressed": "button", "button_disabled": "button",
           "switch_row": "switch_row", "small": "small", "gauge_empty": "gauge"}
TRIM = ["tab_on", "tab_off", "info", "caption", "prob_success", "prob_keep", "prob_destroy", "gain",
        "button_normal", "button_pressed", "button_disabled", "switch_row", "small"]


def main_box(im):
    """판 모양 네모 (x0, y0, x1, y1) (끝 미포함): 가장자리 EDGE줄 안에서 거의 빈 줄 (불투명 40% 미만) 바깥은
    옆 판 테두리 부스러기로 보고 잘라 냄 (빈 줄 바로 안쪽 줄이 60% 이상 차 있을 때)"""
    w, h = im.size
    a = im.getchannel("A").load()
    row = [sum(a[x, y] >= 128 for x in range(w)) / w for y in range(h)]
    col = [sum(a[x, y] >= 128 for y in range(h)) / h for x in range(w)]

    def cut(cover, n, rev):
        idx = list(range(n))[::-1] if rev else list(range(n))
        at = 0
        for k in range(min(EDGE, n - 1)):
            if cover[idx[k]] < 0.4 and cover[idx[k + 1]] >= 0.6:
                at = k + 1
        return at

    x0, x1 = cut(col, w, False), w - cut(col, w, True)
    y0, y1 = cut(row, h, False), h - cut(row, h, True)
    return (x0, y0, x1, y1)


def main():
    src = sys.argv[1]
    with open(os.path.join(src, "layout.json"), encoding="utf-8") as fh:
        rects = json.load(fh)["rects"]
    for region in ("rural", "suburb", "city"):
        a, b = os.path.join(src, region), os.path.join(OUT, region)
        os.makedirs(b, exist_ok=True)
        for f in os.listdir(a):
            if f.endswith(".png") and f != "top_strip.png":
                shutil.copyfile(os.path.join(a, f), os.path.join(b, f))
        with open(os.path.join(a, "manifest.json"), encoding="utf-8") as fh:
            man = json.load(fh)
        boxes = {}
        for name in TRIM:
            p = os.path.join(b, name + ".png")
            im = Image.open(p).convert("RGBA")
            box = main_box(im)
            im.crop(box).save(p)
            boxes[name] = box
            print(region, name, im.size, "→", box)
        empty = Image.open(os.path.join(b, "gauge_empty.png")).convert("RGBA")
        box = main_box(empty)
        boxes["gauge_empty"] = box
        empty.crop(box).save(os.path.join(b, "gauge_empty.png"))
        Image.open(os.path.join(b, "gauge_full.png")).convert("RGBA").crop(box).save(os.path.join(b, "gauge_full.png"))
        ox = man["gauge"]["at"][0] + box[0]
        man["gauge"]["cells_local"] = [[c[0] - ox, c[1] - ox] for c in man["gauge"]["cells"]]
        assert all(0 <= c[0] <= c[1] < box[2] - box[0] for c in man["gauge"]["cells_local"]), man["gauge"]["cells_local"]
        print(region, "gauge", empty.size, "→", box, "칸", len(man["gauge"]["cells_local"]))
        man["expand"] = {}
        for name, box in boxes.items():
            at = man["gauge"]["at"] if name == "gauge_empty" else man["button"]["at"] if name.startswith("button_") else man["pieces"][RECT_OF[name]]["at"]
            r = rects[RECT_OF[name]]
            top, bottom = at[1] + box[1], at[1] + box[3] - 1   # 자른 조각의 캔버스 위·아래 줄 (끝 포함)
            man["expand"][name] = [max(0, r[1] - top), max(0, bottom - r[3])]
        print(region, "넘침", man["expand"])
        with open(os.path.join(b, "manifest.json"), "w", encoding="utf-8") as fh:
            json.dump(man, fh, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
