#!/bin/bash
#
#   rm-staticlibs - Remove static library files (*.a) from the package
#
#   Copyright (c) 2013-2024 Pacman Development Team <pacman-dev@archlinux.org>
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

post_package=true

main() {

    if [[ "${EASYDEB_PRE_BUILD:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi
    msg2 "$(gettext "Removing static library files...")"
        local l
        while IFS= read -rd '' l; do
            if [[ -f "${l%.a}.so" || -h "${l%.a}.so" ]]; then
                rm "$l"
            fi
            done < <(find . ! -type d -name "*.a" -print0)
}

# vim: set sw=4 expandtab:
