#!/usr/bin/env python3
"""Draw the PNG pieces for the Roamsa boot animations (Plymouth) and GRUB menu.

    python3 tools/make-boot-assets.py

Two boot screens:
  boot/plymouth/roamsa                    Bauhaus Play: bouncing shapes
  boot/plymouth/roamsa-overclock-<neon>   OVERCLOCK: hex reactor + boot feed,
                                          one folder per neon (ice, toxic, crimson),
                                          script filled from templates/overclock.script.in

Everything is drawn with Qt (PySide6), so it uses the exact Roamsa colours and
fonts. Re-run after changing a palette.
"""
import math
import os
import sys
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
from PySide6.QtCore import Qt, QPointF, QRectF                       # noqa: E402
from PySide6.QtGui import (QGuiApplication, QImage, QPainter, QColor, QPen,  # noqa: E402
                           QPolygonF, QFont, QFontDatabase, QFontMetrics)

ROOT = Path(__file__).resolve().parents[1]
PLY = ROOT / "boot" / "plymouth" / "roamsa"
PLY_ROOT = ROOT / "boot" / "plymouth"
NEONS = {   # same values as shell/config/Theme.qml
    "ice":     {"c1": "#00E5FF", "c2": "#FFB020", "c3": "#2D6BFF", "c4": "#FF3B6B", "bg": "#03060A", "ink": "#DCF9FF", "soft": "#7397AC"},
    "toxic":   {"c1": "#C6FF00", "c2": "#FF2BD6", "c3": "#7A5CFF", "c4": "#FF3B3B", "bg": "#040603", "ink": "#F1FFD9", "soft": "#8CA06A"},
    "crimson": {"c1": "#FF1E3C", "c2": "#FF7A1A", "c3": "#C9CED6", "c4": "#FF0050", "bg": "#060304", "ink": "#FFE6EA", "soft": "#A8767E"},
}
GRUB = ROOT / "boot" / "grub" / "roamsa"

RED, YELLOW, BLUE, GREEN = "#E5322D", "#F7C21B", "#1E4FD6", "#14A37F"
INK, PAPER = "#121212", "#F1EFEA"


def canvas(w, h):
    img = QImage(w, h, QImage.Format_ARGB32_Premultiplied)
    img.fill(Qt.transparent)
    p = QPainter(img)
    p.setRenderHint(QPainter.Antialiasing)
    return img, p


def shape(kind, color, size=150, stroke=9, shadow=10):
    img, p = canvas(size + shadow, size + shadow)
    for dx, fill, pen in ((shadow, INK, None), (0, color, QPen(QColor(INK), stroke, Qt.SolidLine, Qt.SquareCap, Qt.MiterJoin))):
        p.setBrush(QColor(fill))
        p.setPen(pen if pen else Qt.NoPen)
        s = stroke / 2
        r = QRectF(dx + s, dx + s, size - stroke, size - stroke)
        if kind == "circle":
            p.drawEllipse(r)
        elif kind == "square":
            p.drawRect(r)
        elif kind == "triangle":
            p.drawPolygon(QPolygonF([QPointF(r.center().x(), r.top()), r.bottomRight(), r.bottomLeft()]))
    p.end()
    return img


def text_image(text, family, px, color, weight=QFont.Bold, spacing=0.0):
    f = QFont(family)
    f.setPixelSize(px)
    f.setWeight(weight)
    f.setLetterSpacing(QFont.AbsoluteSpacing, spacing)
    m = QFontMetrics(f)
    w, h = m.horizontalAdvance(text) + 8, m.height() + 8
    img, p = canvas(w, h)
    p.setFont(f)
    p.setPen(QColor(color))
    p.drawText(QRectF(0, 0, w, h), Qt.AlignCenter, text)
    p.end()
    return img


def solid(w, h, color):
    img = QImage(w, h, QImage.Format_ARGB32_Premultiplied)
    img.fill(QColor(color))
    return img


def alpha(c, a):
    q = QColor(c)
    q.setAlphaF(a)
    return q


