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

To compare all themes on one page, see [Theme Previews](../README.md#theme-previews).

| Theme | File | Preview |
| --- | --- | --- |
| Ayu Dark | [`ayu_dark.conf`](ayu_dark.conf) | [View](previews/ayu_dark.svg) |
| Catppuccin Latte (light) | [`catppuccin_latte.conf`](catppuccin_latte.conf) | [View](previews/catppuccin_latte.svg) |
| Catppuccin Macchiato | [`catppuccin_macchiato.conf`](catppuccin_macchiato.conf) | [View](previews/catppuccin_macchiato.svg) |
| Catppuccin Mocha | [`catppuccin_mocha.conf`](catppuccin_mocha.conf) | [View](previews/catppuccin_mocha.svg) |
| Dracula | [`dracula.conf`](dracula.conf) | [View](previews/dracula.svg) |
| Dracula Soft | [`dracula_soft.conf`](dracula_soft.conf) | [View](previews/dracula_soft.svg) |
| Everforest Dark | [`everforest_dark.conf`](everforest_dark.conf) | [View](previews/everforest_dark.svg) |
| GitHub Dark | [`github_dark.conf`](github_dark.conf) | [View](previews/github_dark.svg) |
| Gruvbox Dark | [`gruvbox_dark.conf`](gruvbox_dark.conf) | [View](previews/gruvbox_dark.svg) |
| Gruvbox Light | [`gruvbox_light.conf`](gruvbox_light.conf) | [View](previews/gruvbox_light.svg) |
| Kanagawa Wave | [`kanagawa_wave.conf`](kanagawa_wave.conf) | [View](previews/kanagawa_wave.svg) |
| Monokai | [`monokai.conf`](monokai.conf) | [View](previews/monokai.svg) |
| Night Owl | [`night_owl.conf`](night_owl.conf) | [View](previews/night_owl.svg) |
| Nord | [`nord.conf`](nord.conf) | [View](previews/nord.svg) |
| One Dark | [`one_dark.conf`](one_dark.conf) | [View](previews/one_dark.svg) |
| Rose Pine | [`rose_pine.conf`](rose_pine.conf) | [View](previews/rose_pine.svg) |
| Rose Pine Dawn (light) | [`rose_pine_dawn.conf`](rose_pine_dawn.conf) | [View](previews/rose_pine_dawn.svg) |
| Solarized Dark | [`solarized_dark.conf`](solarized_dark.conf) | [View](previews/solarized_dark.svg) |
| Solarized Light | [`solarized_light.conf`](solarized_light.conf) | [View](previews/solarized_light.svg) |
| Tokyo Night | [`tokyo_night.conf`](tokyo_night.conf) | [View](previews/tokyo_night.svg) |
| Tokyo Night Storm | [`tokyo_night_storm.conf`](tokyo_night_storm.conf) | [View](previews/tokyo_night_storm.svg) |
