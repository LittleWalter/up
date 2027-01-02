# ╻ ╻┏━┓   ┏━╸┏┓╻╻ ╻╻┏━┓┏━┓┏┓╻┏┳┓┏━╸┏┓╻╺┳╸   ╻ ╻┏━┓┏━┓┏━┓ ┏┓ ┏━┓┏━┓╻ ╻
# ┃ ┃┣━┛   ┣╸ ┃┗┫┃┏┛┃┣┳┛┃ ┃┃┗┫┃┃┃┣╸ ┃┗┫ ┃    ┃┏┛┣━┫┣┳┛┗━┓ ┣┻┓┣━┫┗━┓┣━┫
# ┗━┛╹  ╺━╸┗━╸╹ ╹┗┛ ╹╹┗╸┗━┛╹ ╹╹ ╹┗━╸╹ ╹ ╹ ╺━╸┗┛ ╹ ╹╹┗╸┗━┛╹┗━┛╹ ╹┗━┛╹ ╹
# Constant definitions used by `up` including those defined by
# environment variables, plus related helper functions.
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up

### Non-environment constants: avoid magic values in logic ######################

# NOTE: `up` is sourced, so its variables live in your shell. Name them like so:
#   _UP_NAME  settings for users to change (and the version info)
#   _up_name  internal globals
#   name      everything else, declared with `local` inside a function
_UP_VERSION="1.2.0"
_UP_CHANGED_DATE="December 31, 2026"

_up_exit_success=0
_up_exit_failure=1

# Error exit code constants
_up_err_bad_arg=2     # invalid argument passed
_up_err_access=127    # inaccessible directory or `cd` or other command
_up_err_no_change=3   # no directory change

# Verbose mode constants
_up_verbose_two_lines=2
_up_verbose_default=3

### Helpers for loading constants ###############################################

# Assign empty string to all styling constants
_up::reset_styling() {
	_up_bold=""
	_up_underline=""
	_up_label_style=""
	_up_dir_change_style=""
	_up_err_style=""
	_up_oldpwd_style=""
	_up_pwd_style=""
	_up_regex_style=""
	_up_stripe_style=""
	_up_reset=""
}

# Run with `eval` inside a function: gives it local copies of the color styles,
# which `_up::apply_color_mode` can blank without changing the shell's settings
_up_local_colors='local _up_no_color_mode="${_up_no_color_mode:-false}"
	local _up_dir_change_style="$_up_dir_change_style" _up_err_style="$_up_err_style"
	local _up_oldpwd_style="$_up_oldpwd_style" _up_pwd_style="$_up_pwd_style"
	local _up_regex_style="$_up_regex_style" _up_stripe_style="$_up_stripe_style"'

