[← Back to the main README](../README.md)

📜 **Contents:** 🐚 [Shell](#shell) · 🛠️ [Standard Tools](#standard-tools) · 🧩 [Optional Tools](#optional-tools) · `>_` [Terminal Emulators](#terminal-emulators) · 💻 [Development](#development)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/requirements-dark.svg">
  <img src="../assets/banners/requirements-light.svg" alt="Requirements" width="980">
</picture>

What `up` needs, what’s optional, and which terminals work nicely with it.

<a id="shell"></a>
## 🐚 Shell

`up` needs Bash or Zsh. There’s nothing to compile.

| Shell | Tested with |
| --- | --- |
| [`bash`](https://www.gnu.org/software/bash/) | `5.3.20` |
| [`zsh`](https://www.zsh.org/) | `5.9` |

In Zsh, tab completion needs `compinit` and `bashcompinit` loaded before `up.bash` and `up_completion.bash`. See [Installation](../README.md#installation).

In Bash, completing the arguments of a command wrapped by `up_passthru` needs the [`bash-completion`](https://github.com/scop/bash-completion) package.

<a id="standard-tools"></a>
## 🛠️ Standard Tools

Most systems already have these.

| Tools | Used for |
| --- | --- |
| `cat`, `cut`, `dirname`, `seq`, `tr` | Jumping, help, and general text handling |
| `awk`, `date`, `find`, `grep`, `mkdir`, `mktemp`, `mv`, `nl`, `rm`, `rmdir`, `sed`, `sleep`, `sort`, `tac`, `tail`, `touch`, `uniq`, `wc`, `xargs` | Configuration, path history, and `fzf` lists |
| `perl` | `-R` (recent paths) and clearing history by timeframe |

> [!NOTE]
> `tac` comes with GNU Coreutils and may be missing from some BSD or macOS systems. Check with:
> ```sh
> command -v tac
> ```
> 🍺 Homebrew installation:
> ```sh
> brew install coreutils
> ```

<a id="optional-tools"></a>
## 🧩 Optional Tools

### Interactive Jumping

| Tool | Used for |
| --- | --- |
| [`fzf`](https://github.com/junegunn/fzf) | `-f`, `-F`, `-R`, and `-m` |
| [`eza`](https://github.com/eza-community/eza) | Icon-rich `tree` and `ls` previews |
| [`tree`](https://oldmanprogrammer.net/source.php?dir=projects/tree) | Directory previews when `eza` isn’t installed |
| `ls`, `stat` | Preview panes. `ustat` ([uutils](https://github.com/uutils/coreutils)) or `gstat` ([GNU Coreutils](https://www.gnu.org/software/coreutils/)) is preferred over BSD `stat` for readability |

The default `fzf` options were tested with version 0.61.1 and later. Older versions may not support all of them.

### Clipboard

`-y` / `--yank` and `-Y` / `--yank-full` use the first of these that fits:

| Tool | Where |
| --- | --- |
| [`pbcopy`](https://man.freebsd.org/cgi/man.cgi?query=pbcopy&apropos=0&sektion=1&manpath=macOS+27.3.1&format=html) | macOS |
| [`wl-copy`](https://github.com/bugaevc/wl-clipboard) | Wayland, when `WAYLAND_DISPLAY` is set |
| [`xclip`](https://github.com/astrand/xclip) or [`xsel`](https://github.com/kfish/xsel) | X11, when `DISPLAY` is set |
| [`clip.exe`](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/clip) | WSL and Git Bash |
| [`termux-clipboard-set`](https://wiki.termux.com/wiki/Termux-clipboard-set) | [Termux](https://f-droid.org/packages/com.termux/) on Android |

#### Over SSH

`-y` and `-Y` copy to the machine you’re sitting at, even if the server is headless. With X11 forwarding it uses `xclip` or `xsel`. Otherwise it sends an [OSC 52](https://invisible-island.net/xterm/ctlseqs/ctlseqs.html) escape sequence through the connection (using `base64`), and your local terminal sets its clipboard. Nothing needs installing on your end, but the terminal has to cooperate:

| Local terminal | OSC 52 |
| --- | --- |
| Alacritty, foot, Ghostty, kitty, Konsole, WezTerm | Works by default |
| iTerm2 | Enable clipboard access for terminal applications in its settings |
| xterm | Blocked until `allowWindowOps` is set |
| GNOME Terminal, Ptyxis, Xfce Terminal, Terminator, Warp | Not supported |

> [!IMPORTANT]
> The terminal sends no reply, so `up` can't confirm the copy. With `-v` it says the path was sent to your terminal's clipboard.

In `tmux`, add this to `~/.tmux.conf` on the machine running `tmux`:

```
set -s set-clipboard on
```

This lets any program in a `tmux` pane set your clipboard. See the [tmux clipboard guide](https://github.com/tmux/tmux/wiki/Clipboard).

GNU Screen isn't supported. Without an SSH session or a clipboard tool, `-y` reports an error.

### Paging

Help and history lists use the first of these found, in order: [`bat`](https://github.com/sharkdp/bat) (`batcat` on some systems), `less`, `most`, `more`. Without any, `up` prints directly via `cat` as a fallback. See [Paging](configuration.md#paging) to choose your own.

### Fonts and Color

- A [Nerd Font](https://www.nerdfonts.com/) shows the icons in the default `fzf` headers and `eza` output.
- An ANSI-compatible terminal shows the styled output.
- The [color themes](../examples/themes/README.md) need 24-bit color.

### Extras

| Extra | Needs |
| --- | --- |
| [`man` pages](../man/README.md) | `man`, plus `sudo` for a system-wide install |
| [`tldr` pages](../tldr/README.md) | [Node.js `tldr`](https://github.com/tldr-pages/tldr-node-client), [`tlrc`](https://github.com/tldr-pages/tlrc), or [`tealdeer`](https://github.com/tealdeer-rs/tealdeer) (1.7.0+ to view them by name) |
| [`rmd`](../bin/README.md) | POSIX `sh`. Uses `eza`, `tree`, and `less` for richer previews if installed |
| [Sample configuration](../examples/up_settings.conf) | `eza`, `gstat`, and `rmd`, or edit out what you don’t have. Its `ctrl-d` binding uses `fzf` 0.45.0+ features |

<a id="terminal-emulators"></a>
## `>_` Terminal Emulators

Any ANSI-compatible terminal should work. Only **Alacritty** and **WezTerm** have been tested with these scripts. The rest reportedly work with Nerd Fonts, though most need one installed and selected.

Here’s a running list of interesting terminal emulators.[^terminal-icons]

[^terminal-icons]: Terminal icons belong to their respective projects and are only shown for identification.

### Free and Open Source

| Terminal | Platforms | Notes | Official | Source |
| --- | --- | --- | --- | --- |
| <img src="../assets/terminals/alacritty.png" width="16" height="16" alt=""> Alacritty | Linux, BSD, macOS, Windows | Fast and minimal; portable TOML config, built-in vi mode for viewport selection, no tabs or splits |  [Site](https://alacritty.org/) | [GitHub](https://github.com/alacritty/alacritty) |
| <img src="../assets/terminals/foot.webp" width="16" height="16" alt=""> foot | Linux (Wayland) | Extremely lightweight, written in C | [Site](https://codeberg.org/dnkl/foot) | [Codeberg](https://codeberg.org/dnkl/foot) |
| <img src="../assets/terminals/ghostty.png" width="16" height="16" alt=""> Ghostty | Linux, macOS | GPU-accelerated, native UI, built-in Nerd Font support | [Site](https://ghostty.org/) | [GitHub](https://github.com/ghostty-org/ghostty) |
| <img src="../assets/terminals/gnome_console.webp" width="16" height="16" alt=""> GNOME Console | Linux (GNOME) | Simple, with tabs | [Site](https://apps.gnome.org/Console/) | [GitLab](https://gitlab.gnome.org/GNOME/console) |
| <img src="../assets/terminals/gnome_terminal.webp" width="16" height="16" alt=""> GNOME Terminal | Linux (GNOME) | Long-standing, with profiles and color schemes | [Docs](https://help.gnome.org/gnome-terminal/) | [GitLab](https://gitlab.gnome.org/GNOME/gnome-terminal) |
| <img src="../assets/terminals/guake.png" width="16" height="16" alt=""> Guake | Linux (GNOME) | Quake-style drop-down |  [Site](https://guake.github.io/) | [GitHub](https://github.com/Guake/guake) |
| <img src="../assets/terminals/iterm2.png" width="16" height="16" alt=""> iTerm2 | macOS | Highly customizable, tabs and split panes |  [Site](https://iterm2.com/) | [GitHub](https://github.com/gnachman/iTerm2) |
| <img src="../assets/terminals/kitty.png" width="16" height="16" alt=""> Kitty | Linux, macOS, FreeBSD | GPU-accelerated, "kittens" extensions, its own graphics protocol | [Site](https://sw.kovidgoyal.net/kitty/) | [GitHub](https://github.com/kovidgoyal/kitty) |
| <img src="../assets/terminals/konsole.webp" width="16" height="16" alt=""> Konsole | Linux (KDE) | KDE’s default, with split views and profiles | [Site](https://apps.kde.org/konsole/) | [KDE Invent](https://invent.kde.org/utilities/konsole) |
| <img src="../assets/terminals/kwi.png" width="16" height="16" alt=""> Kwi | Linux (KDE and others) | New, GPU-accelerated, built on `libghostty-vt` | [Site](https://apps.kde.org/kwi/) | [KDE Invent](https://invent.kde.org/utilities/kwi) |
| <img src="../assets/terminals/mintty.png" width="16" height="16" alt=""> mintty | Windows | Default for Git Bash, Cygwin, and MSYS2 | [Site](https://mintty.github.io/) | [GitHub](https://github.com/mintty/mintty) |
| <img src="../assets/terminals/ptyxis.webp" width="16" height="16" alt=""> Ptyxis | Linux (GNOME) | Container-focused, with tabs and profiles | [Site](https://devsuite.app/ptyxis/) | [GitLab](https://gitlab.gnome.org/chergert/ptyxis) |
| <img src="../assets/terminals/rio.png" width="16" height="16" alt=""> Rio | Cross-platform | GPU-accelerated, written in Rust | [Site](https://rioterm.com/) | [GitHub](https://github.com/raphamorim/rio) |
| <img src="../assets/terminals/st.png" width="16" height="16" alt=""> st | Linux (X11) | Minimalist, lightweight, and unapologetically hands-on; configure in `config.h` and recompile | [Site](https://st.suckless.org/) | [suckless Git](https://git.suckless.org/st) |
| <img src="../assets/terminals/tabby.png" width="16" height="16" alt=""> Tabby | Linux, macOS, Windows | Electron-based, built-in SSH and serial clients | [Site](https://tabby.sh/) | [GitHub](https://github.com/Eugeny/tabby) |
| <img src="../assets/terminals/terminator.png" width="16" height="16" alt=""> Terminator | Linux | Tiled grids of terminals in one window | [Site](https://gnome-terminator.org/) | [GitHub](https://github.com/gnome-terminator/terminator) |
| <img src="../assets/terminals/velocitty.png" width="16" height="16" alt=""> Velocitty | Linux | From the Linux Mint team, GPLv3+ | [GitHub](https://github.com/xapp-project/velocitty) | [GitHub](https://github.com/xapp-project/velocitty) |
| <img src="../assets/terminals/warp.png" width="16" height="16" alt=""> Warp | Linux, macOS, Windows | AGPL client with a heavy focus on AI features | [Site](https://www.warp.dev/) | [GitHub](https://github.com/warpdotdev/warp) |
| <img src="../assets/terminals/wezterm.png" width="16" height="16" alt=""> WezTerm | Cross-platform | Portable Lua configuration, ligatures, images, built-in multiplexer, but resource heavy | [Site](https://wezterm.org/) | [GitHub](https://github.com/wezterm/wezterm) |
| <img src="../assets/terminals/windows_terminal.png" width="16" height="16" alt=""> Windows Terminal | Windows | Default on Windows 11, handy with WSL | [Docs](https://learn.microsoft.com/en-us/windows/terminal/) | [GitHub](https://github.com/microsoft/terminal) |
| <img src="../assets/terminals/xfce-terminal.png" width="16" height="16" alt=""> xfce4-terminal | Linux (Xfce) | Lightweight, with a drop-down mode | [Docs](https://docs.xfce.org/apps/xfce4-terminal/start) | [GitLab](https://gitlab.xfce.org/apps/xfce4-terminal) |
| <img src="../assets/terminals/xterm.png" width="16" height="16" alt=""> xterm | X11 | The classic; set a Nerd Font with `faceName` | [Site](https://invisible-island.net/xterm) | [GitHub snapshots](https://github.com/ThomasDickey/xterm-snapshots) |
| Yakuake | Linux (KDE) | Quake-style drop-down built on Konsole |  [Site](https://apps.kde.org/yakuake/) | [KDE Invent](https://invent.kde.org/utilities/yakuake) |

### Proprietary or No Published License

| Terminal | Platforms | Notes | Official |
| --- | --- | --- | --- |
| <img src="../assets/terminals/rex.webp" width="16" height="16" alt=""> Rex | macOS, Linux server, iOS client | Free terminal and multiplexer built on `libghostty` (which is MIT-licensed); no license published for Rex itself |  [Site](https://superlogical.com/) |
| <img src="../assets/terminals/terminal_macos_bigsur.png" width="16" height="16" alt=""> Terminal.app | macOS | Default on macOS. It looks pretty awful, but perfect for installing [Homebrew](https://brew.sh/), then another terminal emulator.[^macos-26-tahoe] | [Guide](https://support.apple.com/guide/terminal/welcome/mac) |

[^macos-26-tahoe]: Finally, in 2025, [macOS 26 Tahoe](https://www.apple.com/os/pdf/All_New_Features_macOS_Tahoe_Sept_2025.pdf#page=15) brought Apple’s built-in Terminal app into the (more) modern era, adding 24-bit Truecolor support (16.7 million colors) and built-in Powerline glyph support. Unless you don’t want to use a cross-platform terminal emulator, iTerm2 is probably still a better choice.

<a id="development"></a>
## 💻 Development

Only needed to work on `up` itself. See [Contributing](../CONTRIBUTING.md) and [Tests](../tests/README.md).

| Tool | Used for |
| --- | --- |
| [`bats-core`](https://github.com/bats-core/bats-core) 1.5.0+ | Running the tests |
| `perl`, `zsh`, `en_US.UTF-8` locale | Timeframe, Zsh, and Unicode tests |
| [`shellcheck`](https://www.shellcheck.net) | Linting (optional) |
| [Bash Language Server](https://github.com/bash-lsp/bash-language-server) | Editor support (optional) |
| [`vhs`](https://github.com/charmbracelet/vhs) | Regenerating the demo GIF (optional) |
