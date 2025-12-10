#!/bin/bash
#
#   maintainer_scripts.sh - Check the maintainer scripts files exist.
#
#   Copyright (c) 2025 easydeb Development Team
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
#

[[ -n "$LIBEASYDEB_LINT_MAINTAINER_SCRIPTS_SH" ]] && return
LIBEASYDEB_LINT_MAINTAINER_SCRIPTS_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/util/message.sh"
source "$LIBRARY/util/debbuild.sh"
source "$LIBRARY/util/schema.sh"
source "$LIBRARY/lint_debbuild/util.sh"

lint_debbuild_functions+=('lint_maintainer_scripts')


lint_maintainer_scripts() {
    local script script_list pkg file

    # Collect global maintainer scripts
    for script in "${debbuild_maintainer_scripts[@]}"; do
        if [[ -n "${!script}" ]]; then
            script_list+=("${!script}")
        fi
    done

    # Collect package-specific maintainer scripts
    for pkg in "${pkgname[@]}"; do
        for script in "${debbuild_maintainer_scripts[@]}"; do
            extract_function_variable "package_$pkg" "${script}" 0 file
            script_list+=("$file")
        done
    done

    # Process collected scripts
    for script in "${script_list[@]}"; do
        # Skip empty or non-existent files
        if [[ -n "$script" && ! -f "$script" ]]; then
            warning "$(gettext "Maintainer script not found: %s")" "$script"
        fi
    done
}
