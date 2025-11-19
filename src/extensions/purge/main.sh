#!/bin/bash
#
#   purge - Remove unwanted files from the package
#
#   Copyright (c) 2008-2024 Pacman Development Team <pacman-dev@archlinux.org>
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

post-package=true

main() {

    if [[ "${EASYDEB_PRE_BUILD:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi


    if [[ -n ${PURGE_TARGETS[*]} ]]; then
        msg2 "$(gettext "Purging unwanted files...")"
        local pt
        for pt in "${PURGE_TARGETS[@]}"; do
            if [[ ${pt} = "${pt//\/}" ]]; then
                find . ! -type d -name "${pt}" -exec rm -f -- '{}' +
            else
                rm -f ${pt}
            fi
        done
    fi

}

# vim: set sw=4 expandtab:
