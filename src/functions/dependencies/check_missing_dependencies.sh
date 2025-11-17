#!/bin/bash
#
#   check_missing_dependencies.sh - function for checking missing build/check dependencies
#
#   Copyright (c) 2025 easydeb Development Team
#   Copyright (c) 2014-2021 Pacman Development Team <pacman-dev@archlinux.org>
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

[[ -n "$LIBEASYDEB_CHECK_MISSING_DEPENDENCIES_SH" ]] && return
LIBEASYDEB_CHECK_MISSING_DEPENDENCIES_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

check_missing_dependencies() {
    local tmpdepends

    msg "$(gettext "Checking for missing build dependencies...")"

    if (( NOCHECK == 0 )); then
        # FIXME the tests always fail because of the subshell
        # Check both builddepends and checkdepends when --no-check is not used
        if ! tmpdepends="$(TEXTDOMAINDIR="${TEXTDOMAINDIR}" NOCOLOR="${NOCOLOR}" python3 "${LIBRARY}/dependencies/missing_apt_dependencies.py" "${builddepends[@]}" "${checkdepends[@]}")" ; then
            error "$(gettext "Failed to check missing build dependencies.")"
            exit "${E_INSTALL_DEPS_FAILED}"
        else
            mapfile -t missing_build_deps <<< "$tmpdepends"
        fi
    else
        # Check only builddepends when --no-check is used
        if ! tmpdepends="$(TEXTDOMAINDIR="${TEXTDOMAINDIR}" NOCOLOR="${NOCOLOR}" python3 "${LIBRARY}/dependencies/missing_apt_dependencies.py" "${builddepends[@]}")" ; then
            error "$(gettext "Failed to check missing build dependencies.")"
            exit "${E_INSTALL_DEPS_FAILED}"
        else
            mapfile -t missing_build_deps <<< "$tmpdepends"
        fi
    fi
}

# vim: set syntax=bash ts=4 sw=4 expandtab:
