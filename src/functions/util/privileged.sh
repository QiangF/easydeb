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

# Function to check if a command is on the allowlist for privileged execution.
is_allowed_command_privileged() {
    local to_check="$1"
    local resolved_path

    resolved_path=$(command -v "$to_check")
    if [[ -z "$resolved_path" ]]; then
        error "$(gettext "command '%s' not found")" "$to_check"
        return 1
    fi

    local allowed_commands=("/usr/bin/apt-get" "/usr/bin/apt-mark")
    for allowed in "${allowed_commands[@]}"; do
        if [[ "$resolved_path" == "$allowed" ]]; then
            return 0
        fi
    done

    error "$(gettext "command '%s' (%s) is not on the allowlist for privileged execution")" \
        "$(basename "$to_check")" "$resolved_path"
    error2 "$(gettext "allowed command paths are: %s")" "${allowed_commands[*]}"
    return 1
}

# Function to check if a tool is on the allowlist for privilege escalation.
is_allowed_tool_privileged() {
    local to_check="$1"
    local resolved_path

    resolved_path=$(command -v "$to_check")
    if [[ -z "$resolved_path" ]]; then
        warning "$(gettext "privilege escalation tool '%s' not found, falling back to sudo")" "$to_check"
        return 1
    fi

    if ! [ -x "$resolved_path" ]; then
        warning "$(gettext "privilege escalation tool '%s' is not executable, falling back to sudo")" "$resolved_path"
        return 1
    fi

    local allowed_tools=("/usr/bin/sudo" "/usr/bin/pkexec" "/usr/bin/doas")
    for allowed in "${allowed_tools[@]}"; do
        if [[ "$resolved_path" == "$allowed" ]]; then
            return 0
        fi
    done

    warning "$(gettext "privilege escalation tool '%s' is not on the allowlist, falling back to sudo")" \
        "$(basename "$to_check")"
    return 1
}

# Function to run a command with elevated privileges
# Usage: run_privileged "command" [args...]
run_privileged() {
    local ret

    # --- Auditing with logger ---
    if command -v logger >/dev/null 2>&1; then
        logger -p user.info "easydeb: attempting privileged execution of: $*"
    fi

    if (( $# == 0 )); then
        error "$(gettext "no command provided to '%s'")" "run_privileged"
        return 1
    fi

    # Check if the command is on the allowlist
    if ! is_allowed_command_privileged "$1"; then
        return 1
    fi

    local cmd_array=()

    # Try using APT_AUTH if configured and allowed
    if [[ -n "${APT_AUTH[0]:-}" ]]; then
        if is_allowed_tool_privileged "${APT_AUTH[0]}"; then
            cmd_array=("${APT_AUTH[@]}")
            if [[ -n "${PASS_ENV:-}" ]]; then
                cmd_array+=("${APT_AUTH_ENV[@]}")
            fi
            cmd_array+=("$@")
            # Don't fall back on failure for a user-configured tool
            execute_privileged "${cmd_array[@]}"
            ret=$?
            # no persist
            [[ ! -v APT_AUTH_NO_PERSIST ]] || "${APT_AUTH[@]}" "${APT_AUTH_NO_PERSIST[@]}" > /dev/null 2>&1

            return $ret
        fi
    fi

    # Fall back to sudo if available and allowed
    if is_allowed_tool_privileged "/usr/bin/sudo"; then
        cmd_array=("/usr/bin/sudo")
        if [[ -n "${PASS_ENV:-}" ]]; then
            cmd_array+=("-E")
        fi
        cmd_array+=("$@")
        execute_privileged "${cmd_array[@]}"
        ret=$?

        # no persist
        [[ ! -v APT_AUTH_NO_PERSIST ]] || /usr/bin/sudo -k > /dev/null 2>&1

        return $ret
    fi

    error "$(gettext "no privilege escalation method available (tried: %s and %s)")" \
        "${APT_AUTH[0]:-none}" "sudo"
    if command -v logger >/dev/null 2>&1; then
        logger -p user.error "easydeb: failed privileged execution: no escalation method found for '$*'"
    fi
    return 1
}

# Internal function to handle the actual execution and logging.
# Arguments are the full command array to be executed.
execute_privileged() {
    warning2 "$*"
    "$@"
    local exit_code=$?

    if command -v logger >/dev/null 2>&1; then
        logger -p user.info "easydeb: privileged execution of '$*' finished with exit code $exit_code"
    fi

    return $exit_code
}

# Function to handle --pass-env flag
# Usage: handle_pass_env
handle_pass_env() {
    PASS_ENV=1
}

# Make functions read-only as a security measure
readonly -f is_allowed_command_privileged
readonly -f is_allowed_tool_privileged
readonly -f run_privileged
readonly -f execute_privileged
readonly -f handle_pass_env