# Initialize fzf options:
# Ctrl-P toggles preview; Ctrl-J/Ctrl-K PGDN/PGUP in preview
# Ctrl-L displays `ls` as a long list, in human-readable sizes, and in color
# Ctrl-T displays dir tree in color (dependency: might need to install `tree` or `eza`)
# Ctrl-I displays `stat` information in preview
_up::initialize_fzf_options() {
	local tree_option="tree -C {1}"
	local ls_option="ls --color=always -lAh {1}"
	local stat_option="echo '\`stat\`:'; stat {1}"

	# Check for `eza` availability
	if _up::is_command_available "eza"; then
		tree_option="eza --color=always --tree --icons {1}"
		ls_option="eza --color=always --icons -laah {1}"
	fi

	# Check for Rust-based `ustat` availability
	# NOTE: Added in case there's a GNU coreutils vs. uutils-coreutils linking conflict in
	# Homebrew, etc. The one-line BSD version of `stat` is harder to read.
	if _up::is_command_available "ustat"; then
		stat_option="echo '\`stat\`:'; ustat {1}"
	elif _up::is_command_available "gstat"; then
		stat_option="echo '\`stat\`:'; gstat {1}" # GNU coreutils are prefixed with "g" when using brew
	fi

	# Initialize default FZF options for history and PWD
	_up_fzf_histopts_default=(
		--height=50%
		--layout=reverse
		--prompt="󰜊 Path: "
		--header="cd 󰌑   ^P   󱊷 󰿟^C   Missing Paths Omitted"
		--preview-window=hidden
		--preview="$tree_option"
		--bind="ctrl-l:change-preview($ls_option)"
		--bind="ctrl-t:change-preview($tree_option)"
		--bind="ctrl-i:change-preview($stat_option)"
		--bind="ctrl-p:toggle-preview"
		--bind="ctrl-j:preview-page-down,ctrl-k:preview-page-up"
		--preview-window=70%,border-double,top
		--preview-label="[ 󰈍 ^L   ^T   ^I   ^J   ^K ]"
	)

	_up_fzf_pwdopts_default=(
		--height=50%
		--layout=reverse
		--prompt=" Path: "
		--header="cd 󰌑   ^P   󱊷 󰿟^C"
		--preview="$tree_option"
		--bind="ctrl-l:change-preview($ls_option)"
		--bind="ctrl-t:change-preview($tree_option)"
		--bind="ctrl-i:change-preview($stat_option)"
		--bind="ctrl-p:toggle-preview"
		--bind="ctrl-j:preview-page-down,ctrl-k:preview-page-up"
		--preview-window=70%,border-double,top
		--preview-label="[ 󰈍 ^L   ^T   ^I   ^J   ^K ]"
	)

	# Override with user-defined environment options if set
	_up_fzf_histopts=("${_UP_FZF_HISTOPTS[@]:-${_up_fzf_histopts_default[@]}}")
	_up_fzf_pwdopts=("${_UP_FZF_PWDOPTS[@]:-${_up_fzf_pwdopts_default[@]}}")
}

# Parses and processes key-value pairs in configuration file, if the file exists.
# Comments and empty lines are skipped.
# WARNING: Arrays need ( and ) on separate lines, with one option per line. Other values must
# fit on one line.
_up::load_config_file() {
	local -r config_file="${_UP_CONFIG_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/up/up_settings.conf}"

	if [ -f "$config_file" ]; then
		declare -a current_array=()
		local inside_array=false
		local line var_name var_value current_value

		while IFS= read -r line || [ -n "$line" ]; do
			# Trim leading whitespace using parameter expansion
			local trimmed_line="${line#"${line%%[![:space:]]*}"}"

			# Skip empty lines and comments
			if [ -z "$line" ] || [ "${trimmed_line:0:1}" = "#" ]; then
				continue
			fi

			# Detect the start of a multiline array
			# NOTE: Use `command grep`, in the event grep is aliased to ripgrep (`rg`)
			# ripgrep does not have an `-E` flag
			if echo "$trimmed_line" | command grep -qE '^[a-zA-Z_][a-zA-Z0-9_]*=\([[:space:]]*(#.*)?$'; then
				var_name=$(echo "$trimmed_line" | command cut -d'=' -f1)
				current_array=()
				inside_array=true
				continue
			fi

			# Detect the end of the multiline array
			if [ "$inside_array" = true ] && echo "$trimmed_line" | command grep -qE '^\)[[:space:]]*(#.*)?$'; then
				inside_array=false
				eval "$var_name=(\"\${current_array[@]}\")" # Export array as variable
				current_array=()
				continue
			fi

			# Skip comments within arrays
			if [ "$inside_array" = true ] && [ "${trimmed_line:0:1}" = "#" ]; then
				continue
			fi

			# Accumulate array elements
			if [ "$inside_array" = true ]; then
				current_array+=("$(eval echo "$line")") # Expand variables if needed
				continue
			fi

			# Process regular key-value pairs
			var_name=$(echo "$line" | command cut -d'=' -f1)
			var_value=$(echo "$line" | command cut -d'=' -f2-)
			if [[ "$var_value" == ~* ]]; then
				var_value="${var_value/#\~/$HOME}" # Expand ~ to $HOME
			fi
			var_value=$(eval echo "$var_value") # Expand environment variables
			eval current_value="\$$var_name"
			if [ -z "$current_value" ]; then
				export "$var_name"="$var_value"
			fi
		done < "$config_file"
	fi
}

