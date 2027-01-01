# ╻ ╻┏━┓   ╻ ╻┏━┓┏━┓┏━┓┏━┓┏━╸┏━┓┏━┓ ┏┓ ┏━┓┏━┓╻ ╻
# ┃ ┃┣━┛   ┃╻┃┣┳┛┣━┫┣━┛┣━┛┣╸ ┣┳┛┗━┓ ┣┻┓┣━┫┗━┓┣━┫
# ┗━┛╹  ╺━╸┗┻┛╹┗╸╹ ╹╹  ╹  ┗━╸╹┗╸┗━┛╹┗━┛╹ ╹┗━┛╹ ╹
# `up` wrapper function definitions: `up_passthru`, `ph` (path history)
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up

_up::print_up_passthru_banner() {
	command cat <<EOF
╻ ╻┏━┓   ┏━┓┏━┓┏━┓┏━┓╺┳╸╻ ╻┏━┓╻ ╻
┃ ┃┣━┛   ┣━┛┣━┫┗━┓┗━┓ ┃ ┣━┫┣┳┛┃ ┃
┗━┛╹  ╺━╸╹  ╹ ╹┗━┛┗━┛ ╹ ╹ ╹╹┗╸┗━┛ for $(_up::print_version true)
EOF
}

# Display help message for `up_passthru` function
_up::print_passthru_help() {
	_up::print_up_passthru_banner
	command cat <<EOF

Tracks and captures path changes triggered by directory navigation commands
(cd, etc.), enhancing history management. By default, path histories are
only logged by invoking \`up\` directly.
EOF
	_up::print_help_label "USAGE"
	command cat <<EOF
up_passthru <FLAGS|command name>
EOF
	_up::print_help_label "FLAGS"
	command cat <<EOF
  -H, --hist-status  Display the status of history logging
  -N, --no-color     Turn off color in \`up\` output (must come before the command)
  -V, --version      Print \`up --version\` information
  -h, --help         Print help
  -n, --no-pager     Print help without a pager (must come before the command)
EOF
	_up::print_help_label "EXAMPLES"
	command cat <<EOF
  To track directory changes with \`cd\`, add to your Bash/Zsh configuration:
  alias cd='up_passthru cd'

  Use \`builtin cd -- <path>\` to skip logging with \`cd\`.

  Other directory-changing commands work the same way:
  alias pushd='up_passthru pushd'  # shell built-in command
  alias popd='up_passthru popd'    # shell built-in command
  alias z='up_passthru z'          # zoxide
  alias zi='up_passthru zi'        # zoxide (interactive)
  alias j='up_passthru j'          # autojump
EOF
	_up::print_help_label "RELATED ENVIRONMENT VARIABLES"
	command cat <<EOF
  _UP_ENABLE_HIST     Enable history file (Default: false)
  _UP_EXCLUDED_PATHS  List of paths to exclude from history as an array
  _UP_HISTFILE        Path to the history file (Set as: $(_up::tildify_path "$_up_log_file"))
  _UP_HISTSIZE        Maximum number of history entries (Set as: $_up_log_size)
EOF
}

# Pass directory changes to `up` without affecting `cd`, `zoxide`, `jump`, etc., behavior
# TIP: Add to your configuration:
#      `alias cd='up_passthru cd'` (cd support)
#      `alias z='up_passthru z'` (zoxide support)
up_passthru() {
	# Only checked first, so the wrapped command keeps its own `-n` flags
	local _up_no_pager="$_up_no_pager"
	eval "$_up_local_colors"
	while [[ "$1" =~ ^(-[nN]+|--no-pager|--no-color)$ ]]; do
		_up::extract_output_flags "$1"
		shift
	done
	_up::apply_color_mode

	# Process flags or print help if no args passed
	if [[ "$1" =~ ^(-h|--help)$ ]] || [[ "$#" -eq 0 ]]; then
		_up::print_passthru_help | _up::page help
		return 0
	fi
	if [[ "$1" =~ ^(-V|--version)$ ]]; then
		printf 'up_passthru for '
		_up::print_version true
		return 0
	fi
	if [[ "$1" =~ ^(-H|--hist-status)$ ]]; then
		_up::print_history_status
		return 0
	fi

	local -r prejump_path="$PWD"
	local -r main_command="$1"
	shift # Consume the dir change command name

	# Check if the command exists
	if ! _up::is_command_available "$main_command"; then
		_up::print_msg "command ${_up_err_style}'$main_command'${_up_reset} not valid for directory changes"
		return "$_up_err_access"
	fi

	# Handle directory changes, keeping the command's exit status
	local exit_code=0
	"$main_command" "$@" || exit_code=$?

	_up::validate_and_log_history "$prejump_path" || true # Logging isn't the result
	return "$exit_code"

	# Handle directory changes
	# if [[ $# -eq 0 ]]; then
	# 	"$main_command" # Commonly, commands change to HOME w/o args
	# else
	# 	"$main_command" "${@}" # Change to specified directory
	# fi
	#
	# _up::validate_and_log_history "$prejump_path"
	# return "$?"
}

_up::print_ph_banner() {
	command cat <<EOF
┏━┓╻ ╻
┣━┛┣━┫
╹  ╹ ╹ for $(_up::print_version true)
EOF
}

# Display help information for `ph` function
_up::print_ph_help() {
	_up::print_ph_banner
	command cat <<EOF

\`ph\` acts as a wrapper around \`up\`, focusing on path history navigation.
Use this function for streamlined directory jumps based on previous paths.
This function is particularly useful in conjunction with \`up_passthru\` to
track global path history.
EOF
	_up::print_help_label "USAGE"
	command cat <<EOF
ph <FLAGS> [index|timeframe abbrev.]
EOF
	_up::print_help_label "FLAGS"
	command cat <<EOF
  -H, --hist-status  Display the status of history logging
  -L, --list-freq    List historic paths by frequency w/ pagination, descending
  -V, --version      Print \`up --version\` information
  -c, --clear        Clear all history entries or filtered by <integer>(min|h|d|m)
  -f, --fzf          Open \`fzf\` for all valid history entries, if available
  -g, --find         List history paths matching a <regex>
  -h, --help         Print help
  -j, --jump         Jump to a path in history by its most recent index
  -l, --list         List the history of paths w/ pagination, ordered by recency
  -m, --fzf-freq     Open \`fzf\` for the most frequently visited historic paths
  -N, --no-color     Turn off color for this run
  -n, --no-pager     Print directly, without a pager
  -p, --prune        Remove missing paths from history
  -r, --recent       Open \`fzf\` for recent valid paths by <integer>(min|h|d|m)
  -s, --size         Display the current history size
  -v, --verbose      Print additional information about directory changes, etc.
  -y, --yank         Copy a history path, with \`~\` for HOME, by index
  -Y, --yank-full    Same as \`--yank\`, but copy the full path
EOF
	_up::print_help_label "EXAMPLES"
	command cat <<EOF
  ph         Opens interactive \`fzf\` for all valid history, if available
  ph --fzf   Same as example above but using optional flag
  ph 5       Jumps to 5th most recent path in history
  ph -j 17   Jumps to 17th most recent path using optional flag
  ph --list  Lists the history of paths with pagination
  ph -g src  Lists history paths matching 'src' (regex)
  ph -r 2h   Opens \`fzf\` for valid paths accessed in the last 2 hours
  ph -r      Opens \`fzf\` for valid paths accessed in the last hour (default)
  ph -y 2    Copies the 2nd most recent path to the clipboard
  ph -Y 2    Same, without abbreviating HOME
EOF
	_up::print_help_label "RELATED ENVIRONMENT VARIABLES"
	command cat <<EOF
  _UP_ENABLE_HIST     Enable history file (Default: false)
  _UP_EXCLUDED_PATHS  List of paths to exclude from history as an array
  _UP_FZF_HISTOPTS    Set \`fzf\` options for history as an array
  _UP_HISTFILE        Path to the history file (Set as: $(_up::tildify_path "$_up_log_file"))
  _UP_HISTSIZE        Maximum number of history entries (Set as: $_up_log_size)
EOF
}

# `ph` (path history) is a convenience wrapper for history-related
# functionality of `up`; esp. useful for pairing w/ `up_passthru` for global
# path history
ph() {
	local _up_no_pager="$_up_no_pager" # Changes last for this invocation only
	local UP_ARGS
	eval "$_up_local_colors"
	_up::extract_output_flags "$@"
	set -- "${UP_ARGS[@]}"
	_up::apply_color_mode

	local verbose_mode=${_UP_ALWAYS_VERBOSE:-false}
	# Process flags
	local flag_type=default
	local hist_action=""
	while [[ "$1" =~ ^- ]]; do
		case "$1" in
			-h|--help)
				_up::print_ph_help | _up::page help
				return 0 # Don't bother shifting args, just exit
				;;
			-V|--version)
				printf 'ph for '
				_up::print_version true
				return 0
				;;
			-l|--list)
				up --list-hist # Print contents of _up_log_file
				return 0
				;;
			-L|--list-freq)
				up --list-freq
				return 0
				;;
			-c|--clear)
				hist_action=clear # Runs after all flags are read
				shift
				;;
			-p|--prune)
				hist_action=prune
				shift
				;;
			-s|--size)
				_up::print_history_size
				return 0
				;;
			-H|--hist-status)
				_up::print_history_status
				return 0
				;;
			-g|--find)
				flag_type=HIST_FIND
				shift # Consume flag; the regex is left in $1
				;;
			-j|--jump)
				flag_type=HIST_JUMP
				shift # Consume flag
				;;
			-f|--fzf)
				flag_type=HIST_FZF
				shift # Consume flag
				;;
			-y|--yank)
				flag_type=YANK_HIST
				shift # Consume flag
				;;
			-Y|--yank-full)
				flag_type=YANK_HIST_FULL
				shift # Consume flag
				;;
			-m|--fzf-freq)
				flag_type=MOST_FREQ_FZF
				shift # Consume flag
				;;
			-r|--recent)
				flag_type=RECENT_HIST_FZF
				shift
				;;
			-v|--verbose)
				verbose_mode=true
				shift # Consume flag
				;;
			-*)
				# Loop through combined single-character flags
				local combined_flags="${1:1}" # Remove leading tack "-"
				local i=0
				while [ $i -lt ${#combined_flags} ]; do
					char=$(echo "$combined_flags" | command cut -c $((i + 1)))
					case "$char" in
						h) # Help nested in the shortened flags
							_up::print_ph_help | _up::page help
							return 0
							;;
						l)
							_up::show_history
							return 0
							;;
						L)
							up --list-freq
							return 0
							;;
						c)
							hist_action=clear
							;;
						p)
							hist_action=prune
							;;
						g)
							flag_type=HIST_FIND
							;;
						j)
							flag_type=HIST_JUMP
							;;
						f)
							flag_type=HIST_FZF
							;;
						y)
							flag_type=YANK_HIST
							;;
						Y)
							flag_type=YANK_HIST_FULL
							;;
						m)
							flag_type=MOST_FREQ_FZF
							;;
						r)
							flag_type=RECENT_HIST_FZF
							;;
						s)
							_up::print_history_size
							return 0
							;;
						H)
							_up::print_history_status
							return 0
							;;
						v)
							verbose_mode=true
							;;
						*)
							_up::print_msg "ph: unknown flag: ${_up_err_style}-$char${_up_reset}"
							return $_up_err_bad_arg
							;;
					esac
					i=$((i + 1))
				done
				shift
			;;
		esac
	done

	if [[ -n "$hist_action" ]]; then
		_up::run_hist_action "$hist_action" "$@"
		return $?
	fi

	if [[ "$flag_type" == HIST_FIND ]]; then
		_up::find_history "$1" "${_UP_ALWAYS_IGNORE_CASE:-false}"
	elif [[ "$flag_type" != default ]]; then
		_up::secondary_processing_flags "$1"
	elif [ -n "$1" ]; then
		# Jump to specified history index
		[[ "$verbose_mode" == true ]] && up -vj "$1" && return $?
		up -j "$1"
	else
		# Launch fuzzy finder to jump history
		[[ "$verbose_mode" == true ]] && up -vF && return $?
		up -F
	fi
}
