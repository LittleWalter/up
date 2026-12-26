# `up` Man Page

The optional `up` man page covers usage and options in more depth than the main README or `up --help`.

## Installation

Use the installation script, or copy `up.1` into place yourself.

### Using the Installation Script

From the directory containing the man page and script, run:

```sh
cd ~/.config/shell/up/man # Or wherever you placed these files
bash install_man_pages.bash
```

The script lets you install the man page system-wide or for your user account only.

### Manual Installation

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

## Verifying Installation

```sh
man up
```

If the page isn't found, run `manpath` and check that the directory above `man1` is listed. If your user directory is missing, add this to your shell config:

```sh
export MANPATH="$HOME/.local/share/man:$MANPATH" # An empty entry, such as a trailing colon, keeps the system paths
```
