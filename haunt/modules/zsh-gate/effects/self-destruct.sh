#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}%BSELF-DESTRUCT SEQUENCE INITIATED%b%f"
for n in 5 4 3 2 1; do print -n "\r  detonation in $n "; sleep 0.6; done
print "\r  detonation in 0 "
sleep 0.4
print -P "%F{green}...sequence defused. The box was bluffing.%f"
exit 0
