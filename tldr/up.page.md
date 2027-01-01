# up

> Jump to ancestor directories and revisit path history.
> History options require `_UP_ENABLE_HIST=true`.
> More information: <https://github.com/LittleWalter/up>.

- Go up a number of directories:

`up {{2}}`

- Jump to a parent directory by name:

`up {{directory_name}}/`

- Jump to the nearest parent matching a regex:

`up -r '{{^src}}'`

- Pick a parent directory with `fzf`:

`up -f`

- Pick from path history with `fzf`:

`up -F`

- Pick from paths visited in a recent timeframe:

`up -R {{1h}}`

- List history paths matching a regex:

`up -g {{regex}}`

- Review and clear history older than a timeframe:

`up -vc {{2d}}`

- Remove missing paths from history:

`up -p`

- Run once without color:

`up -N {{-l}}`

- Show your settings, with color samples:

`up -E`

- Copy the nth most recent path in history to the system clipboard, with `~` for home:

`up -y {{42}}`

- Same, but copy the full path:

`up -Y {{42}}`
