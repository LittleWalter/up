# ph

> A wrapper for `up` that searches and jumps through path history.
> Requires `_UP_ENABLE_HIST=true`.
> More information: <https://github.com/LittleWalter/up>.

- Pick a path from history with `fzf`:

`ph`

- Jump to the nth most recent path:

`ph {{5}}`

- Pick from your most frequently visited paths:

`ph -m`

- Pick from paths visited in a recent timeframe in the form <integer>[min|h|d|m]:

`ph -r {{2h}}`

- List history, newest first:

`ph -l`

- List history paths matching a regex:

`ph -g {{regex}}`

- Review and clear entries older than a timeframe in the form <integer>[min|h|d|m]:

`ph -vc {{6m}}`

- Remove missing paths from history:

`ph -p`

- Record directory changes made by another command (add to shell config):

`alias {{cd}}='up_passthru {{cd}}'`

- Copy latest path to system clipboard:

`ph -y`

- Copy the nth most recent path in history to the system clipboard:

`ph -y {{42}}`

- Same, but copy the full path instead of abbreviating home with `~`:

`ph -Y {{42}}`