def hexagon(cx, cy, r, rot=0.0):
    return QPolygonF([QPointF(cx + r * math.cos(rot + k * math.pi / 3), cy + r * math.sin(rot + k * math.pi / 3)) for k in range(6)])


def glow_pen(p, color, width, passes=((10, 0.10), (5, 0.25))):
    """Stroke helper: wide faint passes first, then the crisp line."""
    return [(QPen(alpha(color, a), width + extra, Qt.SolidLine, Qt.FlatCap, Qt.MiterJoin)) for extra, a in passes] + \
           [QPen(QColor(color), width, Qt.SolidLine, Qt.FlatCap, Qt.MiterJoin)]


def overclock(neon, pal):
    out = PLY_ROOT / f"roamsa-overclock-{neon}"
    out.mkdir(parents=True, exist_ok=True)
    c1, c2, c3, c4, ink = pal["c1"], pal["c2"], pal["c3"], pal["c4"], pal["ink"]
    N = 420
    # ticks ring
    img, p = canvas(N, N)
    for k in range(72):
        a = k * math.tau / 72
        r0, r1 = N / 2 - 8, N / 2 - (26 if k % 6 == 0 else 16)
        p.setPen(QPen(alpha(c1, 0.9 if k % 6 == 0 else 0.45), 3 if k % 6 == 0 else 2))
        p.drawLine(QPointF(N / 2 + r0 * math.cos(a), N / 2 + r0 * math.sin(a)), QPointF(N / 2 + r1 * math.cos(a), N / 2 + r1 * math.sin(a)))
    p.end(); img.save(str(out / "ticks.png"))
    # outer hex: broken into 6 segments with gaps
    img, p = canvas(N, N)
    for pen in glow_pen(p, c1, 4):
        p.setPen(pen)
        hx = hexagon(N / 2, N / 2, 150, math.pi / 6)
        for k in range(6):
            a, b = hx[k], hx[(k + 1) % 6]
            p.drawLine(QPointF(a.x() + (b.x() - a.x()) * 0.08, a.y() + (b.y() - a.y()) * 0.08),
                       QPointF(a.x() + (b.x() - a.x()) * 0.78, a.y() + (b.y() - a.y()) * 0.78))
    p.end(); img.save(str(out / "hex_outer.png"))
    # inner hex, second colour, with a notch
    img, p = canvas(N, N)
    for pen in glow_pen(p, c2, 3):
        p.setPen(pen)
        p.setBrush(Qt.NoBrush)
        p.drawPolygon(hexagon(N / 2, N / 2, 96))
    p.setBrush(QColor(c2)); p.setPen(Qt.NoPen)
    p.drawRect(QRectF(N / 2 + 96 - 6, N / 2 - 10, 12, 20))
    p.end(); img.save(str(out / "hex_inner.png"))
    # core: filled hex with a bright eye
    img, p = canvas(200, 200)
    p.setPen(QPen(alpha(c1, 0.2), 14)); p.setBrush(alpha(c1, 0.25)); p.drawPolygon(hexagon(100, 100, 56, math.pi / 6))
    p.setPen(QPen(QColor(c1), 3)); p.setBrush(alpha(c1, 0.35)); p.drawPolygon(hexagon(100, 100, 56, math.pi / 6))
    p.setPen(Qt.NoPen); p.setBrush(QColor(ink)); p.drawEllipse(QPointF(100, 100), 16, 16)
    p.setBrush(QColor(c1)); p.drawEllipse(QPointF(100, 100), 7, 7)
    p.end(); img.save(str(out / "core.png"))
    # pulse ring
    img, p = canvas(N, N)
    p.setPen(QPen(QColor(c1), 3)); p.setBrush(Qt.NoBrush); p.drawEllipse(QPointF(N / 2, N / 2), N / 2 - 6, N / 2 - 6)
    p.end(); img.save(str(out / "pulse.png"))
    # wordmark + glitch ghosts
    text_image("OVERCLOCK", "Chakra Petch", 84, c1, spacing=18).save(str(out / "wordmark.png"))
    text_image("OVERCLOCK", "Chakra Petch", 84, c4, spacing=18).save(str(out / "wordmark_a.png"))
    text_image("OVERCLOCK", "Chakra Petch", 84, c3, spacing=18).save(str(out / "wordmark_b.png"))
    text_image("ROAMSA  //  DESIGNED & BUILT BY K S PANKAJ", "JetBrains Mono", 18, pal["soft"], QFont.DemiBold, 2).save(str(out / "credit.png"))
    # corner brackets, one per corner (drawn, not rotated, so they stay crisp)
    for name, (hx, vy) in {"tl": (0, 0), "tr": (60, 0), "br": (60, 60), "bl": (0, 60)}.items():
        img, p = canvas(64, 64)
        p.setPen(Qt.NoPen); p.setBrush(QColor(c1))
        p.drawRect(QRectF(0, vy, 64, 4)); p.drawRect(QRectF(hx, 0, 4, 64))
        p.end(); img.save(str(out / f"corner_{name}.png"))
    # progress segments
    solid(14, 12, c1).save(str(out / "seg_on.png"))
    solid(14, 12, alpha(c1, 0.15).name(QColor.HexArgb)).save(str(out / "seg_off.png"))
    # password box + bullet
    img, p = canvas(560, 76)
    p.setBrush(alpha(pal["bg"], 0.9)); p.setPen(QPen(QColor(c1), 2))
    p.drawPolygon(QPolygonF([QPointF(16, 2), QPointF(558, 2), QPointF(558, 60), QPointF(542, 74), QPointF(2, 74), QPointF(2, 18)]))
    p.end(); img.save(str(out / "box.png"))
    solid(16, 16, c1).save(str(out / "bullet.png"))

    def rgb(c):
        q = QColor(c)
        return f"{q.redF():.3f}, {q.greenF():.3f}, {q.blueF():.3f}"
    script = (PLY_ROOT / "templates" / "overclock.script.in").read_text()
    for k, v in {"@NEON@": neon, "@BG@": rgb(pal["bg"]), "@NEON_RGB@": rgb(c1), "@INK_RGB@": rgb(ink), "@ALERT_RGB@": rgb(c4)}.items():
        script = script.replace(k, v)
    (out / f"roamsa-overclock-{neon}.script").write_text(script)
    (out / f"roamsa-overclock-{neon}.plymouth").write_text(
        "[Plymouth Theme]\n"
        f"Name=Roamsa OVERCLOCK ({neon.title()})\n"
        "Description=OVERCLOCK boot screen: hex reactor, glitch wordmark and a live boot feed — designed & built by K S Pankaj\n"
        "ModuleName=script\n\n[script]\n"
        f"ImageDir=/usr/share/plymouth/themes/roamsa-overclock-{neon}\n"
        f"ScriptFile=/usr/share/plymouth/themes/roamsa-overclock-{neon}/roamsa-overclock-{neon}.script\n")
    return out


