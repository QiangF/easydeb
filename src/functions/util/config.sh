#!/bin/bash
#
#   config.sh - functions for handling easydeb config files
#
#   Copyright (c) 2006-2021 Pacman Development Team <pacman-dev@archlinux.org>
#   Copyright (c) 2002-2006 by Judd Vinet <jvinet@zeroflux.org>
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

[[ -n "$LIBEASYDEB_UTIL_CONFIG_SH" ]] && return
LIBEASYDEB_UTIL_CONFIG_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/util/error.sh"
source "$LIBRARY/util/message.sh"
source "$LIBRARY/util/util.sh"

# correctly source easydeb.conf, respecting user precedence and the system conf
source_easydeb_config() {
	# $1: override system config file

	local EASYDEB_CONF=${1:-${EASYDEB_CONF}}

	# Source the config file; fail if it is not found
	if [[ -r $EASYDEB_CONF ]]; then
		source_safe "$EASYDEB_CONF"
	else
		error "$(gettext "%s not found.")" "$EASYDEB_CONF"
		plainerr "$(gettext "Aborting...")"
		exit "$E_CONFIG_ERROR"
	fi

	# Source user-specific easydeb.conf overrides, but only if no override config
	# file was specified
	XDG_EASYDEB_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/easydeb"
	if [[ $EASYDEB_CONF = "/etc/easydeb.conf" ]]; then
		if [[ -r $XDG_EASYDEB_DIR/easydeb.conf ]]; then
			source_safe "$XDG_EASYDEB_DIR/easydeb.conf"
		fi
	fi
}

# load easydeb.conf by sourcing the configuration files, and preserving
# existing environment settings
load_easydeb_config() {
	# $1: override system config file

	local EASYDEB_CONF=${1:-${EASYDEB_CONF:-/etc/easydeb.conf}}

	# preserve environment variables to override easydeb.conf
	local restore_envvars
	restore_envvars=$(
		for var in PKGDEST SRCDEST SRCPKGDEST LOGDEST BUILDDIR PKGEXT SRCEXT GPGKEY PACKAGER CARCH; do
			# the output of 'declare -p' results in locally scoped values when used within a function
			[[ -v $var ]] && printf '%s=%s\n' "$var" "${!var@Q}"
		done
	)

	source_easydeb_config "$EASYDEB_CONF"

	eval "$restore_envvars"
	
	# Make APT_AUTH vars read-only to prevent overrides
	[[ ! -v APT_AUTH ]] || readonly APT_AUTH
	[[ ! -v APT_AUTH_ENV ]] || readonly APT_AUTH_ENV
	[[ ! -v APT_AUTH_NO_PERSIST ]] || readonly APT_AUTH_NO_PERSIST
}
