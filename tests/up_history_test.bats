#!/usr/bin/env bats
# Tests for path history: prune, clear, list, jump, and locking

bats_require_minimum_version 1.5.0 # for `run -127`

setup() {
	export HOME="$BATS_TEST_TMPDIR/home"
	export _UP_ENABLE_HIST=true
	export _UP_HISTFILE="$BATS_TEST_TMPDIR/history.log"
	export _UP_NO_STYLES=true
	unset _UP_CONFIG_FILE XDG_CONFIG_HOME
	mkdir -p "$HOME" "$BATS_TEST_TMPDIR/keep" "$BATS_TEST_TMPDIR/with space"
	source "$BATS_TEST_DIRNAME/../up.bash"
	cd "$BATS_TEST_TMPDIR"
}

# $1=<path> $2=<optional timestamp>
add_entry() {
	echo "${2:-2000-01-01 00:00:00} $1" >>"$_UP_HISTFILE"
}

@test 'prune removes missing paths and keeps valid ones' {
	add_entry "$BATS_TEST_TMPDIR/keep"
	add_entry "$BATS_TEST_TMPDIR/gone"
	add_entry "$BATS_TEST_TMPDIR/with space"

	run up --prune-hist

	[ "$status" -eq 0 ]
	[ "$(wc -l <"$_UP_HISTFILE" | xargs)" -eq 2 ]
	! grep -q gone "$_UP_HISTFILE"
}

@test 'prune empties the log when every entry is stale' {
	add_entry /no/such/dir

	run up -p

	[ "$status" -eq 0 ]
	[ ! -s "$_UP_HISTFILE" ]
}

@test 'prune never executes code in a path' {
	add_entry "$BATS_TEST_TMPDIR/\$(touch PWNED)"
	add_entry "$BATS_TEST_TMPDIR/\`touch PWNED\`"
	add_entry "$BATS_TEST_TMPDIR/\"; touch PWNED; \""

	run up -p

	[ ! -e PWNED ]
}

@test 'verbose clear keeps a single entry when not confirmed' {
	add_entry /old

	run up -vc 1d <<<n

	grep -q /old "$_UP_HISTFILE"
}

@test 'verbose clear removes a single entry when confirmed' {
	add_entry /old

	run up -vc 1d <<<y

	[ ! -s "$_UP_HISTFILE" ]
}

@test 'clear with a timeframe removes only older entries' {
	add_entry /old
	add_entry /new "$(date '+%Y-%m-%d %H:%M:%S')"

	run up -c 1d

	[[ "$output" == *"cleared 1 history entry"* ]]
	! grep -q /old "$_UP_HISTFILE" || false
	grep -q /new "$_UP_HISTFILE"
}

@test 'clear without a timeframe empties the log' {
	add_entry /one
	add_entry /two

	run up --clear

	[ ! -s "$_UP_HISTFILE" ]
}

@test 'clear rejects a bad timeframe' {
	add_entry /old

	run up -c soon

	grep -q /old "$_UP_HISTFILE"
	[[ "$output" == *"invalid timeframe"* ]]
}

@test 'list shows entries' {
	add_entry /listed

	run up -l

	[[ "$output" == */listed* ]]
}

@test 'jump goes to the indexed path' {
	add_entry "$BATS_TEST_TMPDIR/keep"
	add_entry "$BATS_TEST_TMPDIR/with space"

	up -j 2

	[[ "$PWD" == "$BATS_TEST_TMPDIR/keep" ]]
}

@test 'a held lock leaves the log untouched' {
	add_entry /no/such/dir
	mkdir "$_UP_HISTFILE.lock"

	run -127 up -p # _up_err_access

	grep -q /no/such/dir "$_UP_HISTFILE"
	[ -d "$_UP_HISTFILE.lock" ]
}

@test 'a stale lock is reclaimed' {
	add_entry /no/such/dir
	mkdir "$_UP_HISTFILE.lock"
	touch -t 200001010000 "$_UP_HISTFILE.lock"

	run up -p

	[ "$status" -eq 0 ]
	[ ! -s "$_UP_HISTFILE" ]
}

# Logging ##############################################################

@test 'changing directory with up logs the new path' {
	cd "$BATS_TEST_TMPDIR/keep"

	up

	grep -q " $BATS_TEST_TMPDIR\$" "$_UP_HISTFILE"
}