### Environment variable loading ################################################

_up::load_config_file # Load config settings first

_up_log_file="${_UP_HISTFILE:-${XDG_CACHE_HOME:-$HOME/.cache}/up_history.log}"

_up_hist_enabled=${_UP_ENABLE_HIST:-false}

# Create the log file if it doesn't exist
if [[ ! -f "$_up_log_file" ]] && [[ "$_up_hist_enabled" == true ]]; then
	command mkdir -p "$(command dirname "$_up_log_file")"  # Create the directory if it doesn't exist
	command touch "$_up_log_file"
fi

_up_log_size_default=250
_up_log_size=${_UP_HISTSIZE:-$_up_log_size_default}

# Preferred pager (command name or full path); empty means auto-detect
_up_pager_path="${_UP_PAGER_PATH:-}"

# Skip the pager for all output
_up_no_pager=${_UP_NO_PAGER:-false}

# `fzf` (interactive fuzzy finder)
_up::initialize_fzf_options

# Set styling constants: colors displayed for `up`, mostly for verbose mode
if [[ "${_UP_NO_STYLES:-false}" == true ]]; then
	_up::reset_styling
else
	# REF: For fallback color definitions see https://gist.github.com/jonsuh/3c89c004888dfc7352be
	_up_bold="\033[1m"
	_up_underline="\033[4m"
	_up_label_style="${_up_bold}${_up_underline}"
	_up_dir_change_style="${_UP_DIR_CHANGE_STYLE:-${ORANGE:-\033[0;33m}}"
	_up_err_style="${_UP_ERR_STYLE:-${RED:-\033[0;31m}}"
	_up_oldpwd_style="${_UP_OLDPWD_STYLE:-${LIGHTGRAY:-\033[1;37m}}"
	_up_pwd_style="${_UP_PWD_STYLE:-${LIGHTGREEN:-\033[0;32m}}"
	_up_regex_style="${_UP_REGEX_STYLE:-${CYAN:-\033[0;36m}}"
	_up_stripe_style="${_UP_STRIPE_STYLE:-\033[0;36m}"
	[[ "${_UP_NO_STRIPES:-false}" == true ]] && _up_stripe_style=""
	_up_reset="\033[0m"
fi

### `up -E`/`--env`: report the settings in effect ##############################

