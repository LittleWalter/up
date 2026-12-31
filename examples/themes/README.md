[← Back to the Config Examples README](../README.md)

📜 **Contents:** ⌨️ [Usage](#usage) · 🌸 [`fzf` Colors](#fzf) · 🫟 [Themes](#themes)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/banners/color_themes-dark.svg">
  <img src="../../assets/banners/color_themes-light.svg" alt="Color Themes" width="980">
</picture>

Each `.conf` file sets the six `_UP_*_STYLE` variables for one theme. `_UP_STRIPE_STYLE` is a subtle background for every second row of the history lists, mixed from the theme’s background and text colors.

<a id="usage"></a>
## ⌨️ Usage

1. Open a theme file and copy its `_UP_*_STYLE` lines.
2. Paste them into `~/.config/up/up_settings.conf`, replacing any existing style lines.
3. Open a new terminal, or source `up.bash` again.

Style variables exported in your shell configuration take precedence over the config file.

<a id="fzf"></a>
## 🌸 `fzf` Colors (Optional)

Each file also has commented `--color` lines. Paste them inside `_UP_FZF_PWDOPTS` and `_UP_FZF_HISTOPTS`, remove the leading `#`, and delete your old `--color` lines.

Themes need a terminal with 24-bit color. Light themes are meant for light terminal backgrounds.

<a id="themes"></a>
## 🫟 Themes

These are unofficial adaptations of each palette for `up`. The Source column links to the original project or source repository.

To compare all themes on one page, see [Theme Previews](../README.md#themes).

| Theme | File | Preview | Source |
| --- | --- | --- | --- |
| Ayu Dark | 📄 [`ayu_dark.conf`](ayu_dark.conf) | [![Ayu Dark colors](previews/swatches/ayu_dark.svg)](previews/ayu_dark.svg) | 🔗 [Ayu](https://github.com/ayu-theme/ayu-colors) |
| Bluloco Dark | 📄 [`bluloco_dark.conf`](bluloco_dark.conf) | [![Bluloco Dark colors](previews/swatches/bluloco_dark.svg)](previews/bluloco_dark.svg) | 🔗 [bluloco.nvim](https://github.com/uloco/bluloco.nvim) |
| Catppuccin Frappé | 📄 [`catppuccin_frappe.conf`](catppuccin_frappe.conf) | [![Catppuccin Frappe colors](previews/swatches/catppuccin_frappe.svg)](previews/catppuccin_frappe.svg) | 🔗 [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Catppuccin Latte (light) | 📄 [`catppuccin_latte.conf`](catppuccin_latte.conf) | [![Catppuccin Latte (light) colors](previews/swatches/catppuccin_latte.svg)](previews/catppuccin_latte.svg) | 🔗 [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Catppuccin Macchiato | 📄 [`catppuccin_macchiato.conf`](catppuccin_macchiato.conf) | [![Catppuccin Macchiato colors](previews/swatches/catppuccin_macchiato.svg)](previews/catppuccin_macchiato.svg) | 🔗 [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Catppuccin Mocha | 📄 [`catppuccin_mocha.conf`](catppuccin_mocha.conf) | [![Catppuccin Mocha colors](previews/swatches/catppuccin_mocha.svg)](previews/catppuccin_mocha.svg) | 🔗 [Catppuccin](https://github.com/catppuccin/catppuccin) |
| Coldark Cold (light) | 📄 [`coldark_cold.conf`](coldark_cold.conf) | [![Coldark Cold (light) colors](previews/swatches/coldark_cold.svg)](previews/coldark_cold.svg) | 🔗 [coldark-bat](https://github.com/ArmandPhilippot/coldark-bat) |
| Coldark Dark | 📄 [`coldark_dark.conf`](coldark_dark.conf) | [![Coldark Dark colors](previews/swatches/coldark_dark.svg)](previews/coldark_dark.svg) | 🔗 [coldark-bat](https://github.com/ArmandPhilippot/coldark-bat) |
| Dracula | 📄 [`dracula.conf`](dracula.conf) | [![Dracula colors](previews/swatches/dracula.svg)](previews/dracula.svg) | 🔗 [Dracula](https://github.com/dracula/dracula-theme) |
| Dracula Soft | 📄 [`dracula_soft.conf`](dracula_soft.conf) | [![Dracula Soft colors](previews/swatches/dracula_soft.svg)](previews/dracula_soft.svg) | 🔗 [dracula.nvim (port)](https://github.com/Mofiqul/dracula.nvim) |
| Everforest Dark | 📄 [`everforest_dark.conf`](everforest_dark.conf) | [![Everforest Dark colors](previews/swatches/everforest_dark.svg)](previews/everforest_dark.svg) | 🔗 [Everforest](https://github.com/sainnhe/everforest) |
| GitHub Dark | 📄 [`github_dark.conf`](github_dark.conf) | [![GitHub Dark colors](previews/swatches/github_dark.svg)](previews/github_dark.svg) | 🔗 [GitHub](https://github.com/primer/github-vscode-theme) |
| GitHub Light | 📄 [`github_light.conf`](github_light.conf) | [![GitHub Light colors](previews/swatches/github_light.svg)](previews/github_light.svg) | 🔗 [GitHub](https://github.com/primer/github-vscode-theme) |
| Gruvbox Dark | 📄 [`gruvbox_dark.conf`](gruvbox_dark.conf) | [![Gruvbox Dark colors](previews/swatches/gruvbox_dark.svg)](previews/gruvbox_dark.svg) | 🔗 [Gruvbox](https://github.com/morhetz/gruvbox) |
| Gruvbox Light | 📄 [`gruvbox_light.conf`](gruvbox_light.conf) | [![Gruvbox Light colors](previews/swatches/gruvbox_light.svg)](previews/gruvbox_light.svg) | 🔗 [Gruvbox](https://github.com/morhetz/gruvbox) |
| Kanagawa Wave | 📄 [`kanagawa_wave.conf`](kanagawa_wave.conf) | [![Kanagawa Wave colors](previews/swatches/kanagawa_wave.svg)](previews/kanagawa_wave.svg) | 🔗 [Kanagawa](https://github.com/rebelot/kanagawa.nvim) |
| Material | 📄 [`material.conf`](material.conf) | [![Material colors](previews/swatches/material.svg)](previews/material.svg) | 🔗 [material.vim](https://github.com/kaicataldo/material.vim) |
| Material Darker | 📄 [`material_darker.conf`](material_darker.conf) | [![Material Darker colors](previews/swatches/material_darker.svg)](previews/material_darker.svg) | 🔗 [material.vim](https://github.com/kaicataldo/material.vim) |
| Material Lighter | 📄 [`material_lighter.conf`](material_lighter.conf) | [![Material Lighter colors](previews/swatches/material_lighter.svg)](previews/material_lighter.svg) | 🔗 [material.vim](https://github.com/kaicataldo/material.vim) |
| Material Ocean | 📄 [`material_ocean.conf`](material_ocean.conf) | [![Material Ocean colors](previews/swatches/material_ocean.svg)](previews/material_ocean.svg) | 🔗 [material.vim](https://github.com/kaicataldo/material.vim) |
| Material Palenight | 📄 [`material_palenight.conf`](material_palenight.conf) | [![Material Palenight colors](previews/swatches/material_palenight.svg)](previews/material_palenight.svg) | 🔗 [material.vim](https://github.com/kaicataldo/material.vim) |
| Monokai | 📄 [`monokai.conf`](monokai.conf) | [![Monokai colors](previews/swatches/monokai.svg)](previews/monokai.svg) | 🔗 [Monokai](https://monokai.com/) |
| Night Owl | 📄 [`night_owl.conf`](night_owl.conf) | [![Night Owl colors](previews/swatches/night_owl.svg)](previews/night_owl.svg) | 🔗 [Night Owl](https://github.com/sdras/night-owl-vscode-theme) |
| Nord | 📄 [`nord.conf`](nord.conf) | [![Nord colors](previews/swatches/nord.svg)](previews/nord.svg) | 🔗 [Nord](https://github.com/nordtheme/nord) |
| Nordic | 📄 [`nordic.conf`](nordic.conf) | [![Nordic colors](previews/swatches/nordic.svg)](previews/nordic.svg) | 🔗 [nordic.nvim](https://github.com/AlexvZyl/nordic.nvim) |
| One Dark | 📄 [`one_dark.conf`](one_dark.conf), [`onehalf_dark.conf`](onehalf_dark.conf) | [![One Dark colors](previews/swatches/one_dark.svg)](previews/one_dark.svg) | 🔗 [One Dark](https://github.com/atom/one-dark-syntax), [One Half](https://github.com/sonph/onehalf) |
| One Light | 📄 [`one_light.conf`](one_light.conf), [`onehalf_light.conf`](onehalf_light.conf) | [![One Light colors](previews/swatches/one_light.svg)](previews/one_light.svg) | 🔗 [One Light](https://github.com/atom/one-light-syntax), [One Half](https://github.com/sonph/onehalf) |
| Rose Piné | 📄 [`rose_pine.conf`](rose_pine.conf) | [![Rosé Pine colors](previews/swatches/rose_pine.svg)](previews/rose_pine.svg) | 🔗 [Rosé Pine](https://github.com/rose-pine/rose-pine-theme) |
| Rose Piné Dawn (light) | 📄 [`rose_pine_dawn.conf`](rose_pine_dawn.conf) | [![Rosé Pine Dawn (light) colors](previews/swatches/rose_pine_dawn.svg)](previews/rose_pine_dawn.svg) | 🔗 [Rosé Pine](https://github.com/rose-pine/rose-pine-theme) |
| Snazzy | 📄 [`snazzy.conf`](snazzy.conf) | [![Snazzy colors](previews/swatches/snazzy.svg)](previews/snazzy.svg) | 🔗 [hyper-snazzy](https://github.com/sindresorhus/hyper-snazzy) |
| Solarized Dark | 📄 [`solarized_dark.conf`](solarized_dark.conf) | [![Solarized Dark colors](previews/swatches/solarized_dark.svg)](previews/solarized_dark.svg) | 🔗 [Solarized](https://github.com/altercation/solarized) |
| Solarized Light | 📄 [`solarized_light.conf`](solarized_light.conf) | [![Solarized Light colors](previews/swatches/solarized_light.svg)](previews/solarized_light.svg) | 🔗 [Solarized](https://github.com/altercation/solarized) |
| Synthwave '84 | 📄 [`synthwave_84.conf`](synthwave_84.conf) | [![Synthwave '84 colors](previews/swatches/synthwave_84.svg)](previews/synthwave_84.svg) | 🔗 [Synthwave '84](https://github.com/robb0wen/synthwave-vscode) |
| Tokyo Night | 📄 [`tokyo_night.conf`](tokyo_night.conf) | [![Tokyo Night colors](previews/swatches/tokyo_night.svg)](previews/tokyo_night.svg) | 🔗 [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme) |
| Tokyo Night Storm | 📄 [`tokyo_night_storm.conf`](tokyo_night_storm.conf) | [![Tokyo Night Storm colors](previews/swatches/tokyo_night_storm.svg)](previews/tokyo_night_storm.svg) | 🔗 [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme) |
| Visual Studio Dark+ | 📄 [`vscode_dark_plus.conf`](vscode_dark_plus.conf) | [![Visual Studio Dark+ colors](previews/swatches/vscode_dark_plus.svg)](previews/vscode_dark_plus.svg) | 🔗 [VS Code](https://github.com/microsoft/vscode) |
| Zenburn | 📄 [`zenburn.conf`](zenburn.conf) | [![Zenburn colors](previews/swatches/zenburn.svg)](previews/zenburn.svg) | 🔗 [Zenburn](https://github.com/jnurmine/Zenburn) |
