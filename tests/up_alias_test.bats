#!/usr/bin/env bats
# Aliases and functions in a user's shell config must not change what `up` does.
# Aliases are defined before sourcing `up`, the worst case: the shell expands
# them into function bodies as it reads them.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	export _UP_ENABLE_HIST=true _UP_NO_STYLES=true _UP_NO_PAGER=true
	export _UP_HISTFILE="$ROOT/logs/history.log"

	export DEEP="$HOME/Alpha/beta-src/gamma logs/delta"
	mkdir -p "$DEEP" "$XDG_CONFIG_HOME/up"
	# Read while `up` loads, so config parsing runs under the aliases too
	printf '_UP_HISTSIZE=50\n' >"$XDG_CONFIG_HOME/up/up_settings.conf"

	# Every external program `up` calls, each hijacked
	HOSTILE="awk cat cut date dirname find fzf mkdir mktemp mv nl perl rm rmdir
		sed seq sleep sort tac tail touch tr uniq wc xargs grep"
	cat >"$ROOT/aliases.sh" <<SH
for name in $(echo $HOSTILE); do
	alias "\$name"="echo HIJACKED-\$name"
done
alias cd='echo HIJACKED-cd'
SH
}

# Run a snippet in a clean shell that defines the aliases, then loads `up`
# $1=<bash|zsh> $2=<snippet>
run_in() {
	command -v "$1" >/dev/null || skip "$1 not installed"
	cat >"$ROOT/script" <<SH
[ -n "\$BASH_VERSION" ] && shopt -s expand_aliases
source "$ROOT/aliases.sh"
source "$REPO/up.bash" || exit 99
[ -n "\$BASH_VERSION" ] && source "$REPO/up_completion.bash"
builtin cd -- "$DEEP" || exit 98
$2
SH
	if [ "$1" = zsh ]; then
		run zsh -f "$ROOT/script"
	else
		run bash --norc --noprofile "$ROOT/script"
	fi
}

refute_hijacked() {
	echo "status=$status"; echo "$output" # Bats shows this only when a test fails
	if [[ "$output" == *HIJACKED* ]]; then
		echo "$output"
		return 1
	fi
}

check_jumps() {
	run_in "$1" 'up 2 && builtin pwd
		builtin cd -- "$DEEP" && up Alpha && builtin pwd
		builtin cd -- "$DEEP" && up -r "^beta" && builtin pwd
		builtin cd -- "$DEEP" && up -i alpha && builtin pwd'
	[ "$status" -eq 0 ]
	refute_hijacked
	[ "${lines[0]}" = "$HOME/Alpha/beta-src" ]
	[ "${lines[1]}" = "$HOME/Alpha" ]
	[ "${lines[2]}" = "$HOME/Alpha/beta-src" ]
	[ "${lines[3]}" = "$HOME/Alpha" ]
}

check_help() {
	run_in "$1" 'up --help && ph --help && up_passthru --help'
	[ "$status" -eq 0 ]
	refute_hijacked
	[[ "$output" == *"USAGE"* ]]
}

check_history() {
	run_in "$1" 'up && up
		up -l
		up -L
		up -j 2
		builtin pwd
		up -S
		up --prune-hist'
	[ "$status" -eq 0 ]
	refute_hijacked
	[[ "$output" == *"PATH HISTORY"* ]]
	[[ "$output" == *"PATHS BY FREQUENCY"* ]]
	[[ "$output" == *"3/50"* ]] # The limit came from the config file
	[[ "$output" == *"nothing pruned"* ]]
	[ "$(command wc -l <"$_UP_HISTFILE")" -eq 3 ] # The jump was logged too
}

check_clear() {
	mkdir -p "${_UP_HISTFILE%/*}"
	printf '2000-01-01 00:00:00 %s\n' "$HOME" >"$_UP_HISTFILE"
	run_in "$1" 'up --clear 1d'
	[ "$status" -eq 0 ]
	refute_hijacked
	[ ! -s "$_UP_HISTFILE" ]
}

check_cd_dash() {
	run_in "$1" 'builtin cd -- "$HOME" && builtin cd -- "$DEEP"
		up - && builtin pwd'
	[ "$status" -eq 0 ]
	refute_hijacked
	[ "${lines[-1]}" = "$HOME" ]
}

# A real `fzf` on PATH is stood in for, so the alias is all that could get in the way
check_fzf() {
	mkdir -p "$ROOT/bin"
	printf '#!/bin/sh\nhead -n 1\n' >"$ROOT/bin/fzf"
	chmod +x "$ROOT/bin/fzf"
	export PATH="$ROOT/bin:$PATH"
	# One history entry, so every picker has the same single path to offer
	run_in "$1" 'up 2
		builtin cd -- "$DEEP" && up -F && builtin pwd
		builtin cd -- "$DEEP" && up -R 1h && builtin pwd
		builtin cd -- "$DEEP" && up -m && builtin pwd'
	[ "$status" -eq 0 ]
	refute_hijacked
	[ "${#lines[@]}" -eq 3 ]
	[ "${lines[0]}" = "$HOME/Alpha/beta-src" ]
	[ "${lines[1]}" = "$HOME/Alpha/beta-src" ]
	[ "${lines[2]}" = "$HOME/Alpha/beta-src" ]
}

# An aliased pager is still found on disk, not skipped or run with the alias
check_pager_path() {
	mkdir -p "$ROOT/bin"
	printf '#!/bin/sh\n' >"$ROOT/bin/mypager"
	chmod +x "$ROOT/bin/mypager"
	export PATH="$ROOT/bin:$PATH"
	run_in "$1" 'alias mypager="mypager --aliased"
		_up::program_path mypager
		function mypager { :; }
		_up::program_path mypager'
	[ "$status" -eq 0 ]
	[ "${lines[0]}" = "$ROOT/bin/mypager" ]
	[ "${lines[1]}" = "$ROOT/bin/mypager" ]
}

@test "bash: jumps ignore aliases" { check_jumps bash; }
@test "zsh: jumps ignore aliases" { check_jumps zsh; }
@test "bash: help text ignores aliases" { check_help bash; }
@test "zsh: help text ignores aliases" { check_help zsh; }
@test "bash: history ignores aliases" { check_history bash; }
@test "zsh: history ignores aliases" { check_history zsh; }
@test "bash: clearing history ignores aliases" { check_clear bash; }
@test "zsh: clearing history ignores aliases" { check_clear zsh; }
@test "bash: up - ignores a cd alias" { check_cd_dash bash; }
@test "zsh: up - ignores a cd alias" { check_cd_dash zsh; }
@test "bash: fzf pickers ignore aliases" { check_fzf bash; }
@test "zsh: fzf pickers ignore aliases" { check_fzf zsh; }
@test "bash: an aliased pager resolves to the program" { check_pager_path bash; }
@test "zsh: an aliased pager resolves to the program" { check_pager_path zsh; }

@test "bash: completion ignores aliases" {
	run_in bash 'COMP_WORDS=(up Al); COMP_CWORD=1
		_up
		printf "%s\n" "${COMPREPLY[@]}"'
	[ "$status" -eq 0 ]
	refute_hijacked
	[[ "$output" == *"Alpha/"* ]]
}
