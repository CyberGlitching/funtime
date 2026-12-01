#!/usr/bin/env bash
phrases=(
 "ALWAYS WATCHES" "NO EYES" "DON'T LOOK" "IT FOLLOWS" "CAN'T RUN"
 "BEHIND YOU" "LEAVE NOW" "HELP ME" "DON'T RUN IT SEES" "NO NO NO NO"
 "STILL HERE" "YOU LEFT A DOOR OPEN" "IT REMEMBERS YOU" "GO BACK"
)
msg="${phrases[$((RANDOM % ${#phrases[@]}))]}"

command -v xfconf-query >/dev/null || exit 0

img=/tmp/haunt_slender.png
ok=0
if command -v convert >/dev/null; then
    convert -size 2560x1440 xc:black -fill '#d0d0d0' -gravity center \
        -pointsize $((RANDOM % 50 + 120)) -annotate 0 "$msg" "$img" 2>/dev/null \
        && [[ -s "$img" ]] && ok=1
fi

mapfile -t styles < <(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/image-style$')
(( ${#styles[@]} )) || exit 0

orig="$HOME/.haunt_wallpaper_orig"
if [[ ! -f "$orig" ]]; then
    b="${styles[0]%/image-style}"
    cur="$(xfconf-query -c xfce4-desktop -p "$b/last-image" 2>/dev/null)"
    [[ -z "$cur" ]] && cur="$(xfconf-query -c xfce4-desktop -p "$b/image-path" 2>/dev/null)"
    [[ -n "$cur" ]] && printf '%s\n' "$cur" > "$orig"
fi

for s in "${styles[@]}"; do
    b="${s%/image-style}"
    if (( ok )); then
        xfconf-query -c xfce4-desktop -p "$b/last-image" -s "$img" 2>/dev/null \
            || xfconf-query -c xfce4-desktop -p "$b/last-image" -n -t string -s "$img" 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$b/image-path" -s "$img" 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$b/last-single-image" -s "$img" 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$b/image-style" -s 5 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$b/image-show" -s true 2>/dev/null
    else
        xfconf-query -c xfce4-desktop -p "$b/image-show" -s false 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$b/color-style" -s 0 2>/dev/null
    fi
done

xfdesktop --reload 2>/dev/null
exit 0
