[← Back to the main README](../README.md)

📜 **Contents:** 🧪 [Test Files](#tests) · ✅ [Requirements](#requirements) · 🏃‍♂️ [Running](#running) · 🔒 [History Log](#safety) · ✏️ [Writing](#writing) · 🙈 [Not Covered](#not-covered)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/banners/tests-dark.svg">
  <img src="../assets/banners/tests-light.svg" alt="Tests" width="980">
</picture>

[`bats`](https://github.com/bats-core/bats-core) tests for `up`.

<a id="tests"></a>
## 🧪 Test Files

| File | Tests | Covers |
| --- | --- | --- |
| [`up_test.bats`](./up_test.bats) | 38 | Jumping by index and name, edge-case directory names, `HOME` and root, verbose and help output |
| [`up_completion_test.bats`](./up_completion_test.bats) | 17 | Tab completion, including whitespace, special characters, Unicode, and deep paths |
| [`up_history_test.bats`](./up_history_test.bats) | 29 | Logging, exclusions, size limit, list, jump, clear, prune, locking, `ph`, `up_passthru`, and `fzf` history |
| [`up_fzf_test.bats`](./up_fzf_test.bats) | 5 | Reloading the `fzf` list, temporary file cleanup, and leaving a deleted directory |
| [`up_zsh_test.bats`](./up_zsh_test.bats) | 28 | The same core behavior in Zsh; skipped if `zsh` isn't installed |
| [`up_alias_test.bats`](./up_alias_test.bats) | 15 | Hostile aliases in Bash and Zsh: jumps, help, history, `fzf` pickers, pager lookup, completion |
| [`up_stripe_test.bats`](./up_stripe_test.bats) | 10 | Row striping in Bash and Zsh: padding, environment variables, plain output when piped |
| [`up_color_test.bats`](./up_color_test.bats) | 14 | `NO_COLOR` and `-N` in Bash and Zsh: messages, stripes, `fzf` options, `up_passthru` |
| [`up_yank_test.bats`](./up_yank_test.bats) | 20 | `-y` / `--yank` and `-Y` / `--yank-full` in Bash and Zsh: tildified and full paths, indexes, `ph`, verbose output, errors, SSH |
| [`up_env_test.bats`](./up_env_test.bats) | 12 | `-E` / `--env` in Bash and Zsh: every variable listed, set vs. default, color samples, arrays |

<a id="requirements"></a>
## ✅ Requirements

* `bats-core` 1.5.0 or newer
* `perl`, used by the timeframe option of `--clear`
* The `en_US.UTF-8` locale for the Unicode tests
* `zsh`, for the Zsh tests

`fzf` isn't needed: the history and `fzf` tests replace it with a small stand-in function.

Install `bats-core` with Homebrew:

```bash
brew install bats-core
```

On Linux, use your package manager and check the version with `bats --version`.

<a id="running"></a>
## 🏃‍♂️ Running Tests

From the repository root:

```bash
bats tests                            # Everything
bats tests/up_history_test.bats       # One file
bats tests --filter 'prune'           # Tests with matching names
```

<a id="safety"></a>
## 🔒 Keeping Your History Safe

The history, Zsh, alias, stripe, color, env, and yank tests use a temporary `HOME` and history log. The other files load your own configuration, so if you have history enabled, they may add temporary paths to your real log. To avoid that, run:

```bash
HOME="$(mktemp -d)" _UP_ENABLE_HIST=false _UP_CONFIG_FILE=/dev/null bats tests
```

If you don’t care that much, you can simply prune the nonsense paths from your log.

```sh
up -vp  # Show and remove missing paths
```

<a id="writing"></a>
## ✏️ Writing Tests

* Work inside `$BATS_TEST_TMPDIR`.
* `run` uses a subshell, so call `up` directly when checking `$PWD`.
* Use `run` when checking `$status` or `$output`. For an expected exit status of 127, use `run -127`.
* In history tests, set environment variables *before* `up.bash` is sourced in `setup`.
* In `up` itself, call external programs as `command <name>` so aliases can't change them (`\fzf` is the exception, to allow wrapper functions).

<a id="not-covered"></a>
## 🙈 Not Covered

* How the `-R` (recent) and `-m` (frequent) pickers order and filter paths.
* Several shells writing history at once.
