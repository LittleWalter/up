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

Each preview shows the five style colors on the theme's background. See [`themes/`](./themes/) to install one, including optional `fzf` colors.

### Ayu Dark

![Ayu Dark colors](./themes/previews/ayu_dark.svg)

### Bluloco Dark

![Bluloco Dark colors](./themes/previews/bluloco_dark.svg)

### Catppuccin Latte (light)

![Catppuccin Latte (light) colors](./themes/previews/catppuccin_latte.svg)

### Catppuccin Macchiato

![Catppuccin Macchiato colors](./themes/previews/catppuccin_macchiato.svg)

### Catppuccin Mocha

![Catppuccin Mocha colors](./themes/previews/catppuccin_mocha.svg)

### Dracula

![Dracula colors](./themes/previews/dracula.svg)

### Dracula Soft

![Dracula Soft colors](./themes/previews/dracula_soft.svg)

### Everforest Dark

![Everforest Dark colors](./themes/previews/everforest_dark.svg)

### GitHub Dark

![GitHub Dark colors](./themes/previews/github_dark.svg)

### Gruvbox Dark

![Gruvbox Dark colors](./themes/previews/gruvbox_dark.svg)

### Gruvbox Light

![Gruvbox Light colors](./themes/previews/gruvbox_light.svg)

### Kanagawa Wave

![Kanagawa Wave colors](./themes/previews/kanagawa_wave.svg)

### Monokai

![Monokai colors](./themes/previews/monokai.svg)

### Night Owl

![Night Owl colors](./themes/previews/night_owl.svg)

### Nord

![Nord colors](./themes/previews/nord.svg)

### Nordic

![Nordic colors](./themes/previews/nordic.svg)

### One Dark

![One Dark colors](./themes/previews/one_dark.svg)

### Rose Pine

![Rose Pine colors](./themes/previews/rose_pine.svg)

### Rose Pine Dawn (light)

![Rose Pine Dawn (light) colors](./themes/previews/rose_pine_dawn.svg)

### Solarized Dark

![Solarized Dark colors](./themes/previews/solarized_dark.svg)

### Solarized Light

![Solarized Light colors](./themes/previews/solarized_light.svg)

### Tokyo Night

![Tokyo Night colors](./themes/previews/tokyo_night.svg)

### Tokyo Night Storm

![Tokyo Night Storm colors](./themes/previews/tokyo_night_storm.svg)
