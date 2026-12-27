# `up` Color Themes

Each `.conf` file sets the five `_UP_*_STYLE` variables for one theme.

## Usage

1. Open a theme file and copy its `_UP_*_STYLE` lines.
2. Paste them into `~/.config/up/up_settings.conf`, replacing any existing style lines.
3. Open a new terminal, or source `up.bash` again.

Style variables exported in your shell configuration take precedence over the config file.

## `fzf` Colors (Optional)

Each file also has commented `--color` lines. Paste them inside `_UP_FZF_PWDOPTS` and `_UP_FZF_HISTOPTS`, remove the leading `#`, and delete your old `--color` lines.

Themes need a terminal with 24-bit color. Light themes are meant for light terminal backgrounds.

## Themes

These are unofficial adaptations of each palette for `up`. The Source column links to the original project, except for Dracula Soft, which links to the port its colors came from.

To compare all themes on one page, see [Theme Previews](../README.md#theme-previews).

| Theme | File | Preview | Source |
| --- | --- | --- | --- |
| Ayu Dark | [`ayu_dark.conf`](ayu_dark.conf) | [View](previews/ayu_dark.svg) | [Ayu](https://github.com/ayu-theme/ayu-colors) |
| Bluloco Dark | [`bluloco_dark.conf`](bluloco_dark.conf) | [View](previews/bluloco_dark.svg) | [bluloco.nvim](https://github.com/uloco/bluloco.nvim) |
| Catppuccin Frappe | [`catppuccin_frappe.conf`](catppuccin_frappe.conf) | [View](previews/catppuccin_frappe.svg) | [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Catppuccin Latte (light) | [`catppuccin_latte.conf`](catppuccin_latte.conf) | [View](previews/catppuccin_latte.svg) | [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Catppuccin Macchiato | [`catppuccin_macchiato.conf`](catppuccin_macchiato.conf) | [View](previews/catppuccin_macchiato.svg) | [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Catppuccin Mocha | [`catppuccin_mocha.conf`](catppuccin_mocha.conf) | [View](previews/catppuccin_mocha.svg) | [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Dracula | [`dracula.conf`](dracula.conf) | [View](previews/dracula.svg) | [Dracula](https://github.com/dracula/dracula-theme) |
| Dracula Soft | [`dracula_soft.conf`](dracula_soft.conf) | [View](previews/dracula_soft.svg) | [dracula.nvim (port)](https://github.com/Mofiqul/dracula.nvim) |
| Everforest Dark | [`everforest_dark.conf`](everforest_dark.conf) | [View](previews/everforest_dark.svg) | [Everforest](https://github.com/sainnhe/everforest) |
| GitHub Dark | [`github_dark.conf`](github_dark.conf) | [View](previews/github_dark.svg) | [GitHub](https://github.com/primer/github-vscode-theme) |
| GitHub Light (light) | [`github_light.conf`](github_light.conf) | [View](previews/github_light.svg) | [GitHub](https://github.com/primer/github-vscode-theme) |
| Gruvbox Dark | [`gruvbox_dark.conf`](gruvbox_dark.conf) | [View](previews/gruvbox_dark.svg) | [Gruvbox](https://github.com/morhetz/gruvbox) |
| Gruvbox Light | [`gruvbox_light.conf`](gruvbox_light.conf) | [View](previews/gruvbox_light.svg) | [Gruvbox](https://github.com/morhetz/gruvbox) |
| Kanagawa Wave | [`kanagawa_wave.conf`](kanagawa_wave.conf) | [View](previews/kanagawa_wave.svg) | [Kanagawa](https://github.com/rebelot/kanagawa.nvim) |
| Monokai | [`monokai.conf`](monokai.conf) | [View](previews/monokai.svg) | [Monokai](https://monokai.com/) |
| Night Owl | [`night_owl.conf`](night_owl.conf) | [View](previews/night_owl.svg) | [Night Owl](https://github.com/sdras/night-owl-vscode-theme) |
| Nord | [`nord.conf`](nord.conf) | [View](previews/nord.svg) | [Nord](https://github.com/nordtheme/nord) |
| Nordic | [`nordic.conf`](nordic.conf) | [View](previews/nordic.svg) | [nordic.nvim](https://github.com/AlexvZyl/nordic.nvim) |
| One Dark | [`one_dark.conf`](one_dark.conf) | [View](previews/one_dark.svg) | [One Dark](https://github.com/atom/one-dark-syntax) |
| One Light (light) | [`one_light.conf`](one_light.conf) | [View](previews/one_light.svg) | [One Light](https://github.com/atom/one-light-syntax) |
| Rose Pine | [`rose_pine.conf`](rose_pine.conf) | [View](previews/rose_pine.svg) | [Rosé Pine](https://github.com/rose-pine/rose-pine-theme) |
| Rose Pine Dawn (light) | [`rose_pine_dawn.conf`](rose_pine_dawn.conf) | [View](previews/rose_pine_dawn.svg) | [Rosé Pine](https://github.com/rose-pine/rose-pine-theme) |
| Solarized Dark | [`solarized_dark.conf`](solarized_dark.conf) | [View](previews/solarized_dark.svg) | [Solarized](https://github.com/altercation/solarized) |
| Solarized Light | [`solarized_light.conf`](solarized_light.conf) | [View](previews/solarized_light.svg) | [Solarized](https://github.com/altercation/solarized) |
| Tokyo Night | [`tokyo_night.conf`](tokyo_night.conf) | [View](previews/tokyo_night.svg) | [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme) |
| Tokyo Night Storm | [`tokyo_night_storm.conf`](tokyo_night_storm.conf) | [View](previews/tokyo_night_storm.svg) | [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme) |
