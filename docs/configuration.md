[← Back to the main README](../README.md)

📜 **Contents:** 🌎 [Env](#env) · 🐚 [Shell Config](#shell-config) · 📄 [Config File](#config-file) · 🫟  [Style Environment Variables](#style-environment-variables)  · 📟  [Paging](#paging)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/configuration-dark.svg">
  <img src="../assets/banners/configuration-light.svg" alt="Configuration" width="980">
</picture>

`up` offers two straightforward methods to configure environment variables: directly in your shell configuration or through an optional configuration file.

For a complete list of available environment variables and their default values, refer to `up --help` or consult the optional man page.

<a id="env"></a>
## 🌎 Environment Variables — Checking Settings

Use `-E` / `--env` to see what `up` is using right now:

```sh
up -E
up --env -n    # Without the pager
```

It lists every variable `up` reads, the value in effect, and whether it is set (by your shell or the configuration file) or a default. Style variables also show a line of sample text, which makes it quick to try out a theme. An excerpt:

```text
  _UP_HISTSIZE            250  (default)
  _UP_PWD_STYLE           \033[0;32m  (default)
      sample: pwd: ~/projects
```

In your terminal, the sample is drawn in that style, unless color is off (`-N` or `NO_COLOR`). Most settings are read when `up` loads, so reload your shell after changing one.

<a id="shell-config"></a>
## 🐚 **Option 1:** Add to Your Shell Configuration

Define environment variables directly in your shell configuration file (`.bashrc`, `.zshrc`, or `.zshenv`). This approach integrates seamlessly into your existing shell setup:

```bash
export _UP_NO_STYLES=true
export _UP_HISTFILE=$HOME/.cache/up/up_history.log
export _UP_HISTSIZE=1000
export _UP_ALWAYS_VERBOSE=true
…
```

<a id="config-file"></a>
## 📄 **Option 2:** Specify a Configuration File

You can centralize your environment variable definitions in a dedicated configuration file. By default, `up` looks for `~/.config/up/up_settings.conf`. To use a custom path, set the `_UP_CONFIG_FILE` environment variable:

```bash
export _UP_CONFIG_FILE=$HOME/.config/up/my_custom_config.conf
```

A sample file is included at [`examples/up_settings.conf`](../examples/up_settings.conf). To use it:

```sh
mkdir -p ~/.config/up
cp ~/.local/share/shell/up/examples/up_settings.conf ~/.config/up/
```

### Configuration File Format

The configuration file sets `up`’s options using shell syntax:

```sh
_UP_NO_PAGER=false
_UP_EXCLUDED_PATHS=(
    "/"
    "$HOME"
)
_UP_DIR_CHANGE_STYLE="\033[38;2;249;226;175m"
```

Arrays need `(` and `)` on separate lines, with one option per line. Other values must fit on one line.

Variables are expanded automatically (e.g., `$HOME` becomes `/home/user`). If a setting is defined in both your shell configuration and this file, the shell’s value wins.

> [!IMPORTANT]
> The samples in [`./examples/`](../examples/) include the author’s personal setup. It uses [`eza`](https://github.com/eza-community/eza), the [GNU Coreutils](https://www.gnu.org/software/coreutils/) version of `stat` (installed as `gstat`), and the bundled [`rmd`](../bin/README.md) script for the `ctrl-d` delete binding. Without Coreutils, replace `gstat` with `stat`; without `rmd`, remove the `ctrl-d` binding.

<a id="style-environment-variables"></a>
## 🫟 Style Environment Variables

![up example using the Catppuccin Mocha theme for style output](../assets/up_catppuccin_mocha_theme_example.jpg "Style example: Catppuccin Mocha theme in WezTerm")
___Example:___ _The dark pastel tones of Catppuccin Mocha_

Define output styles to tailor how directory changes, errors, and other terminal messages appear. Setting environment variables allows you to enhance readability and match colors to your terminal theme.

Set ANSI escape sequences in your shell configuration file (i.e., `.bashrc`, `.zshrc`, or `.zshenv`) to avoid editing `up.bash` manually.

* `_UP_DIR_CHANGE_STYLE` for the number of parent directories jumped.
    - Default: Orange (`\033[0;33m`)
* `_UP_ERR_STYLE` for error messages.
    - Default: Red (`\033[0;31m`)
* `_UP_OLDPWD_STYLE` for the previous directory.
    - Default: Light Gray (`\033[0;37m`)
* `_UP_PWD_STYLE` for your current working directory.
    - Default: Light Green (`\033[0;32m`)
* `_UP_REGEX_STYLE` for regular expression patterns, e.g., `'^big_kahuna_.urger$'`.
    - Default: Cyan (`\033[0;36m`)
* `_UP_STRIPE_STYLE` for every second row of a list.
    - Default: Cyan (`\033[0;36m`)

### Row Striping

The history list (`-l`), the search results (`-g`), the frequency list (`-L`), and the paths shown by `-v` with `--clear` or `--prune-hist` alternate between plain and styled rows. Striped rows are padded to the longest line, so a background color forms even bars:

```bash
export _UP_STRIPE_STYLE="\033[48;2;51;52;70m"  # Background stripe for Catppuccin Mocha
export _UP_NO_STRIPES=true                     # Or turn striping off
```

Nothing is striped when the output is piped or redirected, or when `_UP_NO_STYLES` is `true`. The `fzf` pickers use their own `--color` options instead.

### Default Colors

Default values represent standard ANSI colors, which work reliably across most terminal emulators.

Some terminal emulators may be flexible displaying basic colors and automatically match your preconfigured terminal theme, depending on the capabilities of your terminal emulator (e.g., [WezTerm](https://wezterm.org/) for advanced color support).

> [!TIP]
> Refer to [`./examples/themes/`](../examples/themes/) or [this GitHub Gist](https://gist.github.com/JBlond/2fea43a3049b38287e5e9cefc87b2124) for more styling ideas.

### Turning Off Styling

To turn off styling and display plaintext only, add the following line to `.bashrc`, `.zshrc`, or `.zshenv`:

```bash
export _UP_NO_STYLES=true
```

### Turning Off Color

To drop color but keep bold and underline, use `-N` / `--no-color` for a single run, or set [`NO_COLOR`](https://no-color.org) to any value:

```bash
up -N -l              # One run; also -lN
NO_COLOR=1 up -F      # Same, through the environment
export NO_COLOR=1     # Always (other programs honor this too)
```

In the `fzf` pickers, `up` then passes `--no-color`, which overrides the `--color` options in your `_UP_FZF_*` arrays and `FZF_DEFAULT_OPTS`. In your preview and key-binding commands, it changes `--color=always` to `--color=never` and `tree -C` to `tree -n`, and it sets `NO_COLOR` for them. Other ways of forcing color in a custom command, or preview commands set in `FZF_DEFAULT_OPTS`, may still show color.

Like `-n`, `-N` goes in any position for `up` and `ph`, but must come before the command for `up_passthru`.

<a id="paging"></a>
## 📟 Paging

Help text (`up`, `ph`, and `up_passthru`) and history lists (`-l`, `-L`) use the first available of `bat`, `less`, `most`, or `more`. To pick your own, set `_UP_PAGER_PATH` to a command name or full path (without options). To always print directly, set `_UP_NO_PAGER`:

```bash
export _UP_PAGER_PATH="/usr/bin/less"
export _UP_NO_PAGER=true
```

To skip the pager just once, pass `-n` or `--no-pager` in any position, e.g., `up -l -n`, `up -ln`, or `ph --list --no-pager`. For `up_passthru`, it must be the first argument.

Output that is piped or redirected is never paged.
