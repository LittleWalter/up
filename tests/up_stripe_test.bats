#!/usr/bin/env bats
# Row striping for the history lists, in Bash and Zsh.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	export _UP_ENABLE_HIST=true _UP_NO_PAGER=true
	export _UP_HISTFILE="$ROOT/history.log"
	unset COLUMNS

	mkdir -p "$HOME/a/b"
}

# Run a snippet in a clean shell with `up` loaded: $1=<bash|zsh> $2=<snippet>
run_in() {
	command -v "$1" >/dev/null || skip "$1 not installed"
	local flags="--norc --noprofile"
	[ "$1" = zsh ] && flags="-f"
	run "$1" $flags -c 'source "$REPO/up.bash" || exit 99
		'"$2"
}

# Prints the lines with visible escape characters
STRIPE='printf "short\nmuch longer\nthree\nfour\n" | _up::stripe_rows "<"'

check_alternates() {
	run_in "$1" '_up_reset=">"; '"$STRIPE"
	[ "$status" -eq 0 ]
	[ "${lines[0]}" = "short" ]
	[ "${lines[1]}" = "<much longer>" ]
	[ "${lines[2]}" = "three" ]
	[ "${lines[3]}" = "<four       >" ] # Padded to the longest line
}

check_narrow_terminal() {
	run_in "$1" '_up_reset=">"; COLUMNS=6; '"$STRIPE"
	[ "${lines[1]}" = "<much longer>" ]
	[ "${lines[3]}" = "<four  >" ]
}

check_empty_style() {
	run_in "$1" 'printf "1\ta\\\\b\n2\tc\n" | _up::stripe_rows ""'
	[ "${lines[0]}" = "$(printf '1\ta\\b')" ]
	[ "${lines[1]}" = "$(printf '2\tc')" ]
}

check_variables() {
	run_in "$1" 'printf "%s\n" "$_up_stripe_style"'
	[ "$output" = '\033[0;36m' ]
	_UP_STRIPE_STYLE='\033[48;5;236m' run_in "$1" 'printf "%s\n" "$_up_stripe_style"'
	[ "$output" = '\033[48;5;236m' ]
	_UP_NO_STRIPES=true run_in "$1" 'printf "[%s]\n" "$_up_stripe_style"; printf "%s\n" "$_up_pwd_style"'
	[ "${lines[0]}" = "[]" ]
	[ -n "${lines[1]}" ] # Other styles are kept
	_UP_NO_STYLES=true run_in "$1" 'printf "[%s]\n" "$_up_stripe_style"'
	[ "$output" = "[]" ]
}

check_piped_lists() {
	export _UP_STRIPE_STYLE='\033[7m'
	printf '2000-01-01 00:00:0%s %s\n' 1 "$HOME" 2 "$HOME/a" 3 "$HOME/a/b" >"$_UP_HISTFILE"
	run_in "$1" 'up -l && up -L'
	[ "$status" -eq 0 ]
	[[ "$output" == *"~/a/b"* ]]
	[[ "$output" != *$'\033[7m'* ]]
}

@test "bash: every second row is striped" { check_alternates bash; }
@test "zsh: every second row is striped" { check_alternates zsh; }
@test "bash: padding stops at the terminal width" { check_narrow_terminal bash; }
@test "zsh: padding stops at the terminal width" { check_narrow_terminal zsh; }
@test "bash: no style leaves lines untouched" { check_empty_style bash; }
@test "zsh: no style leaves lines untouched" { check_empty_style zsh; }
@test "bash: stripe environment variables" { check_variables bash; }
@test "zsh: stripe environment variables" { check_variables zsh; }
@test "bash: piped lists aren't striped" { check_piped_lists bash; }
@test "zsh: piped lists aren't striped" { check_piped_lists zsh; }
