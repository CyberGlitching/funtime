#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
[[ $EUID -eq 0 ]] || exec sudo -E "$0" "$@"

echo "[*] Installing dependencies..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y zsh dnsmasq libnss3-tools python3-cryptography openssl \
    imagemagick cowsay fortune-mod cmatrix curl \
    libnotify-bin zenity x11-xserver-utils

echo "[*] Marking scripts executable..."
chmod +x "$HERE/haunt.sh" \
    "$HERE"/modules/*/module.sh \
    "$HERE"/modules/zsh-gate/*.sh \
    "$HERE"/modules/zsh-gate/games/*.sh \
    "$HERE"/modules/zsh-gate/effects/*.sh 2>/dev/null || true

echo "[*] Staging all modules..."
for d in "$HERE"/modules/*/; do
    m="$(basename "$d")"
    "$HERE/haunt.sh" stage "$m"
done

echo "[*] Applying..."
"$HERE/haunt.sh" apply

echo
echo "[*] Done. Manage with:  sudo haunt {list|status|panic}"
echo "[*] Open a NEW zsh shell to arm the chaos engine."
