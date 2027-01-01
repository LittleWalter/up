#-----------------------------------------------------------------------
#               _               _
#  _   _ _ __  | |__   __ _ ___| |__
# | | | | '_ \ | '_ \ / _` / __| '_ \
# | |_| | |_) || |_) | (_| \__ \ | | |
#  \__,_| .__(_)_.__/ \__,_|___/_| |_| For Bash & Zsh
#       |_|
# up: an alternative way to quickly change directories upward!
#     (Plus bonus goodies like optional path history tracking.)
#
# Default without arguments is `up 1` directory, to parent.
#
# USAGE: up <FLAG> [integer | directory name]
#        up [optional: number of directories]
#        up <directory name; default: exact match>
#        up 0/ (integer w/ slash to jump to int-named dir)
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up
#-----------------------------------------------------------------------

# Get the absolute path of this file; avoids problems of relative paths
# NOTE: Using `builtin cd -- <path>` to avoid additional line in history
# if using `up_passthru`
if [ -n "${BASH_SOURCE[0]}" ]; then
	_up_abs_path="$(builtin cd -- "$(command dirname "${BASH_SOURCE[0]}")" && pwd)"
else
	_up_abs_path="$(builtin cd -- "$(command dirname "$0")" && pwd)"
fi

# Source dependencies
_up_library_path="$_up_abs_path/up_lib"
source "$_up_library_path/up_utils.bash" # Load misc helper functions first
source "$_up_library_path/up_environment_vars.bash" # Constant definitions

if [[ "$_up_hist_enabled" == true ]]; then # Don't pollute shell config w/ unused functions
	source "$_up_library_path/up_history.bash" # Path history logging
	source "$_up_library_path/up_wrappers.bash" # `ph` and `up_passthru`
fi

### Function definitions: print and related helpers ####################

# Display simple `up` version and last-changed date
# $1=<print `up ` Boolean>
_up::print_version() {
	local -r print_up=${1:-false}
	if $print_up; then
		printf "up v"
	fi
	echo -e "$_UP_VERSION ($_UP_CHANGED_DATE)"
}

# Helper: Label styling for helper sections
# $1=<label text>
# $2=<title Boolean flag>
_up::print_help_label() {
	local -r is_title=${2:-false}
	if $is_title; then
		echo -e "${_up_label_style}$1${_up_reset}\n"
	else
		echo -e "\n${_up_label_style}$1${_up_reset}"
	fi
}

# Display a cute little banner for `up`
# RUN: toilet -f future up
_up::print_banner() {
	command cat <<EOF
╻ ╻┏━┓
┃ ┃┣━┛
┗━┛╹  v$(_up::print_version)
EOF
}

