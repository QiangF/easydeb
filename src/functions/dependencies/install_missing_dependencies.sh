#!/bin/bash
#
#   install_missing_dependencies.sh - function for installing missing build/check dependencies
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

[[ -n "$LIBEASYDEB_INSTALL_MISSING_DEPENDENCIES_SH" ]] && return
LIBEASYDEB_INSTALL_MISSING_DEPENDENCIES_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

install_missing_dependencies() {
    local prev_installed_packages
    local deb
    local args

    if [[ -n "${missing_build_deps[@]}" ]]; then

        if (( "${SYNCDEPS}" )); then

            # Get a list of currently installed packages.
            mapfile -t prev_installed_packages < <(dpkg-query -Wf '${Package}\n' | sort)

            msg "$(gettext "Installing missing build dependencies...")"
            if ! run_privileged /usr/bin/apt-get satisfy "${APTARGS[@]}" -- "${missing_build_deps[@]}"; then
                error "$(gettext "Failed to install missing build dependencies.")"
                exit "${E_INSTALL_DEPS_FAILED}"
            fi

            # Get the list of packages that were just installed.
            mapfile -t BUILDTIME_INSTALLED_BUILD_DEPS < <(comm -13 --nocheck-order <(printf '%s\n' "${prev_installed_packages[@]}") <(dpkg-query -Wf '${Package}\n' | sort))

        else

            error "$(gettext "The following build dependencies are missing:")"
            for dep in "${missing_build_deps[@]}"; do
                error2 "${dep}"
            done
            args=("${0}" "${CLI_ARGS[@]}" '-s')
            error "$(gettext "Try running '%s'.")" "${args[*]}"
            exit "${E_INSTALL_DEPS_FAILED}"

        fi
    fi

    unset missing_build_deps
}

readonly -f install_missing_dependencies

# vim: set syntax=bash ts=4 sw=4 expandtab:
