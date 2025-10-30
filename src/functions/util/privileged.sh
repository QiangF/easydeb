#!/bin/bash
#
# privileged.sh - Centralized privileged command execution
#
#   Copyright (c) 2025 EasyDeb Team
#
#   This program is free software; you can redistribute it and/or modify
#   it under the terms of the GNU General Public License as published by
#   the Free Software Foundation; either version 2 of the License, or
#   (at your option) any later version.
#
#   This program is distributed in the hope that it will be useful,
#   but WITHOUT ANY WARRANTY; without even the implied warranty of
#   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#   GNU General Public License for more details.
#
#   You should have received a copy of the GNU General Public License
#   along with this program.  If not, see <http://www.gnu.org/licenses/>.

[[ -n "$LIBEASYDEB_UTIL_PRIVILEGED_SH" ]] && return
LIBEASYDEB_UTIL_PRIVILEGED_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/util/message.sh"

# Function to run a command with elevated privileges
# Usage: run_privileged "command" [args...]
run_privileged()
{
    if (( $# == 0 )); then
        error "No command provided to run_privileged"
        return 1
    fi

    # Try using APT_AUTH if configured
    if [[ -n "${APT_AUTH[0]:-}" ]]; then
        local privilege_cmd=("${APT_AUTH[@]}")
        
        # Add arguments from APT_AUTH_ENV if --pass-env was called
        if [[ -n "${PASS_ENV:-}" ]]; then
            privilege_cmd+=("${APT_AUTH_ENV[@]}")
        fi

        # Add the actual command and its arguments
        privilege_cmd+=("$@")

        # Only check if the command exists and is executable
        if ! command -v "${APT_AUTH[0]}" >/dev/null 2>&1; then
            warning "Command '${APT_AUTH[0]}' not found, falling back to sudo"
        elif ! [ -x "$(command -v "${APT_AUTH[0]}")" ]; then
            warning "Command '${APT_AUTH[0]}' is not executable, falling back to sudo"
        else
            # Execute the command and return its status, don't fall back on failure
            "${privilege_cmd[@]}"
            return $?
        fi
    fi

    # Fall back to sudo if APT_AUTH is not set, not found, or failed
    if command -v sudo >/dev/null 2>&1; then
        local sudo_cmd=(sudo)
        [[ -n "${PASS_ENV:-}" ]] && sudo_cmd+=(-E)
        "${sudo_cmd[@]}" "$@"
        return $?
    fi

    error "No privilege escalation method available (tried: ${APT_AUTH[0]:-none} and sudo)"
    return 1
}

# Function to handle --pass-env flag
# Usage: handle_pass_env
handle_pass_env() {
    PASS_ENV=1
}

# Function to check if we can run privileged commands
# Returns 0 if we can, 1 otherwise
can_run_privileged() {
    # Check if the first element of APT_AUTH is executable
    if [[ -n "${APT_AUTH[0]:-}" ]] && command -v "${APT_AUTH[0]}" >/dev/null 2>&1; then
        return 0
    fi
    return 1
}
