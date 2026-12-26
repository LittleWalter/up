#!/usr/bin/env bats
# Zsh coverage for `up`. Bats runs in Bash, so each test starts a clean Zsh.

setup() {
	command -v zsh >/dev/null || skip "zsh not installed"
	export REPO="${REPO:-$BATS_TEST_DIRNAME/..}"

	# Physical path, since macOS temp directories sit behind a symlink
	ROOT="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	export ROOT HOME="$ROOT/home"
	export XDG_CONFIG_HOME="$ROOT/config" XDG_CACHE_HOME="$ROOT/cache"

	# Keep the caller's own `up` settings out of the tests
	local var
	for var in $(compgen -e | grep '^_UP_' || true); do unset "$var"; done
	export _UP_ENABLE_HIST=false _UP_NO_STYLES=true _UP_NO_PAGER=true
	export _UP_HISTFILE="$ROOT/history.log"

	export DEEP="$HOME/Alpha/beta-src/gamma logs/delta"
	mkdir -p "$DEEP" "$ROOT/bin"
}

# Run a snippet in a clean Zsh with `up` loaded, starting in $DEEP
zrun() {
	run zsh -f -c 'source "$REPO/up.bash" || exit 99
		builtin cd -- "$DEEP" || exit 98
		'"$1"
}

# Run `up` with the given arguments, then print where it landed
jump() {
	zrun "up $1"'; rc=$?; print -r -- "$PWD"; exit $rc'
}

assert_landed() {
	[ "$status" -eq 0 ]
	[ "${lines[-1]}" = "$1" ]
}

assert_stayed() {
	[ "$status" -eq "$1" ]
	[ "${lines[-1]}" = "$DEEP" ]
}

enable_history() {
	export _UP_ENABLE_HIST=true
	: >"$_UP_HISTFILE"
}

add_entry() {
	printf '%s %s\n' "${2:-2000-01-01 00:00:00}" "$1" >>"$_UP_HISTFILE"
}

# A stand-in for `fzf`: records its options and picks line $FZF_PICK
fake_fzf() {
	cat >"$ROOT/bin/fzf" <<'SH'
#!/bin/sh
printf '%s\n' "$@" >"$ROOT/fzf_args"
sed -n "${FZF_PICK:-1}p"
SH
	chmod +x "$ROOT/bin/fzf"
	export PATH="$ROOT/bin:$PATH"
}

### Jumping by number and name ###

@test "zsh: up with no arguments goes to the parent" {
	jump ""
	assert_landed "$HOME/Alpha/beta-src/gamma logs"
}

@test "zsh: up 2 jumps two directories" {
	jump "2"
	assert_landed "$HOME/Alpha/beta-src"
}

@test "zsh: exact name" {
	jump "Alpha"
	assert_landed "$HOME/Alpha"
}

@test "zsh: name containing a space" {
	jump "'gamma logs'"
	assert_landed "$HOME/Alpha/beta-src/gamma logs"
}

@test "zsh: trailing slash treats a number as a name" {
	DEEP="$HOME/2/x/y"
	mkdir -p "$DEEP"
	jump "2/"
	assert_landed "$HOME/2"
}

@test "zsh: up ~ goes home" {
	jump "~"
	assert_landed "$HOME"
}

@test "zsh: up - returns to the previous directory" {
	zrun 'up 2 && up - >/dev/null && print -r -- "$PWD"'
	assert_landed "$DEEP"
}

@test "zsh: missing name fails and stays put" {
	jump "nope"
	assert_stayed 2
}

@test "zsh: unknown flag fails and stays put" {
	jump "-z"
	assert_stayed 2
}

### Regex flags ###

@test "zsh: -r matches part of a name" {
	jump "-r 'eta'"
	assert_landed "$HOME/Alpha/beta-src"
}

@test "zsh: -s matches the start of a name" {
	jump "-s Al"
	assert_landed "$HOME/Alpha"
}

@test "zsh: -e matches the end of a name" {
	jump "-e src"
	assert_landed "$HOME/Alpha/beta-src"
}

@test "zsh: -i ignores case" {
	jump "-i ALPHA"
	assert_landed "$HOME/Alpha"
}

