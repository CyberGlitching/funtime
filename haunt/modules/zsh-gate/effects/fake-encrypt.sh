#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}%B!! YOUR FILES HAVE BEEN ENCRYPTED BY THE BOX !!%b%f"
for f in documents photos secrets.kdbx taxes.pdf; do
    print -n "  encrypting $f"; sleep 0.3; print -P "  %F{red}[locked]%f"
done
print -P "%F{yellow}Send 3 flags to recover. Countdown: 3..2..1..%f"; sleep 1
print -P "%F{green}Just kidding. Nothing was touched. The box giggles.%f"
exit 0