@test 'up_passthru logs a path containing spaces' {
	up_passthru cd "$BATS_TEST_TMPDIR/with space"

	grep -q " $BATS_TEST_TMPDIR/with space\$" "$_UP_HISTFILE"
}

@test 'up_passthru logs nothing when the directory is unchanged' {
	up_passthru cd .

	[ ! -s "$_UP_HISTFILE" ]
}

@test 'excluded paths are not logged' {
	_UP_EXCLUDED_PATHS=("$BATS_TEST_TMPDIR/keep")

	up_passthru cd "$BATS_TEST_TMPDIR/keep"

	[ ! -s "$_UP_HISTFILE" ]
}

@test 'the log is trimmed to its size limit, dropping the oldest' {
	_up_log_size=2
	add_entry /oldest
	add_entry /older

	up_passthru cd "$BATS_TEST_TMPDIR/keep"

	[ "$(wc -l <"$_UP_HISTFILE" | xargs)" -eq 2 ]
	! grep -q /oldest "$_UP_HISTFILE"
}

# Other history commands ###############################################

@test 'clear understands each time unit' {
	local unit
	for unit in min h d m; do
		: >"$_UP_HISTFILE"
		add_entry /old
		add_entry /new "$(date '+%Y-%m-%d %H:%M:%S')"

		up -c "2$unit"

		! grep -q /old "$_UP_HISTFILE" || false
		grep -q /new "$_UP_HISTFILE"
	done
}

@test 'jump rejects an out-of-range index' {
	add_entry "$BATS_TEST_TMPDIR/keep"

	run up -j 5

	[ "$status" -eq 2 ]
	[[ "$output" == *"out of range"* ]]
}

@test 'frequency list counts repeat visits' {
	add_entry /often
	add_entry /often
	add_entry /once

	run up -L

	[[ "$output" == *"2 /often"* ]]
}

@test 'ph with an index jumps to that entry' {
	add_entry "$BATS_TEST_TMPDIR/keep"

	ph 1

	[[ "$PWD" == "$BATS_TEST_TMPDIR/keep" ]]
}

@test 'fzf history skips missing paths' {
	fzf() { head -n 1 ; } # Stand-in that picks the first line offered
	add_entry "$BATS_TEST_TMPDIR/keep"
	add_entry /no/such/dir

	up -F

	[[ "$PWD" == "$BATS_TEST_TMPDIR/keep" ]]
}

@test 'up_passthru returns the status of a failed command' {
	run -1 up_passthru cd /no/such/dir
}

@test 'clear asks first in every verbose flag order' {
	local flags
	for flags in '-vc' '-cv' '-v -c' '-c -v' '--clear --verbose' '-c 1d -v' '-cv 1d'; do
		echo "2000-01-01 00:00:00 $BATS_TEST_TMPDIR/keep" >"$_UP_HISTFILE"

		run up $flags <<<n

		[[ "$output" == *"Confirm clear"* ]]
		[ "$(wc -l <"$_UP_HISTFILE" | xargs)" -eq 1 ]
	done
}

@test 'ph -cv asks before clearing' {
	add_entry "$BATS_TEST_TMPDIR/keep"

	run ph -cv <<<n

	[[ "$output" == *"Confirm clear"* ]]
	[ -s "$_UP_HISTFILE" ]
}

@test 'clear changes nothing when given an unexpected argument' {
	add_entry "$BATS_TEST_TMPDIR/keep"

	run up -c 1d extra

	[ "$status" -eq 2 ]
	[ -s "$_UP_HISTFILE" ]
}

@test 'list and frequency work with a space in the history path' {
	_up_log_file="$BATS_TEST_TMPDIR/with space/history.log"
	echo "2000-01-01 00:00:00 $BATS_TEST_TMPDIR/keep" >"$_up_log_file"

	run up -l
	[[ "$output" == *"/keep"* ]]

	run up -L
	[[ "$output" == *"/keep"* ]]
}

@test 'jump reaches a directory whose name ends in a space' {
	mkdir "$BATS_TEST_TMPDIR/trail "
	add_entry "$BATS_TEST_TMPDIR/trail "

	up -j 1

	[ "$PWD" = "$BATS_TEST_TMPDIR/trail " ]
}

@test 'jump accepts an index with a leading zero' {
	add_entry "$BATS_TEST_TMPDIR/keep"

	run up -j 08

	[[ "$output" != *"too great for base"* ]]
	[[ "$output" == *"out of range"* ]]
}
