#!/usr/bin/env python3
"""Draw the PNG pieces for the Roamsa boot animation (Plymouth) and GRUB menu.

    python3 tools/make-boot-assets.py

Shapes, wordmark and credit line are drawn with Qt (PySide6), so they use the
exact Roamsa colours and fonts. Re-run after changing the palette.
"""
import os
import sys
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
from PySide6.QtCore import Qt, QPointF, QRectF                       # noqa: E402
from PySide6.QtGui import (QGuiApplication, QImage, QPainter, QColor, QPen,  # noqa: E402
                           QPolygonF, QFont, QFontDatabase, QFontMetrics)

ROOT = Path(__file__).resolve().parents[1]
PLY = ROOT / "boot" / "plymouth" / "roamsa"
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
    print("boot assets written to", PLY, "and", GRUB)


if __name__ == "__main__":
    main()
