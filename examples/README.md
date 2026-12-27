[← Back to the main README](../README.md)

# `up` Configuration Examples

Sample configuration for `up`.

| Path | Contents |
| --- | --- |
| [`up_settings.conf`](./up_settings.conf) | A complete configuration file: behavior, history, `fzf` options, and styles |
| [`themes/`](./themes/) | Color themes; see its [README](./themes/README.md) |

## Installing the Config

From the repository root:

```bash
mkdir -p ~/.config/up
cp -i examples/up_settings.conf ~/.config/up/
```

`-i` asks before overwriting an existing file. Then open a new terminal, or source `up.bash` again.

To keep the file elsewhere, set `_UP_CONFIG_FILE` to its path *before* sourcing `up.bash`.

## Before You Use It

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

## Optional Tools

| Tool | Used for | Without it |
| --- | --- | --- |
| [`fzf`](https://github.com/junegunn/fzf) | Interactive pickers | Picker flags aren’t available |
| [`eza`](https://github.com/eza-community/eza) | Previews | Replace with `tree -C {1}` and `ls -lAh {1}` |
| [`bat`](https://github.com/sharkdp/bat) | Paging | `up` falls back to another pager |
| [`rmd`](../bin/README.md) | `Ctrl-D` delete | Remove the binding |
| [Nerd Font](https://www.nerdfonts.com) | Icons | Icons may not display |

## Editing the File

* Use `KEY=value` lines, or arrays with `(` and `)` on their own lines as shown.
* In `fzf` preview and key-binding commands, use `{1}` (the full path), not `{}`.
* Single values set in your shell take precedence over the file. **Arrays in the file replace** ones set in your shell.
* The file’s values are evaluated by the shell, so only use config files you trust.

See `man up` or `up --help` for every setting.

## Theme Previews

Each preview shows the five style colors on the theme’s background. See [`themes/`](./themes/) to install one, including optional `fzf` colors.

### Ayu Dark

Warm orange and lime accents on a near-black background. Source: [Ayu](https://github.com/ayu-theme/ayu-colors)

![Ayu Dark colors](./themes/previews/ayu_dark.svg)

### Bluloco Dark

Bright, saturated blue, green, and gold on slate gray. Source: [bluloco.nvim](https://github.com/uloco/bluloco.nvim)

![Bluloco Dark colors](./themes/previews/bluloco_dark.svg)

### Catppuccin Frappé

Soft, muted pastels, the lightest of Catppuccin’s three dark flavors. Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

![Catppuccin Frappé colors](./themes/previews/catppuccin_frappe.svg)

### Catppuccin Latte (light)

The light Catppuccin flavor, with rich accents on an off-white background. Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

![Catppuccin Latte (light) colors](./themes/previews/catppuccin_latte.svg)

### Catppuccin Macchiato

Soft pastels on a deep blue-gray, a bit lighter than Mocha. Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

![Catppuccin Macchiato colors](./themes/previews/catppuccin_macchiato.svg)

### Catppuccin Mocha

Soft pastels on the darkest Catppuccin background. The sample config uses this one. Source: [Catppuccin](https://github.com/catppuccin/catppuccin)

![Catppuccin Mocha colors](./themes/previews/catppuccin_mocha.svg)

### Coldark Cold (light)

The pale blue-grey light half of Coldark. Source: [coldark-bat](https://github.com/ArmandPhilippot/coldark-bat)

![Coldark Cold colors](./themes/previews/coldark_cold.svg)

### Coldark Dark

Cool, readable colors on deep navy. Source: [coldark-bat](https://github.com/ArmandPhilippot/coldark-bat)

![Coldark Dark colors](./themes/previews/coldark_dark.svg)

### Dracula

Vivid yellow, green, and cyan on a dark purple-gray. Source: [Dracula](https://github.com/dracula/dracula-theme)

![Dracula colors](./themes/previews/dracula.svg)

### Dracula Soft

A gentler, muted take on Dracula. Source: [dracula.nvim (port)](https://github.com/Mofiqul/dracula.nvim)

![Dracula Soft colors](./themes/previews/dracula_soft.svg)

### Everforest Dark

Earthy, forest-inspired greens and tans that are easy on the eyes. Source: [Everforest](https://github.com/sainnhe/everforest)

![Everforest Dark colors](./themes/previews/everforest_dark.svg)

### GitHub Dark

Crisp accents on near-black, like GitHub’s dark mode. Source: [GitHub](https://github.com/primer/github-vscode-theme)

![GitHub Dark colors](./themes/previews/github_dark.svg)

### GitHub Light

Crisp, high-contrast accents on pure white, like GitHub’s light mode. Source: [GitHub](https://github.com/primer/github-vscode-theme)

![GitHub Light (light) colors](./themes/previews/github_light.svg)

### Gruvbox Dark

Retro, warm yellows and olive greens on charcoal. Source: [Gruvbox](https://github.com/morhetz/gruvbox)

![Gruvbox Dark colors](./themes/previews/gruvbox_dark.svg)

### Gruvbox Light

Gruvbox’s deeper earth tones on a cream background. Source: [Gruvbox](https://github.com/morhetz/gruvbox)

![Gruvbox Light colors](./themes/previews/gruvbox_light.svg)

### Kanagawa Wave

Muted colors inspired by [Katsushika Hokusai’s *The Great Wave off Kanagawa*](https://en.wikipedia.org/wiki/The_Great_Wave_off_Kanagawa) (c. 1831). Source: [Kanagawa](https://github.com/rebelot/kanagawa.nvim)

![Kanagawa Wave colors](./themes/previews/kanagawa_wave.svg)

### Material

The default blue-grey Material look. Source: [material.vim](https://github.com/kaicataldo/material.vim)

![Material colors](./themes/previews/material.svg)

### Material Darker

Material accents on a neutral charcoal. Source: [material.vim](https://github.com/kaicataldo/material.vim)

![Material Darker colors](./themes/previews/material_darker.svg)

### Material Lighter

Material for light terminals. Source: [material.vim](https://github.com/kaicataldo/material.vim)

![Material Lighter colors](./themes/previews/material_lighter.svg)

### Material Ocean

The deepest blue-black of the Material set. Source: [material.vim](https://github.com/kaicataldo/material.vim)

![Material Ocean colors](./themes/previews/material_ocean.svg)

### Material Palenight

Material with a purple-tinted background. Source: [material.vim](https://github.com/kaicataldo/material.vim)

![Material Palenight colors](./themes/previews/material_palenight.svg)

### Monokai

The classic editor look: punchy pink, green, and yellow on dark olive-gray. Source: [Monokai](https://monokai.com/)

![Monokai colors](./themes/previews/monokai.svg)

### Night Owl

High-contrast greens and teal on deep navy, made with late nights in mind. Source: [Night Owl](https://github.com/sdras/night-owl-vscode-theme)

![Night Owl colors](./themes/previews/night_owl.svg)

### Nord

Cool, understated arctic blues and soft accents. Source: [Nord](https://github.com/nordtheme/nord)

![Nord colors](./themes/previews/nord.svg)

### Nordic

A darker, warmer spin on Nord. Source: [nordic.nvim](https://github.com/AlexvZyl/nordic.nvim)

![Nordic colors](./themes/previews/nordic.svg)

### One Dark

The well-known, balanced slate-gray palette from the [Atom text editor](https://en.wikipedia.org/wiki/Atom_(text_editor)) (now discontinued). Source: [One Dark](https://github.com/atom/one-dark-syntax)

![One Dark colors](./themes/previews/one_dark.svg)

### One Light

The light companion to One Dark, on a soft off-white. Source: [One Light](https://github.com/atom/one-light-syntax)

![One Light (light) colors](./themes/previews/one_light.svg)

### OneHalf Dark

A clean take on the One palette, bundled with `bat`. Source: [One Half](https://github.com/sonph/onehalf)

![OneHalf Dark colors](./themes/previews/onehalf_dark.svg)

### OneHalf Light

The light half, bundled with `bat`. Source: [One Half](https://github.com/sonph/onehalf)

![OneHalf Light colors](./themes/previews/onehalf_light.svg)

### Rosé Pine

Muted gold, rose, and pine on a dark plum background. Source: [Rosé Pine](https://github.com/rose-pine/rose-pine-theme)

![Rosé Pine colors](./themes/previews/rose_pine.svg)

### Rosé Pine Dawn (light)

The light Rosé Pine variant, on a warm off-white. Source: [Rosé Pine](https://github.com/rose-pine/rose-pine-theme)

![Rosé Pine Dawn (light) colors](./themes/previews/rose_pine_dawn.svg)

### Snazzy

Bright and cheerful, known to `bat` users as Sublime Snazzy. Source: [hyper-snazzy](https://github.com/sindresorhus/hyper-snazzy)

![Snazzy colors](./themes/previews/snazzy.svg)

### Solarized Dark

A carefully balanced, lower-contrast palette on deep teal. Source: [Solarized](https://github.com/altercation/solarized)

![Solarized Dark colors](./themes/previews/solarized_dark.svg)

### Solarized Light

The same Solarized accents on a warm cream background. Source: [Solarized](https://github.com/altercation/solarized)

![Solarized Light colors](./themes/previews/solarized_light.svg)

### Synthwave '84

Neon pinks, yellows, and cyan, straight from the 80s. Source: [Synthwave '84](https://github.com/robb0wen/synthwave-vscode)

![Synthwave '84 colors](./themes/previews/synthwave_84.svg)

### Tokyo Night

Cool blues and soft accents on deep indigo, inspired by city lights. Source: [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme)

![Tokyo Night colors](./themes/previews/tokyo_night.svg)

### Tokyo Night Storm

Tokyo Night on a lighter, stormier blue-gray. Source: [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme)

![Tokyo Night Storm colors](./themes/previews/tokyo_night_storm.svg)

### Visual Studio Dark+

The familiar VS Code default dark colors. Source: [VS Code](https://github.com/microsoft/vscode)

![Visual Studio Dark+ colors](./themes/previews/vscode_dark_plus.svg)

### Zenburn

Soft, low-contrast colors that are easy on the eyes. Source: [Zenburn](https://github.com/jnurmine/Zenburn)

![Zenburn colors](./themes/previews/zenburn.svg)
