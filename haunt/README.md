# haunt — personal notes

My modular "haunted box" framework for Kali. A manager (`haunt.sh`) stages
mischief **modules** and installs them as persistent systemd services or login
hooks. Everything installs into the system so it **survives reboots and deleting
this repo**. One command (`panic`) rips it all out and restores the box.

> Authorized use only — this is for my own machine / lab. It intercepts DNS/TLS
> and edits system files. The `panic` command is the always-available undo.

---

## Quick start

```bash
chmod +x haunt.sh modules/*/module.sh modules/zsh-gate/games/*.sh modules/zsh-gate/reward.sh

sudo ./haunt.sh list                 # catalog + chaos level + staged?
sudo ./haunt.sh stage zsh-gate       # arm modules
sudo ./haunt.sh stage dns-redirect
sudo ./haunt.sh apply                # install+enable staged, remove un-staged
sudo ./haunt.sh status
sudo haunt panic                     # <-- nuke everything, restore (works even if repo is gone)
```

After `apply`, the manager is installed to `/usr/local/sbin/haunt`, so I can run
`sudo haunt ...` from anywhere — even after deleting this folder.

## Commands

| cmd | does |
|-----|------|
| `list` | show all modules, chaos rating, staged state |
| `stage <m>` / `unstage <m>` | arm / disarm a module (edits `state/staged.list`) |
| `apply` | make reality match the staged set (install+enable staged, uninstall the rest) |
| `status` | per-module running/installed state |
| `panic` | uninstall **everything**, restore DNS/trust/services, clear staging |

## Persistence model (survives reboot + repo deletion)

- `apply` copies `modules/` → `/usr/local/lib/haunt/modules/` and installs
  `haunt` → `/usr/local/sbin/`. Nothing live depends on this repo afterward.
- **service** modules (`TYPE=service`) write a `haunt-*.service` unit and
  `systemctl enable --now` it → comes back every boot, tears down on shutdown.
- **hook** modules (`TYPE=hook`) edit a system file (e.g. `/etc/zsh/zshrc`) inside
  marker fences `# >>> haunt ... >>>` so uninstall removes exactly its block.
- To fully remove: `sudo haunt panic` (or `unstage` + `apply`).

## Reward system

Beating any login game drops a flag into `~/ctfFlag.txt`
(`flag{box_bested_via_<game>_<rand>}`). Wired in `zsh-gate/gate.sh` on win via
`reward.sh` — so surviving the haunt is actually worth something.

## zsh-gate = the chaos engine

One hook in `/etc/zsh/zshrc` sources `gate.sh`, which rolls dice and, on a hit,
fires **one random item** from the pool (`games/` + `effects/`).

- **Triggers:** `1/HAUNT_START_ODDS` on shell startup (default **1/250**) and
  `1/HAUNT_CMD_ODDS` after every command via a `precmd` hook (default **1/400**).
  Tune live: `export HAUNT_START_ODDS=10 HAUNT_CMD_ODDS=10`.
- **Fail-open:** the hook line is `[[ -o interactive ]] && [[ -r gate.sh ]] && source`.
  Broken/missing engine = normal shell. Effects run in an isolated subshell, so a
  buggy effect can't harm your shell. Only *losing a game* ends the shell (reopen re-rolls).
- **Pool:**
  - `games/*.sh` — gate you. exit `0` = pass (+ `reward.sh` drops a flag), exit `1` = shell exits.
  - `effects/*.sh` — one-shot gags. Run in a subshell, exit code ignored, never block.
- **Add one:** drop a `.sh` in `games/` or `effects/`, re-`apply`. That's it.
- **Fire log:** every trigger appends to `/tmp/haunt-fired.log` (name + timestamp).
- **Test:** `zsh modules/zsh-gate/effects/fake-panic.sh`, or force constant chaos:
  `export HAUNT_SKIP= HAUNT_START_ODDS=1 HAUNT_CMD_ODDS=1 && zsh`.
