#!/bin/bash
#
#   deprecated.sh - Warn for deprecated variables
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

[[ -n "$LIBEASYDEB_LINT_DEPRECATED_SH" ]] && return
LIBEASYDEB_LINT_DEPRECATED_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/util/message.sh"
source "$LIBRARY/util/debbuild.sh"
source "$LIBRARY/util/schema.sh"

lint_debbuild_functions+=('lint_deprecated')

lint_deprecated() {
    local i

    for i in "${debbuild_schema_deprecated[@]}"; do
        if declare -p "$i" > /dev/null 2>&1; then
            warning "$(gettext "%s is deprecated, don't use.")" "$i"
        fi
    done

    if in_array "any" "${arch[@]}"; then
        warning "$(gettext "%s is deprecated, don't use.")" "any"
    fi
}



