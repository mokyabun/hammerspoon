# hammerspoon

Personal [Hammerspoon](https://www.hammerspoon.org/) configuration for macOS with custom UI modules and `yabai` integration.

Managed via [`dotori-config`](https://github.com/mokyabun/dotori-config) and paired with [`mokyabun/dotfiles`](https://github.com/mokyabun/dotfiles).

## Structure

- `init.lua` — Entrypoint that wires up modules with `start()`/`stop()` lifecycles and starts the shared UDP socket.
- `modules/`
  - `alttab/` — Canvas-based window switcher (`Cmd+Tab` for current space, `Cmd+Shift+Tab` for all spaces) backed by `yabai`.
  - `clipboard/` — SQLite-backed clipboard history watcher and chooser (`Option+Space`, up to 500 entries).
  - `launcher/` — Frecency-ranked application launcher and utility command palette (`Cmd+Space`).
  - `overlay/` — Right-edge sidebar showing `yabai` spaces per display, the clock and caffeinate status, plus rounded desktop corners.
  - `yabai/` — Local UDP event listener (`127.0.0.1:9001`) for workspace and layout change HUD notifications.
  - `remap/` — Feature-split keyboard remapping (`hid.lua` for `Right Cmd` → `F19` / `Caps Lock` → `F18`, `meh.lua` for `F18` hold as `Ctrl+Option`), enabled automatically on MacBooks.
- `lib/` — Shared utilities: Dracula color palette, chooser factory, SQLite helper, host detection (`pmset`), `yabai` CLI wrapper, app icon cache, canvas HUD notifications, UDP socket router, and HID key remapping library.

## Setup

Requirements:

- macOS
- [Hammerspoon](https://www.hammerspoon.org/)
- [`yabai`](https://github.com/koekeishiya/yabai) (and optionally `skhd`)
- `JetBrainsMono Nerd Font`

Clone into `~/.config/hammerspoon` and point Hammerspoon at `init.lua` (`modules/remap` is enabled automatically on MacBooks via `pmset`):

```bash
git clone https://github.com/mokyabun/hammerspoon ~/.config/hammerspoon
defaults write org.hammerspoon.Hammerspoon MJConfigFile "$HOME/.config/hammerspoon/init.lua"
```

Runtime SQLite databases (`launcher.db`, `clipboard.db`) are created automatically under `data/` and ignored by Git.

## Credits

- [`lib/foundation_remapping.lua`](./lib/foundation_remapping.lua) is from [hetima/hammerspoon-foundation_remapping](https://github.com/hetima/hammerspoon-foundation_remapping).

## License

[MIT](./LICENSE)