- `HAUNT_SKIP=1` → bypass entirely (used internally so effects/games can't recurse).

Effects run in a **non-interactive subshell** (no access to your live shell), so
"session-persistent" ideas (rainbow-prompt, backwards-day) are implemented as
**one-shot** theatrical versions. System-level ideas (hosts-prank, captive-portal,
lag-gremlin) are **theatrical only** — they print the gag but touch nothing. Say
the word if you want a "real" persistent version of any of those as its own service module.

## Writing a module

```
modules/<name>/
├── meta         # NAME= DESC= CHAOS=1..10 TYPE=service|hook
└── module.sh    # subcommands: install, uninstall, status  (+ start/stop if service)
```
`module.sh install` sets up + enables; `uninstall` tears down + restores. The
manager just dispatches to these for staged/un-staged modules.

---

## Module catalog — all built

Everything below the two real modules lives in `zsh-gate/` as pool items fired
at random by the chaos engine (1/250 startup, 1/400 per command).

### Real modules
- [x] **dns-redirect** (service) — every domain 302s to a target; HTTPS via local CA.
- [x] **zsh-gate** (hook) — the chaos engine: random pool fire + game gate + flag rewards.
- [x] **poltergeist** (hook) — background daemon (XFCE autostart, runs in the GUI
  session) that fires a random ambient scare every HAUNT_POLTER_MIN..MAX seconds
  (default 180-480) with NO terminal needed: `ambient/` = wallpaper (Slender text),
  notify (desktop notification), popup (zenity/xmessage), sound, flicker. Logs to
  `/tmp/haunt-poltergeist.log`. Starts at next desktop login; uninstall restores wallpaper.
  Tune cadence: edit the autostart or `export HAUNT_POLTER_MIN=30 HAUNT_POLTER_MAX=90`.

### Games (`zsh-gate/games/` — win = flag, lose = shell exits)
- [x] **rps** — rock-paper-scissors, best of 3.
- [x] **number-guess** — find 1-100 in 7 tries.
- [x] **trivia** — one terminal-trivia question.
- [x] **reaction** — hit ENTER under 600ms.
- [x] **boss-fight** — 3 mixed trials (math/memory/reverse). Hard. Big flag.

### Effects (`zsh-gate/effects/` — one-shot gags, isolated, never block)
Login theater: [x] fake-panic · [x] motd-oracle · [x] fortune-curse · [x] backwards-day
· [x] hal9000 · [x] slow-boot-theater · [x] fake-sudo · [x] login-toll
Mischief: [x] typo-gremlin · [x] echo-ghost · [x] ls-liar · [x] clear-denied
· [x] history-haunt · [x] rainbow-prompt · [x] cd-quips
Fake-scary (jokes, zero harm): [x] fake-encrypt · [x] fake-update · [x] self-destruct · [x] fake-format
Visual/audio: [x] matrix-rain · [x] glitch-banner · [x] beep-ghost · [x] ascii-weather
Network (theatrical only): [x] hosts-prank · [x] captive-portal · [x] lag-gremlin
Reward/CTF (beneficial): [x] flag-drop (hides a real flag under `~`) · [x] oracle-hint
· [x] achievement (stats + `~/.haunt_achievements`)
Time-flavored: [x] midnight-whisper
Desktop (XFCE): [x] wallpaper-roulette — swaps wallpaper to a black Slender-style
ominous phrase, then restores your original after ~12s. Needs ImageMagick
(`convert`) for text; falls back to a solid black desktop, then to a terminal
message if there's no GUI session.

### Optional packages (effects degrade gracefully without them)
`sudo apt install -y cowsay fortune-mod cmatrix` — enables richer fortune-curse,
matrix-rain. Everything works without them (ascii/text fallback).

### Not built (say the word)
- [ ] Real persistent versions of hosts-prank / captive-portal / lag-gremlin as
  their own service modules (the pool versions are theatrical).
- [ ] **daily-flag / hourly-fortune** as real systemd *timers* (folded into the
  random pool instead, per the "don't spam the lab" rule).

---

## Files
```
haunt.sh                     manager
state/staged.list            which modules are armed
modules/dns-redirect/        service module (DNS+TLS redirect)
modules/zsh-gate/            hook module (chaos engine)
  gate.sh                    sourced per shell; startup + precmd rolls, random fire
  reward.sh                  drops ctfFlag.txt on a win
  games/*.sh                 rps, number-guess, trivia, reaction, boss-fight
  effects/*.sh               ~30 one-shot gags (fired at random)
```

Runtime files: `/tmp/haunt-fired.log` (what fired, when), `~/ctfFlag.txt`
(flags from wins), `~/.haunt_achievements` (achievement effect log).
