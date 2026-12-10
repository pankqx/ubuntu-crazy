#!/usr/bin/env python3
"""Render a Roamsa QML scene to a PNG without a running desktop.

Real components and modules are used as-is. Quickshell-only pieces (services,
windows, Settings) are swapped for the mocks in tools/preview/mocks and the
stubs in tools/preview/stubs, so the pictures show exactly what the shell
draws, fed with sample data.

    python3 tools/preview/render.py scenes/Gallery.qml out.png --size 1400x900
    python3 tools/preview/render.py scenes/Desktop.qml out.png --dark --palette albers

Needs PySide6 (pip install PySide6).
"""
import argparse
import os
import re
import shutil
import sys
import tempfile
import time
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
os.environ.setdefault("QT_QUICK_BACKEND", "software")

from PySide6.QtCore import QUrl, QTimer, QEventLoop          # noqa: E402
from PySide6.QtGui import QGuiApplication, QFontDatabase     # noqa: E402
from PySide6.QtQuick import QQuickView                       # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
SHELL = ROOT / "shell"
PREVIEW = ROOT / "tools" / "preview"


def write_module(dest: Path, name: str, files: list[Path]):
    dest.mkdir(parents=True, exist_ok=True)
    lines = [f"module {name}"]
    for f in files:
        shutil.copy(f, dest / f.name)
        text = f.read_text()
        kind = "singleton " if re.search(r"^\s*pragma\s+Singleton", text, re.M) else ""
        lines.append(f"{kind}{f.stem} {f.name}")
    (dest / "qmldir").write_text("\n".join(lines) + "\n")


def build_imports(tmp: Path, dark: bool, palette: str, motion: str, skin: str = "overclock", neon: str = "ice"):
    # Quickshell stubs
    for sub in sorted((PREVIEW / "stubs").rglob("qmldir")):
        rel = sub.parent.relative_to(PREVIEW / "stubs")
        shutil.copytree(sub.parent, tmp / rel, dirs_exist_ok=True)

    mocks = PREVIEW / "mocks"
    # qs.<dir> modules: real files, overridden by mocks of the same name
    dirs = {p.parent for p in SHELL.rglob("*.qml")} | {p.parent for p in mocks.rglob("*.qml")}
    modules = {}
    for d in dirs:
        base = SHELL if SHELL in d.parents or d == SHELL else mocks
        rel = d.relative_to(base)
        if str(rel) == ".":
            continue
        modules.setdefault(str(rel), {})
    for rel in modules:
        files = {}
        real = SHELL / rel
        if real.is_dir():
            for f in real.glob("*.qml"):
                files[f.name] = f
        mock = mocks / rel
        if mock.is_dir():
            for f in mock.glob("*.qml"):
                files[f.name] = f
        dest = tmp / "qs" / rel
        write_module(dest, "qs." + rel.replace(os.sep, "."), sorted(files.values()))

    # shell assets (scanline tile etc.) next to the qs modules, like in the real tree
    shutil.copytree(SHELL / "assets", tmp / "qs" / "assets", dirs_exist_ok=True)

    # bake the requested look into the mock Settings
    s = tmp / "qs" / "config" / "Settings.qml"
    text = s.read_text()
    text = re.sub(r'property bool dark: \w+', f'property bool dark: {"true" if dark else "false"}', text)
    text = re.sub(r'property string palette: "\w+"', f'property string palette: "{palette}"', text)
    text = re.sub(r'property string motion: "\w+"', f'property string motion: "{motion}"', text)
    text = re.sub(r'property string skin: "\w+"', f'property string skin: "{skin}"', text)
    text = re.sub(r'property string neon: "\w+"', f'property string neon: "{neon}"', text)
    s.write_text(text)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("scene")
    ap.add_argument("out")
    ap.add_argument("--size", default="1400x900")
    ap.add_argument("--dark", action="store_true")
    ap.add_argument("--palette", default="primary")
    ap.add_argument("--skin", default="overclock")
    ap.add_argument("--neon", default="ice")
    ap.add_argument("--motion", default="play")
    ap.add_argument("--wait", type=int, default=1600, help="ms to let animations settle")
    args = ap.parse_args()

    w, h = (int(v) for v in args.size.split("x"))
    app = QGuiApplication(sys.argv[:1])
    for font in sorted((ROOT / "assets" / "fonts").glob("*.ttf")):
        QFontDatabase.addApplicationFont(str(font))

    tmp = Path(tempfile.mkdtemp(prefix="roamsa-preview-"))
    build_imports(tmp, args.dark, args.palette, args.motion, args.skin, args.neon)

    view = QQuickView()
    view.engine().addImportPath(str(tmp))
    errors = []
    view.engine().warnings.connect(lambda ws: errors.extend(str(x.toString()) for x in ws))
    scene = Path(args.scene)
    if not scene.is_absolute():
        scene = (PREVIEW / "scenes" / scene) if not scene.exists() else scene.resolve()
    view.setResizeMode(QQuickView.SizeRootObjectToView)
    view.resize(w, h)
    view.setSource(QUrl.fromLocalFile(str(scene)))
    if view.status() == QQuickView.Error:
        for e in view.errors():
            print("QML ERROR:", e.toString(), file=sys.stderr)
        sys.exit(1)
    view.show()

    loop = QEventLoop()
    QTimer.singleShot(args.wait, loop.quit)
    loop.exec()

    img = view.grabWindow()
    img.save(args.out)
    for e in errors:
        print("QML WARNING:", e, file=sys.stderr)
    print(f"saved {args.out} ({w}x{h})")
    shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
