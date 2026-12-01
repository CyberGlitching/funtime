#!/usr/bin/env bash
phrases=(
 "ALWAYS WATCHES" "NO EYES" "DON'T LOOK" "IT FOLLOWS" "CAN'T RUN"
 "BEHIND YOU" "LEAVE NOW" "HELP ME" "DON'T RUN IT SEES" "NO NO NO NO"
 "STILL HERE" "YOU LEFT A DOOR OPEN" "IT REMEMBERS YOU" "GO BACK"
)
msg="${phrases[$((RANDOM % ${#phrases[@]}))]}"

command -v xfconf-query >/dev/null || exit 0

img=/tmp/haunt_slender.png
if command -v convert >/dev/null; then
    convert -size 1920x1080 xc:black -fill '#cfcfcf' -gravity center \
        -pointsize $((RANDOM % 60 + 110)) -annotate $((RANDOM % 11 - 5)) "$msg" \
        -blur 0x0.6 "$img" 2>/dev/null
fi

props="$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/last-image$')"
if [[ -z "$props" ]]; then
    mons="$(xrandr 2>/dev/null | awk '/ connected/{print $1}')"
    [[ -z "$mons" ]] && mons="monitor0"
    for m in $mons; do
        p="/backdrop/screen0/monitor${m}/workspace0/last-image"
        xfconf-query -c xfce4-desktop -p "$p" -n -t string -s "${img:-/root/none}" 2>/dev/null
        props+="$p"$'\n'
    done
fi

orig="$HOME/.haunt_wallpaper_orig"
if [[ ! -f "$orig" ]]; then
    first="$(head -1 <<< "$props")"
    cur="$(xfconf-query -c xfce4-desktop -p "$first" 2>/dev/null)"
    [[ -n "$cur" ]] && printf '%s\n' "$cur" > "$orig"
fi

while IFS= read -r p; do
    [[ -z "$p" ]] && continue
    [[ -f "$img" ]] && xfconf-query -c xfce4-desktop -p "$p" -s "$img" 2>/dev/null
    xfconf-query -c xfce4-desktop -p "${p/last-image/image-style}" -s 5 2>/dev/null
    xfconf-query -c xfce4-desktop -p "${p/last-image/image-show}" -s true 2>/dev/null
done <<< "$props"

xfdesktop --reload 2>/dev/null
exit 0
