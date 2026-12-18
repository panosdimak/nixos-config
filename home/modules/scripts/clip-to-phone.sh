# KDE Connect's clipboard sync is text-only on Android, so an image on the
# clipboard goes over Share instead and lands in the phone's Downloads.

app="Clip to phone"

dev=$(kdeconnect-cli -a --id-only | head -n1)
if [ -z "$dev" ]; then
  notify-send -a "$app" -u critical "No phone reachable"
  exit 1
fi

types=$(wl-paste --list-types 2>/dev/null || true)
if grep -qx image/png <<<"$types"; then
  type=image/png
else
  type=$(grep -m1 '^image/' <<<"$types" || true)
fi

if [ -z "$type" ]; then
  kdeconnect-cli -d "$dev" --send-clipboard
  notify-send -a "$app" "Clipboard sent"
  exit
fi

# The transfer reads the file after kdeconnect-cli returns, so keep it around
# and sweep old ones on later runs instead.
dir="${XDG_CACHE_HOME:-$HOME/.cache}/clip-to-phone"
mkdir -p "$dir"
find "$dir" -type f -mmin +1440 -delete

f="$dir/clip-$(date +%Y%m%d-%H%M%S).${type#image/}"
wl-paste -t "$type" >"$f"
kdeconnect-cli -d "$dev" --share "$f"
notify-send -a "$app" -i "$f" "Image sent" "$(basename "$f")"
