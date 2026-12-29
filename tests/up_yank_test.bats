#!/usr/bin/env bats
# `-y`/`--yank`, in Bash and Zsh. A stand-in `pbcopy` replaces the clipboard.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	unset NO_COLOR WAYLAND_DISPLAY DISPLAY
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
	local flags="--norc --noprofile"
	[ "$1" = zsh ] && flags="-f"
	run "$1" $flags -c 'source "$REPO/up.bash" || exit 99
		builtin cd -- "$HOME" || exit 98
		'"$2"
}

# The clipboard holds exactly $1, with no trailing newline
copied() {
	printf '%s' "$1" | cmp - "$ROOT/clipboard"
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

check_bad_index() {
	local index
	for index in 0 4 nope; do
		run_in "$1" "up -y $index"
		[ "$status" -ne 0 ]
		[[ "$output" == *"history index"* ]] || return 1
		[ ! -e "$ROOT/clipboard" ]
	done
}

check_no_history() {
	: >"$_UP_HISTFILE"
	local cmd
	for cmd in "up -y" "up -y 2" "ph -y"; do
		run_in "$1" "$cmd"
		[ "$status" -ne 0 ]
		[[ "$output" == *"no history entries to copy"* ]] || return 1
	done
	rm "$_UP_HISTFILE"
	export _UP_ENABLE_HIST=false
	run_in "$1" 'up -y'
	[ "$status" -ne 0 ]
	[[ "$output" == *"history logging disabled"* ]] || return 1
	[ ! -e "$ROOT/clipboard" ]
}

check_tool_failure() {
	printf '#!/bin/sh\nexit 1\n' >"$ROOT/bin/pbcopy"
	run_in "$1" 'up -vy'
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
