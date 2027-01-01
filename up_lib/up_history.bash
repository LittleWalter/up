# ╻ ╻┏━┓   ╻ ╻╻┏━┓╺┳╸┏━┓┏━┓╻ ╻ ┏┓ ┏━┓┏━┓╻ ╻
# ┃ ┃┣━┛   ┣━┫┃┗━┓ ┃ ┃ ┃┣┳┛┗┳┛ ┣┻┓┣━┫┗━┓┣━┫
# ┗━┛╹  ╺━╸╹ ╹╹┗━┛ ╹ ┗━┛╹┗╸ ╹ ╹┗━┛╹ ╹┗━┛╹ ╹
# `up` path history function definitions
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up

# Prints the history logging status
_up::print_history_status() {
	if [[ "$_up_hist_enabled" == true ]]; then
		local -r log_file_formatted="$_up_pwd_style$(_up::tildify_path "$_up_log_file")$_up_reset"
		_up::print_msg "history enabled at: $log_file_formatted (max size $_up_log_size)"
	else
		_up::print_msg "history disabled; set \`export _UP_ENABLE_HIST=true\` in shell config"
	fi
}

# Add a new entry to the history log, or skip if in the excluded paths array
# $1=<path to log>
_up::log_history() {
	local -r log_entry="$1"
	local -r timestamp="$(command date '+%Y-%m-%d %H:%M:%S')"

	# Process exclusion patterns directly without expanding them prematurely
	for excluded in "${_UP_EXCLUDED_PATHS[@]}"; do

		# Handle wildcard matching directly
		# FIXME: Wildcard matching not working as expected/desired, maybe circle back to this.
		# For example, "*\.git*". Works for exact matches, though.
		if [[ "$log_entry" == $excluded ]]; then
			if [[ "$verbose_mode" == true ]]; then
				_up::print_msg "path excluded from history log…"
			fi
		# Skip logging if the entry matches an excluded pattern
		return 0
		fi
	done

	# Append log entry to the log file, if not excluded
	echo "$timestamp $log_entry" >> "$_up_log_file"

	# Trim the log file
	command tail -n "$_up_log_size" "$_up_log_file" > "$_up_log_file.tmp" && command mv "$_up_log_file.tmp" "$_up_log_file"
}

# Lock the history log. `mkdir` is atomic, so only one shell can succeed.
# A lock older than a minute is treated as left over from an interrupted shell.
_up::lock_history() {
	local -r lock_dir="${_up_log_file}.lock"
	local attempts=0

	if [[ -n "$(command find "$lock_dir" -prune -mmin +1 2>/dev/null)" ]]; then
		command rmdir "$lock_dir" 2>/dev/null
	fi

	while ! command mkdir "$lock_dir" 2>/dev/null; do
		attempts=$((attempts + 1))
		if [[ "$attempts" -ge 10 ]]; then
			_up::print_msg "failed to lock history file; if no other shell is using it, remove: $(_up::tildify_path "$lock_dir")"
			return "$_up_err_access"
		fi
		command sleep 0.1
	done
}

_up::unlock_history() {
	command rmdir "${_up_log_file}.lock" 2>/dev/null
}

# Checks to see if path changed before adding line to history
# $1=<prejump_path>
_up::validate_and_log_history() {
	[[ "$_up_hist_enabled" != true ]] && return 0

	local -r prejump_path="$1"
	local -r log_entry="$PWD"

	if [[ "$log_entry" != "$prejump_path" ]]; then
		_up::lock_history || return "$_up_err_access"
		_up::log_history "$log_entry"
		_up::unlock_history
	else
		return "$_up_err_no_change"
	fi
}

