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

| Theme | File |
| --- | --- |
| Ayu Dark | [`ayu_dark.conf`](ayu_dark.conf) |
| Catppuccin Latte (light) | [`catppuccin_latte.conf`](catppuccin_latte.conf) |
| Catppuccin Macchiato | [`catppuccin_macchiato.conf`](catppuccin_macchiato.conf) |
| Catppuccin Mocha | [`catppuccin_mocha.conf`](catppuccin_mocha.conf) |
| Dracula | [`dracula.conf`](dracula.conf) |
| Everforest Dark | [`everforest_dark.conf`](everforest_dark.conf) |
| GitHub Dark | [`github_dark.conf`](github_dark.conf) |
| Gruvbox Dark | [`gruvbox_dark.conf`](gruvbox_dark.conf) |
| Gruvbox Light | [`gruvbox_light.conf`](gruvbox_light.conf) |
| Kanagawa Wave | [`kanagawa_wave.conf`](kanagawa_wave.conf) |
| Monokai | [`monokai.conf`](monokai.conf) |
| Night Owl | [`night_owl.conf`](night_owl.conf) |
| Nord | [`nord.conf`](nord.conf) |
| One Dark | [`one_dark.conf`](one_dark.conf) |
| Rose Pine | [`rose_pine.conf`](rose_pine.conf) |
| Rose Pine Dawn (light) | [`rose_pine_dawn.conf`](rose_pine_dawn.conf) |
| Solarized Dark | [`solarized_dark.conf`](solarized_dark.conf) |
| Solarized Light | [`solarized_light.conf`](solarized_light.conf) |
| Tokyo Night | [`tokyo_night.conf`](tokyo_night.conf) |
| Tokyo Night Storm | [`tokyo_night_storm.conf`](tokyo_night_storm.conf) |
