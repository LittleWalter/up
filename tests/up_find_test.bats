#!/usr/bin/env bats
# `-g`/`--find-hist` and `ph --find`, in Bash and Zsh.

setup() {
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	export _UP_ENABLE_HIST=true _UP_NO_PAGER=true _UP_NO_STYLES=true
	export _UP_HISTFILE="$ROOT/history.log"

	mkdir -p "$HOME"
	# Oldest first, so index 1 is the last line
	printf '2026-12-31 10:00:0%s\n' "1 $HOME/Projects/up" '2 /var/log' \
		'3 /srv/with space/a\tb' "4 $HOME/src/up/tests" >"$_UP_HISTFILE"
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

# The output has a title, then exactly these entries: $@=<index> <path> pairs
matched() {
	local -a found=()
	local line

	for line in "${lines[@]:1}"; do
		found+=("$(printf '%s' "$line" | awk '{
			index_ = $1
			sub(/^[[:space:]]*[0-9]+[[:space:]]+[0-9-]+[[:space:]]+[0-9:]+[[:space:]]+/, "")
			print index_ " " $0
		}')")
	done

	[ "${lines[0]}" = "HISTORY MATCHES" ] || return 1
	[ "${#found[@]}" -eq "$(($# / 2))" ] || return 1

	local i=0
	while [ $# -gt 0 ]; do
		[ "${found[$i]}" = "$1 $2" ] || return 1
		i=$((i + 1))
		shift 2
	done
}

# matched() {
# 	local -a found=()
# 	local line
# 	for line in "${lines[@]:1}"; do
# 		found+=("$(printf '%s' "$line" | awk '{ index_ = $1; sub(/^[^:]*:[0-9]+:[0-9]+ /, ""); print index_ " " $0 }')")
# 	done
# 	[ "${lines[0]}" = "HISTORY MATCHES" ] || return 1
# 	[ "${#found[@]}" -eq "$(($# / 2))" ] || return 1
# 	local i=0
# 	while [ $# -gt 0 ]; do
# 		[ "${found[$i]}" = "$1 $2" ] || return 1
# 		i=$((i + 1))
# 		shift 2
# 	done
# }

check_keeps_indexes() {
	local cmd
	for cmd in "up -g up" "up --find-hist up" "ph -g up" "ph --find up"; do
		run_in "$1" "$cmd"
		[ "$status" -eq 0 ] || return 1
		matched 1 '~/src/up/tests' 4 '~/Projects/up' || return 1
	done
}

check_regex_and_paths_only() {
	run_in "$1" "up -g '^/var/.+g\$'"
	matched 3 /var/log
	run_in "$1" "up -g 'with space'"
	matched 2 '/srv/with space/a\tb' # Backslashes in names stay as they are
	run_in "$1" "up -g '2026'" # Timestamps aren't searched
	[ "$status" -eq 1 ]
	[[ "$output" == *"no history matches"* ]]
}

check_ignore_case() {
	run_in "$1" 'up -g projects'
	[ "$status" -eq 1 ]
	local cmd
	for cmd in "up -ig projects" "up -g -i projects" "up -i --find-hist projects"; do
		run_in "$1" "$cmd"
		matched 4 '~/Projects/up' || return 1
	done
	export _UP_ALWAYS_IGNORE_CASE=true
	run_in "$1" 'ph -g projects'
	matched 4 '~/Projects/up'
}

check_index_works_with_jump() {
	mkdir -p "$HOME/src/up/tests"
	run_in "$1" 'up -g tests; up -j 1; pwd'
	[ "${lines[$((${#lines[@]} - 1))]}" = "$HOME/src/up/tests" ]
}

check_bad_input() {
	run_in "$1" 'up -g'
	[ "$status" -eq 2 ]
	[[ "$output" == *"no regex"* ]] || return 1
	run_in "$1" "up -g '('"
	[ "$status" -eq 2 ]
	[[ "$output" == *"invalid regex"* ]] || return 1
	: >"$_UP_HISTFILE"
	run_in "$1" 'ph -g up'
	[ "$status" -eq 1 ]
	[[ "$output" == *"no history entries"* ]]
}

check_history_disabled() {
	export _UP_ENABLE_HIST=false
	run_in "$1" 'up -g up; echo "status $?"'
	[[ "$output" == *"history logging disabled"* ]] || return 1
	[[ "$output" == *"status 127"* ]]
}

# check_aliases() {
#     run_in "$1" 'shopt -s expand_aliases 2>/dev/null
#         alias grep=false tac=false nl=false awk=false cut=false tr=false
#         source "$REPO/up.bash"
#         eval "up -g var"'
#
#     printf '\nShell: %s\n' "$1"
#     printf 'Status: %s\n' "$status"
#     printf 'Output:\n%s\n' "$output"
#
#     [ "$status" -eq 0 ]
#     matched 3 /var/log
# }

check_aliases() {
	run_in "$1" 'shopt -s expand_aliases 2>/dev/null
		alias grep=false tac=false nl=false awk=false cut=false tr=false
		source "$REPO/up.bash"
		eval "up -g var"'
	[ "$status" -eq 0 ]
	matched 1 '~/src/up/tests' 3 /var/log 4 '~/Projects/up'
	#matched 3 /var/log
}

@test "bash: -g lists matches with their indexes" { check_keeps_indexes bash; }
@test "zsh: -g lists matches with their indexes" { check_keeps_indexes zsh; }
@test "bash: -g takes a regex and searches only paths" { check_regex_and_paths_only bash; }
@test "zsh: -g takes a regex and searches only paths" { check_regex_and_paths_only zsh; }
@test "bash: -g with -i ignores case" { check_ignore_case bash; }
@test "zsh: -g with -i ignores case" { check_ignore_case zsh; }
@test "bash: a -g index works with -j" { check_index_works_with_jump bash; }
@test "zsh: a -g index works with -j" { check_index_works_with_jump zsh; }
@test "bash: -g rejects bad input" { check_bad_input bash; }
@test "zsh: -g rejects bad input" { check_bad_input zsh; }
@test "bash: -g needs history enabled" { check_history_disabled bash; }
@test "zsh: -g needs history enabled" { check_history_disabled zsh; }
@test "bash: -g ignores aliased tools" { check_aliases bash; }
@test "zsh: -g ignores aliased tools" { check_aliases zsh; }
