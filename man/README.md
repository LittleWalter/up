[← Back to the main README](../README.md)

📜 **Contents:** ⚙️ [Install Script](#install) · 🎛️ [Options](#options) · ⌨️ [Manual Installation](#manual-installation) · ✔️ [Verify](#verify)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/man_pages-dark.svg">
  <img src="../assets/banners/man_pages-light.svg" alt="man pages" width="980">
</picture>

The optional `up` man page covers usage and options in more depth than the main README or `up --help`.

> [!NOTE]
> The `up` man page is meant to be exhaustive. For the short version, see the [`tldr` pages](../tldr/).

<a id="install"></a>
## ⚙️ Install Script

Use the installation script, or copy `up.1` into place yourself.

### Using the Installation Script

From the directory containing the man page and script, run:

```sh
cd ~/.config/shell/up/man # Or wherever you placed these files
bash install_man_pages.bash
```

The script lets you install the man page system-wide or for your user account only.

<a id="options"></a>
## 🎛️ Options

The install script also accepts options, so it can run without prompts:

| Option | Description |
| --- | --- |
| `--user` | Install for your account only (`~/.local/share/man`); skips the prompt |
| `--system` | Install system-wide (`/usr/local/share/man`); requires `sudo`; skips the prompt |
| `-r`, `--with-rmd` | Also install the optional `rmd` man page (without this flag, you are asked when running interactively) |
| `-u`, `--uninstall` | Remove the installed man pages, including `rmd`’s (both locations, unless `--user` or `--system` is given) |
| `-c`, `--no-color` | Disable colored output (the `NO_COLOR` environment variable is also respected) |
| `-h`, `--help` | Show usage and exit |

For a user install, `man` must be able to find `~/.local/share/man`. The script checks your `manpath` and prints the `export MANPATH=...` line only if it is needed.

<a id="manual-installation"></a>
## ⌨️ Manual Installation

For your user account only:

```sh
mkdir -p ~/.local/share/man/man1
cp up.1 ~/.local/share/man/man1/
```

System-wide:

```sh
sudo mkdir -p /usr/local/share/man/man1
sudo cp up.1 /usr/local/share/man/man1/
```

On Linux, you can also update the search index used by `apropos` and `whatis`:

```sh
sudo mandb    # After a system-wide installation
```

<a id="verify"></a>
## ✔️ Verifying Installation

```sh
man up
```

If the page isn't found, run `manpath` and check that the directory above `man1` is listed. If your user directory is missing, add this to your shell config:

```sh
export MANPATH="$HOME/.local/share/man:$MANPATH" # An empty entry, such as a trailing colon, keeps the system paths
```
