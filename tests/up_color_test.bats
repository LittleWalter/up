#!/usr/bin/env bats
# `NO_COLOR` and `-N`/`--no-color`, in Bash and Zsh.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	unset NO_COLOR
	export _UP_ENABLE_HIST=true _UP_NO_PAGER=true
	export _UP_HISTFILE="$ROOT/history.log"

	mkdir -p "$HOME/a/b/c"
}

# Run a snippet from `$HOME/a/b/c` with `up` loaded: $1=<bash|zsh> $2=<snippet>
run_in() {
	command -v "$1" >/dev/null || skip "$1 not installed"
	local flags="--norc --noprofile"
	[ "$1" = zsh ] && flags="-f"
	run "$1" $flags -c 'source "$REPO/up.bash" || exit 99
		builtin cd -- "$HOME/a/b/c" || exit 98
		'"$2"
}

# True if the output sets a foreground or background color
has_color() {
	local re=$'\033\\[([0-9;]*;)?[34][0-9]'
	[[ "$output" =~ $re ]]
}

check_flag() {
	run_in "$1" 'up -v'
	has_color
	local flags
	for flags in "-N -v" "-v --no-color" "-vN" "-Nv 1"; do
		run_in "$1" "up $flags && builtin pwd"
		[ "$status" -eq 0 ]
		! has_color || return 1
		[ "${lines[${#lines[@]}-1]}" = "$HOME/a/b" ]
	done
}

check_env() {
	NO_COLOR=1 run_in "$1" 'up -v'
	! has_color || return 1
	NO_COLOR= run_in "$1" 'up -v' # Empty doesn't count
	has_color
	run_in "$1" 'export NO_COLOR=1; up -v' # Set after loading
	! has_color
}

check_one_run_only() {
	run_in "$1" 'up -N; up -v'
	has_color
}

check_errors_and_wrappers() {
	run_in "$1" 'up -N nowhere'
	[ "$status" -ne 0 ]
	! has_color || return 1
	run_in "$1" 'up 1; ph -N -vj 1; up_passthru -N nope; up_passthru -nN nope; true'
	[[ "$output" == *"not valid"* ]]
	! has_color
}

check_passthru_keeps_flags() {
	run_in "$1" 'show() { printf "[%s]" "$@"; echo; }
		up_passthru -N show -N -n'
	[ "${lines[0]}" = "[-N][-n]" ]
}

# A stand-in `fzf` records what it was given and picks the first path
FAKE_FZF='fzf() { printf "%s\n" "$@" >"$ROOT/args"; printf "%s" "$NO_COLOR" >"$ROOT/env"; command head -n 1; }
	export _UP_X=1
	_up_fzf_pwdopts=(--color=fg:#ffffff "--preview=eza --color=always {1}" "--bind=ctrl-t:change-preview(tree -C {1})")
	'

check_fzf() {
	run_in "$1" "$FAKE_FZF"'up -N -f'
	grep -qx -- '--no-color' "$ROOT/args"
	grep -qx -- '--preview=eza --color=never {1}' "$ROOT/args"
	grep -qx -- '--bind=ctrl-t:change-preview(tree -n {1})' "$ROOT/args"
	[ "$(cat "$ROOT/env")" = 1 ]
}

check_fzf_with_color() {
	run_in "$1" "$FAKE_FZF"'up -f'
	! grep -qx -- '--no-color' "$ROOT/args" || return 1
	grep -qx -- '--preview=eza --color=always {1}' "$ROOT/args"
}

@test "bash: -N turns off color" { check_flag bash; }
@test "zsh: -N turns off color" { check_flag zsh; }
@test "bash: NO_COLOR turns off color" { check_env bash; }
@test "zsh: NO_COLOR turns off color" { check_env zsh; }
@test "bash: -N lasts one run" { check_one_run_only bash; }
@test "zsh: -N lasts one run" { check_one_run_only zsh; }
@test "bash: errors, ph and up_passthru take -N" { check_errors_and_wrappers bash; }
@test "zsh: errors, ph and up_passthru take -N" { check_errors_and_wrappers zsh; }
@test "bash: up_passthru leaves the command's flags" { check_passthru_keeps_flags bash; }
@test "zsh: up_passthru leaves the command's flags" { check_passthru_keeps_flags zsh; }
@test "bash: -N reaches fzf" { check_fzf bash; }
@test "zsh: -N reaches fzf" { check_fzf zsh; }
@test "bash: fzf keeps color otherwise" { check_fzf_with_color bash; }
@test "zsh: fzf keeps color otherwise" { check_fzf_with_color zsh; }