# Cuts a long value so its row fits the screen: $1=<value> $2=<note beside it>
_up::fit_value() {
	local value="${1//$'\n'/ }" # One row, even for multiline options
	local width=${COLUMNS:-80}
	(( width > 0 )) || width=80 # Zsh reports 0 without a terminal
	local room=$(( width - 30 - ${#2} )) # Indent, name column, and "  (note)"
	(( room > 10 )) || room=10

	if (( ${#value} > room )); then
		printf '%s…' "${value:0:$((room - 1))}"
	else
		printf '%s' "$value"
	fi
}

# One `name  value  (note)` row: $1=<name> $2=<value> $3=<note>
_up::env_row() {
	printf '  %-24s%s  (%s)\n' "$1" "$2" "$3"
}

# Whether a variable was set (by the shell or config file): $1=<name>
_up::env_origin() {
	local is_set="" value=""
	eval "is_set=\${$1+x} value=\"\${$1-}\""
	if [[ -z "$is_set" ]]; then
		echo "default"
	elif [[ -z "$value" ]]; then
		echo "empty, using default"
	else
		echo "set"
	fi
}

# Row for a single value. Some are only read when `up` is loaded, so also flag
# a variable that has changed since then
# $1=<name> $2=<value in effect> $3=<"loaded" if only read at load time>
_up::env_value() {
	local note value=""
	note=$(_up::env_origin "$1")
	eval "value=\"\${$1-}\""
	if [[ "$3" == loaded && "$note" == set && "$value" != "$2" ]]; then
		note="changed since loading: reload \`up\` to apply"
	fi
	_up::env_row "$1" "$2" "$note"
}

# Every element of an array setting: $1=<name> $2..=<elements in effect>
_up::env_array() {
	local -r name="$1"
	shift
	local note="default" element
	eval "[[ -n \"\${$name+x}\" ]] && note=set"
	_up::env_row "$name" "$# $(_up::pluralize "item" "$#")" "$note"
	for element in "$@"; do
		printf '      %s\n' "$element"
	done
}

# A style variable: its escape code, then sample text drawn with it
# $1=<name> $2=<configured style> $3=<style for this run> $4=<sample text>
_up::env_style() {
	local -r name="$1" configured="$2" active="$3" sample="$4"
	local -r code="${configured//$'\033'/\\033}" # Print real ESC bytes visibly
	local note value=""
	note=$(_up::env_origin "$name")
	eval "value=\"\${$name-}\""

	if [[ "${_UP_NO_STYLES:-false}" == true ]]; then
		note="$note, off: _UP_NO_STYLES"
	elif [[ "$name" == _UP_STRIPE_STYLE && "${_UP_NO_STRIPES:-false}" == true ]]; then
		note="$note, off: _UP_NO_STRIPES"
	elif [[ "$note" == set && "$value" != "$configured" ]]; then
		note="changed since loading: reload \`up\` to apply"
	fi

	_up::env_row "$name" "${code:-none}" "$note"
	printf '      sample: %b%s%b\n' "$active" "$sample" "${active:+$_up_reset}"
}

# Lists every environment variable `up` reads, with the values in effect.
# Call after `_up::apply_color_mode`, passing the styles as they were before it:
# $1=<dir change> $2=<error> $3=<OLDPWD> $4=<PWD> $5=<regex> $6=<stripe>
_up::print_env() {
	local -r config_file="${_UP_CONFIG_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/up/up_settings.conf}"
	local config_note no_color_note="not set"
	config_note=$(_up::env_origin _UP_CONFIG_FILE)
	[[ -f "$config_file" ]] || config_note="$config_note, file not found"
	[[ -n "${NO_COLOR+x}" ]] && no_color_note="empty, ignored"
	[[ -n "$NO_COLOR" ]] && no_color_note="set, color is off"

	_up::print_help_label "GENERAL" true
	_up::env_value _UP_ALWAYS_VERBOSE "${_UP_ALWAYS_VERBOSE:-false}"
	_up::env_row _UP_CONFIG_FILE "$(_up::tildify_path "$config_file")" "$config_note"
	_up::env_value _UP_NO_PAGER "${_UP_NO_PAGER:-false}"
	_up::env_row _UP_PAGER_PATH "${_up_pager_path:-auto-detect}" "$(_up::env_origin _UP_PAGER_PATH)"

	_up::print_help_label "PWD NAVIGATION"
	_up::env_value _UP_ALWAYS_IGNORE_CASE "${_UP_ALWAYS_IGNORE_CASE:-false}"
	_up::env_value _UP_REGEX_DEFAULT "${_UP_REGEX_DEFAULT:-false}"
	_up::env_array _UP_FZF_PWDOPTS "${_up_fzf_pwdopts[@]}"

	_up::print_help_label "PATH HISTORY"
	_up::env_value _UP_ENABLE_HIST "$_up_hist_enabled" loaded
	if (( ${#_UP_EXCLUDED_PATHS[@]} )); then
		_up::env_array _UP_EXCLUDED_PATHS "${_UP_EXCLUDED_PATHS[@]}" | _up::tildify_paths
	else
		_up::env_row _UP_EXCLUDED_PATHS "none" "$(_up::env_origin _UP_EXCLUDED_PATHS)"
	fi
	_up::env_array _UP_FZF_HISTOPTS "${_up_fzf_histopts[@]}"
	_up::env_row _UP_HISTFILE "$(_up::tildify_path "$_up_log_file")" "$(_up::env_origin _UP_HISTFILE)"
	_up::env_value _UP_HISTSIZE "$_up_log_size" loaded

	_up::print_help_label "OUTPUT STYLING"
	_up::env_row NO_COLOR "${NO_COLOR:--}" "$no_color_note"
	_up::env_value _UP_NO_STYLES "${_UP_NO_STYLES:-false}"
	_up::env_value _UP_NO_STRIPES "${_UP_NO_STRIPES:-false}"
	[[ "$_up_no_color_mode" == true ]] && echo "  Color is off for this run, so samples are plain."
	_up::env_style _UP_DIR_CHANGE_STYLE "$1" "$_up_dir_change_style" "jumped 2 dirs"
	_up::env_style _UP_ERR_STYLE "$2" "$_up_err_style" "unknown flag: -z"
	_up::env_style _UP_OLDPWD_STYLE "$3" "$_up_oldpwd_style" "~/Documents/Invoices"
	_up::env_style _UP_PWD_STYLE "$4" "$_up_pwd_style" "/Volumes/WD_SSD_1TB/Pictures"
	_up::env_style _UP_REGEX_STYLE "$5" "$_up_regex_style" "'^proj'"
	_up::env_style _UP_STRIPE_STYLE "$6" "$_up_stripe_style" "    42  2026-12-28 15:23:00 ~/Developer/shell/up  "

	_up::print_help_label "RELATED (used by the shell and other tools)"
	_up::env_row BAT_THEME "${BAT_THEME:-not set}" "$(_up::env_origin BAT_THEME)"
	_up::env_row EZA_COLORS "${EZA_COLORS:-not set}" "$(_up::env_origin EZA_COLORS)"
	_up::env_row EZA_CONFIG_DIR "$(_up::tildify_path "${EZA_CONFIG_DIR:-$HOME/.config/eza}")" "$(_up::env_origin EZA_CONFIG_DIR)"
	_up::env_row FZF_DEFAULT_OPTS "${FZF_DEFAULT_OPTS:-none}" "$(_up::env_origin FZF_DEFAULT_OPTS)"
	note="$(_up::env_origin LS_COLORS)"
	_up::env_row LS_COLORS "$(_up::fit_value "${LS_COLORS:-not set}" "$note")" "$note"
	_up::env_row TERM "${TERM:-not set}" "$(_up::env_origin TERM)"
	_up::env_row XDG_CACHE_HOME "$(_up::tildify_path "${XDG_CACHE_HOME:-\`up\` uses $HOME/.cache}")" "$(_up::env_origin XDG_CACHE_HOME)"
	_up::env_row XDG_CONFIG_HOME "$(_up::tildify_path "${XDG_CONFIG_HOME:-\`up\` uses $HOME/.config}")" "$(_up::env_origin XDG_CONFIG_HOME)"

	_up::print_help_label "XDG BASE DIRECTORY (by default, not used by \`up\`)"
	_up::env_row XDG_CONFIG_DIRS "$(_up::tildify_path "${XDG_CONFIG_DIRS:-not set}")" "$(_up::env_origin XDG_CONFIG_DIRS)"
	_up::env_row XDG_DATA_DIRS "$(_up::tildify_path "${XDG_DATA_DIRS:-not set}")" "$(_up::env_origin XDG_DATA_DIRS)"
	_up::env_row XDG_DATA_HOME "$(_up::tildify_path "${XDG_DATA_HOME:-not set}")" "$(_up::env_origin XDG_DATA_HOME)"
	_up::env_row XDG_RUNTIME_DIR "$(_up::tildify_path "${XDG_RUNTIME_DIR:-not set}")" "$(_up::env_origin XDG_RUNTIME_DIR)"
	_up::env_row XDG_STATE_HOME "$(_up::tildify_path "${XDG_STATE_HOME:-not set}")" "$(_up::env_origin XDG_STATE_HOME)"

	echo -e "\nMost settings are read when \`up\` loads: \`source\` your shell config after modification."
}
