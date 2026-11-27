#!/bin/bash
# Cài HoangTungSync cho Mac bằng một lệnh (không cần App Store):
#   curl -fsSL https://tungnb.github.io/hoangtungsync/cai-dat.sh | bash
# Tải bản mới nhất từ GitHub, kiểm mã SHA-256, chép vào /Applications rồi mở. Chạy lại lệnh này để cập nhật.
set -e
REL=https://github.com/tungnb/hoangtungsync/releases/latest/download
DEST=${HTS_DEST:-/Applications}
[ -w "$DEST" ] || DEST=~/Applications
mkdir -p "$DEST"
T=$(mktemp -d)
trap 'hdiutil detach "$T/m" >/dev/null 2>&1; rm -rf "$T"' EXIT
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ] || { echo "Cần macOS 14 trở lên."; exit 1; }
echo "Đang tải HoangTungSync…"
curl -fL --progress-bar "$REL/HoangTungSync.dmg" -o "$T/HoangTungSync.dmg"
curl -fsSL "$REL/HoangTungSync.dmg.sha256" -o "$T/sum"
[ "$(shasum -a 256 "$T/HoangTungSync.dmg" | awk '{print $1}')" = "$(awk '{print $1}' "$T/sum")" ] || {
  echo "Tệp tải về không khớp mã kiểm tra, dừng lại. Hãy thử lại."; exit 1; }
mkdir "$T/m"
hdiutil attach -nobrowse -readonly -mountpoint "$T/m" "$T/HoangTungSync.dmg" >/dev/null
if [ -z "$HTS_DEST" ]; then
  osascript -e 'quit app "HoangTungSync"' >/dev/null 2>&1 || true
  sleep 1
fi
rm -rf "$DEST/HoangTungSync.app"
cp -R "$T/m/HoangTungSync.app" "$DEST/"
xattr -dr com.apple.quarantine "$DEST/HoangTungSync.app" 2>/dev/null || true
codesign --verify --strict "$DEST/HoangTungSync.app"
echo "Đã cài vào $DEST/HoangTungSync.app"
if [ -z "$HTS_DEST" ]; then
  open "$DEST/HoangTungSync.app"
  echo "Biểu tượng hai mũi tên đã hiện trên thanh menu. Bấm vào đó → Ghép nối điện thoại… để bắt đầu."
fi
