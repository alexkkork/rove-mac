# Rove (macOS)

A Roblox script executor for macOS, Apple Silicon. Ships as a single drop-in
`libmimalloc.3.dylib` (a from-source mimalloc v3.1.6 with Rove folded into the
same image) that replaces Roblox's bundled allocator, so there is no separate
injected library.

**Requirements**
- Apple Silicon Mac (M1/M2/M3/M4), arm64
- macOS
- Pinned to **Roblox 0.751.0.7511587** — the installer downloads that exact
  build from Roblox's CDN so the offsets match. (Nothing Roblox-owned is bundled
  in this repo.)

## Install

```bash
git clone <this repo>
cd rove-mac
./install.sh
```

The installer stops Roblox, fetches the pinned arm64 build from
`setup.rbxcdn.com`, swaps in `libmimalloc.3.dylib`, and ad-hoc signs the app.

## Run

```bash
open -a Roblox          # launch, log in, join any game
python3 send.py script.lua
echo 'print("hi")' | python3 send.py -
```

`print` / `warn` / `error` output shows up in the newest log under
`~/Library/Logs/Roblox/`.

Rove listens on `127.0.0.1`, first free port in **7243–7248** (loopback only).

## Uninstall / revert

Delete `/Applications/Roblox.app` and reinstall Roblox normally from
roblox.com, or just run Roblox's own updater.

---

Client-side tooling for authorized use on your own account. Pinned to one Roblox
version; a Roblox update will break it until rebuilt against new offsets.
