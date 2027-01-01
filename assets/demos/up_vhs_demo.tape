#                    _                _
# _   _ _ __  __   _| |__  ___     __| | ___ _ __ ___   ___
#| | | | '_ \ \ \ / / '_ \/ __|   / _` |/ _ \ '_ ` _ \ / _ \
#| |_| | |_) | \ V /| | | \__ \  | (_| |  __/ | | | | | (_) |
# \__,_| .__/___\_/ |_| |_|___/___\__,_|\___|_| |_| |_|\___/
#      |_| |_____|           |_____| _
#                                   | |_ __ _ _ __   ___
# Programmatic animated terminal    | __/ _` | '_ \ / _ \
# GIF generator courtesy of `vhs`   | || (_| | |_) |  __/
# by charmbracelet.                (_)__\__,_| .__/ \___|
#                                            |_|
# REF: https://github.com/charmbracelet/vhs
#
# Copyright © 2026 LittleWalter
# SPDX-License-Identifier: MIT
# Source: https://github.com/LittleWalter/up

# Where should we write the GIF?
Output up_vhs_demo_animation.gif

# Set up a 1920x1080 (FHD) terminal with 32px font.
Set FontFamily "JetBrainsMonoNL Nerd Font"
Set FontSize 20
Set Width 1280
Set Height 1080
Set WindowBar Colorful
Set TypingSpeed 60ms
Set Theme "Catppuccin Mocha"
Set Margin 10
Set MarginFill "#CBA6F7"
Set Padding 10
Set BorderRadius 15
Set PlaybackSpeed 1.0

Hide
# Use a throwaway history log so recording never touches your real one.
# These must come BEFORE `source`, which reads them.
Type "export _UP_ENABLE_HIST=true _UP_NO_PAGER=true"
Enter
Type "export _UP_HISTFILE=$(mktemp)"
Enter
# TIP: Change this path, if necessary
Type "cd ~/Developer/shell/up"
Enter
Type "source ./up.bash"
Enter
Type "source ./up_completion.bash"
Enter
# Seed a few history entries for `ph`
Type "up_passthru cd ~/.config_repo"
Enter
Type "up_passthru cd ~/.config_repo/zsh"
Enter
# TIP: Change this path, if necessary
Type "up_passthru cd /Volumes/WD_SSD_1TB/Pictures/wallpapers/apple"
Enter
Type "clear"
Enter
Sleep 1s
Show

Type "# Jump `up` the directory tree with ease!"
Sleep 1s
Enter
Type "pwd"
Enter
Sleep 1500ms

Type "# Tab-complete an ancestor directory name"
Enter
Type "up "
Tab@500ms 2
Sleep 1s
Type "Pic"
Sleep 1s
Tab
Sleep 1s
Enter
Sleep 2s

Type "cd -"
Enter
Sleep 1s

Type "up 2  # or jump by index"
Sleep 1s
Enter
Sleep 2s

Type "pwd"
Enter
Sleep 1500ms

Type "cd -"
Enter
Sleep 1s

Type "up -iv ssd  # jump by regex (ignore case) w/ verbosity"
Sleep 1s
Enter
Sleep 3s

Type "up -  # same as `cd -` (OLDPWD)"
Sleep 1s
Enter
Sleep 1s

Type "up -fv  # pick an ancestor w/ fzf"
Sleep 1s
Enter
Sleep 2s
Down
Sleep 2s
Ctrl+j
Sleep 2s
Ctrl+j
Sleep 2s
Ctrl+j
Sleep 2s
Ctrl+j
Sleep 4s
Ctrl+l
Sleep 4s
Ctrl+i
Sleep 4s
Ctrl+t
Sleep 4s
Enter
Sleep 2s

Type "up -l  # list all path history, if enabled"
Sleep 1s
Enter
Sleep 2s

Type "ph -v  # jump through your path history"
Sleep 1s
Enter
Sleep 2s

Type@200ms "zsh"
Sleep 1s
Enter
Sleep 2s

Type "# Use the `up_passthru` helper to capture all path changes"
Enter
Sleep 1s

Type "clear"
Enter
Sleep 1s

Type "up_passthru --help
Enter
Sleep 10s
