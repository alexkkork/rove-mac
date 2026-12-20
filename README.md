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

One line in Terminal — nothing to download first:

```bash
curl -fsSL https://raw.githubusercontent.com/alexkkork/rove-mac/main/install.sh | bash
```

It installs the pinned Roblox build, swaps in Rove, and ad-hoc signs it.

<details>
<summary>Prefer to clone?</summary>

```bash
git clone https://github.com/alexkkork/rove-mac
cd rove-mac
./install.sh
```
</details>

## Use

1. `open -a Roblox`, log in, join any game.
2. Rove listens on `127.0.0.1:7243-7248`. Send a script with `send.py`:

```bash
curl -fsSL https://raw.githubusercontent.com/alexkkork/rove-mac/main/send.py -o ~/rove-send.py
python3 ~/rove-send.py yourscript.lua
# or pipe a one-off:
echo 'print("hello from Rove")' | python3 ~/rove-send.py -
```

> Use an alt account.
