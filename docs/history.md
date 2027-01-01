← 📙 [Documentation](README.md)

📜 **Contents:** 🎚️ [Enable](#enable) · ❌ [Exclusions](#exclude) · `⫶☰` [List](#list) · `⁀➴` [Jump](#jump) · 🔎 [Find](#find) · 📋 [Copy](#yank) · 📏 [Size](#log-size) · 🗑️ [Clear & Prune](#clear-and-prune) · 🌸 [`fzf`](#fzf) · 📦 [Wrappers](#wrappers)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/up_penrose_triangle-dark.svg">
  <img src="../assets/up_penrose_triangle-light.svg" alt="Penrose triangle showing how up fits with your tools" title="The Penrose triangle, a.k.a. the Penrose tribar or the impossible triangle" width="900">
</picture>

# Path History (Optional)

Keep track of directory changes with a plain-text history log.

Path history is disabled by default.

Choose which directory-changing commands to track using [`up_passthru`](#up-passthru), otherwise paths are only recorded with `up`.

<a id="enable"></a>
## 🎚️ Enable Path History

To enable path history tracking in up, add the following to your `.bashrc`, `.zshrc`, or `.zshenv`:

```bash
export _UP_ENABLE_HIST=true
```

By default, the path history file is located at `~/.cache/up_history.log` with a maximum size (in lines) of 250.

Export the `_UP_HISTFILE` and `_UP_HISTSIZE` to your preferred path and maximum size in `.bashrc`, `.zshrc`, or `.zshenv`.

```bash
export _UP_HISTFILE="$XDG_CACHE_HOME/up/up_path_history.log"
export _UP_HISTSIZE=1000
```

> [!TIP]
> **Configuration File**
>
> Keep your shell configuration clean by avoiding a large list of `up`-specific environment variables. Instead, put them in a dedicated configuration file, such as:
> ```sh
> ~/.config/shell/up/up_settings.conf
> ```
>
> Refer to the [example configurations](../examples/README.md) for more information, or take a look at the [full sample configuration](../examples/up_settings.conf).

<a id="exclude"></a>
## ❌ Exclude Paths from History

Exclude paths from history logging with the `_UP_EXCLUDED_PATHS` environment variable in `.bashrc`, `.zshrc`, or `.zshenv`:

```bash
_UP_EXCLUDED_PATHS=(
  "$HOME"
  "$HOME/.Trash"
  "$HOME/.ssh"
  "/tmp"
  "/var/log"
)
export _UP_EXCLUDED_PATHS
```

> [!WARNING]
> **Path Exclusion Limitations**
>
> `_UP_EXCLUDED_PATHS` accepts full paths only; relative paths and [glob patterns](https://en.wikipedia.org/wiki/Glob_(programming)) are not supported. Ensure that all entries are formatted correctly and represent valid directories or files to avoid unexpected behavior.

<a id="list"></a>
## `⫶☰` List All History Entries

While the history file is ordered by oldest to newest, path histories are indexed by most recent.

```sh
$ up -l
$ up --list-hist
```

To show the list of most frequently visited paths, use `-L`, `--list-freq` flags:

```sh
$ up -L
$ up --list-freq
```

Every second row is striped to make long lists easier to scan. See [Row Striping](configuration.md#row-striping) to change the color or turn it off.

<a id="jump"></a>
## `⁀➴` Jump to a Specific History Index

`-j` / `--jump-hist` changes directory to a given history index from `-l` / `--list-hist`. Use `ph` to skip the flag.

```sh
$ up -j 42  # Jump to the 34th most recent tracked path
$ ph 42     # Same, but with `ph` wrapper
```

<a id="find"></a>
## 🔎 Find History Entries w/ Regex

`-g` / `--find-hist` lists the history entries whose path matches a regex, as searched by [`grep -E`](https://en.wikibooks.org/wiki/Regular_Expressions/POSIX-Extended_Regular_Expressions) (`--extended-regexp`). With `ph`, use `-g` / `--find`:

```sh
$ up -g 'projects/.*/tests$'  # Paths ending in `tests`, somewhere under `projects`
$ up -ig downloads            # Ignore case
$ ph --find up                # Paths containing `up`
```

Each result keeps its index from `-l`, so you can follow up with `-j` to jump there or `-y` to copy it.

Paths are matched as stored, starting at `/`, although they’re shown with `~` in place of your home directory. Quote the regex so your shell doesn’t expand it.

<a id="yank"></a>
## 📋 Copy a Path to the Clipboard

`-y` / `--yank` copies a history path without changing directory, with `~` in place of your home directory. `-Y` / `--yank-full` copies the full path instead. Both take the same index as `-j`; without one, they copy the most recent entry (last logged directory change).

```sh
$ up -y        # Copy the most recent path
$ up -vy 3     # Copy the 3rd most recent path and show it
up: copied to clipboard: ~/projects/up
$ up -vY 3     # Same entry, full path
up: copied to clipboard: /home/mwallace/projects/up
$ ph --yank 3  # Same as `up -y 3`, with `ph`
```

The path is copied with no trailing newline. Paths outside your home directory are the same with either flag. A quoted `~` isn’t expanded by the shell, so use `-Y` if you plan to paste the path inside quotes. It’s an error if history is disabled or empty. It also works over SSH. See [Clipboard](requirements.md#clipboard) for the supported tools and terminal setup.

<a id="log-size"></a>
## 📏 History Log File Size

Display the size of the history with `-S` / `--size`:

```sh
$ up --size
up: history size: [=================...] 88% (221/250)
```

<a id="clear-and-prune"></a>
## 🗑️ Clear and Prune History Entries

Clear history entries with `-c` / `--clear` and passing a timeframe argument in the form `<integer>(min|h|d|m)`, where `min` represents minutes, `h` for hours, `d` for days, and `m` for months.

For example, to remove history entries older than 5 days:

```sh
$ up --clear 5d
up: cleared 31 history entries older than 5d: ~/.cache/up_history.log
```

To clear all history, pass no timeframe argument:

```sh
$ up -c
up: history file cleared: /home/mrpink/.cache/up_history.log
```

Add the verbose flag (`-v`) to `-c` / `--clear` to display and confirm the removed paths. The order doesn’t matter: `-vc`, `-cv` and `--clear --verbose` all ask first.

```sh
$ up -vc 12h
Removing 14 Entries:
  2025-04-13 22:58:09 ~
  2025-04-13 23:34:30 ~/.cache
  2025-04-13 23:36:25 ~
  2025-04-14 01:51:14 ~/.local
  2025-04-14 01:51:19 ~/.local/share
  2025-04-14 01:51:24 ~/.local/share/bin
  2025-04-14 01:51:36 ~
  2025-04-14 01:52:39 ~/bin
  2025-04-14 01:54:11 ~
  2025-04-14 01:59:55 ~/.local/share/bin
  2025-04-14 02:00:06 ~/.local/share/bin/.fzf
  2025-04-14 02:00:14 ~/.local/share/bin/.fzf/bin
  2025-04-14 02:00:38 ~
  2025-04-14 02:07:08 ~/.config
  2025-04-14 02:07:15 ~
Confirm clear of path history entries older than 12h (y/N): y
up: cleared 14 history entries older than 12h: ~/.cache/up_history.log
```

Prune missing paths in history file with `-p` / `--prune-hist`:

```sh
$ up --prune-hist
up: pruned history: removed 28 invalid paths (24 remaining, max: 250)
```

<a id="fzf"></a>
## 🌸 Use `fzf` (Fuzzy Finder) to Inspect and Jump Path History

```sh
$ up -F
$ up --fzf-hist
```

To filter by most recent paths, use `-R`, `--fzf-recent` flags passing `<integer>[min|h|d|m]` argument:

```sh
$ up -R                 # Paths accessed in the last hour
$ up --fzf-recent 15min # Paths accessed in the last 15 minutes
$ up -R 5h              # Paths accessed in the last 5 hours
$ up -R 2d              # Paths accessed in the last 2 days
$ up -R 1m              # Paths accessed in the last month
```

To filter by the most frequently visited paths, use `-m`, `--fzf-freq` flags:

```sh
$ up -m
$ up --fzf-freq
```

### Customizing `fzf` Options for Paths in History

When [`eza`](https://github.com/eza-community/eza) is not installed, the default `fzf` options for listing historic paths are:

```sh
FZF_HISTOPTS_DEFAULT=(
        --height=50%
        --layout=reverse
        --prompt="󰜊 Path: "
        --header="󰌑 cd   ^P   Missing Paths Omitted"
        --preview-window=hidden
        --preview="tree -C {1}"
        --bind="ctrl-l:change-preview(ls --color=always -lAh {1})"
        --bind="ctrl-t:change-preview(tree -C {1})"
        --bind="ctrl-i:change-preview(echo '\`stat\` Information:'; stat {1})"
        --bind="ctrl-p:toggle-preview"
        --bind="ctrl-j:preview-page-down,ctrl-k:preview-page-up"
        --preview-window=70%,border-double,top
        --preview-label="[ 󰈍 ^L   ^T   ^I   ^J   ^K ]"
)
```

The preview window is hidden by default; `Ctrl-P` to toggle the preview window.

In the header, "Missing Paths Omitted" denotes non-jumpable paths in history are skipped.

### Example: `fzf` Options for Paths in History

To customize the display of `fzf`, export `_UP_FZF_HISTOPTS` within `.bashrc`, `.zshrc`, or `.zshenv`.

```sh
# Example: Define array-based fzf options w/ `ls -A` preview
_UP_FZF_HISTOPTS=(
    --height=50%
    --layout=reverse
    --prompt="Select: "
    --preview="ls -A {1}"
    --bind="ctrl-p:toggle-preview"
)
export _UP_FZF_HISTOPTS
```

<a id="wrappers"></a>
## 📦 `up` Wrapper Functions

To access the following wrapper functions, set the `_UP_ENABLE_HIST` environment variable within `.bashrc`, `.zshrc`, or `.zshenv`:

```bash
export _UP_ENABLE_HIST=true
```

<a id="up-passthru"></a>
### `up_passthru` Helper Function

By default, `up` only tracks its own path history when `_UP_ENABLE_HIST=true` is exported.

To capture and track global path histories, use the `up_passthru` helper function by adding aliases to `.bashrc` and `.zshrc`.

<details>
<summary>🖼️ <b>`up_passthru --help` Screenshot</b></summary>

![`up_passthru --help` Screenshot](../assets/screenshots/up_passthru_screenshot.jpg "`up_passthru --help` screenshot")

</details>

#### Examples

```bash
# Record directory changes made by other commands in up's history.
# Put these AFTER sourcing up.bash and initializing the tools they wrap.

# Shell builtins
alias cd='up_passthru cd'
alias pushd='up_passthru pushd'
alias popd='up_passthru popd'

# zoxide
alias z='up_passthru z'
alias zi='up_passthru zi'     # interactive picker

# jump or autojump (both commonly use `j`)
alias j='up_passthru j'

# File managers, via their "cd on quit" shell functions
alias y='up_passthru y'       # yazi
alias br='up_passthru br'     # broot
alias n='up_passthru n'       # nnn
alias lf='up_passthru lfcd'   # lf

# Your own functions (define them before the alias)
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }        # make path & cd into it
alias mkcd='up_passthru mkcd'

cdg() { cd "$(git rev-parse --show-toplevel)"; }  # jump to Git repo root
alias cdg='up_passthru cdg'
```

### `ph` (Path History) Wrapper Function

`ph` is a wrapper for `up` that focuses on path history navigation.

If you are tracking path history of `cd`, `zoxide`, `jump`, etc., using `up_passthru`, this is a more intuitive interface.

<details>
<summary>🖼️ <b>`ph --help` Screenshot</b></summary>

![ph --help screenshot](../assets/screenshots/ph_help_screenshot.jpg "`ph --help` is an `up` wrapper for path history")

</details>

### Keybind for `ph` (Optional)

To launch `ph` with a shortut, add a widget to your shell configuration. This example uses `Ctrl-G`, which normally only aborts the current line (`Ctrl-C` does the same).

Zsh (`.zshrc`):

```zsh
ph-widget() {
  zle push-line         # stash whatever you were typing
  BUFFER=" ph"          # leading space: skipped by HIST_IGNORE_SPACE, if set
  zle accept-line
}
zle -N ph-widget
bindkey '^G' ph-widget  # Ctrl+G
```

Bash (`.bashrc`):

```bash
bind '"\C-g": "\C-a\C-k ph\n"' # Ctrl+G; clears the current line first
```

> [!TIP]
> Avoid `Ctrl-P` (previous history) and `Ctrl-H` (Backspace in some terminals). Before binding any key, check for conflicts with `bindkey` in Zsh or `bind -P` in Bash. With a Zsh vi-mode plugin, the binding applies to insert mode only; bind it again in command mode with `bindkey -M vicmd '^G' ph-widget` if you want it there.