@test "zsh: -is and -si behave the same" {
	jump "-is al"
	assert_landed "$HOME/Alpha"
	jump "-si al"
	assert_landed "$HOME/Alpha"
}

@test "zsh: -ei matches an ending in any case" {
	jump "-ei SRC"
	assert_landed "$HOME/Alpha/beta-src"
}

@test "zsh: regex with no match fails and stays put" {
	jump "-r 'zzz'"
	assert_stayed 2
}

@test "zsh: _UP_REGEX_DEFAULT allows partial names, -x turns it off" {
	export _UP_REGEX_DEFAULT=true
	jump "eta"
	assert_landed "$HOME/Alpha/beta-src"
	jump "-x eta"
	assert_stayed 2
}

### History ###

@test "zsh: a jump is logged" {
	enable_history
	jump "2"
	grep -qF "$HOME/Alpha/beta-src" "$_UP_HISTFILE"
}

@test "zsh: up_passthru logs and keeps the exit status" {
	enable_history
	zrun 'up_passthru cd "$HOME"'
	[ "$status" -eq 0 ]
	grep -qF "$HOME" "$_UP_HISTFILE"
	zrun 'up_passthru false'
	[ "$status" -eq 1 ]
}

@test "zsh: excluded paths from a config array are not logged" {
	enable_history
	mkdir -p "$XDG_CONFIG_HOME/up"
	printf '_UP_EXCLUDED_PATHS=( # comment\n$HOME/Alpha\n  )\n' >"$XDG_CONFIG_HOME/up/up_settings.conf"
	jump "Alpha"
	assert_landed "$HOME/Alpha"
	! grep -q 'Alpha$' "$_UP_HISTFILE"
}

@test "zsh: list shows entries" {
	enable_history
	add_entry /listed
	zrun 'up -l'
	[[ "$output" == */listed* ]]
}

@test "zsh: ph N jumps to a history entry, spaces included" {
	enable_history
	add_entry "$HOME/Alpha/beta-src/gamma logs"
	add_entry "$HOME"
	zrun 'ph 2 >/dev/null; print -r -- "$PWD"'
	assert_landed "$HOME/Alpha/beta-src/gamma logs"
}

@test "zsh: prune removes only missing paths" {
	enable_history
	add_entry "$HOME/Alpha"
	add_entry /no/such/dir
	zrun 'up -p'
	[ "$status" -eq 0 ]
	grep -qF "$HOME/Alpha" "$_UP_HISTFILE"
	! grep -q /no/such/dir "$_UP_HISTFILE"
}

@test "zsh: -cv asks before clearing a single entry" {
	enable_history
	add_entry /old
	zrun 'up -cv 1d <<<n'
	grep -q /old "$_UP_HISTFILE"
}

@test "zsh: clear with a timeframe keeps newer entries" {
	enable_history
	add_entry /old
	add_entry /new "$(date '+%Y-%m-%d %H:%M:%S')"
	zrun 'up -c 1d'
	! grep -q /old "$_UP_HISTFILE" || false
	grep -q /new "$_UP_HISTFILE"
}

### fzf pickers (with a fake fzf) ###

@test "zsh: -f jumps to the picked ancestor" {
	fake_fzf
	export FZF_PICK=2 # line 1 is the current directory, line 2 its parent
	jump "-f"
	assert_landed "$HOME/Alpha/beta-src/gamma logs"
}

@test "zsh: -F jumps to the picked history entry" {
	enable_history
	fake_fzf
	add_entry "$HOME/Alpha"
	zrun 'up -F >/dev/null; print -r -- "$PWD"'
	assert_landed "$HOME/Alpha"
}

@test "zsh: -R adds the timeframe to the fzf header" {
	enable_history
	fake_fzf
	add_entry "$HOME/Alpha" "$(date '+%Y-%m-%d %H:%M:%S')"
	zrun 'up -R 1h >/dev/null; print -r -- "$PWD"'
	assert_landed "$HOME/Alpha"
	grep -q -- '--header=.*1h ago' "$ROOT/fzf_args"
}
