#!/bin/bash
#
#   rm-local extension - Remove /usr/local folder from tree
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

post_package=true

main() {

    if [[ "${EASYDEB_POST_PACKAGE:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi

    msg2 "$(gettext "Removing local folder from path...")"
    mv "$pkgdir/usr/local/"* "$pkgdir/usr/"
    rmdir "$pkgdir/usr/local"
}

# vim: set sw=4 expandtab:
