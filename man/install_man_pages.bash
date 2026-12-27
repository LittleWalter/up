#!/usr/bin/env bash
# ╻┏┓╻┏━┓╺┳╸┏━┓╻  ╻     ┏┳┓┏━┓┏┓╻   ┏━┓┏━┓┏━╸┏━╸┏━┓ ┏┓ ┏━┓┏━┓╻ ╻
# ┃┃┗┫┗━┓ ┃ ┣━┫┃  ┃     ┃┃┃┣━┫┃┗┫   ┣━┛┣━┫┃╺┓┣╸ ┗━┓ ┣┻┓┣━┫┗━┓┣━┫
# ╹╹ ╹┗━┛ ╹ ╹ ╹┗━╸┗━╸╺━╸╹ ╹╹ ╹╹ ╹╺━╸╹  ╹ ╹┗━┛┗━╸┗━┛╹┗━┛╹ ╹┗━┛╹ ╹
# Simple man page installation script for the `up` function and, optionally, the `rmd` script.
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up

# Set man page filenames and paths
CORE_PAGES=("up.1")
OPTIONAL_PAGES=("rmd.1") # Only installed with -r/--with-rmd (or when you answer yes)
MANPAGES=("${CORE_PAGES[@]}" "${OPTIONAL_PAGES[@]}") # Everything uninstall looks for
SYSTEM_MAN_DIR="/usr/local/share/man/man1/"
LEGACY_MAN_DIR="/usr/share/man/man1/" # Old system location, still cleaned up on uninstall
USER_MAN_ROOT="$HOME/.local/share/man"
USER_MAN_DIR="$USER_MAN_ROOT/man1/"

# Parse arguments first so that -c/--no-color takes effect before colors are set up
SHOW_HELP=0
UNINSTALL=0
INSTALL_RMD=0
SCOPE=""
SCOPE_CONFLICT=0
BAD_OPTION=""
for arg in "$@"; do
	case "$arg" in
		-h | --help) SHOW_HELP=1 ;;
		-c | --no-color) NO_COLOR=1 ;;
		-u | --uninstall) UNINSTALL=1 ;;
		-r | --with-rmd) INSTALL_RMD=1 ;;
		--user | --system)
			[[ -n "$SCOPE" && "$SCOPE" != "${arg#--}" ]] && SCOPE_CONFLICT=1
			SCOPE="${arg#--}"
			;;
		*) [[ -z "$BAD_OPTION" ]] && BAD_OPTION="$arg" ;;
	esac
done

# Set up ANSI colors (disabled when output is not a terminal or NO_COLOR is set)
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
	BOLD=$'\033[1m'
	UNDERLINE=$'\033[4m'
	RED=$'\033[31m'
	GREEN=$'\033[32m'
	YELLOW=$'\033[33m'
	CYAN=$'\033[36m'
	RESET=$'\033[0m'
else
	BOLD="" UNDERLINE="" RED="" GREEN="" YELLOW="" CYAN="" RESET=""
fi

# Message helpers
info() { printf '%s\n' "${CYAN}$*${RESET}"; }
success() { printf '%s\n' "${GREEN}$*${RESET}"; }
warn() { printf '%s\n' "${YELLOW}$*${RESET}"; }
error() { printf '%s\n' "${RED}$*${RESET}" >&2; }
banner() {
	cat <<EOF
╻┏┓╻┏━┓╺┳╸┏━┓╻  ╻     ┏┳┓┏━┓┏┓╻   ┏━┓┏━┓┏━╸┏━╸┏━┓ ┏┓ ┏━┓┏━┓╻ ╻
┃┃┗┫┗━┓ ┃ ┣━┫┃  ┃     ┃┃┃┣━┫┃┗┫   ┣━┛┣━┫┃╺┓┣╸ ┗━┓ ┣┻┓┣━┫┗━┓┣━┫
╹╹ ╹┗━┛ ╹ ╹ ╹┗━╸┗━╸╺━╸╹ ╹╹ ╹╹ ╹╺━╸╹  ╹ ╹┗━┛┗━╸┗━┛╹┗━┛╹ ╹┗━┛╹ ╹
EOF
}

