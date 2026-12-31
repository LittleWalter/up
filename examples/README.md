[← Back to the main README](../README.md)

📜 **Contents:** ⚙️ [Install](#installing) · ⚠️ [Before You Use It](#before) · 🛠️ [Optional Tools](#optional) · 📝 [Editing](#editing) · 🫟 [Theme Previews](#themes)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/config_examples-dark.svg">
  <img src="../assets/banners/config_examples-light.svg" alt="Config Examples" width="980">
</picture>

Sample configurations for `up`.

| Path | Contents |
| --- | --- |
| [`up_settings.conf`](./up_settings.conf) | A complete configuration file: behavior, history, `fzf` options, and styles |
| [`themes/`](./themes/) | Color themes; see its [README](./themes/README.md) |

<a id="installing"></a>
## ⚙️ Install the Config

From the repository root:

```bash
mkdir -p ~/.config/shell/up
cp -i examples/up_settings.conf ~/.config/shell/up/
```

`-i` asks before overwriting an existing file. Then open a new terminal, or source `up.bash` again.

To keep the file elsewhere, set `_UP_CONFIG_FILE` to its path *before* sourcing `up.bash`.

<a id="before"></a>
## ⚠️ Before You Use It

This is a personal setup, so review these settings to fit your desired configuration:

* Use `KEY=value` on a single line, or arrays with `(` and `)` on their own lines and one item per line.
* **History is on** (`_UP_ENABLE_HIST=true`) and keeps up to 10,000 entries. The default size is 250.
* **`/` and `$HOME` aren’t logged** (`_UP_EXCLUDED_PATHS`).
* **`Ctrl-D` in the history pickers runs `rmd`**, which deletes the *directory itself* after confirmation, not just its history entry. Remove that `--bind` line if you don’t want it.
* **Colors** are Catppuccin Mocha and need a terminal with 24-bit color.

### Refreshing After Recursive Path Deletion

To remove a directory with `Ctrl-D` and refresh the list, use this binding in your `_UP_FZF_HISTOPTS` (it uses the bundled `rmd` script):

```bash
--bind='ctrl-d:execute(rmd -l {1})+reload(eval "$_UP_FZF_RELOAD")'
```

The reload drops every entry that no longer exists, including subdirectories of the one you removed. `up` sets `_UP_FZF_RELOAD` only inside its `fzf` session, so don’t set it yourself.

With `fzf` 0.45.0+, you can skip the reload when you cancel the deletion:

```bash
--bind='ctrl-d:execute(rmd -l {1})+transform([ -d {1} ] || echo "reload(eval \"\$_UP_FZF_RELOAD\")")'
```

If you delete the current directory, or one of its parents, `up` moves you to the nearest remaining parent when `fzf` closes with `Esc` or `Ctrl-C`.

<a id="optional"></a>
## 🛠️ Optional Tools

| Tool | Used for | Without it |
| --- | --- | --- |
| [`fzf`](https://github.com/junegunn/fzf) | Interactive pickers | Picker flags aren’t available |
| [`eza`](https://github.com/eza-community/eza) | Previews | Replace with `tree -C {1}` and `ls -lAh {1}` |
| [`bat`](https://github.com/sharkdp/bat) | Paging | `up` falls back to another pager |
| [`rmd`](../bin/README.md) | `Ctrl-D` delete | Remove the binding |
| [Nerd Font](https://www.nerdfonts.com) | Icons | Icons may not display |

<a id="editing"></a>
## 📝 Editing the File

* Use `KEY=value` lines, or arrays with `(` and `)` on their own lines as shown.
* In `fzf` preview and key-binding commands, use `{1}` (the full path), not `{}`.
* Single values set in your shell take precedence over the file. **Arrays in the file replace** ones set in your shell.
* The file’s values are evaluated by the shell, so only use config files you trust.

See `man up` or `up --help` for every setting.

<a id="themes"></a>
## 🫟 Theme Previews

Each preview shows the six style colors on the theme’s background, including the row stripe used in history lists. See [`themes/`](./themes/) to install one, including optional `fzf` colors.

### Ayu Dark

Warm orange and lime accents on a near-black background.

![Ayu Dark colors](./themes/previews/ayu_dark.svg)

📄 [`ayu_dark.conf`](./themes/ayu_dark.conf) · 🔗 Source: [Ayu](https://github.com/ayu-theme/ayu-colors)

### Bluloco Dark

Bright, saturated blue, green, and gold on slate gray.

![Bluloco Dark colors](./themes/previews/bluloco_dark.svg)

📄 [`bluloco_dark.conf`](./themes/bluloco_dark.conf) · 🔗 Source: [bluloco.nvim](https://github.com/uloco/bluloco.nvim)

### Catppuccin Frappé

Soft, muted pastels, the lightest of Catppuccin’s three dark flavors.

![Catppuccin Frappé colors](./themes/previews/catppuccin_frappe.svg)

📄 [`catppuccin_frappe.conf`](./themes/catppuccin_frappe.conf) · 🔗 Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

### Catppuccin Latte (light)

The light Catppuccin flavor, with rich accents on an off-white background.

![Catppuccin Latte (light) colors](./themes/previews/catppuccin_latte.svg)

📄 [`catppuccin_latte.conf`](./themes/catppuccin_latte.conf) · 🔗 Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

### Catppuccin Macchiato

Soft pastels on a deep blue-gray, a bit lighter than Mocha.

![Catppuccin Macchiato colors](./themes/previews/catppuccin_macchiato.svg)

📄 [`catppuccin_macchiato.conf`](./themes/catppuccin_macchiato.conf) · 🔗 Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

### Catppuccin Mocha

Soft pastels on the darkest Catppuccin background – a popular favorite! The [sample config](./up_settings.conf) uses this one.

![Catppuccin Mocha colors](./themes/previews/catppuccin_mocha.svg)

📄 [`catppuccin_mocha.conf`](./themes/catppuccin_mocha.conf) · 🔗 Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

### Coldark Cold (light)

The pale blue-grey light half of Coldark.

![Coldark Cold colors](./themes/previews/coldark_cold.svg)

📄 [`coldark_cold.conf`](./themes/coldark_cold.conf) · 🔗 Source: [coldark-bat](https://github.com/ArmandPhilippot/coldark-bat)

### Coldark Dark

Cool, readable colors on deep navy.

![Coldark Dark colors](./themes/previews/coldark_dark.svg)

📄 [`coldark_dark.conf`](./themes/coldark_dark.conf) · 🔗 Source: [coldark-bat](https://github.com/ArmandPhilippot/coldark-bat)

### Dracula

Vivid yellow, green, and cyan on a dark purple-gray.

![Dracula colors](./themes/previews/dracula.svg)

📄 [`dracula.conf`](./themes/dracula.conf) · 🔗 Source: [Dracula](https://github.com/dracula/dracula-theme)

### Dracula Soft

A gentler, muted take on Dracula.

![Dracula Soft colors](./themes/previews/dracula_soft.svg)

📄 [`dracula_soft.conf`](./themes/dracula_soft.conf) · 🔗 Source: [dracula.nvim (port)](https://github.com/Mofiqul/dracula.nvim)

### Everforest Dark

Earthy, forest-inspired greens and tans that are easy on the eyes.

![Everforest Dark colors](./themes/previews/everforest_dark.svg)

📄 [`everforest_dark.conf`](./themes/everforest_dark.conf) · 🔗 Source: [Everforest](https://github.com/sainnhe/everforest)

### GitHub Dark

Crisp accents on near-black, like GitHub’s dark mode.

![GitHub Dark colors](./themes/previews/github_dark.svg)

📄 [`github_dark.conf`](./themes/github_dark.conf) · 🔗 Source: [GitHub](https://github.com/primer/github-vscode-theme)

### GitHub Light

Crisp, high-contrast accents on pure white, like GitHub’s light mode.

![GitHub Light (light) colors](./themes/previews/github_light.svg)

📄 [`github_light.conf`](./themes/github_light.conf) · 🔗 Source: [GitHub](https://github.com/primer/github-vscode-theme)

### Gruvbox Dark

Retro, warm yellows and olive greens on charcoal.

![Gruvbox Dark colors](./themes/previews/gruvbox_dark.svg)

📄 [`gruvbox_dark.conf`](./themes/gruvbox_dark.conf) · 🔗 Source: [Gruvbox](https://github.com/morhetz/gruvbox)

### Gruvbox Light

Gruvbox’s deeper earth tones on a cream background.

![Gruvbox Light colors](./themes/previews/gruvbox_light.svg)

📄 [`gruvbox_light.conf`](./themes/gruvbox_light.conf) · 🔗 Source: [Gruvbox](https://github.com/morhetz/gruvbox)

### Kanagawa Wave

Muted colors inspired by [Katsushika Hokusai’s *The Great Wave off Kanagawa*](https://en.wikipedia.org/wiki/The_Great_Wave_off_Kanagawa) (c. 1831).

![Kanagawa Wave colors](./themes/previews/kanagawa_wave.svg)

📄 [`kanagawa_wave.conf`](./themes/kanagawa_wave.conf)· 🔗 Source: [Kanagawa](https://github.com/rebelot/kanagawa.nvim)

### Material

The default blue-grey Material look.

![Material colors](./themes/previews/material.svg)

📄 [`material.conf`](./themes/material.conf) · 🔗 Source: [material.vim](https://github.com/kaicataldo/material.vim)

### Material Darker

Material accents on a neutral charcoal.

![Material Darker colors](./themes/previews/material_darker.svg)

📄 [`material_darker.conf`](./themes/material_darker.conf) · 🔗 Source: [material.vim](https://github.com/kaicataldo/material.vim)

### Material Lighter

Material for light terminals.

![Material Lighter colors](./themes/previews/material_lighter.svg)

📄 [`material_lighter.conf`](./themes/material_lighter.conf) · 🔗 Source: [material.vim](https://github.com/kaicataldo/material.vim)

### Material Ocean

The deepest blue-black of the Material set.

![Material Ocean colors](./themes/previews/material_ocean.svg)

📄 [`material_ocean.conf`](./themes/material_ocean.conf) · 🔗 Source: [material.vim](https://github.com/kaicataldo/material.vim)

### Material Palenight

Material with a purple-tinted background.

![Material Palenight colors](./themes/previews/material_palenight.svg)

📄 [`material_palenight.conf`](./themes/material_palenight.conf) · 🔗 Source: [material.vim](https://github.com/kaicataldo/material.vim)

### Monokai

The classic editor look: punchy pink, green, and yellow on dark olive-gray.

![Monokai colors](./themes/previews/monokai.svg)

📄 [`monokai.conf`](./themes/monokai.conf) · 🔗 Source: [Monokai](https://monokai.com/)

### Night Owl

High-contrast greens and teal on deep navy, made with late nights in mind.

![Night Owl colors](./themes/previews/night_owl.svg)

📄 [`night_owl.conf`](./themes/night_owl.conf) · 🔗 Source: [Night Owl](https://github.com/sdras/night-owl-vscode-theme)

### Nord

Cool, understated arctic blues and soft accents.

![Nord colors](./themes/previews/nord.svg)

📄 [`nord.conf`](./themes/nord.conf) · 🔗 Source: [Nord](https://github.com/nordtheme/nord)

### Nordic

A darker, warmer spin on Nord.

![Nordic colors](./themes/previews/nordic.svg)

📄 [`nordic.conf`](./themes/nordic.conf) · 🔗 Source: [nordic.nvim](https://github.com/AlexvZyl/nordic.nvim)

### One Dark

The well-known, balanced slate-gray palette from the [Atom text editor](https://en.wikipedia.org/wiki/Atom_(text_editor)) (now discontinued). Also mostly matches the colors of `bat`’s OneHalfDark.

![One Dark colors](./themes/previews/one_dark.svg)

📄 [`one_dark.conf`](./themes/one_dark.conf), [`onehalf_dark.conf`](./themes/onehalf_dark.conf) · 🔗 Source: [One Dark](https://github.com/atom/one-dark-syntax), [One Half](https://github.com/sonph/onehalf)

### One Light

The light companion to One Dark, on a soft off-white. Close to `bat`’s OneHalfLight.

![One Light (light) colors](./themes/previews/one_light.svg)

📄 [`one_light.conf`](./themes/one_light.conf), [`onehalf_light.conf`](./themes/onehalf_light.conf) · 🔗 Source: [One Light](https://github.com/atom/one-light-syntax), [One Half](https://github.com/sonph/onehalf)

### Rosé Pine

Muted gold, rose, and pine on a dark plum background.

![Rosé Pine colors](./themes/previews/rose_pine.svg)

📄 [`rose_pine.conf`](./themes/rose_pine.conf) · 🔗 Source: [Rosé Pine](https://github.com/rose-pine/rose-pine-theme)

### Rosé Pine Dawn (light)

The light Rosé Pine variant, on a warm off-white.

![Rosé Pine Dawn (light) colors](./themes/previews/rose_pine_dawn.svg)

📄 [`rose_pine_dawn.conf`](./themes/rose_pine_dawn.conf) · 🔗 Source: [Rosé Pine](https://github.com/rose-pine/rose-pine-theme)

### Snazzy

Bright and cheerful, known to `bat` users as Sublime Snazzy.

![Snazzy colors](./themes/previews/snazzy.svg)

📄 [`snazzy.conf`](./themes/snazzy.conf) · 🔗 Source: [hyper-snazzy](https://github.com/sindresorhus/hyper-snazzy)

### Solarized Dark

A carefully balanced, lower-contrast palette on deep teal.

![Solarized Dark colors](./themes/previews/solarized_dark.svg)

📄 [`solarized_dark.conf`](./themes/solarized_dark.conf) · 🔗 Source: [Solarized](https://github.com/altercation/solarized)

### Solarized Light

The same Solarized accents on a warm cream background.

![Solarized Light colors](./themes/previews/solarized_light.svg)

📄 [`solarized_light.conf`](./themes/solarized_light.conf) · 🔗 Source: [Solarized](https://github.com/altercation/solarized)

### Synthwave '84

Neon pinks, yellows, and cyan, straight from the 80s.

![Synthwave '84 colors](./themes/previews/synthwave_84.svg)

📄 [`synthwave_84.conf`](./themes/synthwave_84.conf) · 🔗 Source: [Synthwave '84](https://github.com/robb0wen/synthwave-vscode)

### Tokyo Night

Cool blues and soft accents on deep indigo, inspired by city lights.

![Tokyo Night colors](./themes/previews/tokyo_night.svg)

📄 [`tokyo_night.conf`](./themes/tokyo_night.conf) · 🔗 Source: [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme)

### Tokyo Night Storm

Tokyo Night on a lighter, stormier blue-gray.

![Tokyo Night Storm colors](./themes/previews/tokyo_night_storm.svg)

📄 [`tokyo_night_storm.conf`](./themes/tokyo_night_storm.conf) · 🔗 Source: [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme)

### Visual Studio Dark+

The familiar VS Code default dark colors.

![Visual Studio Dark+ colors](./themes/previews/vscode_dark_plus.svg)

📄 [`vscode_dark_plus.conf`](./themes/vscode_dark_plus.conf) · 🔗 Source: [VS Code](https://github.com/microsoft/vscode)

### Zenburn

Soft, low-contrast colors that are easy on the eyes.

![Zenburn colors](./themes/previews/zenburn.svg)

📄 [`zenburn.conf`](./themes/zenburn.conf) · 🔗 Source: [Zenburn](https://github.com/jnurmine/Zenburn)
