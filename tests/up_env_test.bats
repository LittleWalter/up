#!/usr/bin/env bats
# `-E`/`--env`, in Bash and Zsh.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	unset NO_COLOR FZF_DEFAULT_OPTS
	export _UP_NO_PAGER=true

	mkdir -p "$HOME"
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

has_line() {
	grep -qF -- "$1" <<<"$output"
}

# Every `_UP_*` variable the source reads must appear in the report
check_complete() {
	run_in "$1" 'up -E'
	[ "$status" -eq 0 ]
	local name
	for name in $(grep -ohE '\$\{#?_UP_[A-Z_]+' "$REPO/up.bash" "$REPO"/up_lib/*.bash |
		grep -oE '_UP_[A-Z_]+' | sort -u); do
		case "$name" in
			_UP_VERSION|_UP_CHANGED_DATE|_up_local_colors|_UP_FZF_LIST|_UP_FZF_RELOAD) continue ;;
		esac
		has_line "  $name " || { echo "missing: $name"; return 1; }
	done
	has_line "  NO_COLOR "
}

check_flag_forms() {
	local flags
	for flags in -E --env -vE "-E -n"; do
		run_in "$1" "up $flags"
		[ "$status" -eq 0 ]
		has_line "_UP_HISTSIZE" || return 1
	done
}

check_origins_and_samples() {
	export _UP_PWD_STYLE='\033[35m'
	run_in "$1" 'up -E'
	has_line '_UP_PWD_STYLE           \033[35m  (set)'
	has_line $'sample: \033[35m/Volumes/WD_SSD_1TB/Pictures\033[0m'
	has_line '_UP_DIR_CHANGE_STYLE    \033[0;33m  (default)'
}

check_no_color() {
	run_in "$1" 'up -NE'
	[[ "$output" != *$'sample: \033'* ]]
	has_line '_UP_PWD_STYLE           \033[0;32m  (default)' # Still shows the setting
	has_line 'Color is off for this run'
	NO_COLOR=1 run_in "$1" 'up -E'
	[[ "$output" != *$'sample: \033'* ]]
	has_line "set, color is off"
}

check_stale_and_arrays() {
	export _UP_ENABLE_HIST=true
	run_in "$1" '_UP_HISTSIZE=9; _UP_EXCLUDED_PATHS=("$HOME" "/tmp/a b"); up -E'
	has_line "_UP_HISTSIZE            250  (changed since loading"
	has_line "_UP_EXCLUDED_PATHS      2 items  (set)"
	has_line "      ~"
	has_line "      /tmp/a b"
}

check_no_styles() {
	export _UP_NO_STYLES=true
	run_in "$1" 'up -E'
	[[ "$output" != *$'\033'* ]]
	has_line "off: _UP_NO_STYLES"
}

@test "bash: -E lists every variable" { check_complete bash; }
@test "zsh: -E lists every variable" { check_complete zsh; }
@test "bash: -E, --env and combined flags" { check_flag_forms bash; }
@test "zsh: -E, --env and combined flags" { check_flag_forms zsh; }
@test "bash: -E shows origin and color samples" { check_origins_and_samples bash; }
@test "zsh: -E shows origin and color samples" { check_origins_and_samples zsh; }
@test "bash: -E without color" { check_no_color bash; }
@test "zsh: -E without color" { check_no_color zsh; }
@test "bash: -E flags late changes and lists arrays" { check_stale_and_arrays bash; }
@test "zsh: -E flags late changes and lists arrays" { check_stale_and_arrays zsh; }
@test "bash: -E with styles off" { check_no_styles bash; }
@test "zsh: -E with styles off" { check_no_styles zsh; }