# Function to display help
usage() {
	banner
	cat <<EOF

${BOLD}${UNDERLINE}USAGE${RESET}
  ${0##*/} [OPTIONS]

  Install the ${CORE_PAGES[*]} man page found in the current directory, plus the
  optional ${OPTIONAL_PAGES[*]} man page for the \`rmd\` script if you ask for it.
  Uninstalling removes all of them (${MANPAGES[*]}).

  Without --user or --system, you will be prompted to choose an installation type:
    ${BOLD}1${RESET}  System-wide: $SYSTEM_MAN_DIR (requires sudo)
    ${BOLD}2${RESET}  User-specific: $USER_MAN_DIR (only for your account)

${BOLD}${UNDERLINE}OPTIONS${RESET}
  -r, --with-rmd   Also install the optional rmd man page (without this flag,
                   you are asked when running interactively)
  -u, --uninstall  Remove the installed man pages (user and system copies,
                   unless --user or --system is given)
      --user       Use the user-specific location; skips the prompt
      --system     Use the system-wide location (requires sudo); skips the prompt
  -c, --no-color   Disable colored output (same as setting NO_COLOR)
  -h, --help       Show this help message and exit

${BOLD}${UNDERLINE}ENVIRONMENT${RESET}
  NO_COLOR         Set to any non-empty value to disable colored output

${BOLD}${UNDERLINE}EXAMPLES${RESET}
  ${0##*/} --user              Install for your account without prompting
  ${0##*/} --user --with-rmd   Also install the rmd man page
  sudo ${0##*/} --system       Install system-wide without prompting
  ${0##*/} --uninstall --user  Remove only the user-specific copies
EOF
}

# Handle parsed arguments
if ((SHOW_HELP)); then
	usage
	exit 0
fi

if [[ -n "$BAD_OPTION" ]]; then
	error "Unknown option: $BAD_OPTION"
	echo >&2
	usage >&2
	exit 2
fi

if ((SCOPE_CONFLICT)); then
	error "Choose only one of --user or --system."
	exit 2
fi

# Rebuild the man database (directly if root, otherwise via sudo)
run_mandb() {
	command -v mandb &>/dev/null || return 0 # macOS has no `mandb`, and `man` works without it

	if [[ $EUID -eq 0 ]]; then
		mandb
	else
		sudo mandb
	fi
}

# Check whether the user man directory is already on the MANPATH
user_man_on_manpath() {
	command -v manpath &>/dev/null || return 1
	[[ ":$(manpath 2>/dev/null):" == *":$USER_MAN_ROOT:"* ]]
}

# Function to install the man pages found in the current directory
# Uses the AVAILABLE_PAGES array built in the main section below
install_manpages() {
	local target_dir="$1" page names=""
	printf '\n'
	info "Installing man pages to $target_dir"
	mkdir -p "$target_dir" || { error "Failed to create directory $target_dir"; exit 1; }
	for page in "${AVAILABLE_PAGES[@]}"; do
		cp "$page" "$target_dir" || { error "Failed to copy $page to $target_dir"; exit 1; }
		printf '  %s\n' "$page"
		names="${names:+$names, }${BOLD}\`man ${page%.1}\`${RESET}"
	done

	# Rebuild man database if installing system-wide
	if [[ "$target_dir" == "$SYSTEM_MAN_DIR" ]]; then
		info "Updating man database..."
		run_mandb || { error "Failed to update man database"; exit 1; }
	fi

	success "Man pages installed successfully!"
	printf '%s\n' "Try: $names"
}

install_system() {
	if [[ $EUID -ne 0 ]]; then
		error "System-wide installation requires \`sudo\`. Please run this script with \`sudo\`."
		exit 1
	fi
	install_manpages "$SYSTEM_MAN_DIR"
}

install_user() {
	install_manpages "$USER_MAN_DIR"
	printf '\n'

	if user_man_on_manpath; then
		success "$USER_MAN_ROOT is already on your MANPATH."
	else
		warn "If necessary, add the following line to your shell config file (e.g., ~/.bashrc or ~/.zshrc):"
		printf '%s\n' "${BOLD}export MANPATH=\"$USER_MAN_ROOT:\$MANPATH\"${RESET}"
		printf '%s\n' "Then run: ${BOLD}\`source ~/.bashrc\`${RESET} (or ${BOLD}\`source ~/.zshrc\`${RESET})"

		if command -v manpath &>/dev/null; then
			printf '\n'
			info "\`manpath\` currently outputs:"
			manpath
		fi
	fi
}

# Remove the man pages from one directory
# Returns: 0 = removed at least one, 1 = none installed there, 2 = error
uninstall_manpages() {
	local target_dir="$1" page target removed=0

	for page in "${MANPAGES[@]}"; do
		target="$target_dir$page"
		[[ -f "$target" ]] || continue

		if [[ "$target_dir" != "$USER_MAN_DIR" && $EUID -ne 0 ]]; then
			error "Removing $target requires \`sudo\`. Please run this script with \`sudo\`."
			return 2
		fi

		info "Removing $target"
		rm -f "$target" || { error "Failed to remove $target"; return 2; }
		removed=1
	done

	((removed)) || return 1

	# Rebuild man database if removing system-wide
	if [[ "$target_dir" != "$USER_MAN_DIR" ]]; then
		info "Updating man database..."
		run_mandb || { error "Failed to update man database"; return 2; }
	fi

	success "Removed man pages from $target_dir"
	return 0
}

run_uninstall() {
	local dirs=() dir rc removed=0 failed=0

	case "$SCOPE" in
		user) dirs=("$USER_MAN_DIR") ;;
		system) dirs=("$SYSTEM_MAN_DIR" "$LEGACY_MAN_DIR") ;;
		*) dirs=("$USER_MAN_DIR" "$SYSTEM_MAN_DIR" "$LEGACY_MAN_DIR") ;;
	esac

	for dir in "${dirs[@]}"; do
		uninstall_manpages "$dir"
		rc=$?
		case $rc in
			0) removed=1 ;;
			2) failed=1 ;;
		esac
	done

	if ((failed)); then
		exit 1
	fi

	if ((!removed)); then
		warn "No installed man pages (${MANPAGES[*]}) found in: ${dirs[*]}"
	fi
	exit 0
}

# Main script entry
if ((UNINSTALL)); then
	run_uninstall
fi

# Offer the optional pages when running interactively (no --user/--system given)
if [[ -z "$SCOPE" ]] && ((!INSTALL_RMD)) && [[ -f "rmd.1" ]]; then
	banner
	read -rp "Optional fzf support — install the rmd man page? (y/N): " answer
	[[ "$answer" == [yY]* ]] && INSTALL_RMD=1
	printf '\n'
fi

# Collect the man pages to install that exist in the current directory
AVAILABLE_PAGES=()
PAGES_TO_INSTALL=("${CORE_PAGES[@]}")
((INSTALL_RMD)) && PAGES_TO_INSTALL+=("${OPTIONAL_PAGES[@]}")
for page in "${PAGES_TO_INSTALL[@]}"; do
	if [[ -f "$page" ]]; then
		AVAILABLE_PAGES+=("$page")
	else
		warn "Skipping $page: not found in the current directory."
	fi
done

if ((${#AVAILABLE_PAGES[@]} == 0)); then
	error "No man pages (${PAGES_TO_INSTALL[*]}) found in the current directory."
	exit 1
fi

# Prompt for an installation type unless --user or --system was given
if [[ -z "$SCOPE" ]]; then
	printf '%s\n' "${BOLD}Choose installation type of the man pages (${AVAILABLE_PAGES[*]}):${RESET}"
	echo "1) System-wide (requires sudo)"
	echo "2) User-specific (only for your account)"

	read -rp "Enter choice (1, 2, or anything else to quit): " choice

	case "$choice" in
		1) SCOPE="system" ;;
		2) SCOPE="user" ;;
		*)
			error "Invalid choice. Exiting."
			exit 1
			;;
	esac
fi

case "$SCOPE" in
	system) install_system ;;
	user) install_user ;;
esac
