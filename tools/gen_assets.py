#!/usr/bin/env python3
"""生成 ZekunDemo 的占位资源图，替换原工程遗留的素材。

输出：
  desktop.imageset/zk_desktop@2x.png   方框图标
  scan.imageset/zk_scan@2x.png         扫码框图标
  history.imageset/zk_history@2x.png   时钟图标
  AppIcon.appiconset/*.png             几何 Z 字母图标
"""
from pathlib import Path

from PIL import Image, ImageDraw

ASSETS = Path(__file__).resolve().parent.parent / "ZekunDemo" / "Assets.xcassets"

INK = (28, 28, 30, 255)
ACCENT = (0, 122, 255, 255)
CLEAR = (0, 0, 0, 0)


def new(size: int) -> Image.Image:
    return Image.new("RGBA", (size, size), CLEAR)


def draw_box(d: ImageDraw.ImageDraw, s: int) -> None:
    """四条边的方框。"""
    m, t = int(s * 0.16), max(2, int(s * 0.09))
    d.rectangle([m, m, s - m, s - m], outline=INK, width=t)


def draw_scan(d: ImageDraw.ImageDraw, s: int) -> None:
    """四角取景框 + 中间扫描线。"""
    m, t = int(s * 0.14), max(2, int(s * 0.085))
    ln = int(s * 0.22)
    for x, y, dx, dy in ((m, m, 1, 1), (s - m, m, -1, 1),
                         (m, s - m, 1, -1), (s - m, s - m, -1, -1)):
        d.line([(x, y), (x + dx * ln, y)], fill=INK, width=t)
        d.line([(x, y), (x, y + dy * ln)], fill=INK, width=t)
    d.line([(int(s * 0.28), s // 2), (int(s * 0.72), s // 2)], fill=ACCENT, width=t)


def draw_history(d: ImageDraw.ImageDraw, s: int) -> None:
    """圆形时钟 + 指针。"""
    m, t = int(s * 0.14), max(2, int(s * 0.085))
    d.ellipse([m, m, s - m, s - m], outline=INK, width=t)
    c = s // 2
    d.line([(c, c), (c, int(s * 0.28))], fill=INK, width=t)
    d.line([(c, c), (int(s * 0.70), c)], fill=INK, width=t)


def draw_app_icon(s: int) -> Image.Image:
    """圆角底 + 折线 Z。"""
    icon = Image.new("RGBA", (s, s), CLEAR)
    d = ImageDraw.Draw(icon)
    radius = int(s * 0.22)
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=radius, fill=(250, 250, 252, 255))

    # 折线 Z：上横、斜杠、下横
    x0, x1 = int(s * 0.28), int(s * 0.72)
    y0, y1 = int(s * 0.30), int(s * 0.70)
    w = max(2, int(s * 0.075))
    d.line([(x0, y0), (x1, y0)], fill=ACCENT, width=w)
    d.line([(x1, y0), (x0, y1)], fill=ACCENT, width=w)
    d.line([(x0, y1), (x1, y1)], fill=ACCENT, width=w)
    return icon


def save(img: Image.Image, rel: str) -> None:
    path = ASSETS / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "PNG")
    print(f"  {rel}  {path.stat().st_size // 1024} KB")


def main() -> None:
    print("生成图标资源：")
    for name, painter in (("desktop", draw_box), ("scan", draw_scan), ("history", draw_history)):
        img = new(96)
        painter(ImageDraw.Draw(img), 96)
        save(img, f"{name}.imageset/zk_{name}@2x.png")

    print("生成 AppIcon（文件名与 Contents.json 对应）：")
    # (边长, 输出文件名)
    for size, filename in (
        (40, "40.png"), (60, "60.png"),          # 20pt @2x/@3x
        (58, "58.png"), (87, "87.png"),          # 29pt
        (80, "80.png"), (120, "120.png"),        # 40pt
        (120, "120-1.png"), (180, "180.png"),    # 60pt
        (1024, "1024.png"),                      # App Store
    ):
        save(draw_app_icon(size), f"AppIcon.appiconset/{filename}")


if __name__ == "__main__":
    main()
