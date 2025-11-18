#!/bin/bash
#
#   strip extension - Strip binaries
#
#   Copyright (c) 2025 easydeb Development Team
#   Copyright (c) 2011-2021 Pacman Development Team <pacman-dev@archlinux.org>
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
    local file_iter
    local files
    local strip_flags

    if [[ "${EASYDEB_POST_PACKAGE:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi

    msg2 "$(gettext "Stripping debug symbols...")"
    mapfile -t files < <(find "${pkgdir}" -type f)

    for file_iter in "${files[@]}"; do
        strip_flags=""

        # Handle archives first, since readelf doesn't
        if file -b "${file_iter}" | grep -q 'current ar archive'; then
            strip_flags="${STRIP_STATIC}"
        else
            # Not an archive, so try readelf for ELF files
            case "$(LC_ALL=C readelf -h "${file_iter}" 2>/dev/null)" in
                *'Type:'*'DYN (Shared object file)'*)
                    strip_flags="${STRIP_SHARED}"
                    ;;
                *'Type:'*'DYN (Position-Independent Executable file)'*)
                    strip_flags="${STRIP_SHARED}"
                    ;;
                *'Type:'*'EXEC (Executable file)'*)
                    if [[ "$(readelf -x .dynamic "${file_iter}" 2>/dev/null)" ]]; then
                        strip_flags="${STRIP_BINARIES}"
                    else
                        strip_flags="${STRIP_STATIC}"
                    fi
                    ;;
                *'Type:'*'REL (Relocatable file)'*)
                    if [[ "${file_iter}" == *'.ko' || "${file_iter}" == *'.o' ]]; then
                        strip_flags="${STRIP_SHARED}"
                    fi
                    ;;
            esac
        fi

        if [[ -n "${strip_flags}" ]]; then
            strip ${strip_flags} "${file_iter}" || warning "$(gettext "Failed to strip %s")" "${file_iter}"
        fi
    done
}

# vim: set sw=4 expandtab:
