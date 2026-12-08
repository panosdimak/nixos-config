# yt-ts <url> [lang]: copy a video transcript. json3 since VTT auto-captions repeat lines

url=${1:?usage: yt-ts <url> [lang]}
lang=${2:-en}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# YouTube wants a sign-in over VPN; logged in only in the "google" container
cookies=${YT_TS_COOKIES-firefox:$HOME/.zen::google}
cookie_args=()
[[ -n $cookies ]] && cookie_args=(--cookies-from-browser "$cookies")

fetch() {
  yt-dlp --quiet --no-warnings --no-playlist --skip-download "${cookie_args[@]}" "$@" \
    --sub-langs "$lang,$lang-orig,$lang-[A-Z][A-Z]" --sub-format json3 \
    -o "$tmp/%(id)s.%(ext)s" "$url"
}

shopt -s nullglob
fetch --write-subs
files=("$tmp"/*.json3)
if ((${#files[@]} == 0)); then
  fetch --write-auto-subs
  files=("$tmp"/*.json3)
fi
if ((${#files[@]} == 0)); then
  echo "yt-ts: no '$lang' subtitles for $url" >&2
  exit 1
fi

text=$(jq -r '[.events[]?.segs[]?.utf8] | join("")' "${files[0]}" | tr -s ' \n' ' ' | sed 's/^ //; s/ $//')
printf '%s' "$text" | wl-copy
echo "yt-ts: copied $(wc -w <<<"$text") words" >&2
