← 🏠 [Home](README.md)

📜 **Contents:** 🏃[Motivation & Goals](#motivation-and-goals) · ✏️ [Entries](#entries) · 🐞 [Known Issues](#known-issues) · ✅ [TODOs](#todos) · 💡 [Ideas](#ideas) · 🍿 [Credits](#credits)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banners/penrose_trail-dark.svg">
  <img src="assets/banners/penrose_trail-light.svg" alt="Penrose tiling with a trail climbing up" title="Animated Penrose tiling" width="980">
</picture>

# DEVLOG

Development notes. Not quite a CHANGELOG (or, perhaps, a very wordy one).

<a id="motivation-and-goals"></a>
## 🏃 Motivation & Goals

The goal of this project is to deepen my understanding of shell scripting, specifically Bash and Zsh, by building something useful. While I recognize there are excellent existing solutions for directory navigation, this project serves as a creative opportunity to experiment and learn.

Maybe I’ll get around to learning POSIX-compliant scripting for portability later.

<a id="entries"></a>
## ✏️ Entries

### December 2026

While v1.0.0 seemed to work fine, I eventually came back to give the UI some attention after it annoyed me too much.

The plan was to improve its overall ergonomics and squash a few bugs. What I didn't realize was just how many glaring issues there were—things that really needed addressing if I was going to use this program as a daily driver in the long run.

This time I built it with [Claude](https://en.wikipedia.org/wiki/Claude_(AI)) during a clean-up sprint, in something like [agile](https://en.wikipedia.org/wiki/Agile_software_development) [“pair programming”](https://en.wikipedia.org/wiki/Pair_programming): I described what I wanted, tried the results, and decided what stayed. Claude wrote much of the code, tests, and documentation, and was especially helpful with working out [edge cases](https://en.wikipedia.org/wiki/Edge_case). I also wrote some of the Bash and docs by hand, edited Claude’s output, reviewed the code, ran the tests, and [dogfooded](https://en.wikipedia.org/wiki/Eating_your_own_dog_food) the scripts on Linux and macOS.

The [SVG](https://en.wikipedia.org/wiki/SVG) images were iterated on through chat; I imagined what I wanted and gathered appropriately licensed FOSS and [Creative Commons](https://en.wikipedia.org/wiki/Creative_Commons_license) assets. Generally, I’m not a fan of most generative AI art, but simple, vector-based illustrations seem like a genuinely good use case. Though having at least some aesthetic sensibility and a basic understanding of graphic design principles probably helps in getting the desired results.

The marketing-copy-type stuff is a bit hit-or-miss. There’s just something off about LLM-generated writing. It often sounds perfectly fine on the surface, but lacks a certain… something.

That said, LLMs are pretty great at cleaning up grammar, catching typos, and rephrasing documentation for clarity—especially when tired. Don’t like how a sentence reads? Well, now we can even iterate over English sentences, too!

With the exception of simple, to-the-point documentation, the trick is making sure the output still reflects your voice, tone, and general verbiage. (Not to mention the overuse of em dashes and bullet points.) You don’t want the clankers zapping all the personality out of your prose. 🤖⚡️ In that sense, it’s best to think of these advanced chatbots as fancy autocorrect, more or less like what you’d find in a word processor or [LanguageTool](https://languagetool.org/).

### January 2027

#### __[2027-01-01]__

🥳 Happy New Year! Getting ready to freeze next release.

* __New:__
    - `up -E` / `--env` now also shows related variables from the shell and other tools (`BAT_THEME`, `EZA_COLORS`, `LS_COLORS`, `TERM`, and friends), trimming `LS_COLORS` to fit the screen, plus the XDG variables that `up` doesn’t use.
* __Documentation__:
    - [`README.md`](./README.md): Added manual Bash and Zsh installation steps, regrouped the path history examples, and noted that regex matching uses POSIX extended syntax.
    - Refined [`docs/history.md`](./docs/history.md) and the `up.1` man page, including the regex wording.
    - Moved the demo animations into [`assets/demos/`](./assets/demos/), and refreshed them along with the screenshots.
* __Tests:__
    - Fixed the alias test for `-g`: a bare `var` also matched macOS temporary folders under `/var`.
    - Updated the [`up -E` test](./tests/up_env_test.bats) for the new color sample text.

#### __[2026-12-31]__

🎉 NYE changes!

* Bumping version number to `1.2.0` — enough changes to tag, release, and use before continued development. Now I might have to be careful of needless [feature creep](https://en.wikipedia.org/wiki/Feature_creep)…
* __New:__
    - Added `-g` / `--find-hist` to `up` and `-g` / `--find` to `ph` to search path history by regex. Matches keep their index, so you can follow up with `-j` or `-y`. `up -ig` ignores case. Added [tests](./tests/up_find_test.bats).
    - Added color to `-h` / `--help` output, including `ph` and `up_passthru`, when using `bat` / `batcat`. Works with `bat` v0.27.0; inconsistent on v0.22.1.
* __Documentation__:
    - `up --help` now describes `NO_COLOR` like the other variables, with `not set` or `set`.
    - Added SVG banners for [`tests/README.md`](./tests/README.md) and a new [`docs/README.md`](./docs/README.md) that indexes the documentation pages.
    - Moved SVG banners into [`assets/banners/`](./assets/banners/), moved screenshots into [`assets/screenshots`](./assets/screenshots/); was starting to look cluttered.
    - [`README.md`](./README.md): Noted that core features work without most of the CLI tools, and added the supported pagers to the requirements table.
    - Polished the terminal descriptions and punctuation in [`docs/requirements.md`](./docs/requirements.md).
* __Tests:__
    - Tightened the [yank tests](./tests/up_yank_test.bats): they now check exact exit statuses, fail explicitly inside loops, and print expected vs. actual output when a copy doesn't match.

#### __[2026-12-30]__

* __New:__
    - Added `-Y` / `--yank-full` to `up` and `ph` to copy the full path to the clipboard.
* __Fixes:__
    - Prefixed internal globals with `_up_` so they can't collide with your shell's variables. Setting `LOG_FILE` could make `up` write to and prune that file, and loading `up` overwrote an exported `LIBRARY_PATH`. Your `_UP_*` settings are unchanged.
    - Added [tests](./tests/up_names_test.bats) for it.
* __Changed:__
    - `-y` / `--yank` now copies the path with `~` in place of `HOME`.
* __Documentation__:
    - Fixed links that pointed to old anchor names.
    - Added the missing SVG banners for the remaining READMEs.
    - Changed the placeholder text for [`docs/history.md`](./docs/history.md): “One loop, never stuck” → “The Path History Cycle”, to match the straightforward titles of the other pages.
    - Collapsed the `up_passthru --help` and `ph --help` screenshots in [`docs/history.md`](./docs/history.md) to reduce scrolling.
    - Added tables of contents and section icons to the [examples](./examples/README.md) and [themes](./examples/themes/README.md) READMEs.
    - Updated the `up.1` aliases to use single quotes and added `y` (`up -vy`) for copying a path.
    - Added hyperlinks to copy-to-clipboard CLI tools.

#### __[2026-12-29]__

* __New:__
    - Added `-y` / `--yank` to `up` and `ph` to copy a history path to the clipboard, plus [tests](./tests/up_yank_test.bats).
    - `-y` works over SSH, including headless servers, by sending an OSC 52 escape sequence to your local terminal.
* __Documentation__:
    - [`docs/requirements.md`](./docs/requirements.md): Added a page that details the requirements and recommendations.
    - Added Penrose tiling banners for [`docs/configuration.md`](./docs/configuration.md), [`docs/requirements.md`](./docs/requirements.md).


#### __[2026-12-28]__

* __New:__
    - Added `-E` / `--env` to list the environment variables in effect, with color samples for the style variables, plus [tests](./tests/up_env_test.bats).
* __Documentation__:
    - [`docs/history.md`](./docs/history.md): Added an illustration showing how the history-related tools work together, using a [Penrose triangle](https://en.wikipedia.org/wiki/Penrose_triangle). The slogan, “One loop, never stuck,” is still awaiting approval from the marketing department.

#### __[2026-12-27]__

🌜 Late-night `<Tab>` mashing (and into the next day), plus a lot more colors.

* __New:__
    - 🎨 Added 14 themes, for a total of 37 (39 counting [OneHalf Dark](./examples/themes/onehalf_dark.conf) and [OneHalf Light](./examples/themes/onehalf_light.conf) from `bat`, which nearly duplicate One Dark and One Light), which covers most of the popular ones (I think). Several are light, to balance out all the dark.
        - [Zenburn](./examples/themes/zenburn.conf) and [Synthwave ’84](./examples/themes/synthwave_84.conf)
        - Material: [Default](./examples/themes/material.conf), [Darker](./examples/themes/material_darker.conf), [Lighter](./examples/themes/material_lighter.conf), [Palenight](./examples/themes/material_palenight.conf), and [Ocean](./examples/themes/material_ocean.conf)
        - Popular with `bat` users: [Snazzy](./examples/themes/snazzy.conf), [Visual Studio Dark+](./examples/themes/vscode_dark_plus.conf), [Coldark Dark](./examples/themes/coldark_dark.conf), and [Coldark Cold](./examples/themes/coldark_cold.conf)
        - [Catppuccin Frappé](./examples/themes/catppuccin_frappe.conf), [GitHub Light](./examples/themes/github_light.conf), and [One Light](./examples/themes/one_light.conf)
    - Added flag completion for `up` and `ph`, with descriptions in Zsh.
    - Added completion for `up_passthru` that hands off to the wrapped command’s own completion.
    - Added row striping to the history and frequency lists, set with `_UP_STRIPE_STYLE` and `_UP_NO_STRIPES`, with a stripe color for every theme.
    - Added `-N` / `--no-color` and `NO_COLOR` support, including in the `fzf` pickers.
* __Fixes:__
    - `install_man_pages.bash --system` now installs to `/usr/local/share/man/man1/` and skips `mandb` where it isn’t available (e.g., macOS). `--uninstall` still removes old copies from `/usr/share/man`.
    - User aliases (like `cat` → `bat`) no longer change what `up` runs, including `cd` aliases affecting `up -`.
    - An aliased `bat` or `less` is no longer skipped when choosing a pager.
* __Documentation:__
    - Added a short description and source link under each theme preview in [`examples/README.md`](./examples/README.md).
    - Added SVG color swatches to the _Preview_ column of [`examples/themes/README.md`](./examples/themes/README.md).
    - Added [alias tests](./tests/up_alias_test.bats) for Bash and Zsh, and updated [`tests/README.md`](./tests/README.md).
* __Tests:__
    - Added [striping](./tests/up_stripe_test.bats) and [color](./tests/up_color_test.bats) tests.

#### __[2026-12-26]__

🧹 Mostly polish: making `up` look more professional-ish.

* __New:__ Added [Nordic](./examples/themes/nordic.conf) and [Bluloco Dark](./examples/themes/bluloco_dark.conf) themes, using the palettes from [nordic.nvim](https://github.com/AlexvZyl/nordic.nvim) and [bluloco.nvim](https://github.com/uloco/bluloco.nvim).
* __Documentation:__
    - Added a [Penrose stairs](https://en.wikipedia.org/wiki/Penrose_stairs) banner with `up` and `ph` commands to the main `README.md`, then gave it more margin, prompt chevrons, and an `fzf`-inspired outlined title set in [Jost](https://github.com/indestructible-type/Jost).
    - Replaced the old top heading with a short description under the banner, and added centered badges.
    - Added an RGB column to the theme previews and source links to the themes [`README.md`](./examples/themes/README.md).
    - Reorganized the main [`README.md`](README.md) into multiple Markdown files in [`./docs/`](./docs/) for readability.
    - Tightened up [`man/README.md`](./man/README.md).
    - Expanded the `up_passthru` alias examples in [`docs/history.md`](./docs/history.md) and `up.1`, and noted which commands are worth wrapping.
    - Added "Back to the main README" links to the subdirectory READMEs.
    - Cross-linked the man page and `tldr` pages: one is exhaustive, the other is the short version.
    - Refreshed the help screenshots and demo GIF.
* __Tests:__
    - Fixed a `COMP_WORD` → `COMP_WORDS` typo, so the tab completion tests now actually test typed prefixes.

#### __[2026-12-25]__

🎄 Merry Xmas! My 🎁 to myself: finding out that my own `fzf` note told people to use `{0}`, which only hands the preview a literal `{0}`. And more 🐞🪲 found.

* __New:__ Added a [Dracula Soft](./examples/themes/dracula_soft.conf) theme to go with Dracula, using the [dracula.nvim](https://github.com/Mofiqul/dracula.nvim) palette.
* __Fixes:__
    - Config file arrays now load with an indented `)` or a trailing comment after `(` or `)`.
    - Cleaned up `up.1` formatting after checking it with `mandoc` and `groff`.
    - `up -f` / `--fzf` returned exit status 1 after a successful jump when history logging and verbose mode were both off.
* __Tests:__
    - Added `tests/up_zsh_test.bats` with 28 Zsh tests covering jumps, regex flags, history, config arrays, and the `fzf` pickers (using a fake `fzf`). Bats only speaks Bash, so each test launches its own `zsh`. It caught the `up -f` bug noted below.
    - Fixed negated (`! …`) checks that could never fail because they weren’t the last line of their test.
* __Documentation:__
    - Corrected the `fzf` placeholder note and examples: use `{1}`, not `{0}` or `{}`.
    - Revised the “Configuration File Format” section of main `README.md`, covering array layout and precedence.
    - Clarified in `examples/README.md` that arrays take one item per line.
    - Turned the `HOME` directory sidenote into a callout and added `tldr` pages to the table of contents.
    - Added color previews for all 21 themes to `examples/README.md`, stored as SVGs in [`./examples/themes/previews/`](./examples/themes/previews/).
    - Added preview links to the themes [`README.md`](./examples/themes/README.md).

#### __[2026-12-24]__

Christmas Eve revisions were supposed to fix `fzf` not refreshing after path deletion via `Ctrl-D`. Apparently, there were lots of edge case bugs to resolve too…

* __Features:__
    - Added `_UP_FZF_RELOAD`, set only inside `up`’s `fzf` session, so key bindings can refresh the list after deleting a directory.
* __Fixes:__
    - `up -cv` and `ph -cv` cleared history without asking. `clear` and `prune` now run after all flags are read, so flag order doesn’t matter, and an unexpected argument stops them.
    - Deleting the current directory, or one of its parents, from within `fzf` no longer leaves the shell in a removed directory.
    - `up -v ~` failed with a read-only variable error when run from inside `$HOME`.
    - Tab completion no longer offers directories left over from earlier completions.
    - `up -l` and `up -L` work when the history file path contains a space.
    - `up -j` can reach directories whose names end in a space, and accepts indexes like `08` in Bash.
* __Changes:__
    - `_up::fzf_tilde` writes the list to a temporary file so it can be reloaded.
    - Added the `_up::leave_deleted_dir` and `_up::run_hist_action` helpers.
    - Sample configs use the plain `reload` binding, which also works with `fzf` older than 0.45.0.
* __Tests:__ Added `tests/up_fzf_test.bats`, plus history, completion and verbose-output tests.
* __Documentation:__
    - Added `tldr` pages for `up` and `ph` in [`./tldr/`](./tldr/), with notes on available client differences. The Rust-based [Tealdeer](https://docs.tealdeer.org/stable/) has support for custom pages.
    - Added a “Refreshed After Recursive Path Deletion” note to `examples/README.md`.
    - Updated the main `README.md` and `up.1` man page, including flag order and configuration precedence.
    - Replaced the outdated `rmd` binding example in `rmd.1` and the `rmd` script.

#### __[2026-12-23]__

* __Fixes:__
    - `up -p` / `--prune-hist` could run commands embedded in a directory name. Paths are now only tested, never executed.
    - Pruning failed when every history entry was stale.
    - `up -vc` deleted a single matching entry without asking, then reported that nothing was cleared.
    - The history file lock never actually locked. It’s now one shared `mkdir` lock, reclaimed if left behind for over a minute.
    - `up_passthru` now returns the wrapped command’s exit status instead of the history logger’s.
    - `-i` no longer overrides an earlier `-e` or `-s`, and `-ei`, `-ie`, and `-eiv` now behave the same in Bash and Zsh.
    - The `bats` test for not jumping up directories with `$HOME` unset.
* __Changes:__
    - The history lock moved from `/tmp` to sit next to the history log (`up_history.log.lock`).
    - The clear confirmation prompt now reads `(y/N)`, matching its default.
    - Corrected the `-f` / `--fzf` description in `up --help`: it browses ancestor directories.
    - The example config now sets `_UP_HISTFILE` under `$HOME/.cache`, since `$XDG_CACHE_HOME` may be unset.
* __Tests:__ Added `tests/up_history_test.bats` for logging, pruning, clearing, locking, jumping, and `fzf` history.
* __Documentation:__ Updated the `up.1` man page.
    - Fixed the missing Known Issues text, the `up_passthru` alias examples, the `fzf` `{1}` examples, config precedence for arrays, and typos.
    - Added EXIT STATUS and FILES sections.
    - Added [./tests/README.md](./tests/README.md) to describe the `bats` tests.

#### __[2026-12-22]__

* Bumping version number to `1.1.0` since I’m adding minor features.
* __Features:__ Added flags for `up`, `ph`, and `up_passthru`:
    - `-V` / `--version` to display the current version number.
    - `-n` / `--no-pager` to print directly to stdout without a pager.
    - Added pagination for `-h` / `--help` output by default.
* __Features:__ Added `_UP_PAGER_PATH` and `_UP_NO_PAGER` settings to control pagination.
* __Changes:__ Paths are now displayed with `~` in place of `$HOME`, including in `fzf` lists. History logs still store full paths.
    - **NOTE:** In custom `_UP_FZF_*OPTS`, replace `{}` with `{1}` in preview and key-binding commands.
* __New:__ Added an optional, POSIX-compliant [`rmd`](./bin/rmd) script in [`./bin/`](./bin/) for use with `fzf`.
    - A safer alternative to `rm -rf` for removing directories and their contents: it displays the count of files and directories and can show a tree view and long listing before permanent deletion.
* __Changes:__ Updated docs.
    - Updated main `README.md`.
    - Updated the `man` page for `up` and added one for the `rmd` script.
    - Added a [`README.md`](./bin/README.md) within [`./bin/`](./bin/).
* __Refactor:__ History `fzf` pickers to share one helper.
* Added an [examples directory](./examples/) to help w/ configuration.
    - My personal config is at [`./examples/up_settings.conf`](./examples/up_settings.conf).
    - 20 auto-generated themes located at [`./examples/themes/`](./examples/themes). The colors probably have to be tweaked per theme, but it’s a start.
* __Fixes:__ various typos. Sometimes, I enjoy handcrafting my sloppy code and docs.

### April 2025

<details>
<summary><b>Show Entries</b></summary>

#### __[2025-04-17]__

* __Features:__ `_UP_EXCLUDED_PATHS` environment variable that defines an array of exact paths to exclude from history log.
* __Other:__ Feature complete, minus minor changes such as adding `_UP_PAGER` environment variable.

#### __[2025-04-14]__

* __Refactor:__ Changed sub-function names from `up::` and `_up::` to `_up::` and `__up::` to obscure from Bash completion. `_up::` denotes sub-functions for `up` and `__up::` for `_up` tab completion.
* __Changes:__
    - Hiding sub-functions from Zsh autocompletion with `zstyle ':completion:*' ignored-patterns '_up::*|__up::*'. Could not figure out how to do the same with Bash.
    - Skipping tab completion for most flags such as `-h`, `-f`, `--list-hist`, etc.
* __Features:__ Added verbose mode output to `-c`/`--clear` to display and confirm history removal. Note: The verbose flag must be passed before the clear flag for this to work, e.g., `up -vc 1d`.

#### __[2025-04-13]__

* __Fixes:__
    - Tab completion properly escapes multiple whitespace characters in a row, e.g., `a dir_name  2 spaces` should be `a\ dir_name\ \ 2\ spaces/`. Directory names with more than one space were collapsed.
    - Properly handle paths with multiple whitespace characters in a row for `-m`/`--fzf-freq`, `-F`/`--fzf-hist`, and `-R`/`--fzf-recent` flags, i.e., options using `fzf`. Paths with spaces were not being shown; mostly incorrect `awk` invocations.
* __Changes:__
    - Added header and history line numbers of removed paths for verbose mode output with the `-p`/`--prune` flag.
    - Generalized `up::pluralize_dir` to `up::pluralize`; moved from `up.bash` to `up_lib/up_utils.bash`.

#### __[2025-04-12]__

* __Fixes:__
    - Changed `awk '{print $3}' "$LOG_FILE"` to `awk '{print substr($0, index($0, $3))}'` in `up::print_paths_by_frequency` and `up::filter_most_frequent_paths` within `up_history.bash`. `{print $3}` truncates path names with whitespace.
    - Changed `awk '{print $3 " " $4 " " $5}')` to `cut -d' ' -f3-` to avoid truncating path names with whitespace in `up::jump_from_history` within `up_history.bash`.
* __Documentation:__ Fixed improperly escaped characters of examples of `fzf` options in man page.
* __Features:__ Added verbose mode output to `-p`/`--prune` showing removed paths. Note: The verbose flag must be passed before the prune flag for this to work, e.g. `up -vp`.

#### __[2025-04-11]__

* __Documentation:__
    - Added dynamic check for config file in `-h` / `--help` output.
    - Fixed minor errors in man page.

#### __[2025-04-10]__

* __Fixes:__ Parsing comments in arrays (`up::load_config_file`).

#### __[2025-04-09]__

* __Fixes:__ Updated all instances of `cd` in `up.bash` and `up_lib/up_history.bash` to use `cd --`, ensuring compatibility with directory names that begin with a hyphen (e.g., `-exampleDir`). This change is now documented under the EDGE CASES subsection within the EXAMPLES section of the man page.
* __Features:__ Introduced support for a centralized configuration file to define environment variables in one location.
    - `_UP_CONFIG_FILE`: A new environment variable allowing users to specify a custom path to the configuration file (default: `~/.config/up/up_settings.conf`).
    - To avoid external parsers such as `tomlq`, the configuration file format defines environment variables using simple key-value pairs, such as:
      ```bash
      _UP_ENVIRONMENT_VARIABLE_NAME=value
      ```

#### __[2025-04-08]__

* __Changes:__ Set `-i` / `--ignore-case` flag to use standard regex matching (`-r`) when not combined with other regex flags. It used to require explicit use of other regex flags.
* __Documentation:__ More additions and refinements to man page.

#### __[2025-04-07]__

* __Documentation:__
  - Created `up.1` man page in `groff` derived from the `--help` output and available Markdown.
    - README for `man` page installation instructions.
    - The simple `install_up_man_page.bash` script automates installation of the manual.
* __Features:__ Modified the `-c` / `--clear` function to take `<integer>(min|h|d|m)` argument.

#### __[2025-04-06]__
* __Refactor:__ Modularized pagination code from `up::show_history` into `up::run_with_pagination`.
* __Features:__
    - `-L` / `--list-freq` flags display the history sorted by frequency of paths visited.
    - `-m` / `--fzf-freq` opens `fzf` with the most frequently visited list, sorted by most to least visited; only displays existing paths.

#### __[2025-04-05]__
* __Refactor:__ Path history functions only sourced when `_UP_ENABLE_HIST=true`. `up.bash` history flags display a message when used while logging is disabled.

#### __[2025-04-04]__
* __Features:__ Added `-R`, `--fzf-recent` to open `fzf` for recent paths by `<integer>[min|h|d|m]` for timeframes representing minutes, hours, days, and months.
* __Documentation:__
  - Updated `-h` / `--help` text by organizing flags by sections "PWD Navigation" and "Path History Management".

#### __[2025-04-02]__
* __Refactor:__
  - Modularized monolithic `up.bash` into multiple files (1200+ raw lines).
    - `up_lib/up_environment_vars.bash`: Definitions of constants defined by environment variables, etc.
    - `up_lib/up_wrappers.bash`: Definitions of wrapper functions such as `ph` and `up_passthru`.
    - `up_lib/up_history.bash`: Definitions of path history functions.
    - `up_lib/up_utils.bash`: Definitions of miscellaneous helper functions.
  - Moved `bats` test files into `tests/` directory.
  - _Linting_: Turned on Bash LSP support for Neovim by using [`bash-language-server`](https://github.com/bash-lsp/bash-language-server) and [`shellcheck`](https://www.shellcheck.net/); fixing basic mistakes and closing most warnings, e.g., missing quotes, etc.
* __Changes:__ Added checks for `ustat` and `gstat` for `fzf` options defaults; the macOS BSD version of `stat` is harder to visually parse.
* __Features:__ Added `-p` / `--prune-hist` to remove dead paths in history file.

#### __[2025-04-01]__
* __Fixes:__ Flag processing behavior for `up` and `ph` on arbitrary combinations of flag ordering. Issues around flags that should not immediately return an exit value such as `fzf`-related commands.
* __Documentation:__ Added programmatic [`vhs`](https://github.com/charmbracelet/vhs) animated demo source code at `assets/up_vhs_demo.tape`; the file is `assets/up_vhs_demo_animation.gif`.
* __Changes:__ Dynamically check for `eza` installation for use with `fzf`; default to `ls` and `tree` when not available.

</details>

### March 2025

Regular commits to main branch.

<details>
<summary><b>Show Entries</b></summary>

#### __[2025-03-31]__
* __Fixes:__ Verbose flag handling for wrapper function `ph -v`.
* __Refactor:__ Minor changes to `up-completion.bash`.
* __Documentation:__
  - Added `ph --help` screenshot to `README.md`.
  - Moved contributing section in `README.md` to `CONTRIBUTING.md`.

#### __[2025-03-30]__
* __Features:__
  * History features must be enabled by setting `export _UP_ENABLE_HIST=true` in shell config.
    - Display message when history-related flags used and history not enabled.
  * Added `-H` / `--hist-status` flags to check whether history logging is on/off.
* __Changes:__ `up::filter_history_with_fzf` omits missing/deleted paths; only valid paths listed by `fzf`.

#### __[2025-03-29]__
* __Documentation:__ Fixed typos and inaccuracies.
* __Fixes:__ Added rudimentary file locking code for writing path history; possible race conditions on multiple shell instances.
* __Refactor:__
  - `up::construct_dotted_path`:
    - Swapped for loop to `printf "../%.0s" $(seq 1 "$jump_index")`.
    - Check to see if the passed index value is not larger than possible for `PWD`.
  - `if $verbose_mode; ...` -> `if [[ "$verbose_mode" == true ]] ...` for Boolean checks (best practice).
* __Features:__
  - Added `up::filter_ancestors_with_fzf` (`-f` / `--fzf`) to jump to ancestor paths within `PWD` only.
  - `_UP_FZF_HISTOPTS`: Environment variable for setting `fzf` options for path history.
  - `_UP_FZF_PWDOPTS`: Environment variable for setting `fzf` options for `PWD`.
* __Changes:__ `up::filter_history_with_fzf` now uses `-F` / `--fzf-hist` flags.

#### __[2025-03-28]__
* __Features:__
  - `ph` (path history): Added convenience function for printing and jumping history log.
  - Added `up::print_history_size` to show current size/percent in history log.
  - Added `fzf` preview toggle for `-f` / `--fzf`, `^P` to toggle; PGDN/PGUP in preview window `^J` / `^K`.
* __Documentation:__
  - Help `-h` / `--help` flags display information for `ph`, `up_passthru`
  - More general verbiage polishing in help output.
  - Moved TODOs and Known Issues sections to this `DEVLOG.md` file.
  - Updated help screenshot.
* __Fixes:__ `return` statements now returning numeric values, forgot to prefix variables with `$`—this is not C! 🙈

#### __[2025-03-27]__
* __Documentation:__
  - Corrected directory terminology within the project; removed words "subdirectory" and "subdirectories".
    - The proper terminology is "parent", "ancestor", and "directory".
  - Added examples section for `up --help` output; simplified usage section.
* __Changes:__ Updated tab completion script to check for `sed` access, along with some minor refactoring.
  - Now using the previous character-escaping code as a fallback. However, this code will only properly escape ASCII directory names, losing Unicode support.
* __Refactor:__ Using `local -r` where possible for immutable variables.
* __Features:__ Started writing code for history log file. New flags and environment variables:
  - `-l` / `--list-hist`: List the content of history log file.
  - `-j` / `--jump-hist`: Jump to path in history by most recent index, i.e., `1` is the previous, etc.
  - `-f` / `--fzf`: Supports fuzzy search if user has `fzf` installed; drop down menu appears below command prompt.
  - `-c` / `--clear`: Clears all history in log file.
  - `_UP_HISTFILE`: Environment variable for the path of the history log file, default: `~/.cache/up_history.zsh`
  - `_UP_HISTSIZE`: Environment variable for the maximum number of history entries, i.e., the number of lines in the log file.
  - `up_passthru`: Function to use with aliases to track directory changes universally in the shell.
    - `alias cd='up_passthru cd'` for shell builtin `cd` support.
    - `alias z='up_passthru z'` for [zoxide](https://github.com/ajeetdsouza/zoxide) support.
* __Fixes:__ Removed `return` from `up::num_of_dirs_changed`; now a call to "return" `echo` instead.
  - `return` only handles unsigned 8-bit integers.

#### __[2025-03-26]__
* __Features:__ Added support for regular expressions. Need to add tests.
  - Added `-r` / `--regex`, `-s` / `--starts-with`, `-e` / `--ends-with`, and `-i` / `--ignore-case` flags.
* __Features:__ Added `_UP_REGEX_STYLE`, `_UP_REGEX_DEFAULT`, `_UP_ALWAYS_IGNORE_CASE` environment variables for regex support.
* __Changes:__ Removed naked (non-tack) flags. All flags must have one or two dashes.

#### __[2025-03-23]__
* Committed initial version of project to GitHub.

</details>

<a id="known-issues"></a>
## 🐞 Known Issues

There may be skill-related limitations: I’m not a Bash scripting expert.

* No color support for tab completion list
    * I could not get Zsh to use `LS_COLORS` via `zstyle` settings.
* Tab completion list not in order of `PWD`
    * There’s no guarantee of the completion list order.

<a id="todos"></a>
## ✅ TODOs

### TODOs

#### December 2026

- [ ] Add more flags and related environment varibles to control UI
    - [x] `-n` / `--no-pager`: Skip pagination for this invocation
        - [x] `_UP_PAGER_PATH`: Name or full path to pager
        - [ ] `_UP_PAGER_OPTS`: Flags/options for pager output
    - [x] `-N` / `--no-color`: Skip ANSI color output for this invocation
        - [x] Respect global [`NO_COLOR`](https://no-color.org)
    - [ ] `-X` / `--skip-log`: Skip/eXclude path history logging for this invocation
    - [x] `-y` / `--yank`: Copy tildifed path to system clipboard
    - [x] `-Y` / `--yank-full`: Copy the full path to system clipboard
    - [x] `-g` / `--find`: Search path history as a convenience for grepping
    - [ ] `--remove`: Remove path history by index, range, or regex w/ confirmation
    - [ ] `--force`: Skip confirmation
    - [x] `-E` / `--env`: Display relevant environment variables
- [x] Add more color to output
    - [x] Lists should stripe path history to increase readability
    - [x] Add color to `-h` / `--help` output just like `bat`!
- [x] Add an `examples/` directory with a complete `_up_settings.conf` sample
    - [x] Place themes to `examples/themes/` to copy and paste; this avoids the logic needed to theme switching
    - [x] Add color definitions for the most popular color schemes
- [x] Add pagination of `-h` / `--help` output.
- [x] More tests and bug fixes
- [x] Improve and reorganize the documentation
- [x] Add optional `rmd` script so that `fzf` can safely delete paths
- [x] Add more tab completions for flags — the surface area of these scripts are fairly large!
- [ ] For `-S` / `--size`: Add history log file size using base 2 (kibibyte/KiB = 1024 bytes)

#### March 2025

- [x] Add pager environment variable.
- [ ] Clean and refactor `up.bash` to make it more readable and maintainable.
- [x] Add `bats` tests for `up.bash` related to:
    - [x] Regex flags
    - [x] History tracking and navigation
- [x] Add more styling examples in `README.md`, e.g., Dracula, gruvbox.

<a id="ideas"></a>
## 💡 Ideas

### December 2026

- [ ] Path workspace support
- [ ] Archival support

### March 2025

- [ ] Write a fish-compatible version.
  * I’m not using [fish](https://fishshell.com/) as my primary shell.
- [ ] Write a binary version of `up.bash` in a language like Go or Rust for universal shell compatibility. (Better idea than this script?)
  * Only completion scripts for target shells would need to be created.
- [ ] History session management.
- [ ] Bookmarking paths.

<a id="credits"></a>
## 🍿 Credits

Thanks to the original script writers and public shell configs!

### [Derek Taylor’s Dotfiles (dwt1 on GitLab)](https://gitlab.com/dwt1/dotfiles)

Originally, I used Derek Taylor’s `up` function unmodified within his [`.zshrc`](https://gitlab.com/dwt1/dotfiles/-/blob/master/.zshrc?ref_type=heads):

<details>
<summary><b>Show Code</b></summary>

```bash
up () {
  local d=""
  local limit="$1"

  # Default to limit of 1
  if [ -z "$limit" ] || [ "$limit" -le 0 ]; then
    limit=1
  fi

  for ((i=1;i<=limit;i++)); do
    d="../$d"
  done

  # perform cd. Show error if cd fails
  if ! cd "$d"; then
    echo "Couldn't go up $limit dirs.";
  fi
}
```

</details>

This minimalist function works well for navigating up by the number of directories.

### [Oliver Weiler’s `up` Bash Scripts (helpermethod on GitHub)](https://github.com/helpermethod/up)

I later found [this simple `up` Bash script](https://github.com/helpermethod/up/blob/main/up) to navigate by directory name, complete with tab completion and [bats](https://bats-core.readthedocs.io/en/stable/index.html) scripts.

<details>
<summary><b>Show Code</b></summary>

```bash
up() {
  (($# == 0)) && cd .. && return
  [[ $1 == / ]] && cd / && return

  # shellcheck disable=SC2164
  cd "${PWD%"${PWD##*/"$1"/}"}"
}
```

</details>

My modifications are a result of combining the functionalities of these two `up` functions.

### [Jonathan Suh’s Terminal Colors for Bash (jonsuh on GitHub)](https://gist.github.com/jonsuh/3c89c004888dfc7352be)

Instead of writing ANSI escape codes manually, use this simple list of 15 colors and a reset value in your shell config.

### Various Tools

* [EmojiDB](https://emojidb.org/): a great emoji search for section icons.
