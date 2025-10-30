#!/bin/bash
#
#   builddepends.sh - Check the 'builddepends' array conforms to requirements.
#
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

[[ -n "$LIBEASYDEB_LINT_DEBBUILD_MAKEDEPENDS_SH" ]] && return
LIBEASYDEB_LINT_DEBBUILD_MAKEDEPENDS_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/lint_debbuild/fullpkgver.sh"
source "$LIBRARY/lint_debbuild/pkgname.sh"
source "$LIBRARY/util/message.sh"
source "$LIBRARY/util/debbuild.sh"


lint_debbuild_functions+=('lint_builddepends')


lint_builddepends() {
	lint_deps 'makedepends' '' || return 1
	lint_deps 'builddepends' '' || return 1
}
