#!/bin/bash
#
#   install_package.sh - function for installing built packages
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

[[ -n "$LIBEASYDEB_INSTALL_PACKAGE_SH" ]] && return
LIBEASYDEB_INSTALL_PACKAGE_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

install_package() {
    (( ! INSTALL )) && return 0

    if (( ! SPLITPKG )); then
        msg "$(gettext "Installing package %s...")" "$pkgname"
    else
        msg "$(gettext "Installing %s package group...")" "$pkgbase"
    fi

    local fullver pkgarch pkg pkglist

    for pkg in "${pkgname[@]}"; do
        fullver=$(NOEPOCH=1 get_full_version)
        pkgarch=$(get_pkg_arch "$pkg")
        pkglist+=("${PKGDEST}/${pkg}_${fullver}_${pkgarch}.deb")
    done

    if ! run_privileged /usr/bin/apt-get install --reinstall "${APTARGS[@]}" -- "${pkglist[@]}"; then
        warning "$(gettext "Failed to install built package(s).")"
        return "$E_INSTALL_FAILED"
    fi

    # TODO delete me and rm apt-mark from allowed commands in util/privileged.sh
    # bug mitigation, --mark-auto ingnored when reinstalling
    # https://bugs.debian.org/973260
    # fixed in apt 3.1.9 in 2025-10
    # https://salsa.debian.org/apt-team/apt/-/commit/f17371c879bd4eedb0fee56ded4bc8a9b766c8e3
    # if aptargs contains --mark-auto and if apt < 3.1.9
    if [[ "${APTARGS[*]}" =~ "--mark-auto" ]] && [[ "$(echo -e "$(apt --version | cut -d ' ' -f 2)\n3.1.8" | sort -V | tail -n1)" == "3.1.8" ]]; then
        msg "$(gettext "Bug workaround, marking built package(s) as automatically installed...")" "${pkgbase}"

        if ! run_privileged /usr/bin/apt-mark auto "${pkgname[@]}"; then
             warning "$(gettext "Failed to mark built package(s) as automatically installed.")"
        fi
    fi
}

readonly -f install_package
