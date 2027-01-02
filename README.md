<!--
<h1>
    <img src="assets/up_folder_icon.svg" alt="Icon representing directory navigation with up script" width="35px">
    Navigate <code>up</code> the Directory Tree with Ease | Bash & Zsh Navigation Script
</h1>
-->

📜 **Contents:** ▶️ [Demos](#demos) · ⭐ [Features](#features) · ⚙️ [Install](#install) · ⌨️ [Usage](#usage) · 🕘 [Path History](#path-history) · 🎛️ [Configuration](#configuration) · 🧹 [Uninstall](#uninstall)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/up_penrose_stairs-dark.svg">
  <img src="assets/up_penrose_stairs-light.svg" alt="Penrose stairs showing up and ph commands" title="The Penrose stairs, a.k.a. the impossible staircase" width="980">
</picture>

<div align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Tests](https://github.com/LittleWalter/up/actions/workflows/test.yml/badge.svg)](https://github.com/LittleWalter/up/actions/workflows/test.yml)
[![Devlog](https://img.shields.io/badge/Devlog-View-blue)](DEVLOG.md)
[![Bash lines of code](https://api.octocounts.com/badge/LittleWalter/up?lang=Bash)](https://octocounts.com/github/LittleWalter/up)
[![Shell lines of code](https://api.octocounts.com/badge/LittleWalter/up?lang=Shell)](https://octocounts.com/github/LittleWalter/up)

</div>

`up` is a Bash and Zsh script for jumping to parent and ancestor directories by number or name, with autocomplete and regex support. Browse them with `fzf`, and optionally track your path history.

<a id="demos"></a>
## ▶️ Bash & Zsh Demos

![vhs animation showing the up script in action](assets/demos/up_vhs_demo_animation.gif "See `up` in action using charmbracelet’s `vhs` tool in Bash!")

📼 *Animated GIF generated programmatically with [`vhs`](https://github.com/charmbracelet/vhs).*

<details>
<summary>🎥 <b>Zsh Demo</b></summary>

![Manually recorded animation of the up script in action](assets/demos/up_example_use_animation.gif "See `up` in action with a handcrafted screengrab using Zsh!")

*Animated GIF captured manually with [LICEcap](https://www.cockos.com/licecap/).*

</details>

<a id="features"></a>
## ⭐ Key Features

- **Jump by index or name:** `up 3`, or `up src`, with tab completion for directories and flags (Unicode and special characters included).
- **Regex matching:** starts with, ends with, or anywhere, with optional case-insensitivity.
- **Interactive picking:** browse ancestors and history with 🌸 [`fzf`](https://github.com/junegunn/fzf).
- **Path history (optional):** including jumps made with `cd`, [`zoxide`](https://github.com/ajeetdsouza/zoxide), [`jump`](https://github.com/gsamokovarov/jump), and friends. Command `history`, [`atuin`](https://atuin.sh/), etc. can serve as a longer-term record, while `up` can be used as a path workspace.
- **Bash and Zsh:** all shell script, so there’s nothing to compile and it’s easy to bend to your liking.

<a id="install"></a>
## ⚙️ Install

### Requirements

Core `up` functionality works without most of the following CLI tools.

| Tools | Used for | Required? |
| --- | --- | --- |
| Bash or Zsh | Everything | Yes |
| [`fzf`](https://github.com/junegunn/fzf) | Interactive jumps: `-f`, `-F`, `-R`, `-m` | Optional, but recommended for interactivity |
| [`eza`](https://github.com/eza-community/eza) | Icon-rich `tree` and `ls` previews in `fzf` | Optional |
| [`tree`](https://oldmanprogrammer.net/source.php?dir=projects/tree) | `fzf` directory previews when `eza` is not installed | Optional |
| `ls`, `stat` | `fzf` preview panes | Standard tools |
| [`bat`](https://github.com/sharkdp/bat)/`batcat`, [`less`](https://en.wikipedia.org/wiki/Less_(Unix)), [`most`](https://en.wikipedia.org/wiki/Most_(Unix)), [`more`](https://en.wikipedia.org/wiki/More_(command)) | Paging through long output | Optional; `cat` used as fallback |
| [`pbcopy`](https://man.freebsd.org/cgi/man.cgi?query=pbcopy&apropos=0&sektion=1&manpath=macOS+27.3.1&format=html) (macOS), [`wl-copy`](https://github.com/bugaevc/wl-clipboard) (Wayland), [`xclip`](https://github.com/astrand/xclip) or [`xsel`](https://github.com/kfish/xsel) (X11/BSD), [`clip.exe`](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/clip) (Windows), [`termux-clipboard-set`](https://wiki.termux.com/wiki/Termux-clipboard-set) (Android) | Copy to system clipboard | Optional, but required for copying path history to clipboard |
| [Nerd Font](https://www.nerdfonts.com/) | Icons in the default `fzf` headers and `eza` output | Optional, but recommended |
| [`rmd`](bin/README.md) (bundled in `bin/`) | Deleting paths from `fzf` with a key binding, as in the [sample](examples/up_settings.conf) [configuration](docs/configuration.md#configuration-file-format) | Optional |

Versions, standard tools, and supported terminals → ✅ **[Requirements](docs/requirements.md)**

### Bash

```sh
git clone https://github.com/LittleWalter/up ~/.local/share/shell/up
echo 'source ~/.local/share/shell/up/up.bash' >> ~/.bashrc
echo 'source ~/.local/share/shell/up/up_completion.bash' >> ~/.bashrc
```

On macOS, you may need `~/.bash_profile` instead of `~/.bashrc`.

<details>
<summary>🤚 <b>Manual Bash Installation</b></summary>


Clone the repo to your desired path:

```sh
git clone https://github.com/LittleWalter/up ~/.local/share/shell/up
```

Add to your config (`.bashrc`):

```sh
source ~/.local/share/shell/up/up.bash
source ~/.local/share/shell/up/up_completion.bash
```

</details>

### Zsh

```sh
git clone https://github.com/LittleWalter/up ~/.local/share/shell/up
echo 'autoload -U +X compinit && compinit' >> ~/.zshrc
echo 'autoload -U +X bashcompinit && bashcompinit' >> ~/.zshrc
echo 'source ~/.local/share/shell/up/up.bash' >> ~/.zshrc
echo 'source ~/.local/share/shell/up/up_completion.bash' >> ~/.zshrc
```

<details>
<summary>🤚 <b>Manual Zsh Installation</b></summary>

Clone the repo to your desired path:

```sh
git clone https://github.com/LittleWalter/up ~/.local/share/shell/up
```

Add to your config (`.zshrc`):

```sh
# Enable Zsh completion w/ Bash completion compatibility
autoload -U +X compinit && compinit
autoload -U +X bashcompinit && bashcompinit

source ~/.local/share/shell/up/up.bash
source ~/.local/share/shell/up/up_completion.bash
```

</details>

### Optional Extras

- [`man` pages](man/README.md): `cd ~/.local/share/shell/up/man/ && bash install_man_pages.bash`
- [`tldr` pages](tldr/README.md): quick examples of `up` and `ph`
- [`rmd`](bin/README.md): a safer `rm -rf`, handy for deleting paths from `fzf`

> [!TIP]
> 🏡 **`HOME` Directory Organization**
>
> To reduce clutter in `HOME`, I recommend following the [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/) and installing `up` somewhere under `XDG_DATA_HOME`.
>
> These variables are often unset, in which case the spec’s defaults apply. To use them in your own paths, define them in `.bashrc` for Bash, or `.zshenv` (preferred) or `.zshrc` for Zsh:
>
> ```sh
> export XDG_CONFIG_HOME="$HOME/.config"      # Configuration files
> export XDG_DATA_HOME="$HOME/.local/share"   # Persistent application data
> export XDG_STATE_HOME="$HOME/.local/state"  # History, logs, and other state
> export XDG_CACHE_HOME="$HOME/.cache"        # Data that's safe to delete
> ```
>
> See [XDG Base Directory variables](https://specifications.freedesktop.org/basedir/latest/#variables) for more.

<a id="usage"></a>
## ⌨️ Usage

<details>
<summary>❓ <b>`up --help` Screenshot</b></summary>

![up --help screenshot](assets/screenshots/up_help_screenshot.jpg "`up --help` has detailed usage information")

</details>

```sh
# Basic navigation
up              # Parent directory
up 3            # Up three levels
up src          # Nearest ancestor named src (try up <tab>)
up -f           # Pick an ancestor w/ fzf
up -v 2         # Show where you came from and landed
up -r SSD       # Nearest ancestor matching regex (POSIX extended)
up -i ssd       # Same, ignoring case

# Mirroring `cd` behavior
up -            # Previous directory
up ~            # HOME directory

# More information
up --help       # Every flag and environment variable
up -E           # Show your environment settings w/ color samples
man up          # Optional: manual page (recommended)
tldr up         # Optional: `tldr` page for concise examples
```

More examples, aliases, and `fzf` options → ⌨️ **[Usage guide](docs/usage.md)**

<a id="path-history"></a>
## 🕘 Path History (Optional)

Turn it on in your shell config:

```sh
# Use `alias <command_name>=up_passthru <command_name>` to capture `cd`, `zoxide`, etc.
export _UP_ENABLE_HIST=true
```

Or within the [configuration file](docs/configuration.md#config-file):
```sh
_UP_ENABLE_HIST=true
```

```sh
# List and pick from all history entries
up -l             # List path history by recency
up -F             # Same, but w/ interactive fzf picker
ph                # Same, but calling w/ `ph` (path history) wrapper
up -R 2h          # Pick paths from the last two hours
ph 5              # Jump to the 5th most recent path
up -j 5           # Same, but using `up` directly

# List and pick by frequency (no path duplication)
up -L             # List path history by frequency
up -m             # Same, but w/ interactive fzf picker
ph -m             # Same, just a synonym

# Search history entries (uses `grep -E`: POSIX extended regex matching)
up -g config      # List history paths matching a regex
ph --find config  # Same, using `ph` wrapper

# Copy, clean, and clear history entries
up --yank         # Copy latest path to clipboard, as ~/some/path/…
up -Y             # Same, but copies the absolute path to clipboard
up -y 42          # Copy the 42nd most recent path to clipboard
up -p             # Prune paths that no longer exist on filesystem
up -vc 6m         # Show and confirm removal of history items over 6 months
```

To log jumps made with other commands and history-related usage → 🕘 **[Path History guide](docs/history.md)**

<a id="configuration"></a>
## 🎛️ Configuration

Set `_UP_*` variables in your shell config or in `~/.config/up/up_settings.conf` (default). See the **[Configuration guide](docs/configuration.md)** for styles and paging, or borrow one of the [color themes](examples/themes/README.md).

> [!TIP]
> Refer to the [sample configuration file](./examples/up_settings.conf) for inspiration.

<a id="uninstall"></a>
## 🧹 Uninstall

`up` installs no background services: remove the lines you added to your config and delete the files.

<details>
<summary>🗑️ <b>Uninstall Steps</b></summary>

1. Remove the `source` lines for `up.bash` and `up_completion.bash` from your `.bashrc`, `.bash_profile`, or `.zshrc`, along with any `up_passthru` aliases and `_UP_*` variables you added.
2. Remove the man pages, if you installed them (do this before deleting the repository, since the script lives there). This removes the `rmd` man page too:

    ```sh
    cd ~/.local/share/shell/up/man
    ./install_man_pages.bash --uninstall
    ```

3. If you linked `rmd` onto your `PATH`, remove the link (or copy):

    ```sh
    rm ~/.local/bin/rmd
    ```

4. Delete the cloned repository:

    ```sh
    rm -rf ~/.local/share/shell/up
    ```

5. Optionally, delete files `up` created: the settings directory `~/.config/up/` and the history log (`~/.cache/up_history.log` by default, or wherever `_UP_HISTFILE` points).

</details>
