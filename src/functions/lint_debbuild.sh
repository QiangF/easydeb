#!/bin/bash
#
#   lint_debbuild.sh - functions for detecting DEBBUILD errors
#
#   Copyright (c) 2015-2021 Pacman Development Team <pacman-dev@archlinux.org>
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

[[ -n "$LIBEASYDEB_LINT_DEBBUILD_SH" ]] && return
LIBEASYDEB_LINT_DEBBUILD_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/util/message.sh"


declare -a lint_debbuild_functions

for lib in "$LIBRARY/lint_debbuild/"*.sh; do
	source "$lib"
done

readonly -a lint_debbuild_functions


lint_debbuild() {
	local output func_ret ret=0
	msg "$(gettext "Checking %s")" "DEBBUILD"
	echo -n "."
	for func in "${lint_debbuild_functions[@]}"; do
		# Store output to prevent it from being mixed with progress dots
		output=$($func 2>&1)
		func_ret=$?
		# If there was output, print it on a new line
		if [[ -n "$output" ]]; then
			echo -e "\n$output"
		fi
		# Set return status if the function failed
		if (( func_ret != 0 )); then
			ret=1
		fi
		echo -n "."
	done

	echo "."

	return $ret
}