GRUB_THEME = """# ┌──────────────────────────────────────────────────────────────────────────┐
# │  ROAMSA · OVERCLOCK boot menu (GRUB) · neon: {neon:<8}                     │
# │  designed & built by K S Pankaj · generated by tools/make-boot-assets.py │
# └──────────────────────────────────────────────────────────────────────────┘
title-text: ""
desktop-image: "background.png"
desktop-color: "{bg}"
terminal-font: "JetBrains Mono Regular 18"
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "0"

+ label {{
    left = 7.8%
    top = 21%
    text = "OVERCLOCK"
    font = "Chakra Petch Bold 56"
    color = "{c1}"
}}
+ label {{
    left = 8%
    top = 30%
    text = "SELECT BOOT TARGET //"
    font = "JetBrains Mono Regular 22"
    color = "{soft}"
}}

+ boot_menu {{
    left = 8%
    top = 37%
    width = 40%
    height = 41%
    item_font = "Chakra Petch Regular 24"
    item_color = "{ink}"
    selected_item_font = "Chakra Petch Bold 24"
    selected_item_color = "{c1}"
    item_height = 46
    item_padding = 18
    item_spacing = 8
    icon_width = 0
    icon_height = 0
    selected_item_pixmap_style = "select_*.png"
    scrollbar = false
}}

+ progress_bar {{
    id = "__timeout__"
    left = 8%
    top = 80%
    width = 40%
    height = 8
    fg_color = "{c1}"
    bg_color = "{faint}"
    border_color = "{faint}"
    text = ""
}}

+ label {{
    left = 8%
    top = 83%
    text = "↑ ↓ SELECT  //  ENTER BOOT  //  E EDIT"
    font = "JetBrains Mono Regular 18"
    color = "{soft}"
}}
+ label {{
    left = 8%
    top = 92%
    text = "ROAMSA // DESIGNED & BUILT BY K S PANKAJ"
    font = "JetBrains Mono Regular 18"
    color = "{c1}"
}}
"""


