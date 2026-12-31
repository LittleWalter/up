[← Back to the main README](../README.md)

📜 **Contents:** 📖 [View the Pages](#view) · 🔀 [Client Differences](#clients) · ⌨️ [Installing Custom Pages in `tealdeer`](#tealdeer)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/tldr_pages-dark.svg">
  <img src="../assets/banners/tldr_pages-light.svg" alt="tldr pages" width="980">
</picture>

Short, example-based companions to `man up`, in the style of [tldr pages](https://tldr.sh) ([GitHub](https://github.com/tldr-pages/tldr)): [`up`](./up.page.md) and [`ph`](./ph.page.md).

> [!NOTE]
> These pages cover common examples only. For every option, see the [`up` man page](../man/).

<a id="view"></a>
## 📖 View the Pages

Every client below installs a command named `tldr`, and each can render a page straight from a file. From the repo root:

```bash
tldr --render tldr/up.page.md
tldr --render tldr/ph.page.md
```

Run `tldr --version` to see which client you have.

<a id="clients"></a>
## 🔀 Client Differences

| Client | Render a file | `tldr up` for these pages |
| --- | --- | --- |
| [Node.js `tldr`](https://github.com/tldr-pages/tldr-node-client) | `--render` or `-f` | No |
| [`tlrc`](https://github.com/tldr-pages/tlrc) | `--render` or `-r` | No |
| [`tealdeer`](https://docs.tealdeer.org/latest/usage_custom_pages.html) | `--render` or `-f` | Yes, with custom pages |

> [!NOTE]
> `-r` means "render" in `tlrc`, but "raw output" in `tealdeer`. Use `--render`, which works in all three.

<a id="tealdeer"></a>
## ⌨️ Installing Custom Pages in `tealdeer`

With [`tealdeer`](https://github.com/tealdeer-rs/tealdeer) 1.7.0+, you can view the custom-defined pages by name:

1. Run `tldr --version` to check for custom page support.
2. Run `tldr --show-paths` to find your custom pages directory. The default is `~/.local/share/tealdeer/pages/`.
3. Create the directory if needed, then copy both `.page.md` files into it.
4. Run `tldr up` or `tldr ph`.

If the pages change, copy the files again after updating `up`.

> [!TIP]
> See the [official documentation](https://docs.tealdeer.org) of `tealdeer` for more information.
