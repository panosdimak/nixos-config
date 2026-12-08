# Terminal paste can't carry images: upload to the desktop, copy the path instead

export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-$XDG_RUNTIME_DIR/gcr/ssh}"

if ! wl-paste --list-types | grep -qx image/png; then
  notify-send -a "Clip to desktop" "No image on the clipboard"
  exit 1
fi

f="/tmp/clip-$(date +%Y%m%d-%H%M%S).png"
if wl-paste -t image/png | ssh -o BatchMode=yes -o ConnectTimeout=5 desktop "cat > $f"; then
  printf '%s' "$f" | wl-copy
  notify-send -a "Clip to desktop" "Uploaded, path copied" "$f"
else
  notify-send -a "Clip to desktop" -u critical "Upload failed"
  exit 1
fi