# Display a simple help message for USAGE information
_up::print_help() {
	_up::print_banner
	command cat <<EOF

Quickly navigate ancestor directories and recall path history to streamline
your workflow—ditch tedious \`cd ..\` commands! Compatible with Bash and Zsh.
EOF
	_up::print_help_label "USAGE"
	command cat <<EOF
  up <FLAGS> [index|directory name/regex|\$HOME]
EOF
	_up::print_help_label "FLAGS"
	command cat <<EOF
  -E, --env      Print environment variable settings and style samples
  -V, --version  Print version number, last-changed date, and exit
  -h, --help     Print help and exit
  -n, --no-pager Print directly, without a pager
  -N, --no-color Turn off color, including in \`fzf\`, for this run
  -v, --verbose  Print additional information about directory changes, etc.

    PWD Navigation:
      -e, --ends-with    Jump to nearest directory regex that ends with <string>
      -f, --fzf          Open \`fzf\` for ancestors of PWD, if available
      -i, --ignore-case  Case-insensitive regex matching <string>
      -r, --regex        Jump to nearest directory regex matching <string>
      -s, --starts-with  Jump to nearest directory regex that starts with <string>
      -x, --exact        Jump to the nearest directory matching <string> exactly

    Path History Management:
      -F, --fzf-hist     Open \`fzf\` for all valid history entries, if available
      -H, --hist-status  Display the status of history logging
      -L, --list-freq    List historic paths by frequency w/ pagination, descending
      -R, --fzf-recent   Open \`fzf\` for recent valid paths by <integer>(min|h|d|m)
      -S, --size         Display the current history size
      -c, --clear        Clear all history entries or filtered by <integer>(min|h|d|m)
      -g, --find-hist    List history paths matching a <regex>; add \`-i\` to ignore case
      -j, --jump-hist    Jump to a path in history by its most recent index
      -l, --list-hist    List the history of paths w/ pagination, ordered by recency
      -m, --fzf-freq     Open \`fzf\` for the most frequently visited historic paths
      -p, --prune-hist   Remove missing paths from history
      -y, --yank         Copy a history path, with \`~\` for HOME, by index
      -Y, --yank-full    Same as \`--yank\`, but copy the full path
EOF
	_up::print_help_label "EXAMPLES"
	command cat <<EOF
  up             Jump to parent directory
  up 2           Jump two levels up in the directory tree
  up ~           Go to HOME path regardless of PWD
  up -           Go to previous path (OLDPWD)
  up <tab>       Display completion list of ancestor directories
  up -r src      Jump to nearest directory matching 'src' (regex)
  up -i 'logs$'  Jump to nearest directory ending with 'logs' (ignore case)
  up -eiv logs   Equivalent to previous example but with verbose output
  up -R 10min    Open \`fzf\` for valid paths accessed in the last 10 minutes
  up -R 1h       Open \`fzf\` for valid paths accessed in the last hour
  up --clear     Clear all history entries without confirmation
  up -vc 2d      List history entries older than 2 days, confirm before clearing
  up -ig src     List history paths matching 'src', ignoring case
  up -E          Check your settings and preview your colors
  up -y          Copy the most recent path in history to the clipboard
  up -vy 3       Copy the 3rd most recent path and show it
  up -Y          Copy the most recent path without abbreviating HOME
EOF
	_up::print_help_label "EDGE CASES"
	command cat <<EOF
  If the directory name is an integer or matches a flag, append \`/\`.
  Example: To jump to a directory named \`0\`, use \`up 0/\`.
  Example: To jump to directories named \`-h\` or \`--help\`, use \`-h/\` or \`--help/\`.
EOF
	# Determine whether user has config file
	local config_path="Default: $HOME/.config/up/up_settings.conf"
	if [ -f "$_UP_CONFIG_FILE" ]; then
		config_path="$_UP_CONFIG_FILE"
	elif [ -f "$HOME/.config/up/up_settings.conf" ]; then
		config_path="$HOME/.config/up/up_settings.conf"
	fi
	# NO_COLOR status
	local no_color_status="set"
	if [[ $(_up::env_origin "NO_COLOR") == "default" ]]; then
		no_color_status="not set"
	fi
	_up::print_help_label "ENVIRONMENT"
	command cat <<EOF
  Run \`up -E\` to see the values in effect.

  _UP_ALWAYS_VERBOSE  Always print change directory information (Default: false)
  _UP_CONFIG_FILE     Path to the optional \`up\` configuration file
                        (Set as: $(_up::tildify_path "$config_path"))
  _UP_NO_PAGER        Always print directly, without a pager (Default: false)
  _UP_PAGER_PATH      Pager for help and history lists (Set as: ${_up_pager_path:-auto-detect})

  PWD Navigation:
    _UP_ALWAYS_IGNORE_CASE  Enable case-insensitive regex by default (Default: false)
    _UP_FZF_PWDOPTS         Set \`fzf\` options for ancestor directories as an array
    _UP_REGEX_DEFAULT       Use regex as default instead of exact matches (Default: false)

  Path History Management:
    _UP_ENABLE_HIST         Enable history file (Default: false)
    _UP_EXCLUDED_PATHS      List of paths to exclude from history as an array
    _UP_FZF_HISTOPTS        Set \`fzf\` options for history as an array
    _UP_HISTFILE            Path to the history file (Set as: $(_up::tildify_path "$_up_log_file"))
    _UP_HISTSIZE            Maximum number of history entries (Set as: $_up_log_size)

  Output Styling:
    _UP_DIR_CHANGE_STYLE    Set ANSI styling for the number of directories jumped
    _UP_ERR_STYLE           Set ANSI styling for error message output
    _UP_NO_STYLES           Disable all output styling (Default: false)
    _UP_OLDPWD_STYLE        Set ANSI styling for the previous directory (OLDPWD)
    _UP_PWD_STYLE           Set ANSI styling for the current directory (PWD)
    _UP_REGEX_STYLE         Set ANSI styling for regex patterns
    _UP_STRIPE_STYLE        Set ANSI styling for every second row of history lists
    _UP_NO_STRIPES          Disable row striping only (Default: false)
    NO_COLOR                Turn off color if set to any value ($no_color_status)
                              SEE: https://no-color.org
EOF
	_up::print_help_label "RELATED COMMANDS"
	command cat <<EOF
  \`ph\`: A wrapper function for up, focusing on path history navigation.

  \`up_passthru\`: A background helper function that captures directory
  changes triggered by commands like \`cd\`, \`zoxide\`, \`jump\`, etc.

  To enable these functions, use: \`export _UP_ENABLE_HIST=true\`.
EOF
}

# REF: https://unix.stackexchange.com/questions/419837/how-to-count-the-number-of-apparitions-of-a-character-in-a-string
_up::get_num_of_slashes() {
	# Counting the number of slashes in the directory path
	local -r slashes=${1//[^\/]} # removes all non-slashes from string
	echo ${#slashes} # counts total chars in string
}

# Helper: Returns the number of dirs changed
# NOTE: Only called within _up::get_dirs_changed_string
_up::num_of_dirs_changed() {
	local old_path=$(_up::get_num_of_slashes "$OLDPWD")
	local -r current_path=$(_up::get_num_of_slashes "$PWD")
	if [ "$PWD" = "/" ]; then
		((old_path=old_path+1)) # Add 1 when navigating to device root directory
	fi
	echo $((old_path - current_path))
}

# Helper: Constructs "<int> dir(s)" string
# USE: Call this function after valid directory change
_up::get_dirs_changed_string() {
	# Determine the number of dirs jumped
	local -r dirs_changed=$(_up::num_of_dirs_changed)
	local -r dir_pluralized=$(_up::pluralize "dir" "$dirs_changed")
	echo "$dirs_changed $dir_pluralized"
}

# Helper: Prints a given $1 value as a string
# TIP: Message format should somewhat mimic core CLI tools like `cd`, `ls`, etc.
_up::print_msg() {
	if [ -n "$1" ]; then
		echo -e "up: $1"
	fi
}

# Helper: Prints stylized PWD
_up::print_pwd() {
	echo -e "pwd: ${_up_pwd_style}$(_up::tildify_path "$PWD")${_up_reset}"
}

# Helper: Prints stylized OLDPWD or $1=<prejump_path>
_up::print_oldpwd() {
	local -r oldpwd=${1:-OLDPWD}
	echo -e "old: ${_up_oldpwd_style}$(_up::tildify_path "$oldpwd")${_up_reset}"
}

# Helper: Prints error message concerning history not enabled
# Returns error exit code, if the history is disabled
_up::print_history_disabled_warning() {
	if [[ "$_up_hist_enabled" == false ]]; then
		_up::print_msg "history logging disabled: use \`export _UP_ENABLE_HIST=true\` in your shell config"
		echo "or use the optional dedicated configuration file (see \`man up\` or \`up --help\` for more details)"
		return "$_up_err_access"
	fi
}

# Print output for verbose mode:
# $1=<version of verbose output to print, 2 or 3 lines>
# $2=<previous path>
# $3=<optional: top message>
_up::print_verbose() {
	local -r oldpwd="$2"

	_up::print_msg "$3" # always print the message

	case "$1" in
		_up_verbose_two_lines)
			_up::print_oldpwd "$oldpwd"
			;;
		_up_verbose_default|*) # Standard verbose output
			_up::print_oldpwd "$oldpwd"
			_up::print_pwd
			;;
	esac
}

### Function definitions: `up <index>` #################################

# Helper: Validate jump count, defaults to 1 (to parent)
_up::validate_jump_index() {
	local -r jump_index="$1"
	if [ -z "$jump_index" ] || [ "$jump_index" -le 0 ]; then
		jump_index=1
	fi
	echo "$(_up::remove_leading_zeros "$jump_index")"
}

# Helper: Create the `../../../etc.` string to use with `cd`
_up::construct_dotted_path() {
	local -r jump_index="$1"
	local -r maximum_index=$(($(_up::get_num_of_slashes "$PWD") + 1))
	if [ "$jump_index" -gt "$maximum_index" ]; then
		local -r dotted_path=$(printf "../%.0s" $(command seq 1 "$maximum_index"))
	else
		local -r dotted_path=$(printf "../%.0s" $(command seq 1 "$jump_index"))
	fi
	echo "$dotted_path"
}

# Jump up n dirs: $1=<number of dirs>
_up::cd_by_int() {
	local -r jump_index=$(_up::validate_jump_index "$1")
	local -r dotted_path=$(_up::construct_dotted_path "$jump_index")

	local -r prejump_path="$PWD"
	local -r dir_pluralized=$(_up::pluralize "dir" "$jump_index")

	# Attempt to change directory
	if ! builtin cd -- "$dotted_path"; then # perform `cd`; show error if `cd` fails
		_up::print_msg "couldn't go up ${_up_err_style}$jump_index $dir_pluralized${_up_reset}…"
		return "$_up_err_access"
	fi

	# Check for no change
	if [ "$prejump_path" = "$PWD" ]; then
		_up::print_msg "did not jump ${_up_err_style}$jump_index $dir_pluralized${_up_reset}, already on root…"
		return "$_up_err_no_change" # technically not an error, but helpful to indicate to user of no change"
	elif [[ "$_up_hist_enabled" == true ]]; then
		_up::validate_and_log_history "$prejump_path"
	fi

	# Verbose mode output on successful dir change
	if [[ "$verbose_mode" == true ]]; then
		local dir_string=$(_up::get_dirs_changed_string)
		local msg="jumped ${_up_dir_change_style}$dir_string${_up_reset}"
		_up::print_verbose _up_verbose_default "$prejump_path" "$msg"
	fi
}

### Function definitions: `up <dir name|regex>` ########################

# Jumps to an exact directory match, default behavior: $1=<directory name>
_up::cd_by_dir_exact() {
	local -r dir_name="$1"
	local -r prejump_path="$PWD"

	# Handle invalid directory case: must be sandwiched between slashes
	if ! [[ "$PWD" =~ "/$dir_name/" ]]; then
		_up::print_msg "directory ${_up_err_style}'$dir_name'${_up_reset} does not exist in:"
		_up::print_pwd
		return "$_up_err_bad_arg"
	fi

	# Attempt to change to the directory
	if ! builtin cd -- "${PWD%"${PWD##*/"$dir_name"/}"}"; then
		_up::print_msg "failed to navigate to directory: ${_up_err_style}'$dir_name'${_up_reset}"
		return "$_up_err_access"
	elif [[ "$_up_hist_enabled" == true ]]; then
		_up::validate_and_log_history "$prejump_path"
	fi

	# Verbose mode output on successful dir change
	if [[ "$verbose_mode" == true ]]; then
		local dir_string=$(_up::get_dirs_changed_string)
		local msg="jumped ${_up_dir_change_style}$dir_string${_up_reset} to nearest: ${_up_pwd_style}$dir_name${_up_reset}"
		_up::print_verbose _up_verbose_default "$prejump_path" "$msg"
	fi
}

# Jumps to nearest directory matching user-specified regex: $1=<user regex>
_up::cd_by_dir_regex() {
	local -r dir_regex="$1" # Original/user input regex; used for output
	local working_regex="$1" # This regex changes depending on case sensitivity
	local -r prejump_path="$PWD"

	# Bash and Zsh handle case insensitivity differently
	if $ignore_case; then
		if [[ -n "$BASH_VERSION" ]]; then
			# NOTE: `tr` is a core utility, should be available on most Unix-like systems
			# Instead of using Perl-style regex patterns of (?i) to ignore case, this
			# should cover compatibility issues on older versions of Bash.
			working_regex=$(echo "$working_regex" | command tr '[:upper:]' '[:lower:]')
		else
			working_regex=${working_regex:l}
		fi
	fi

	# Normalize PWD to replace multiple slashes with a single slash
	# This catches rare edge cases of accidentally malformed paths
	local normalized_pwd=${PWD//\/\//\/}
	local -r pwd_without_leading_slash=${normalized_pwd:1}

	local basenames=()
	# Extract base directory names from $PWD
	while IFS= read -r -d/; do
		basenames+=("$REPLY")
	done <<<"$pwd_without_leading_slash"

	# Initialize loop index
	local i=${#basenames[@]}

	# Iterate over the array from the last element to the first
	while [ "$i" -ge 0 ]; do
		local current_dir="${basenames[i]}"

		# Tranform chars: case insensitivity
		if $ignore_case; then
			if [[ -n "$BASH_VERSION" ]]; then
				current_dir=$(echo "$current_dir" | command tr '[:upper:]' '[:lower:]')
			else
				current_dir=${current_dir:l}
			fi
		fi

		# Check if the current dir matches the regex; regex errors suppressed
		# TODO: Check validity of regex patterns?
		if [[ "$current_dir" =~ $working_regex ]] 2>/dev/null; then
			# Reconstruct the path up to the matching directory
			# NOTE: Bash and Zsh handle array slices differently
			if [[ -n "$BASH_VERSION" ]]; then
				# Bash array slicing
				local target_path=$(printf "/%s" "${basenames[@]:0:i+1}")
			else
				# Zsh array slicing
				local target_path=$(printf "/%s" "${basenames[@]:0:$i}")
			fi

			if builtin cd -- "$target_path"; then
				# Verbose mode output on successful directory change
				if [[ "$verbose_mode" == true ]]; then
					local dir_string=$(_up::get_dirs_changed_string)
					local msg="jumped ${_up_dir_change_style}$dir_string${_up_reset} to nearest regex: ${_up_regex_style}'$dir_regex'${_up_reset}"
					if $ignore_case; then
						msg="${msg} (case insensitive)"
					fi
					_up::print_verbose DEFAULT "$prejump_path" "$msg"
				fi
				[[ "$_up_hist_enabled" == true ]] && _up::validate_and_log_history "$prejump_path"
				return 0
			else
				_up::print_msg "failed to navigate to regex: ${_up_err_style}'$dir_regex'${_up_reset}"
				return "$_up_err_access"
			fi
		fi
		i=$((i - 1))  # Decrement the loop index
	done

	# If no match is found
	_up::print_msg "no directory regex matches ${_up_err_style}'$dir_regex'${_up_reset} in:"
	_up::print_pwd
	return "$_up_err_bad_arg"
}

# Jumps to dir name: $1=<directory name|regex|HOME>
_up::cd_by_dir_name() {
	local dir_name="$1" # The target directory name
	local -r prejump_path="$PWD"

	# Special case 1: handle root directory
	if [[ "$dir_name" == "/" ]]; then
		if [[ "$PWD" == "/" ]]; then
			_up::print_msg "already on the root…"
			return "$_up_err_no_change"
		fi
		if ! builtin cd -- "/"; then
			_up::print_msg "failed to navigate to root"
			return "$_up_err_access"
		elif [[ "$_up_hist_enabled" == true ]]; then
			_up::validate_and_log_history "$prejump_path"
		fi
		# Verbose mode output on successful dir change
		if [[ "$verbose_mode" == true ]]; then
			local dir_string=$(_up::get_dirs_changed_string)
			local msg="jumped ${_up_dir_change_style}$dir_string${_up_reset} to root: ${_up_pwd_style}$PWD${_up_reset}"
			_up::print_verbose _up_verbose_two_lines "$prejump_path" "$msg"
		fi
		return 0
	fi

	# Special case 2: handle HOME path
	if [[ "$dir_name" == "$HOME" || "$dir_name" == "~" ]]; then
		if [[ "$PWD" == "$HOME" ]]; then
			_up::print_msg "already in the HOME directory"
			return "$_up_err_no_change"
		fi
		if ! builtin cd -- "$HOME"; then
			_up::print_msg "failed to navigate to HOME: ${_up_err_style}$HOME${_up_reset}"
			return "$_up_err_access"
		elif [[ "$_up_hist_enabled" == true ]]; then
			_up::validate_and_log_history "$prejump_path"
		fi
		# Verbose mode output on successful dir change
		if [[ "$verbose_mode" == true ]]; then
			local msg="changed to HOME: ${_up_pwd_style}$PWD${_up_reset}"
			if [[ "$prejump_path" == "$HOME"* ]]; then
				local -r dir_string=$(_up::get_dirs_changed_string)
				msg="jumped ${_up_dir_change_style}$dir_string${_up_reset} to HOME: ${_up_pwd_style}$PWD${_up_reset}"
			fi
			_up::print_verbose _up_verbose_two_lines "$prejump_path" "$msg"
		fi
		return 0
	fi

	# General cases start here

	# Sanitize input: remove trailing slash and everything after; must be a single dir
	dir_name="${dir_name%/*}"

	case "$match_mode" in
		MATCH_START)
			_up::cd_by_dir_regex "^${dir_name}"
			;;
		MATCH_END)
			_up::cd_by_dir_regex "${dir_name}$"
			;;
		MATCH_REGEX)
			_up::cd_by_dir_regex "${dir_name}"
			;;
		MATCH_EXACT|*) # Default: exact directory match
			_up::cd_by_dir_exact "$dir_name"
			;;
	esac
}

# Filter paths in PWD using fzf and change into the selected directory
_up::filter_ancestors_with_fzf() {
	# Verify that fzf is installed
	if ! _up::is_command_available "fzf"; then
		_up::print_msg "\`fzf\` command not found: check installation of fuzzy finder"
		return "$_up_err_access"
	fi

	# Constuct array of ancestor full paths
	local pwd="$PWD"
	local paths=()
	while [[ "$pwd" != "/" ]]; do
		paths+=("$pwd")
		pwd=$(command dirname "$pwd") # Go up one level
	done
	paths+=("/") # Add root directory

	# Use fzf for interactive fuzzy selection
	local -r selected_path=$(printf "%s\n" "${paths[@]}" | _up::fzf_tilde "${_up_fzf_pwdopts[@]}")
	_up::leave_deleted_dir

	# Handle case where no selection is made
	if [[ -z "$selected_path" ]]; then
		_up::print_msg "fzf: no ancestor path selected"
		return 0
	fi

	# Change into the selected ancestor path
	if [[ -d "$selected_path" ]]; then
		local -r prejump_path="$PWD"
		if [[ "$selected_path" != "$prejump_path" ]]; then
			if builtin cd -- "$selected_path" && [[ "$verbose_mode" == true ]]; then
				local -r dir_string=$(_up::get_dirs_changed_string)
				local -r msg="fzf: jumped ${_up_dir_change_style}$dir_string${_up_reset}"
				_up::print_verbose _up_verbose_default "$prejump_path" "$msg"
			fi
			if [[ "$_up_hist_enabled" == true ]]; then
				_up::validate_and_log_history "$prejump_path"
			fi
		else
			_up::print_msg "fzf: did not jump up tree"
			return "$_up_err_no_change"
		fi
	else
		_up::print_msg "fzf: invalid ancestor path: ${_up_err_style}$selected_path${_up_reset}"
		return "$_up_err_access"
	fi
}

### `up <int|dir name|regex>` ##########################################

up() {
	local _up_no_pager="$_up_no_pager" # Changes last for this invocation only
	local UP_ARGS
	eval "$_up_local_colors"
	_up::extract_output_flags "$@"
	set -- "${UP_ARGS[@]}"
	local configured_styles=("$_up_dir_change_style" "$_up_err_style" "$_up_oldpwd_style"
		"$_up_pwd_style" "$_up_regex_style" "$_up_stripe_style") # For `--env`, before blanking
	_up::apply_color_mode

	# Check if `cd` is available
	if ! _up::is_command_available "cd"; then
		_up::print_msg "\`cd\` command not found"
		return "$_up_err_access"
	fi

	# Default verbose to the environment variable, if defined, otherwise false
	local verbose_mode=${_UP_ALWAYS_VERBOSE:-false}
	# Default matching mode to exact directory names
	local match_mode=MATCH_EXACT
	if ${_UP_REGEX_DEFAULT:-false}; then
		match_mode=MATCH_REGEX
	fi
	# Default to case sensitive regex
	local ignore_case=${_UP_ALWAYS_IGNORE_CASE:-false}

	# Default to go up one dir, no args or flags passed
	local change_dir_arg="1"
	if [ -n "$1" ]; then
		change_dir_arg="$1" # otherwise assume only 1 arg is passed, no flags
	fi

	# Process flags
	local flag_type=default
	local hist_action=""
	if ! [[ "$1" =~ /$ ]]; then # directory args always end in slash
		local prejump_path="$PWD"
		if [[ "$1" == "-" ]] && builtin cd -; then
			[[ "$_up_hist_enabled" == true ]] && _up::validate_and_log_history "$prejump_path"
			return 0
		fi
		while [[ "$1" =~ ^- ]]; do
			case "$1" in
				-h|--help)
					_up::print_help | _up::page help
					return 0 # Don't bother shifting args, just exit
					;;
				-E|--env)
					_up::print_env "${configured_styles[@]}" | _up::page
					return 0 # Don't bother shifting args, just exit
					;;
				-V|--version)
					_up::print_version
					return 0 # Don't bother shifting args, just exit
					;;
				-l|--list-hist)
					_up::print_history_disabled_warning || return 0
					_up::show_history
					return 0
					;;
				-L|--list-freq)
					_up::print_history_disabled_warning || return 0
					_up::print_paths_by_frequency
					return 0
					;;
				-c|--clear)
					_up::print_history_disabled_warning || return 0
					hist_action=clear # Runs after all flags are read
					shift
					;;
				-p|--prune-hist)
					_up::print_history_disabled_warning || return 0
					hist_action=prune
					shift
					;;
				-S|--size)
					_up::print_history_disabled_warning || return 0
					_up::print_history_size
					return 0
					;;
				-H|--hist-status)
					_up::print_history_disabled_warning || return 0
					_up::print_history_status
					return 0
					;;
				-g|--find-hist)
					_up::print_history_disabled_warning || return "$_up_err_access"
					flag_type=HIST_FIND
					shift # Consume flag; the regex is left in $1
					;;
				-j|--jump-hist)
					_up::print_history_disabled_warning || return 0
					flag_type=HIST_JUMP
					shift # Consume flag
					change_dir_arg="${1:-1}"
					;;
				-y|--yank)
					_up::print_history_disabled_warning || return "$_up_err_access"
					flag_type=YANK_HIST
					shift # Consume flag
					change_dir_arg="${1:-1}"
					;;
				-Y|--yank-full)
					_up::print_history_disabled_warning || return "$_up_err_access"
					flag_type=YANK_HIST_FULL
					shift # Consume flag
					change_dir_arg="${1:-1}"
					;;
				-f|--fzf)
					flag_type=PWD_FZF
					shift # Consume flag
					change_dir_arg="${1:-1}"
					;;
				-F|--fzf-hist)
					_up::print_history_disabled_warning || return 0
					flag_type=HIST_FZF
					shift # Consume flag
					;;
				-m|--fzf-freq)
					_up::print_history_disabled_warning || return 0
					flag_type=MOST_FREQ_FZF
					shift # Consume flag
					;;
				-R|--fzf-recent)
					_up::print_history_disabled_warning || return 0
					flag_type=RECENT_HIST_FZF
					shift
					change_dir_arg="${1:-1}"
					;;
				-v|--verbose)
					verbose_mode=true
					shift # Consume flag
					change_dir_arg="${1:-1}"
					;;
				-r|--regex)
					match_mode=MATCH_REGEX
					shift
					change_dir_arg="${1:-1}"
					;;
				-s|--starts-with)
					match_mode=MATCH_START
					shift
					change_dir_arg="${1:-1}"
					;;
				-e|--ends-with)
					match_mode=MATCH_END
					shift
					change_dir_arg="${1:-1}"
					;;
				-i|--ignore-case)
					ignore_case=true
					# Default to regular regex matches when not combined w/ -s, -e flags
					[[ "$match_mode" == MATCH_EXACT ]] && match_mode=MATCH_REGEX
					shift
					change_dir_arg="${1:-1}"
					;;
				-x|--exact)
					match_mode=MATCH_EXACT
					shift
					change_dir_arg="${1:-1}"
					;;
				-*)
					# Loop through combined single-character flags
					local combined_flags="${1:1}" # Remove leading tack "-"
					local i=0
					while [ $i -lt ${#combined_flags} ]; do
						char=$(echo "$combined_flags" | command cut -c $((i + 1)))
						case "$char" in
							h) # Help nested in the shortened flags
								_up::print_help | _up::page help
								return 0
								;;
							E)
								_up::print_env "${configured_styles[@]}" | _up::page
								return 0
								;;
							l)
								_up::print_history_disabled_warning || return 0
								_up::show_history
								return 0
								;;
							L)
								_up::print_history_disabled_warning || return 0
								_up::print_paths_by_frequency
								return 0
								;;
							c)
								_up::print_history_disabled_warning || return 0
								hist_action=clear
								;;
							p)
								_up::print_history_disabled_warning || return 0
								hist_action=prune
								;;
							g)
								_up::print_history_disabled_warning || return "$_up_err_access"
								flag_type=HIST_FIND
								;;
							j)
								_up::print_history_disabled_warning || return 0
								flag_type=HIST_JUMP
								;;
							y)
								_up::print_history_disabled_warning || return "$_up_err_access"
								flag_type=YANK_HIST
								;;
							Y)
								_up::print_history_disabled_warning || return "$_up_err_access"
								flag_type=YANK_HIST_FULL
								;;
							f)
								flag_type=PWD_FZF
								;;
							F)
								_up::print_history_disabled_warning || return 0
								flag_type=HIST_FZF
								;;
							R)
								_up::print_history_disabled_warning || return 0
								flag_type=RECENT_HIST_FZF
								;;
							m)
								_up::print_history_disabled_warning || return 0
								flag_type=MOST_FREQ_FZF
								;;
							S)
								_up::print_history_disabled_warning || return 0
								_up::print_history_size
								return 0
								;;
							H)
								_up::print_history_disabled_warning || return 0
								_up::print_history_status
								return 0
								;;
							v)
								verbose_mode=true
								;;
							r)
								match_mode=MATCH_REGEX
								;;
							s)
								match_mode=MATCH_START
								;;
							e)
								match_mode=MATCH_END
								;;
							x)
								match_mode=MATCH_EXACT
								;;
							i)
								ignore_case=true
								# Default to regular regex matches when not combined w/ -s, -e flags
								[[ "$match_mode" == MATCH_EXACT ]] && match_mode=MATCH_REGEX
								;;
							*)
								_up::print_msg "unknown flag: ${_up_err_style}-$char${_up_reset}"
								return "$_up_err_bad_arg"
								;;
						esac
						i=$((i + 1))
					done
					shift
					change_dir_arg="${1:-1}"
				;;
			esac
		done
		if [[ -n "$hist_action" ]]; then
			_up::run_hist_action "$hist_action" "$@"
			return $?
		fi
	fi

	# Directory change happens here: where the action's actually at!
	if [[ "$flag_type" == HIST_FIND ]]; then
		_up::find_history "$1" "$ignore_case" # Not `change_dir_arg`, which defaults to 1
	elif [[ "$flag_type" != default ]]; then
		_up::secondary_processing_flags "$change_dir_arg"
	# Check if the arg is an integer, then jump up the desired number
	elif [[ "$change_dir_arg" =~ ^[0-9]+$ ]]; then
		_up::cd_by_int "$change_dir_arg"
	else # Arg is a string or an int/flag w/ slash, try to jump up to the named dir
		_up::cd_by_dir_name "$change_dir_arg" "$match_mode"
	fi
	return $? # Return exit code of directory change
}
