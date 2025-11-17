#!/bin/bash
#
#   remove_installed_dependencies.sh - function for removing new installed build/check dependencies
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

[[ -n "$LIBEASYDEB_REMOVE_INSTALLED_DEPENDENCIES_SH" ]] && return
LIBEASYDEB_REMOVE_INSTALLED_DEPENDENCIES_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}


remove_installed_dependencies() {

    if (( "${RMDEPS}" )); then
        if [[ "${#BUILDTIME_INSTALLED_BUILD_DEPS[@]}" -gt 0 ]]; then
            msg "$(gettext "Removing build dependencies installed for this build...")"
            if ! run_privileged /usr/bin/apt-get remove "${APTARGS[@]}" -- "${BUILDTIME_INSTALLED_BUILD_DEPS[@]}"; then
                error "$(gettext "Failed to remove build dependencies.")"
                exit "${E_REMOVE_DEPS_FAILED}"
            fi
        fi
    fi
}

readonly -f remove_installed_dependencies

# vim: set syntax=bash ts=4 sw=4 expandtab:
