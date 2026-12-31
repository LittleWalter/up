[← Back to the main README](../README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/standalone_scripts-dark.svg">
  <img src="../assets/banners/standalone_scripts-light.svg" alt="Standalone Scripts" width="980">
</picture>

Scripts in this directory ship with the project but are independent of `up`. You don’t need them to use `up`, and `up` doesn’t need them.

## `rmd`: Recursive delete with a safety net

`rmd` is a small POSIX `sh` helper that removes a directory and everything in it, after showing you what is about to go. It is meant as a more careful replacement for typing `rm -rf` by hand.

- Previews the directory’s contents before anything is deleted
- Asks for confirmation (`y/N`, default is **no**)
- Refuses to remove `/`, your home directory and its parents, and common system directories
- Removes only the link itself when given a symlink, never its target
- Honors [`NO_COLOR`](https://no-color.org/) and `-c`/`--no-color`

### Usage

```sh
rmd [OPTIONS] <directory>
```

| Option | Description |
| --- | --- |
| `-c`, `--no-color` | Disable color output |
| `-l`, `--list`, `-v`, `--verbose` | List the directory contents before recursive deletion |
| `-h`, `--help` | Print help, with examples |
| `-V`, `--version` | Print version information |

Run `rmd --help` for the full option list and examples.

### Requirements

`rmd` needs only a POSIX `sh`. For richer previews it will use `eza`, `tree`, and `less` if they are installed, and falls back to plain `ls` otherwise. See `man rmd` for details.

### Accessing `rmd`

Pick whichever method suits you. All of them assume you have cloned this repository.

**1. Run it in place** (no installation):

```sh
./bin/rmd some_directory
```

**2. Symlink it onto your `PATH`** (recommended, since the link stays current with `git pull`):

```sh
mkdir -p ~/.local/bin
ln -s "$PWD/bin/rmd" ~/.local/bin/rmd
```

Make sure `~/.local/bin` is on your `PATH`. Add this to your shell configuration if it isn’t:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

**3. Copy it** (a fixed snapshot, which won’t update on its own):

```sh
install -m 755 bin/rmd ~/.local/bin/rmd
```

**4. Source an alias** instead of installing anything:

```sh
alias rmd='/path/to/up/bin/rmd'
```

To uninstall, delete the symlink or copy: `rm ~/.local/bin/rmd`.

**5. Use a custom scripts directory** (for example, if you keep your own scripts in `~/.local/share/scripts`):

```sh
mkdir -p ~/.local/share/scripts
ln -s "$PWD/bin/rmd" ~/.local/share/scripts/rmd
```

Then add that directory to your `PATH`:

```sh
export PATH="$HOME/.local/share/scripts:$PATH"
```

### Man page

The man page lives in [`man/rmd.1`](../man/rmd.1). The installer in
[`man/`](../man/) installs it along with the `up` man page:

```sh
cd man
./install_man_pages.sh --user    # or --system
```

Then run `man rmd`.

### License

Same as the rest of the project. See [`LICENSE`](../LICENSE).
