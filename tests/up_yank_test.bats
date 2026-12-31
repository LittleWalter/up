#!/usr/bin/env bats
# `-y`/`--yank` and `-Y`/`--yank-full`, in Bash and Zsh. A stand-in `pbcopy` replaces the clipboard.

bats_require_minimum_version 1.5.0

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	unset NO_COLOR WAYLAND_DISPLAY DISPLAY SSH_CONNECTION SSH_TTY
	export _UP_ENABLE_HIST=true _UP_NO_PAGER=true
	export _UP_HISTFILE="$ROOT/history.log"

	mkdir -p "$HOME" "$ROOT/bin"
	printf '#!/bin/sh\ncat >"$ROOT/clipboard"\n' >"$ROOT/bin/pbcopy"
	chmod +x "$ROOT/bin/pbcopy"
	export PATH="$ROOT/bin:$PATH"

	# Oldest first, so index 1 is the last line
	printf '2026-12-29 00:00:0%s\n' '1 /first' '2 /with a space/a\tb' '3 /latest' >"$_UP_HISTFILE"
}

# Run a snippet with `up` loaded: $1=<bash|zsh> $2=<snippet>
run_in() {
	command -v "$1" >/dev/null || skip "$1 not installed"

	local flags=(--norc --noprofile)
	[ "$1" = zsh ] && flags=(-f)

	local expected="${3:-0}"

	local script='
		source "$REPO/up.bash" || exit 99
		builtin cd -- "$HOME" || exit 98
	'

	script+=$'\n'"$2"

	run "-$expected" "$1" "${flags[@]}" -c "$script"
}

# The clipboard holds exactly $1, with no trailing newline
# copied() {
# 	printf '%s' "$1" | cmp - "$ROOT/clipboard"
# }

copied() {
	if ! printf '%s' "$1" | cmp - "$ROOT/clipboard"; then
		echo "Expected clipboard: [$1]" >&3
		echo "Actual clipboard:" >&3
		cat "$ROOT/clipboard" >&3 2>/dev/null || echo "(missing)" >&3
		return 1
	fi
}

check_default_is_latest() {
	local flag
	for flag in -y --yank; do
		rm -f "$ROOT/clipboard"
		run_in "$1" "up $flag && builtin pwd"
		[ "$status" -eq 0 ]
		[ "$output" = "$HOME" ] # Silent, and didn't move
		copied /latest
	done
}

check_index_and_verbose() {
	local cmd
	for cmd in "up -vy 2" "up -yv 2" "up -y -v 2" "up --verbose --yank 2" "ph -vy 2" "ph --yank -v 2"; do
		rm -f "$ROOT/clipboard"
		run_in "$1" "$cmd"
		[ "$status" -eq 0 ]
		copied '/with a space/a\tb'
		[[ "$output" == *$'copied to clipboard: \033[0;32m/with a space/a\\tb\033[0m' ]] || return 1
	done
	run_in "$1" 'ph -y 3'
	copied /first
}

check_tilde_and_full() {
	printf '2026-12-29 00:00:0%s\n' "1 $HOME" "2 $HOME/a b" "3 ${HOME}2/x" >"$_UP_HISTFILE"
	local cmd
	for cmd in "up -y 2" "ph -y 2"; do
		run_in "$1" "$cmd"
		copied '~/a b'
	done
	for cmd in "up -Y 2" "up --yank-full 2" "up -vY 2" "up -Yv 2" "ph -Y 2" "ph --yank-full 2" "ph -vY 2"; do
		rm -f "$ROOT/clipboard"
		run_in "$1" "$cmd"
		[ "$status" -eq 0 ]
		copied "$HOME/a b"
	done
	run_in "$1" 'up -y 3'
	copied '~'
	run_in "$1" 'up -y' # Only looks like HOME
	copied "${HOME}2/x"
}

check_bad_index() {
	local index
	for index in 0 4 nope; do
		run_in "$1" "up -y $index" 2
		[ "$status" -eq 2 ] || return 1
		[[ "$output" == *"history index"* ]] || return 1
		[ ! -e "$ROOT/clipboard" ] || return 1
	done
}

check_no_history() {
	: >"$_UP_HISTFILE"
	local cmd
	for cmd in "up -y" "up -y 2" "ph -y"; do
		run_in "$1" "$cmd" 1
		[ "$status" -ne 0 ]
		[[ "$output" == *"no history entries to copy"* ]] || return 1
	done
	rm "$_UP_HISTFILE"
	export _UP_ENABLE_HIST=false
	run_in "$1" 'up -y' 127
	[ "$status" -ne 0 ]
	[[ "$output" == *"history logging disabled"* ]] || return 1
	[ ! -e "$ROOT/clipboard" ]
}

