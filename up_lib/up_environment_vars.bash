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

_UP_VERSION="1.1.0"
_UP_CHANGED_DATE="December 27, 2026"

EXIT_SUCCESS=0
EXIT_FAILURE=1

# Error exit code constants
ERR_BAD_ARG=2     # invalid argument passed
ERR_ACCESS=127    # inaccessible directory or `cd` or other command
ERR_NO_CHANGE=3   # no directory change

# Verbose mode constants
VERBOSE_TWO_LINES=2
VERBOSE_DEFAULT=3

# Match type constants: for named dirs
MATCH_EXACT=1
MATCH_REGEX=2
MATCH_START=3
MATCH_END=4

# Flag processing constants for non-default behavior (0 or 1 args)
FLAG_DEFAULT=0
HIST_JUMP=1
HIST_FZF=2
RECENT_HIST_FZF=3
PWD_FZF=4
MOST_FREQ_FZF=5

### Helpers for loading constants ###############################################

# Assign empty string to all styling constants
_up::reset_styling() {
	BOLD=""
	UNDERLINE=""
	LABEL_STYLE=""
	DIR_CHANGE_STYLE=""
	ERR_STYLE=""
	OLDPWD_STYLE=""
	PWD_STYLE=""
	REGEX_STYLE=""
	STRIPE_STYLE=""
	RESET=""
}

# Run with `eval` inside a function: gives it local copies of the color styles,
# which `_up::apply_color_mode` can blank without changing the shell's settings
_UP_LOCAL_COLORS='local NO_COLOR_MODE="${NO_COLOR_MODE:-false}"
	local DIR_CHANGE_STYLE="$DIR_CHANGE_STYLE" ERR_STYLE="$ERR_STYLE"
	local OLDPWD_STYLE="$OLDPWD_STYLE" PWD_STYLE="$PWD_STYLE"
	local REGEX_STYLE="$REGEX_STYLE" STRIPE_STYLE="$STRIPE_STYLE"'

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
	FZF_HISTOPTS_DEFAULT=(
		--height=50%
		--layout=reverse
		--prompt="󰜊 Path: "
		--header="cd 󰌑   ^P   󱊷 /^C   Missing Paths Omitted"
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

	FZF_PWDOPTS_DEFAULT=(
		--height=50%
		--layout=reverse
		--prompt=" Path: "
		--header="cd 󰌑   ^P   󱊷 /^C"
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
	FZF_HISTOPTS=("${_UP_FZF_HISTOPTS[@]:-${FZF_HISTOPTS_DEFAULT[@]}}")
	FZF_PWDOPTS=("${_UP_FZF_PWDOPTS[@]:-${FZF_PWDOPTS_DEFAULT[@]}}")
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
				unset current_array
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

LOG_FILE="${_UP_HISTFILE:-${XDG_CACHE_HOME:-$HOME/.cache}/up_history.log}"

HIST_ENABLED=${_UP_ENABLE_HIST:-false}

# Create the log file if it doesn't exist
if [[ ! -f "$LOG_FILE" ]] && [[ "$HIST_ENABLED" == true ]]; then
	command mkdir -p "$(command dirname "$LOG_FILE")"  # Create the directory if it doesn't exist
	command touch "$LOG_FILE"
fi

LOG_SIZE_DEFAULT=250
LOG_SIZE=${_UP_HISTSIZE:-$LOG_SIZE_DEFAULT}

# Preferred pager (command name or full path); empty means auto-detect
PAGER_PATH="${_UP_PAGER_PATH:-}"

# Skip the pager for all output
NO_PAGER=${_UP_NO_PAGER:-false}

# `fzf` (interactive fuzzy finder)
_up::initialize_fzf_options

# Set styling constants: colors displayed for `up`, mostly for verbose mode
if [[ "${_UP_NO_STYLES:-false}" == true ]]; then
	_up::reset_styling
else
	# REF: For fallback color definitions see https://gist.github.com/jonsuh/3c89c004888dfc7352be
	BOLD="\033[1m"
	UNDERLINE="\033[4m"
	LABEL_STYLE="${BOLD}${UNDERLINE}"
	DIR_CHANGE_STYLE="${_UP_DIR_CHANGE_STYLE:-${ORANGE:-\033[0;33m}}"
	ERR_STYLE="${_UP_ERR_STYLE:-${RED:-\033[0;31m}}"
	OLDPWD_STYLE="${_UP_OLDPWD_STYLE:-${LIGHTGRAY:-\033[1;37m}}"
	PWD_STYLE="${_UP_PWD_STYLE:-${LIGHTGREEN:-\033[0;32m}}"
	REGEX_STYLE="${_UP_REGEX_STYLE:-${CYAN:-\033[0;36m}}"
	STRIPE_STYLE="${_UP_STRIPE_STYLE:-\033[0;36m}"
	[[ "${_UP_NO_STRIPES:-false}" == true ]] && STRIPE_STYLE=""
	RESET="\033[0m"
fi
