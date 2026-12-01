#!/usr/bin/env zsh
emulate -L zsh

phrases=(
 "ALWAYS WATCHES" "NO EYES" "DON'T LOOK" "IT FOLLOWS" "CAN'T RUN"
 "BEHIND YOU" "LEAVE NOW" "HELP ME" "DON'T RUN IT SEES" "NO NO NO NO"
 "STILL HERE" "YOU LEFT A DOOR OPEN" "IT REMEMBERS YOU" "GO BACK"
)
msg=${phrases[$((RANDOM%${#phrases}+1))]}

if ! command -v xfconf-query >/dev/null; then
    print -P "%F{red}$msg%f"
    exit 0
fi

img=/tmp/haunt_slender.png
if command -v convert >/dev/null; then
    convert -size 1920x1080 xc:black -fill '#cfcfcf' -gravity center \
        -pointsize $((RANDOM%60+110)) -annotate $((RANDOM%11-5)) "$msg" \
        -blur 0x0.6 "$img" 2>/dev/null
fi

props=(${(f)"$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/last-image$')"})
if (( ${#props} == 0 )); then
    mons=(${(f)"$(xrandr 2>/dev/null | awk '/ connected/{print $1}')"})
    (( ${#mons} )) || mons=(monitor0)
    for m in $mons; do
        p="/backdrop/screen0/monitor${m}/workspace0/last-image"
        xfconf-query -c xfce4-desktop -p "$p" -n -t string -s "${img:-/root/none}" 2>/dev/null
        props+=("$p")
    done
fi

orig_file="$HOME/.haunt_wallpaper_orig"
if [[ ! -f $orig_file ]]; then
    cur=$(xfconf-query -c xfce4-desktop -p ${props[1]} 2>/dev/null)
    [[ -n $cur ]] && print -r -- "$cur" > "$orig_file"
fi

for p in $props; do
    [[ -f $img ]] && xfconf-query -c xfce4-desktop -p "$p" -s "$img" 2>/dev/null
    xfconf-query -c xfce4-desktop -p "${p/last-image/image-style}" -s 5 2>/dev/null
    xfconf-query -c xfce4-desktop -p "${p/last-image/image-show}" -s true 2>/dev/null
done
xfdesktop --reload 2>/dev/null

print -P "%F{red}$msg%f"
exit 0
