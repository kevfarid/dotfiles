# Dotfiles

Minimal yet powerful dotfiles setup for macOS, tailored to supercharge your
daily workflow.

## 🛠 Stack

### 🖥️ Window management

Two tiling window managers are configured; run whichever you prefer. Both use
workspaces numbered `1..9,0`, so the muscle memory carries over.

- [OmniWM](https://omniwm.app/) – tiling window manager for macOS. Set to the
  `niri` scrolling layout, where windows form a horizontal strip of columns you
  scroll through rather than a grid that subdivides. New columns take 80% of the
  usable width (`niri.defaultContainerPrimarySpan`); `Option+.` / `Option+,`
  cycle through the presets. System utilities float by default, and OmniWM's own
  status bar is off in favour of SketchyBar. Needs `general.ipcEnabled = true`
  for `omniwmctl` and for the SketchyBar bridge below.
- [AeroSpace](https://github.com/nikitabobko/AeroSpace) – i3-like tiling window
  manager.
- [SketchyBar](https://github.com/FelixKratz/SketchyBar) – status bar,
  configured in Lua (SbarLua). Shows the focused workspace and the apps open in
  it. It picks its backend from whichever WM is running (`pgrep`), so no edit is
  needed when switching; `SKETCHYBAR_WM=aerospace|omniwm` overrides the probe.
- [JankyBorders](https://github.com/FelixKratz/JankyBorders) – colored border
  around the focused window. Only needed under AeroSpace: OmniWM draws its own
  borders, configured to match `borders/bordersrc`.

#### Editing OmniWM's config

`omniwm/settings.luau` is written by the app's GUI and reloaded live, so most
edits apply without a restart. One exception and three traps:

- The **workspace list** is only read at launch. Restart OmniWM after changing it.
  Changing an existing workspace's `layoutType` does apply live, though.
- A workspace **cannot be named `"0"`** — OmniWM ignores it silently. The tenth
  one is `name = "10"` with `displayName = "0"`.
- `gaps.outer.top` is measured from the **physical top of the screen**, not from
  below the menu bar, so any value under `menuBarHeight` (32) does nothing. It is
  `56` here to clear SketchyBar, whose canvas ends at `y=40`.
- `gaps.fullscreenUsesOuterGaps` must stay `true`, or a lone window ignores every
  gap and sits 2px from the edges.

### 🖥️ Shell & Terminal
- [Ghostty](https://ghostty.org/) – GPU-accelerated terminal.
- [tmux](https://github.com/tmux/tmux) – terminal multiplexer. Ghostty forwards its window-switching keys (`cmd+t`, `ctrl+tab`, `ctrl+shift+tab`) to tmux's prefix table.
- [Fish](https://fishshell.com/) / [Zsh](https://www.zsh.org/) – shells.
- [Starship](https://starship.rs/) – minimal, blazing-fast, cross-shell prompt.

### 💻 Editors
- [Neovim](https://neovim.io/) ([LazyVim](https://www.lazyvim.org/)-based).
- [Zed](https://zed.dev/)

## Installation

```bash
git clone https://github.com/kevfarid/dotfiles ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

`install.sh` symlinks each tool's config directory into `~/.config/<tool>`
(see `setup/symlinks.sh` for the full list) plus `starship.toml` and `.zshrc`.

`setup/omniwm.sh` then installs the launch agent that forwards OmniWM workspace
events to SketchyBar, so the bar reacts immediately instead of falling back to
its 5s poll. It is skipped when `omniwmctl` is not installed.

Everything under `omniwm/` that the app generates is gitignored: the `*.d.luau`
type definitions and `shell/default/`, the stock shell bundle it ships.

SketchyBar's Lua config additionally needs its own dependencies (Lua,
SbarLua, fonts) — see `sketchybar/helpers/install.sh` before starting it.
