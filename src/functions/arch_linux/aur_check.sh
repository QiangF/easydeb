#!/bin/bash
#
#   srcinfo.sh - Needed for registering an AUR account
#
#   Copyright (c) 2020-2023 makedeb Development Team
#   Copyright (c) 2025 easydeb Development Team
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

[[ -n "$LIBEASYDEB_AUR_CHECK_SH" ]] && return
LIBEASYDEB_AUR_CHECK_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

aur_check() {
        # getting versions and year
        local year
	year="$(curl -sL --retry 3 --retry-delay 3 https://archlinux.org/packages/core/x86_64/pacman/ | grep "dateCreated" | sed 's/.*content="//;s/-.*//')"
        local meson
	meson="$(curl -sL --retry 3 --retry-delay 3 https://gitlab.archlinux.org/pacman/pacman/-/raw/master/meson.build)"
        local pacman_version
	pacman_version="$(echo "${meson}" | grep -m 1 "version :" | cut -d \' -f 2)"
        local alpm_version
	alpm_version="$(echo "${meson}" | grep -m 1 libalpm_version | cut -d \' -f 2)"

        printf "
 .--.                  Pacman v%s - libalpm v%s
/ _.-' .-.  .-.  .-.   Copyright (C) 2006-%s Pacman Development Team
\  '-. '-'  '-'  '-'   Copyright (C) 2002-2006 Judd Vinet
 '--'
                       This program may be freely redistributed under
                       the terms of the GNU General Public License.

" "${pacman_version}" "${alpm_version}" "${year}"
}
