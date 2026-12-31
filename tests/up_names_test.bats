#!/usr/bin/env bats
# `up` is sourced, so its variables share a namespace with yours. Bash and Zsh.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	export _UP_ENABLE_HIST=true _UP_NO_PAGER=true
	export _UP_HISTFILE="$ROOT/history.log"
	unset LIBRARY_PATH

	mkdir -p "$HOME/a/b/c"
	printf 'important line 1\nimportant line 2\n' >"$ROOT/mine.log"
}

# Run a snippet in a clean shell: $1=<bash|zsh> $2=<snippet>
in_shell() {
	command -v "$1" >/dev/null || skip "$1 not installed"
	local flags="--norc --noprofile"
	[ "$1" = zsh ] && flags="-f"
	run "$1" $flags -c "$2"
}

# Names of every variable in the shell, one per line
NAMES='names() { if [ -n "$ZSH_VERSION" ]; then print -l ${(k)parameters}; else compgen -v; fi; }'

check_only_prefixed() {
	mkdir -p "$XDG_CONFIG_HOME/up"
	printf '# comment\n_UP_HISTSIZE=100\n_UP_FZF_PWDOPTS=(\n--height=50%%\n)\n' \
		>"$XDG_CONFIG_HOME/up/up_settings.conf"
	in_shell "$1" "$NAMES"'
		names | sort >"$ROOT/before"
		source "$REPO/up.bash" || exit 99
		names | sort >"$ROOT/after"
		comm -13 "$ROOT/before" "$ROOT/after" |
			grep -v -e "^_up_" -e "^_UP_" -e "^BASH_" -e "^zle_" -e "^PIPESTATUS$" -e "^_$"'
	[ "$output" = "" ]
}

check_keeps_your_values() {
	in_shell "$1" 'LOG_FILE=a LOG_SIZE=b RESET=c BOLD=d PWD_STYLE=e
		export LIBRARY_PATH=/opt/mylibs
		source "$REPO/up.bash" || exit 99
		echo "$LOG_FILE $LOG_SIZE $RESET $BOLD $PWD_STYLE"
		sh -c "echo \$LIBRARY_PATH"'
	[ "${lines[0]}" = "a b c d e" ]
	[ "${lines[1]}" = "/opt/mylibs" ]
}

check_log_file() {
	in_shell "$1" 'source "$REPO/up.bash" || exit 99
		LOG_FILE="$ROOT/mine.log"
		cd "$HOME/a/b/c" && up 1 && ph --prune'
	[ "$status" -eq 0 ]
	[ "$(cat "$ROOT/mine.log")" = "$(printf 'important line 1\nimportant line 2')" ]
	grep -q "$HOME/a/b" "$_UP_HISTFILE"
}

check_reset() {
	in_shell "$1" 'source "$REPO/up.bash" || exit 99
		RESET=OOPS BOLD=OOPS PWD_STYLE=OOPS
		cd "$HOME/a/b/c" && up -v 1'
	[ "$status" -eq 0 ]
	[[ "$output" != *OOPS* ]]
}

@test "bash: loading only adds _up_ and _UP_ variables" { check_only_prefixed bash; }
@test "zsh: loading only adds _up_ and _UP_ variables" { check_only_prefixed zsh; }
@test "bash: loading leaves your variables alone" { check_keeps_your_values bash; }
@test "zsh: loading leaves your variables alone" { check_keeps_your_values zsh; }
@test "bash: your LOG_FILE is never written or pruned" { check_log_file bash; }
@test "zsh: your LOG_FILE is never written or pruned" { check_log_file zsh; }
@test "bash: your RESET doesn't leak into output" { check_reset bash; }
@test "zsh: your RESET doesn't leak into output" { check_reset zsh; }
