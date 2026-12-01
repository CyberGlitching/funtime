#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}Formatting /dev/sda ... this cannot be undone%f"
for p in 10 30 55 78 91 99; do print -n "\r  ${p}% complete"; sleep 0.35; done
sleep 0.5
print "\r  format aborted at 99% "
print -P "%F{green}Phew. The box's hand slipped off the keyboard. Nothing erased.%f"
exit 0
