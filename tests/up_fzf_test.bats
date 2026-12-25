#!/usr/bin/env bats
# Tests for the `fzf` helpers: list reloading and leaving a deleted directory

setup() {
	export HOME="$BATS_TEST_TMPDIR/home"
	export TMPDIR="$BATS_TEST_TMPDIR/tmp"
	export _UP_NO_STYLES=true
	unset _UP_CONFIG_FILE XDG_CONFIG_HOME
	mkdir -p "$HOME" "$TMPDIR" "$BATS_TEST_TMPDIR/top/mid/leaf" "$BATS_TEST_TMPDIR/keep me"
	source "$BATS_TEST_DIRNAME/../up.bash"
	cd "$BATS_TEST_TMPDIR"
}

@test 'leave_deleted_dir stays put when the directory exists' {
	cd top/mid

	_up::leave_deleted_dir

	[ "$PWD" = "$BATS_TEST_TMPDIR/top/mid" ]
}

@test 'leave_deleted_dir moves to the nearest surviving ancestor' {
	cd top/mid/leaf
	rm -rf "$BATS_TEST_TMPDIR/top/mid"

	_up::leave_deleted_dir

	[ "$PWD" = "$BATS_TEST_TMPDIR/top" ]
}

@test 'the reload command drops entries that were removed' {
	# Stand-in: delete a directory, then run the reload as `fzf` would
	fzf() {
		rm -rf "$BATS_TEST_TMPDIR/top"
		sh -c "$_UP_FZF_RELOAD" >"$BATS_TEST_TMPDIR/reloaded"
		return 130
	}

	run _up::fzf_tilde <<<"$BATS_TEST_TMPDIR/top/mid
$BATS_TEST_TMPDIR/keep me
$BATS_TEST_TMPDIR/top"

	[ "$(cut -f1 "$BATS_TEST_TMPDIR/reloaded")" = "$BATS_TEST_TMPDIR/keep me" ]
}

@test 'fzf_tilde prints the full path and removes its temporary file' {
	fzf() { head -n 1; }

	run _up::fzf_tilde <<<"$BATS_TEST_TMPDIR/keep me"

	[ "$status" -eq 0 ]
	[ "$output" = "$BATS_TEST_TMPDIR/keep me" ]
	[ -z "$(ls -A "$TMPDIR")" ]
}

@test 'fzf_tilde passes on a cancel and removes its temporary file' {
	fzf() { return 130; }

	run _up::fzf_tilde <<<"$BATS_TEST_TMPDIR/keep me"

	[ "$status" -eq 130 ]
	[ -z "$(ls -A "$TMPDIR")" ]
}
