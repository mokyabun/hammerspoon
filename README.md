# hammerspoon

Personal [Hammerspoon](https://www.hammerspoon.org/) configuration for macOS with custom UI modules and `yabai` integration.

Managed via [`dotori-config`](https://github.com/mokyabun/dotori-config) and paired with [`mokyabun/dotfiles`](https://github.com/mokyabun/dotfiles).

## Modules

- `alttab/` — Canvas-based window switcher (`Cmd+Tab` for current space, `Cmd+Shift+Tab` for all spaces) backed by `yabai`.
- `clipboard/` — SQLite-backed clipboard history watcher and chooser (`Option+Space`, up to 500 entries).
- `launcher/` — Frecency-ranked application launcher and utility command palette (`Cmd+Space`).
- `menubar/` — Custom menu bar widget showing `yabai` spaces per display, layout state, and caffeinate status.
- `yabai/` — Local UDP event listener (`127.0.0.1:9001`) for workspace and layout change HUD notifications.
- `remap/` — Low-level HID key remapping for MacBook (`Caps Lock` as `Ctrl+Option` hold modifier, `Right Cmd` as `F19`).
- `lib/` — Shared utilities: Dracula color palette, chooser factory, SQLite helper, `yabai` CLI wrapper, app icon cache, canvas HUD notifications, UDP socket router, and HID key remapping library.

## Setup

Requirements:

- macOS
- [Hammerspoon](https://www.hammerspoon.org/)
- [`yabai`](https://github.com/koekeishiya/yabai) (and optionally `skhd`)
- `JetBrainsMono Nerd Font`

Clone into `~/.config/hammerspoon` and point Hammerspoon at `init.lua` (`remap/macbook.lua` is loaded automatically on MacBooks via `pmset`):

```bash
git clone https://github.com/mokyabun/hammerspoon ~/.config/hammerspoon
defaults write org.hammerspoon.Hammerspoon MJConfigFile "$HOME/.config/hammerspoon/init.lua"
```

Runtime SQLite databases (`launcher.db`, `clipboard.db`) are created automatically under `data/` and ignored by Git.

## Credits

- [`lib/foundation_remapping.lua`](./lib/foundation_remapping.lua) is from [hetima/hammerspoon-foundation_remapping](https://github.com/hetima/hammerspoon-foundation_remapping).

## License

[MIT](./LICENSE)
