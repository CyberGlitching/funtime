#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}clear: permission denied.%f %F{242}The box remembers everything.%f"
sleep 0.8
print -P "%F{green}(it doesn't, really. your scrollback is safe.)%f"
exit 0
