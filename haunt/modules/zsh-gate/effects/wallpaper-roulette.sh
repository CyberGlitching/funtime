#!/usr/bin/env zsh
emulate -L zsh

phrases=(
 "ALWAYS WATCHES" "NO EYES" "DON'T LOOK" "IT FOLLOWS" "CAN'T RUN"
 "BEHIND YOU" "LEAVE NOW" "HELP ME" "DON'T RUN IT SEES" "NO NO NO NO"
 "STILL HERE" "YOU LEFT A DOOR OPEN" "IT REMEMBERS YOU" "GO BACK"
)
msg=${phrases[$((RANDOM%${#phrases}+1))]}

if [[ -z ${DISPLAY:-} && -z ${DBUS_SESSION_BUS_ADDRESS:-} ]] || ! command -v xfconf-query >/dev/null; then
    print -P "%F{red}$msg%f"
    exit 0
fi

props=(${(f)"$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E 'last-image$')"})
(( ${#props} )) || { print -P "%F{red}$msg%f"; exit 0; }

orig_file="$HOME/.haunt_wallpaper_orig"
if [[ ! -f $orig_file ]]; then
    orig=$(xfconf-query -c xfce4-desktop -p ${props[1]} 2>/dev/null)
    [[ -n $orig ]] && print -r -- "$orig" > "$orig_file"
fi

img=/tmp/haunt_slender.png
if command -v convert >/dev/null; then
    convert -size 1920x1080 xc:black -fill '#cfcfcf' -gravity center \
        -pointsize $((RANDOM%60+110)) -annotate $((RANDOM%11-5)) "$msg" \
        -blur 0x0.6 "$img" 2>/dev/null
fi

for p in $props; do
    s=${p/last-image/image-style}
    if [[ -f $img ]]; then
        xfconf-query -c xfce4-desktop -p "$p" -s "$img" 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$s" -s 5 2>/dev/null
    else
        c=${p/last-image/color-style}
        r=${p/last-image/rgba1}
        xfconf-query -c xfce4-desktop -p "$s" -s 0 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$c" -s 0 2>/dev/null
        xfconf-query -c xfce4-desktop -p "$r" -t double -t double -t double -t double -s 0 -s 0 -s 0 -s 1 2>/dev/null
    fi
done

print -P "%F{red}$msg%f"
exit 0
