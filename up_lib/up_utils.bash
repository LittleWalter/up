# ╻ ╻┏━┓   ╻ ╻╺┳╸╻╻  ┏━┓ ┏┓ ┏━┓┏━┓╻ ╻
# ┃ ┃┣━┛   ┃ ┃ ┃ ┃┃  ┗━┓ ┣┻┓┣━┫┗━┓┣━┫
# ┗━┛╹  ╺━╸┗━┛ ╹ ╹┗━╸┗━┛╹┗━┛╹ ╹┗━┛╹ ╹
# Miscellaneous helper function definitions
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up

# Basic check to check whether a command exists
_up::is_command_available() {
	if command -v "$1" &>/dev/null; then
		return "$EXIT_SUCCESS" # NOTE: Truthiness of exit status
	else
		return "$EXIT_FAILURE"
	fi
}

# Full path of an external program, ignoring aliases and functions of the same name
_up::program_path() {
	(
		unalias -- "$1"
		unset -f -- "$1"
		command -v -- "$1"
	) 2>/dev/null
}

# If the current directory was removed, move to its nearest surviving ancestor
_up::leave_deleted_dir() {
	[[ -d "$PWD" ]] && return 0
	local dir="$PWD"
	while [[ -n "$dir" && ! -d "$dir" ]]; do dir="${dir%/*}"; done
	builtin cd -- "${dir:-/}" || return
	_up::print_msg "current directory was removed: moved to ${PWD_STYLE}$(_up::tildify_path "$PWD")${RESET}"
}

# Displays stdin in a pager, or prints it directly if `_UP_NO_PAGER=true` or
# stdout isn't a terminal. Tries `_UP_PAGER_PATH` first, if set
_up::page() {
	if [[ "$NO_PAGER" == true ]] || [[ ! -t 1 ]]; then
		command cat
		return
	fi

	# Array of paginators (commands w/o options)
	local paginators=("bat" "batcat" "less" "most" "more")

	if [[ -n "$PAGER_PATH" ]]; then
		if [[ "$(_up::program_path "$PAGER_PATH")" == /* ]]; then
			paginators=("$PAGER_PATH" "${paginators[@]}")
		else
			_up::print_msg "pager not found: ${ERR_STYLE}'$PAGER_PATH'${RESET}, using default" >&2
		fi
	fi

	local bat_color=()
	[[ "$NO_COLOR_MODE" == true ]] && bat_color=(--color=never)

	local paginator
	for paginator in "${paginators[@]}"; do
		if [[ "$(_up::program_path "$paginator")" == /* ]]; then
			case "${paginator##*/}" in # match on name, so full paths work
				bat|batcat) command "$paginator" --style="plain" --wrap="never" "${bat_color[@]}" ;;
				less) command "$paginator" -R -S ;; # -R renders ANSI colors; -S scrolls sideways
				*) command "$paginator" ;;
			esac
			return
		fi
	done
	command cat # Fallback: No paginator available
}

# Handles the flags that change only how output looks, which can appear anywhere:
# `-n`/`--no-pager` and `-N`/`--no-color`, alone or combined with other flags.
# Sets NO_PAGER and NO_COLOR_MODE; the remaining arguments go to UP_ARGS
_up::extract_output_flags() {
	local arg
	UP_ARGS=()
	for arg in "$@"; do
		case "$arg" in
			--no-pager) NO_PAGER=true ;;
			--no-color) NO_COLOR_MODE=true ;;
			--*|*/) UP_ARGS+=("$arg") ;; # trailing slash means directory name
			-*[nN]*)
				[[ "$arg" == *n* ]] && NO_PAGER=true
				[[ "$arg" == *N* ]] && NO_COLOR_MODE=true
				arg="${arg//[nN]/}"
				[[ "$arg" != "-" ]] && UP_ARGS+=("$arg")
				;;
			*) UP_ARGS+=("$arg") ;;
		esac
	done
}

# Blanks the color styles for this run if asked to, by flag or by a non-empty
# NO_COLOR (https://no-color.org). Bold and underline stay. The caller must
# first declare its own copies with: eval "$_UP_LOCAL_COLORS"
_up::apply_color_mode() {
	[[ -n "$NO_COLOR" ]] && NO_COLOR_MODE=true
	[[ "$NO_COLOR_MODE" == true ]] || return 0
	DIR_CHANGE_STYLE=""
	ERR_STYLE=""
	OLDPWD_STYLE=""
	PWD_STYLE=""
	REGEX_STYLE=""
	STRIPE_STYLE=""
}

