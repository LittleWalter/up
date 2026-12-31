[← Back to the main README](../README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/library-dark.svg">
  <img src="../assets/banners/library-light.svg" alt="Library" width="980">
</picture>

The helper modules behind `up`. You don’t need to source these yourself; [`up.bash`](../up.bash) does it for you at the top. The history and wrapper modules are only loaded when path history is [enabled](../docs/history.md#enable).

| Module | What’s in it |
| --- | --- |
| 🛠️ [`up_utils.bash`](./up_utils.bash) | Miscellaneous helpers: paging, color and output flags, `~` paths, row striping, and `fzf` picking |
| 🌎 [`up_environment_vars.bash`](./up_environment_vars.bash) | Constants and environment variables, the configuration file loader, `fzf` defaults, and the `--env` listing |
| 🕒 [`up_history.bash`](./up_history.bash) | Path history: logging, listing, pruning, clearing, and copying to system clipboard |
| 📦 [`up_wrappers.bash`](./up_wrappers.bash) | The `up_passthru` and `ph` functions, plus their `--help` text |

## Naming Variables

`up` is sourced, so its variables live in your shell. To avoid collisions, use these conventions:

- `_UP_NAME`: settings for you to change (and the version info)
- `_up_name`: internal globals
- `name`: everything else, declared with `local` inside a function