def grub_overclock(neon, pal):
    out = GRUB.parent / f"roamsa-overclock-{neon}"
    out.mkdir(parents=True, exist_ok=True)
    faint = QColor(pal["c1"]); faint.setAlphaF(1.0)
    faint = QColor.fromRgbF(faint.redF() * 0.25, faint.greenF() * 0.25, faint.blueF() * 0.25).name()
    (out / "theme.txt").write_text(GRUB_THEME.format(neon=neon, faint=faint, **pal))
    # selection bar: a faint neon fill with a bright left edge
    img, p = canvas(8, 44)
    p.fillRect(QRectF(0, 0, 8, 44), alpha(pal["c1"], 0.16)); p.end(); img.save(str(out / "select_c.png"))
    img, p = canvas(8, 44)
    p.fillRect(QRectF(0, 0, 8, 44), alpha(pal["c1"], 0.16)); p.fillRect(QRectF(0, 0, 4, 44), QColor(pal["c1"])); p.end(); img.save(str(out / "select_w.png"))
    img, p = canvas(8, 44)
    p.fillRect(QRectF(0, 0, 8, 44), alpha(pal["c1"], 0.16)); p.end(); img.save(str(out / "select_e.png"))


def main():
    app = QGuiApplication(sys.argv[:1])  # noqa: F841
    for f in (ROOT / "assets" / "fonts").glob("*.ttf"):
        QFontDatabase.addApplicationFont(str(f))
    PLY.mkdir(parents=True, exist_ok=True)
    GRUB.mkdir(parents=True, exist_ok=True)

    shape("square", RED).save(str(PLY / "square.png"))
    shape("circle", YELLOW).save(str(PLY / "circle.png"))
    shape("triangle", BLUE).save(str(PLY / "triangle.png"))
    text_image("ROAMSA", "Bungee", 96, INK, spacing=6).save(str(PLY / "wordmark.png"))
    text_image("DESIGNED & BUILT BY K S PANKAJ", "Jost", 22, "#55544F", QFont.DemiBold, 3).save(str(PLY / "credit.png"))
    solid(4, 4, INK).save(str(PLY / "ink.png"))
    solid(4, 4, "#D9D5CC").save(str(PLY / "track.png"))
    solid(4, 4, RED).save(str(PLY / "red.png"))
    # password box
    box, p = canvas(560, 90)
    p.fillRect(QRectF(8, 8, 552, 82), QColor(INK))
    p.setBrush(QColor("#FFFFFF"))
    p.setPen(QPen(QColor(INK), 6))
    p.drawRect(QRectF(3, 3, 549, 77))
    p.end()
    box.save(str(PLY / "box.png"))
    shape("circle", RED, 26, 3, 0).save(str(PLY / "bullet.png"))

    # GRUB: selection bar pieces + small shapes for the menu
    for name, col in (("select_c", YELLOW), ("select_w", YELLOW), ("select_e", YELLOW)):
        solid(8, 44, col).save(str(GRUB / f"{name}.png"))
    for neon, pal in NEONS.items():
        overclock(neon, pal)
        grub_overclock(neon, pal)
    # the GRUB backgrounds are QML scenes:
    #   python3 tools/preview/render.py tools/preview/scenes/GrubBackground.qml \
    #       boot/grub/roamsa-overclock-ice/background.png --skin overclock --neon ice
    print("boot assets written to", PLY, "the three OVERCLOCK neons, and", GRUB)


if __name__ == "__main__":
    main()