check_tool_failure() {
	printf '#!/bin/sh\nexit 1\n' >"$ROOT/bin/pbcopy"
	run_in "$1" 'up -vy' 127
	[ "$status" -ne 0 ]
	[[ "$output" == *"couldn't copy"* ]] || return 1
	[[ "$output" != *"copied to clipboard"* ]]
}

check_no_color_and_alias() {
	run_in "$1" 'alias pbcopy=false
		up -Nvy'
	[ "$status" -eq 0 ]
	[ "$output" = "up: copied to clipboard: /latest" ]
	copied /latest
}

# Stand in for the terminal, recording what would be sent to it
FAKE_TTY='_up::write_tty() { printf "%s" "$1" >"$ROOT/tty"; }
	'

# sent() {
# 	local encoded
# 	encoded=$(printf '%s' "$1" | base64 | tr -d '\n')
# 	printf '\033]52;c;%s\a' "$encoded" | cmp - "$ROOT/tty"
# }

# The OSC 52 sequence carries exactly $1
sent() {
	local encoded
	encoded=$(printf '%s' "$1" | base64 | tr -d '\n')

	if ! printf '\033]52;c;%s\a' "$encoded" | cmp - "$ROOT/tty"; then
		echo "Expected OSC 52 payload: [$encoded]" >&3
		echo "Actual terminal output:" >&3
		cat "$ROOT/tty" >&3 2>/dev/null || echo "(missing)" >&3
		return 1
	fi
}

check_ssh_uses_osc52() {
	export SSH_CONNECTION="10.0.0.2 50000 10.0.0.3 22"
	run_in "$1" "$FAKE_TTY"'up -y 2'
	[ "$status" -eq 0 ]
	[ -z "$output" ]
	sent '/with a space/a\tb'
	[ ! -e "$ROOT/clipboard" ] # Not the remote machine's `pbcopy`
	run_in "$1" "$FAKE_TTY"'ph -Nvy'
	[ "$output" = "up: sent to your terminal's clipboard: /latest" ]
}

check_ssh_x11() {
	export SSH_TTY=/dev/pts/9 DISPLAY=localhost:10.0
	printf '#!/bin/sh\ncat >"$ROOT/clipboard"\n' >"$ROOT/bin/xclip"
	chmod +x "$ROOT/bin/xclip"
	run_in "$1" "$FAKE_TTY"'up -y'
	copied /latest
	[ ! -e "$ROOT/tty" ]
	printf '#!/bin/sh\nexit 1\n' >"$ROOT/bin/xclip" # e.g., a stale `DISPLAY`
	run_in "$1" "$FAKE_TTY"'up -y'
	[ "$status" -eq 0 ]
	sent /latest
}

check_ssh_without_terminal() {
	export SSH_CONNECTION=x
	run_in "$1" '
		_up::write_tty() { return 1; }
		up -vy
		' 127
	[ "$status" -ne 0 ]
	[[ "$output" == *"couldn't copy"* ]]
}

@test "bash: -y over SSH uses OSC 52" { check_ssh_uses_osc52 bash; }
@test "zsh: -y over SSH uses OSC 52" { check_ssh_uses_osc52 zsh; }
@test "bash: -y with X11 forwarding" { check_ssh_x11 bash; }
@test "zsh: -y with X11 forwarding" { check_ssh_x11 zsh; }
@test "bash: -y over SSH without a terminal" { check_ssh_without_terminal bash; }
@test "zsh: -y over SSH without a terminal" { check_ssh_without_terminal zsh; }
@test "bash: -y copies the latest path" { check_default_is_latest bash; }
@test "zsh: -y copies the latest path" { check_default_is_latest zsh; }
@test "bash: -y takes an index, -v shows the path" { check_index_and_verbose bash; }
@test "zsh: -y takes an index, -v shows the path" { check_index_and_verbose zsh; }
@test "bash: -y rejects a bad index" { check_bad_index bash; }
@test "zsh: -y rejects a bad index" { check_bad_index zsh; }
@test "bash: -y without history is an error" { check_no_history bash; }
@test "zsh: -y without history is an error" { check_no_history zsh; }
@test "bash: -y reports a clipboard failure" { check_tool_failure bash; }
@test "zsh: -y reports a clipboard failure" { check_tool_failure zsh; }
@test "bash: -y with -N and an aliased tool" { check_no_color_and_alias bash; }
@test "zsh: -y with -N and an aliased tool" { check_no_color_and_alias zsh; }
@test "bash: -y abbreviates HOME, -Y does not" { check_tilde_and_full bash; }
@test "zsh: -y abbreviates HOME, -Y does not" { check_tilde_and_full zsh; }
