#!/usr/bin/env bash
# A small fake home folder for rendering Roamsa Files in the preview.
set -euo pipefail
H=/tmp/roamsa-home
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
rm -rf "$H"
mkdir -p "$H"/{Desktop,Documents,Downloads,Pictures,Music,Videos,Projects/ubuntu-crazy,.config,.local/share/Trash/files}
for f in "$ROOT"/docs/shots/overclock-*.png; do cp "$f" "$H/Pictures/"; done
cp "$ROOT"/docs/shots/overclock-hud-toxic.png "$H/hud-toxic.png"
cp "$ROOT"/docs/shots/overclock-wallpapers-ice.png "$H/wallpaper-ice.png"
cp "$ROOT"/README.md "$H/notes.md"
cp "$ROOT"/shell/scripts/sentinel.py "$H/sentinel.py"
printf 'name,score\npank,99\n' > "$H/Documents/marks.csv"
head -c 2400000 /dev/urandom > "$H/Downloads/ubuntu-26.04.1-desktop-amd64.iso"
head -c 340000 /dev/urandom > "$H/Downloads/resume-final.pdf"
head -c 5100000 /dev/urandom > "$H/Music/lofi-coding-mix.mp3"
head -c 81000000 /dev/urandom > "$H/Videos/hackathon-demo.mp4"
head -c 120000 /dev/urandom > "$H/project-backup.tar.gz"
touch "$H/.bashrc" "$H/todo.txt"
echo "$H"