# Rewrites `fzf` options to draw without color, including preview and key-binding
# commands that force it. $@=<fzf options>; the result goes to FZF_ARGS
_up::decolor_fzf_options() {
	local arg
	FZF_ARGS=()
	for arg in "$@"; do
		arg="${arg//--color=always/--color=never}"
		arg="${arg//--color always/--color never}"
		arg="${arg//tree -C /tree -n }"
		FZF_ARGS+=("$arg")
	done
}

# Remove leading 0's, base-10 conversion: $1=<integer string>
_up::remove_leading_zeros() {
	local -r integer="$1"
	if [[ "$integer" =~ ^[0-9]+$ ]]; then
		echo $((10#$integer))
	else
		_up::print_msg "did not remove leading zeros from non-integer: ${ERR_STYLE}$integer${RESET}"
	fi
}

# Pluralizes most file system terms.
# $1=<base word to pluralize> $2=<count>
# NOTE: Many exceptions in English not correctly pluralized such as mouse to mice,
# child to children, criterion to criteria, sheep to sheep, foot to feet, etc.
_up::pluralize() {
	local word_base="$1"  # Input word to pluralize
	local count="$2"      # Count of items

	# Default to singular unless count > 1 or count == 0
	local word_result="$word_base"
	if [[ "$count" -gt 1 || "$count" -eq 0 ]]; then
		if [[ "$word_base" != "key" ]] && [[ "$word_base" =~ y$ ]]; then
			# Words ending in "y" become "ies" (e.g., "directory" -> "directories")
			word_result="${word_base:0:-1}ies"
		elif [[ "$word_base" =~ s$ ]]; then
			# Singular words ending in "s" pluralize with "es" (e.g., "class" -> "classes")
			word_result="${word_base}es"
		else
			# Most common pluralization: add "s" (e.g., "file" -> "files")
			word_result="${word_base}s"
		fi
	fi

	echo "$word_result" # Output the pluralized word
}

# Abbreviate a single path with `~` in place of `$HOME`
# $1=<raw path>
_up::tildify_path() {
	local dir="$1"
	local home="${HOME%/}"  # Ignore any trailing slash

	if [[ -n "$home" && ( "$dir" == "$home" || "$dir" == "$home"/* ) ]]; then
		printf '~%s\n' "${dir#"$home"}"
	else
		printf '%s\n' "$dir"
	fi
}

# A stream-based abbreviation of a path list with `~` in place of `$HOME`
_up::tildify_paths() {
	local line
	while IFS= read -r line; do
		if [[ "$line" == */* ]]; then
			printf '%s' "${line%%/*}"        # Text before the first slash
			_up::tildify_path "/${line#*/}"       # The path itself
		else
			printf '%s\n' "$line"            # Headers, blank lines, etc.
		fi
	done
}

# Zebra-stripes a list: every second line of stdin gets the given style, padded
# to the longest line so the stripes line up. Passes stdin through unchanged if
# the style is empty. $1=<ANSI style, e.g. "\033[0;36m">
_up::stripe_rows() {
	local -r style="$1"
	local rows line padding
	local width=0 row=0
	rows=()

	while IFS= read -r line || [[ -n "$line" ]]; do
		[[ -n "$style" ]] || { printf '%s\n' "$line"; continue; }
		line="${line//$'\t'/  }" # Tabs have no fixed width to pad against
		(( ${#line} > width )) && width=${#line}
		rows+=("$line")
	done
	[[ -n "$style" ]] || return 0

	# Don't pad past the edge of the terminal, or the padding wraps
	[[ -n "$COLUMNS" ]] && (( COLUMNS > 0 && width > COLUMNS )) && width=$COLUMNS

	for line in "${rows[@]}"; do
		row=$((row + 1))
		if (( row % 2 )); then
			printf '%s\n' "$line"
		else
			padding=""
			(( width > ${#line} )) && printf -v padding '%*s' "$((width - ${#line}))" ''
			printf '%b%s%b\n' "$style" "$line$padding" "$RESET"
		fi
	done
}

# Like fzf, but shows paths with ~ and returns the full path
# stdin: one path per line; args: fzf options
# Sends two tab-separated columns (real path, display path) and shows only the second
_up::fzf_tilde() {
	local line selected list rc
	list=$(command mktemp) || return
	while IFS= read -r line; do
		printf '%s\t' "$line"
		_up::tildify_path "$line"
	done > "$list"

	# For `reload(...)` bindings: reprint the list, keeping directories that still exist
	local -r reload='while IFS= read -r l; do if [ -d "${l%%$(printf "\t")*}" ]; then printf "%s\n" "$l"; fi; done < "$_UP_FZF_LIST"'
	local FZF_ARGS color_off=()
	if [[ "$NO_COLOR_MODE" == true ]]; then
		local -x NO_COLOR=1 # For previews and bindings, e.g., `rmd`
		_up::decolor_fzf_options "$@"
		set -- "${FZF_ARGS[@]}"
		color_off=(--no-color) # Passed last, it overrides every `--color` option
	fi
	# `\fzf` skips aliases but, unlike `command`, still honors a wrapper function
	selected=$(_UP_FZF_LIST="$list" _UP_FZF_RELOAD="$reload" \fzf "$@" --delimiter=$'\t' --with-nth=2 "${color_off[@]}" < "$list")
	rc=$?
	command rm -f "$list"
	(( rc == 0 )) || return "$rc"
	printf '%s\n' "${selected%%$'\t'*}"
}

# Reads paths on stdin, one per line, and prints the ones that still exist
_up::existing_dirs() {
	local dir
	while IFS= read -r dir; do
		[[ -d "$dir" ]] && printf '%s\n' "$dir"
	done
	return 0
}

# Pick a path with fzf and cd into it
# stdin: paths, one per line; $1=<list name> $2..=<fzf options>
_up::pick_and_jump() {
	local -r list_name="$1"
	shift

	if ! _up::is_command_available "fzf"; then
		_up::print_msg "\`fzf\` command not found: check installation of fuzzy finder"
		return "$ERR_ACCESS"
	fi

	local paths selected
	paths=$(_up::existing_dirs)
	if [[ -z "$paths" ]]; then
		_up::print_msg "no existing paths in $list_name"
		return 0
	fi

	selected=$(_up::fzf_tilde "$@" <<< "$paths")
	_up::leave_deleted_dir

	if [[ -z "$selected" ]]; then
		_up::print_msg "fzf: no path selected in $list_name"
		return 0
	elif [[ "$selected" == "$PWD" ]]; then
		_up::print_msg "fzf: already in: ${PWD_STYLE}$(_up::tildify_path "$selected")${RESET}"
		return "$ERR_NO_CHANGE"
	fi

	local -r prejump_path="$PWD"
	if ! builtin cd -- "$selected"; then
		_up::print_msg "fzf: failed to change to: ${ERR_STYLE}$(_up::tildify_path "$selected")${RESET}"
		return "$ERR_BAD_ARG"
	fi
	if [[ "$verbose_mode" == true ]]; then
		_up::print_verbose VERBOSE_DEFAULT "$prejump_path" "fzf: jumped to a path in $list_name"
	fi
	_up::validate_and_log_history "$prejump_path"
}

# Non-default behavior flag processing. `up` and `ph` have default behavior
# when no args and exactly 1 arg is passed; this deals w/ arbitrary flag
# combinations passed that don't immediately pass return values.
_up::secondary_processing_flags() {
	local -r hist_arg="${1:-1}" # defaults to "1", if no arg
	case "$flag_type" in
		HIST_JUMP)
			_up::jump_from_history "$hist_arg" # Arg should be a jump index
			;;
		HIST_FZF)
			_up::filter_history_with_fzf
			;;
		RECENT_HIST_FZF)
			# Arg should be a timeframe string in hours or days, e.g., "1h", "2d"
			_up::filter_recent_history_with_fzf "$hist_arg"
			;;
		MOST_FREQ_FZF)
			_up::filter_most_frequent_paths
			;;
		PWD_FZF)
			_up::filter_ancestors_with_fzf
			;;
		YANK_HIST)
			_up::yank_from_history "$hist_arg" # Arg should be a history index
			;;
		YANK_HIST_FULL)
			_up::yank_from_history "$hist_arg" full
			;;
	esac
	return $?
}
