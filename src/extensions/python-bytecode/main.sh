#!/bin/bash
#
#   python-bytecode extension - Compile python bytecode on install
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

pre_deb=true

main() {

    if [[ "${EASYDEB_PRE_DEB:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi

    msg2 "$(gettext "Installing python bytecode scripts")"

    # install postinst"
    if [ -e "${pkgdir}/DEBIAN/postinst" ]; then
        cat "$EASYDEB_EXTENSION_PATH/postinst" | sed "s!@pkgname@!${pkgname}!" | tail -n +3 >> "${pkgdir}/DEBIAN/postinst"
    else
        cat "$EASYDEB_EXTENSION_PATH/postinst" | sed "s!@pkgname@!${pkgname}!" > "${pkgdir}/DEBIAN/postinst"
        chmod 755 "${pkgdir}/DEBIAN/postinst"
    fi
    # install prerm
    if [ -e "${pkgdir}/DEBIAN/prerm" ]; then
        cat "$EASYDEB_EXTENSION_PATH/prerm" | sed "s!@pkgname@!${pkgname}!" | tail -n +3 >> "${pkgdir}/DEBIAN/prerm"
    else
        cat "$EASYDEB_EXTENSION_PATH/prerm" | sed "s!@pkgname@!${pkgname}!" > "${pkgdir}/DEBIAN/prerm"
        chmod 755 "${pkgdir}/DEBIAN/prerm"
    fi
}

# vim: set sw=4 expandtab:
