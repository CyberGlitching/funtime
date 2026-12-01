#!/usr/bin/env zsh
# Theatrical only — no real tc/netem. Just a dramatic pause + message.
emulate -L zsh
print -n -P "%F{yellow}the box sits on your network cable"
for i in {1..4}; do print -n " ."; sleep 0.4; done
print -P "%f"
print -P "%F{green}...and hops off. Latency normal. That was free of charge.%f"
exit 0
