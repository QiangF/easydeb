#!/bin/bash
#
#   buildflags extension - A set of buildflag functions
#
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

pre_build=true

main() {

    if [[ "${EASYDEB_PRE_BUILD:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi
}

buildflags-clear(){
    # Clear user-specified buildflags
    unset CPPFLAGS CFLAGS DEBUG_CFLAGS CXXFLAGS DEBUG_CXXFLAGS LDFLAGS RUSTFLAGS DEBUG_RUSTFLAGS
}

buildflags-clear-makeflags(){
    # Clear user-specified makeflags
    unset MAKEFLAGS
}

buildflags-lto(){
    #  Specify flags for building a package with link-time optimisation
    CFLAGS+=" -flto"
    CXXFLAGS+=" -flto"
}

buildflags-debug(){
    # Specify flags for building a package with debugging symbols
    DEBUG_CFLAGS+=" -fdebug-prefix-map=$srcdir=${DBGSRCDIR:-/usr/src/debug}"
    DEBUG_CXXFLAGS+=" -fdebug-prefix-map=$srcdir=${DBGSRCDIR:-/usr/src/debug}"
    DEBUG_RUSTFLAGS+=" --remap-path-prefix=$srcdir=${DBGSRCDIR:-/usr/src/debug}"
    CFLAGS+=" $DEBUG_CFLAGS"
    CXXFLAGS+=" $DEBUG_CXXFLAGS"
    RUSTFLAGS+=" $DEBUG_RUSTFLAGS"
}

# vim: set sw=4 expandtab:
