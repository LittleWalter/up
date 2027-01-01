← 📙 [Documentation](README.md)

📜 **Contents:** `⁀➴` [Index](#index) · 📛 [Name](#name) · `.*` [Regex](#regex) · 🌸 [`fzf`](#fzf) · 🌎 [Env](#env) · 📣 [Verbose](#verbose) · 🏡 [Home & Prev](#home)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/usage-dark.svg">
  <img src="../assets/banners/usage-light.svg" alt="Usage" width="980">
</picture>

<details>
<summary>❓ <b>`up --help` Screenshot</b></summary>

![up --help screenshot](../assets/screenshots/up_help_screenshot.jpg "`up --help` has detailed usage information")

</details>

<a id="index"></a>
## `⁀➴` Jump by Ancestor Index

```sh
$ up <optional: integer>
```

### Jump 1 Directory

```sh
$ pwd
/Volumes/WD_SSD_1TB/Pictures/wallpapers/apple
$ up
$ pwd
/Volumes/WD_SSD_1TB/Pictures/wallpapers
```

### Jump 3 Directories

```sh
$ up 3
$ pwd
/Volumes/WD_SSD_1TB
```

<a id="name"></a>
## 📛 Jump by Directory Name

### Display the Autocomplete List

```sh
$ up <tab>
/            Pictures/    Volumes/     WD_SSD_1TB/  wallpapers/
```

### Autocomplete Directory Name with Prefix

To autocomplete the only directory that starts with `Pic`:

```sh
$ up Pic<tab>
$ up Pictures/
```

<a id="regex"></a>
## `.*` Jump by Regex of Directory Name

Patterns are [POSIX extended regular expressions](https://en.wikibooks.org/wiki/Regular_Expressions/POSIX-Extended_Regular_Expressions), as in `grep -E`, matched against each directory name.

- **`-i` / `--ignore-case`**: Perform case-insensitive regex jumps with the `-s`, `-e`, and `-r` flags.
- **`-s` / `--starts-with`**: Jump to the nearest directory that starts with a given regex pattern.
    - Automatically prefixes your regex with `^` for matching at the start.
- **`-e` / `--ends-with`**: Jump to the nearest directory that ends with a given regex pattern.
    - Appends your regex with `$` for matching at the end.
- **`-r` / `--regex`**: Jump to the nearest directory that matches any part of your regex.
- **`-x` / `--exact`**: Jump to an exact directory name match (default behavior).
    - Useful when `_UP_REGEX_DEFAULT=true` is exported for regex-based navigation by default.

Example: To jump to the closest directory containing `SSD` within `/Volumes/WD_SSD_1TB/Pictures/wallpapers/apple`:

```sh
$ up -r SSD
$ pwd
/Volumes/WD_SSD_1TB
```
Example: To jump to the same location ignoring case:

```sh
$ up -i ssd
$ pwd
/Volumes/WD_SSD_1TB
```

### `_UP_REGEX_DEFAULT` Environment Variable

Prefer regex-based navigation every time without the need for explicit flags? Add the following line to `.bashrc`, `.zshrc`, or `.zshenv`:


```sh
export _UP_REGEX_DEFAULT=true
```

Use the `-x` flag for exact matches to temporarily disable this behavior.

```sh
$ pwd
/Volumes/WD_SSD_1TB/Pictures/wallpapers/apple
$ up -x Volumes
$ pwd
/Volumes
```

> [!TIP]
> **Aliases**
>
> Short aliases save typing and leave `up`’s default behavior unchanged. Check that a name is free with `command -v <name>`, then add it to `.bashrc` or `.zshrc`:
>
> ```sh
> alias u='up -i'        # Jump to the nearest regex match, ignoring case
> alias m='up -m'        # Pick paths sorted by frequency in `fzf`
> alias qtr='up -R 3m'   # Pick paths accessed in the last 3 months in `fzf`
> ```
>
> To keep things manageable, you can put your aliases in a separate file and `source` it from your shell config.

<a id="fzf"></a>
## 🌸 Jump by [`fzf` (Fuzzy Finder)](https://github.com/junegunn/fzf)

To jump with an optional fuzzy finder, use the `-f` / `--fzf` flags.

```sh
# Open PWD in `fzf`
$ up -f
$ up --fzf
```

### Customizing `fzf` Options for Ancestor Paths (`PWD`)

When [`eza`](https://github.com/eza-community/eza) is not installed, the default `fzf` options for listing ancestor paths of the current working directory are:

```sh
FZF_PWDOPTS_DEFAULT=(
        --height=50%
        --layout=reverse
        --prompt=" Path: "
        --header="cd 󰌑   ^P   󱊷 /^C"
        --preview="tree -C {1}"
        --bind="ctrl-l:change-preview(ls --color=always -lAh {1})"
        --bind="ctrl-i:change-preview(echo '\`stat\` Information:'; stat {1})"
        --bind="ctrl-t:change-preview(tree -C {1})"
        --bind="ctrl-p:toggle-preview"
        --bind="ctrl-j:preview-page-down,ctrl-k:preview-page-up"
        --preview-window=70%,border-double,top
        --preview-label="[ 󰈍 ^L   ^T   ^I   ^J   ^K ]"
)
```

If `eza` is installed, then the `tree` and `ls` respective equivalents are used for preview for icon support: `eza --color=always --tree --icons {1}`, `eza --color=always --icons -laah {1}`.

Default `fzf` keybinds:

* `Ctrl-P`: Toggle preview
* `Ctrl-J` / `Ctrl-K`: Preview PGUP/PGDN
* `Ctrl-T`: [`tree`](https://github.com/Old-Man-Programmer/tree) in preview
* `Ctrl-L`: `ls --color=always -lAh` in preview
* `Ctrl-I`: `stat` information in preview

The line `--layout=reverse` will display `fzf` below the prompt line; `--height=50%` uses half of the available terminal emulator window.

> [!NOTE]
> The [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) for [icons](https://www.nerdfonts.com/) might not render in this Markdown file.

#### Example: `fzf` Options for Ancestor Paths (`PWD`)

To customize the display of `fzf`, export `_UP_FZF_PWDOPTS` within `.bashrc`, `.zshrc`, or `.zshenv`.

For example,

```sh
# Define an array of fzf options for PWD
_UP_FZF_PWDOPTS=(
        --height=50%
        --layout=reverse
        --prompt="Select: "
        --preview="ls -A {1}"
        --bind="ctrl-p:toggle-preview"
)
export _UP_FZF_PWDOPTS
```

> [!CAUTION]
> `up` ignores shell aliases for `fzf`. To change its options, use `FZF_DEFAULT_OPTS` for general settings such as colors, or `_UP_FZF_PWDOPTS` and `_UP_FZF_HISTOPTS`. `up` passes its own options on the command line, so those override `FZF_DEFAULT_OPTS` where they overlap. Setting either `_UP_*` array replaces `up`'s defaults for that picker, including its previews and key bindings.

For inspiration, check out this [detailed `fzf` guide](https://thevaluable.dev/practical-guide-fzf-example/).

<a id="env"></a>
## 🌎 Environment Variables — Check Your Settings

`up -E` / `up --env` lists the environment variables in effect, with color samples for the styles. See [🌎 Environment Variables — Checking Settings](configuration.md#env).

<a id="verbose"></a>
## 📣 Verbose Mode

Just like the `cd` command, `up` will generally not output text upon successful execution.

To display extra information such as `$OLDPWD` and `$PWD` after calling `up`:

```sh
$ up -v [integer or directory name]
$ up --verbose [integer or directory name]
```

### Verbose Mode Examples

```sh
$ up -v Pictures/
up: jumped 2 dirs to nearest: Pictures
old: /Volumes/WD_SSD_1TB/Pictures/wallpapers/apple
pwd: /Volumes/WD_SSD_1TB/Pictures
```

```sh
$ up --verbose 2
up: jumped 2 dirs
old: /Volumes/WD_SSD_1TB/Pictures/wallpapers/apple
pwd: /Volumes/WD_SSD_1TB/Pictures
```

### `_UP_ALWAYS_VERBOSE` Environment Variable

Prefer verbose mode every time without polluting your aliases? Add the following line to `.bashrc`, `.zshrc`, or `.zshenv`:

```bash
export _UP_ALWAYS_VERBOSE=true
```

<a id="home"></a>
## 🏡 Navigate to `HOME` and Previous Paths

For the sake of completeness, navigating to your `HOME` and previous paths are included.

`HOME` is the only valid full path `up` allows; all other arguments must be a single directory name.

You don’t have to be in a `HOME` directory for this to work.

```sh
$ pwd
/Volumes/WD_SSD_1TB/Pictures/wallpapers/apple
$ up ~
$ pwd
/home/mwallace
$ up -
$ pwd
/Volumes/WD_SSD_1TB/Pictures/wallpapers/apple
```