# Removes missing/removed paths from history file
# NOTE: Paths come from directory names, so only ever test them with `[[ -d ]]`
# and never pass them to another shell
_up::prune_history() {
	[[ ! -f "$_up_log_file" ]] && _up::print_msg "no history file found to prune…" && return 0

	local -r original_count=$(_up::history_count)
	[[ "$original_count" -eq 0 ]] && _up::print_msg "no history entries to prune, file empty…" && return 0

	_up::lock_history || return "$_up_err_access"

	local -r temp_file="${_up_log_file}.tmp"
	local line entry_path removed
	local line_number=0 stripe=""
	removed=()
	[[ -t 1 ]] && stripe="$_up_stripe_style" # Only color what goes to a terminal

	while IFS= read -r line || [[ -n "$line" ]]; do
		line_number=$((line_number + 1))
		entry_path="${line#* * }" # Skip the date and time
		if [[ -d "$entry_path" ]]; then
			printf '%s\n' "$line" >&3
		elif [[ "$verbose_mode" == true ]]; then
			removed+=("$line_number: $entry_path")
		fi
	done < "$_up_log_file" 3>| "$temp_file"

	if (( ${#removed[@]} )); then
		echo "History Line: Invalid Path"
		printf '%s\n' "${removed[@]}" | _up::stripe_rows "$stripe"
	fi

	if ! command mv -f "$temp_file" "$_up_log_file"; then
		_up::unlock_history
		_up::print_msg "failed to prune the history file"
		return "$_up_err_access"
	fi
	_up::unlock_history

	# Print summary
	local -r new_count=$(_up::history_count)
	local -r count_diff=$((original_count - new_count))
	if [[ "$count_diff" -eq 0 ]]; then
		_up::print_msg "nothing pruned: all ${_up_dir_change_style}$original_count${_up_reset} entries are valid paths (max: $_up_log_size)"
	else
		[[ "$verbose_mode" == true ]] && echo "" # Whitespace to separate removed paths list
		local -r pluralized_path=$(_up::pluralize "path" "$count_diff")
		_up::print_msg "pruned history: removed ${_up_err_style}$count_diff invalid $pluralized_path${_up_reset} (${_up_dir_change_style}$new_count remaining${_up_reset}, max: $_up_log_size)"
	fi
}

# Prints history entries on one side of a cutoff. Timestamps are zero-padded,
# so they compare correctly as strings
# $1=<cutoff "YYYY-MM-DD HH:MM:SS"> $2=<old|new>
_up::split_history() {
	command awk -v cutoff="$1" -v side="$2" '
		{ is_old = (($1 " " $2) < cutoff) }
		(side == "old") == is_old
	' "$_up_log_file"
}

# Asks a yes/no question, defaulting to no: $1=<question>
_up::confirm() {
	local answer
	printf '%s (y/N): ' "$1"
	read -r answer
	[[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]]
}

# Clear history log file, optionally only entries older than a timeframe
# $1=<integer>(min|h|d|m)
_up::clear_history() {
	local -r timeframe="$1"
	[[ ! -f "$_up_log_file" ]] && _up::print_msg "No history file available…" && return 0
	local -r original_count=$(_up::history_count)
	[[ "$original_count" -eq 0 ]] && _up::print_msg "no history entries to clear…" && return 0

	# Cutoff as a timestamp; entries older than this are removed
	local cutoff="9999-99-99 99:99:99" # No timeframe: everything is older
	if [[ -n "$timeframe" ]]; then
		if ! [[ "$timeframe" =~ ^[0-9]+(min|h|d|m)$ ]]; then
			_up::print_msg "invalid timeframe format: use <integer>(min|h|d|m), e.g., '15min', '5h', '2d', etc."
			return "$_up_err_bad_arg"
		fi
		local seconds
		case "$timeframe" in
			*min) seconds=$((10#${timeframe%min} * 60)) ;;
			*h) seconds=$((10#${timeframe%h} * 3600)) ;;
			*d) seconds=$((10#${timeframe%d} * 86400)) ;;
			*m) seconds=$((10#${timeframe%m} * 2592000)) ;; # ~30 days per month
		esac
		cutoff=$(command perl -MPOSIX -e 'print strftime("%Y-%m-%d %H:%M:%S", localtime(time - $ARGV[0]))' "$seconds")
		[[ -z "$cutoff" ]] && _up::print_msg "could not compute the cutoff time" && return "$_up_err_access"
	fi
	local -r older_than="${timeframe:+ older than $timeframe}"

	local -r removed_count=$(_up::split_history "$cutoff" old | command wc -l | command xargs)
	if [[ "$removed_count" -eq 0 ]]; then
		_up::print_msg "did not clear any history entries$older_than…"
		return 0
	fi

	# Confirm before locking, so other shells aren't blocked at the prompt
	if [[ "$verbose_mode" == true ]]; then
		local stripe=""
		[[ -t 1 ]] && stripe="$_up_stripe_style"
		{
			echo "Removing $removed_count $(_up::pluralize "entry" "$removed_count"):"
			_up::split_history "$cutoff" old | _up::tildify_paths | _up::stripe_rows "$stripe"
		} | _up::page
		_up::confirm "Confirm clear of path history entries$older_than" || return 0
	fi

	_up::lock_history || return "$_up_err_access"
	if ! { _up::split_history "$cutoff" new >| "${_up_log_file}.tmp" && command mv -f "${_up_log_file}.tmp" "$_up_log_file"; }; then
		_up::unlock_history
		_up::print_msg "failed to clear the history file"
		return "$_up_err_access"
	fi
	_up::unlock_history

	_up::print_msg "cleared ${_up_dir_change_style}$removed_count history $(_up::pluralize "entry" "$removed_count")${_up_reset}$older_than: $(_up::tildify_path "$_up_log_file")"
}

# Runs `clear` or `prune` once all flags are read, so flag order doesn't matter.
# Sets the caller's `verbose_mode`. Anything unexpected stops the action
# $1=<clear|prune> $2..=<args left after flag processing>
_up::run_hist_action() {
	local -r action="$1"
	shift
	local arg timeframe=""

	for arg in "$@"; do
		if [[ "$arg" == "-v" || "$arg" == "--verbose" ]]; then
			verbose_mode=true
		elif [[ "$action" == clear && "$arg" != -* && -z "$timeframe" ]]; then
			timeframe="$arg"
		else
			_up::print_msg "unexpected argument, nothing changed: ${_up_err_style}'$arg'${_up_reset}"
			return "$_up_err_bad_arg"
		fi
	done

	if [[ "$action" == clear ]]; then
		_up::clear_history "$timeframe"
	else
		_up::prune_history
	fi
}

# Number of entries (lines) in the history log file
_up::history_count() {
	[[ -f "$_up_log_file" ]] && command wc -l < "$_up_log_file" | command xargs && return 0
	echo "0" # history file doesn't exist
}

# Print current size of history log w/ horizonal bar, percentage, and count/_up_log_size
_up::print_history_size() {
	local -r current=$(_up::history_count)
	local -r max=${_up_log_size}
	local -r scale=20
	local -r percent=$((current * scale / max))
	# Construct the bar
	local -r completed_bar="$(printf '%*s' "$percent" | command tr ' ' '=')"
	local -r incomplete_bar="$(printf '%*s' "$((scale - percent))" | command tr ' ' '.')"
	local -r bar="[${_up_dir_change_style}$completed_bar${_up_reset}$incomplete_bar]"

	_up::print_msg "history size: ${bar} $((current * 100 / max))% (${_up_dir_change_style}${current}${_up_reset}/${max})"
	[[ "$_up_hist_enabled" == false ]] && _up::print_history_status
}

# Print the paths visited by frequency w/ pagination
_up::print_paths_by_frequency() {
	if [[ -f "$_up_log_file" ]] && [[ "$(_up::history_count)" -ne 0 ]]; then
		local -r most_freq_command="command awk '{print substr(\$0, index(\$0, \$3))}' \"\$_up_log_file\" | command sort | command uniq -c | command sort -nr"
		_up::run_with_pagination "PATHS BY FREQUENCY" "$most_freq_command"
	elif [[ "$(_up::history_count)" -eq 0 ]]; then
		_up::print_msg "history file is empty…"
	else
		_up::print_msg "no history file available…"
	fi
}

# Runs an arbitrary command with pagination, striping its output
# $1=<list title> $2=<command>
_up::run_with_pagination() {
	local -r title="$1"
	local -r base_command="$2"
	local stripe=""
	[[ -t 1 ]] && stripe="$_up_stripe_style" # Only color what goes to a terminal

	{
		_up::print_help_label "$title"
		eval "$base_command" | _up::tildify_paths | _up::stripe_rows "$stripe"
	} | _up::page
	[[ "$_up_hist_enabled" == false ]] && { echo ""; _up::print_history_status; }
}

# Lists the history entries whose full path matches a regex. Each keeps its
# index, so it works with `-j` and `-y`. $1=<extended regex> $2=<ignore case?>
_up::find_history() {
	local -r pattern="$1"
	local grep_case=()
	[[ "$2" == true ]] && grep_case=(-i)

	if [[ -z "$pattern" ]]; then
		_up::print_msg "no regex to search the history for"
		return "$_up_err_bad_arg"
	elif [[ "$(_up::history_count)" -eq 0 ]]; then
		_up::print_msg "no history entries…"
		return "$_up_exit_failure"
	fi

	# Search only the paths, newest first, so `grep`'s line number is the index
	local found grep_status
	found="$(command tac "$_up_log_file" | command cut -d' ' -f3- |
		command grep -n -E "${grep_case[@]}" -e "$pattern" 2>/dev/null)"
	grep_status=$?

	if [[ "$grep_status" -eq 1 ]]; then
		_up::print_msg "no history matches: ${_up_err_style}'$pattern'${_up_reset}"
		return "$_up_exit_failure"
	elif [[ "$grep_status" -ne 0 ]]; then
		_up::print_msg "invalid regex: ${_up_err_style}'$pattern'${_up_reset}"
		return "$_up_err_bad_arg"
	fi

	# Number the entries as `--list-hist` does, then keep the ones that matched.
	# The indexes are space-separated: BSD `awk -v` rejects newlines
	local -r indexes="$(printf '%s\n' "$found" | command cut -d: -f1 | command tr '\n' ' ')"
	local -r entries="$(command tac "$_up_log_file" | command nl -b a |
		command awk -v list="$indexes" '
			BEGIN { count = split(list, items, " "); for (i = 1; i <= count; i++) wanted[items[i]] = 1 }
			NR in wanted')"

	_up::run_with_pagination "HISTORY MATCHES" 'printf "%s\n" "$entries"'
	return 0
}

# Print the history log file w/ pagination
_up::show_history() {
	local -r count=$(_up::history_count)
	if [ "$count" -eq 0 ]; then
		_up::print_msg "no history entries…"
		[[ "$_up_hist_enabled" == false ]] && _up::print_history_status
	elif [[ -f "$_up_log_file" ]]; then
		# Display a numbered list of history entries in reverse order
		local -r base_history_command="command nl -b a <(command tac \"\$_up_log_file\")"
		_up::run_with_pagination "PATH HISTORY" "$base_history_command"
	else
		_up::print_msg "no history file available…"
	fi
}

# Writes to the terminal itself, so redirecting `up` doesn't capture it
_up::write_tty() {
	{ printf '%s' "$1" >/dev/tty; } 2>/dev/null
}

# Asks the terminal to set its own clipboard with an OSC 52 escape sequence,
# which travels back over SSH. There's no reply, so success means it was sent
# $1=<text>
_up::copy_with_osc52() {
	[[ -n "$(_up::program_path base64)" ]] || return "$_up_err_access"
	local encoded
	encoded=$(printf '%s' "$1" | command base64 | command tr -d '\n')
	_up::write_tty $'\033]52;c;'"$encoded"$'\a'
}

# Puts text on the clipboard of the machine you're sitting at: $1=<text>
# Sets the caller's `sent_by_osc52`. Returns non-zero if nothing could take it
# NOTE: Tool output is discarded because `xclip` and `wl-copy` stay running in
# the background, which would hold open a pipe or `$(...)`
_up::copy_to_clipboard() {
	local tool=() is_ssh=false
	[[ -n "$SSH_CONNECTION" || -n "$SSH_TTY" ]] && is_ssh=true

	# Over SSH, these would fill the remote machine's clipboard, except for
	# `xclip` and `xsel`, which reach yours through X11 forwarding
	if [[ "$is_ssh" == false && -n "$(_up::program_path pbcopy)" ]]; then # macOS
		tool=(pbcopy)
	elif [[ "$is_ssh" == false && -n "$WAYLAND_DISPLAY" && -n "$(_up::program_path wl-copy)" ]]; then
		tool=(wl-copy)
	elif [[ -n "$DISPLAY" && -n "$(_up::program_path xclip)" ]]; then
		tool=(xclip -selection clipboard)
	elif [[ -n "$DISPLAY" && -n "$(_up::program_path xsel)" ]]; then
		tool=(xsel --clipboard --input)
	elif [[ "$is_ssh" == false && -n "$(_up::program_path clip.exe)" ]]; then # WSL, Git Bash, etc.
		tool=(clip.exe)
	elif [[ "$is_ssh" == false && -n "$(_up::program_path termux-clipboard-set)" ]]; then # Android
		tool=(termux-clipboard-set)
	fi

	if (( ${#tool[@]} )); then
		printf '%s' "$1" | command "${tool[@]}" >/dev/null 2>&1 && return 0
	fi

	# Over SSH, fall back to the terminal, e.g., if `DISPLAY` is stale
	[[ "$is_ssh" == true ]] || return "$_up_err_access"
	_up::copy_with_osc52 "$1" || return
	sent_by_osc52=true
}

# Copy a history path to the clipboard: $1=<history index, 1 is most recent>
_up::yank_from_history() {
	local -r index="$1"
	local -r path_format="$2" # "full" keeps HOME spelled out

	if [[ "$(_up::history_count)" -eq 0 ]]; then
		_up::print_msg "${_up_err_style}no history entries to copy${_up_reset}"
		return "$_up_exit_failure"
	elif ! [[ "$index" =~ ^[0-9]+$ ]]; then
		_up::print_msg "not a valid history index: ${_up_err_style}'$index'${_up_reset}"
		return "$_up_err_bad_arg"
	elif (( 10#$index < 1 || 10#$index > $(_up::history_count) )); then
		_up::print_msg "history index is out of range: ${_up_err_style}$index${_up_reset}"
		return "$_up_err_bad_arg"
	fi

	local -r line_number=$(_up::reverse_history_index "$index")
	local dir="$(command sed "${line_number}q;d" "$_up_log_file" | command cut -d' ' -f3-)"
	[[ "$path_format" == full ]] || dir="$(_up::tildify_path "$dir")"

	# No trailing newline, so pasting at a prompt doesn't run anything
	local sent_by_osc52=false
	if ! _up::copy_to_clipboard "$dir"; then
		_up::print_msg "${_up_err_style}couldn't copy to the clipboard${_up_reset}: needs a working pbcopy, wl-copy, xclip, xsel, clip.exe, or termux-clipboard-set, or an SSH session in a terminal"
		return "$_up_err_access"
	fi

	if [[ "$verbose_mode" == true ]]; then
		# The path is printed with `%s`, so backslashes in names stay as they are
		local action="copied to clipboard"
		[[ "$sent_by_osc52" == true ]] && action="sent to your terminal's clipboard"
		printf 'up: %s: %b%s%b\n' "$action" "$_up_pwd_style" "$dir" "${_up_pwd_style:+$_up_reset}"
	fi
}

# History log file is in chronological order (oldest to newest), so we
# must get the reverse index since `_up::jump_from_history` outputs
# bottom up (i.e., most recent path)
# $1=<index>
_up::reverse_history_index() {
	local index="$1"
	index=$(_up::remove_leading_zeros "$index")
	local -r count=$(_up::history_count)
	echo $((count - index + 1))
}

# Jump to a history path in _up_log_file: $1=<history line number>
_up::jump_from_history() {
	local -r index="$1"
	local -r prejump_path="$PWD"

	# Validate index input as integer value
	if ! [[ "$index" =~ ^[0-9]+$ ]]; then
		_up::print_msg "not a valid history index: ${_up_err_style}'$index'${_up_reset}"
		return "$_up_err_bad_arg"
	fi

	# Get the total number of lines in the log file
	local -r total_lines=$(_up::history_count)

	# Check if the index is within the valid range
	if (( 10#$index < 1 || 10#$index > total_lines )); then # 10#: "08" isn't octal
		_up::print_msg "history index is out of range: ${_up_err_style}$index${_up_reset}"
		return "$_up_err_bad_arg"
	fi

	local -r reversed_index=$(_up::reverse_history_index "$index")

	# Extract the directory path from the history file
	local dir="$(command sed "${reversed_index}q;d" "$_up_log_file" | command cut -d' ' -f3-)" # log is space delimited

	if [[ "$dir" == "$PWD" ]]; then
		_up::print_msg "already in: ${_up_pwd_style}$(_up::tildify_path "$dir")${_up_reset}"
		return "$_up_err_no_change"
	# Check if the directory exists, then jump to it
	elif [[ -d "$dir" ]]; then
		builtin cd -- "$dir" || _up::print_msg \
			"failed to jump to ${_up_err_style}$(_up::tildify_path "$dir")${_up_reset}"
		_up::validate_and_log_history "$prejump_path"
		if [[ "$verbose_mode" == true ]]; then
			local -r msg="jumped to ${_up_dir_change_style}index $index${_up_reset} in history (line $reversed_index)"
			_up::print_verbose _up_verbose_default "$prejump_path" "$msg"
		fi
	else
		_up::print_msg "path does not exist: ${_up_err_style}$(_up::tildify_path "$dir")${_up_reset}"
		return "$_up_err_bad_arg"
	fi
}

# Filter existing paths in the history log using fzf and change into the selected directory
_up::filter_history_with_fzf() {
	local -r prejump_path="$PWD"

	# Warn user if history logging is off…
	[[ "$_up_hist_enabled" == false ]] && _up::print_history_status

	if ! _up::is_command_available "fzf"; then
		_up::print_msg "\`fzf\` command not found: check installation of fuzzy finder"
		return "$_up_err_access"
	elif [[ "$(_up::history_count)" -eq 0 ]]; then
		_up::print_msg "no history entries…"
		return 0
	fi

	_up::pick_and_jump "history" "${_up_fzf_histopts[@]}" \
		< <(command tac "$_up_log_file" | command awk '{print substr($0, index($0, $3))}')
}

# Filters history by recency: $1=<time string by hours or days, e.g., "15min", "2h", "3d">
_up::recent_paths() {
	local -r timeframe="$1" # Accepts timeframe (e.g., "1h", "24h")
	[[ ! -f "$_up_log_file" ]] && _up::print_msg "no history file available…" && return 0
	# Warn user if history logging is off…
	[[ "$_up_hist_enabled" == false ]] && _up::print_history_status

	# Convert timeframe to seconds
	local seconds=0
	case "$timeframe" in
		*min) seconds=$(( ${timeframe%min} * 60 )) ;;  # Minutes
		*h) seconds=$(( ${timeframe%h} * 3600 )) ;;    # Hours
		*d) seconds=$(( ${timeframe%d} * 86400 )) ;;   # Days
		*m) seconds=$(( ${timeframe%m} * 2592000 )) ;; # Months (approx. 30 days per month)
		*) _up::print_msg "invalid timeframe format: use <integer>(min|h|d|m), e.g., '10min', '2h', '1d', etc." && return "$_up_err_bad_arg" ;;
	esac

	# Current time and cutoff time (in UNIX seconds)
	local current_time=$(command date +%s)
	local cutoff_time=$((current_time - seconds))

	# Use Perl to filter paths in the history log
	command perl -e '
		use strict;
		use warnings;
		use Time::Local;

		my $cutoff = $ARGV[0]; # Pass cutoff time as argument
		while (<STDIN>) {
			chomp;
			if (/^(\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}:\d{2}) (.+)$/) {
				my $timestamp = "$1 $2";
				my $path = $3;

				# Parse timestamp into epoch time
				if ($timestamp =~ /(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2}):(\d{2})/) {
					my ($year, $mon, $mday, $hour, $min, $sec) = ($1, $2, $3, $4, $5, $6);
					my $epoch = timelocal($sec, $min, $hour, $mday, $mon - 1, $year);

					# Print path if it is within the cutoff time
					print "$_\n" if $epoch >= $cutoff;
				}
			}
		}
	' "$cutoff_time" < "$_up_log_file" | command sort -rn
}

# Filter existing paths in the history log and given timeframe using fzf, change into the selected directory
# Missing paths removed from list
# $1=<timeframe, e.g. 15min, 2h, 1m, etc.>
_up::filter_recent_history_with_fzf() {
	local timeframe_arg="$1"
	if [[ "$timeframe_arg" =~ ^[0-9]+$ ]]; then
		_up::print_msg "no time unit: defaulting to ${timeframe_arg}h timeframe"
		timeframe_arg="${timeframe_arg}h"
	elif [[ ! "$timeframe_arg" =~ ^[0-9]+("min"|h|d|m)$ ]]; then
		_up::print_msg "invalid timeframe argument, not in form of <integer>[min|h|d|m]: ${_up_err_style}'$timeframe_arg'${_up_reset}"
		return "$_up_err_bad_arg"
	fi

	# Warn user if history logging is off…
	[[ "$_up_hist_enabled" == false ]] && _up::print_history_status

	if [[ "$(_up::history_count)" -eq 0 ]]; then
		_up::print_msg "no history entries…"
		return 0
	fi

	local recent_paths
	recent_paths=$(_up::recent_paths "$timeframe_arg")

	# Ensure recent_paths is not empty
	if [[ -z "$recent_paths" ]]; then
		_up::print_msg "no recent paths found for $timeframe_arg timeframe"
		return 0
	fi

	# Append the timeframe to the fzf header
	local FZF_RECENT_HISTOPTS=("${_up_fzf_histopts[@]}") # Create a copy of the fzf options
	local -r timeframe_header="  󰥌 ${timeframe_arg} ago"
	local i
	# Replace the header line for one-time use
	if [[ -n "$BASH_VERSION" ]]; then
		# Bash-compatible iteration
		for i in "${!FZF_RECENT_HISTOPTS[@]}"; do
			if [[ "${FZF_RECENT_HISTOPTS[i]}" == --header=* ]]; then
				FZF_RECENT_HISTOPTS[i]="${FZF_RECENT_HISTOPTS[i]}$timeframe_header"
			fi
		done
	elif [[ -n "$ZSH_VERSION" ]]; then
		# Zsh-compatible iteration
		for i in {1..${#FZF_RECENT_HISTOPTS[@]}}; do
			if [[ "${FZF_RECENT_HISTOPTS[i]}" == --header=* ]]; then
				FZF_RECENT_HISTOPTS[i]="${FZF_RECENT_HISTOPTS[i]}$timeframe_header"
			fi
		done
	else
		_up::print_msg "unsupported shell detected"
		return "$_up_err_access"
	fi

	_up::pick_and_jump "the last $timeframe_arg" "${FZF_RECENT_HISTOPTS[@]}" \
		< <(command awk '{print substr($0, index($0, $3))}' <<< "$recent_paths")
}

# Filter and select the most frequent paths from the history log; missing paths removed from list
_up::filter_most_frequent_paths() {
	local -r prejump_path="$PWD"

	# Warn user if history logging is off…
	[[ "$_up_hist_enabled" == false ]] && _up::print_history_status

	if ! _up::is_command_available "fzf"; then
		_up::print_msg "\`fzf\` command not found: check installation of fuzzy finder"
		return "$_up_err_access"
	elif [[ "$(_up::history_count)" -eq 0 ]]; then
		_up::print_msg "no history entries…"
		return 0
	fi

	_up::pick_and_jump "most frequent paths" "${_up_fzf_histopts[@]}" \
		< <(command awk '{print substr($0, index($0, $3))}' "$_up_log_file" |
			command sort | command uniq -c | command sort -nr |
			command awk '{print substr($0, index($0, $2))}')
}
