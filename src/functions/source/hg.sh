#!/bin/bash
#
#   hg.sh - function for handling the download and "extraction" of Mercurial sources
#
#   Copyright (c) 2025 EasyDeb Maintainers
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

[[ -n "$LIBEASYDEB_SOURCE_HG_SH" ]] && return
LIBEASYDEB_SOURCE_HG_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source "$LIBRARY/util/message.sh"
source "$LIBRARY/util/debbuild.sh"

download_hg() {
	# abort early if parent says not to fetch
	if declare -p get_vcs > /dev/null 2>&1; then
		(( get_vcs )) || return
	fi

	local netfile=$1

	local dir=$(get_filepath "$netfile")
	[[ -z "$dir" ]] && dir="$SRCDEST/$(get_filename "$netfile")"

	local repo=$(get_filename "$netfile")

	local url=$(get_url "$netfile")
	url=${url#hg+}
	url=${url%%#*}
	url=${url%%\?*}
	local fragment=$(get_uri_fragment "$netfile")

	[[ -d "$dir" ]] && pushd "$dir" >/dev/null

	# Handle existing repo
	if [[ -d "$dir/.hg" ]]; then
		if (( ! HOLDVER )); then
			msg2 "Updating mercurial $repo repo..."
			if ! hg pull; then
				error "Failure while updating mercurial $repo repo"
				plainerr "Aborting..."
				return 1
			fi
			if [[ -n $fragment ]]; then
				msg2 "Updating working copy of mercurial $repo repo..."
				if ! hg update -r "$fragment"; then
					error "Failure while creating working copy of mercurial $repo repo"
					plainerr "Aborting..."
					return 1
				fi
			fi
		fi
	else
		msg2 "Cloning mercurial $repo repo..."
		if ! hg clone "$url" "$dir"; then
			error "Failure while downloading mercurial $repo repo"
			plainerr "Aborting..."
			return 1
		fi

		if [[ -n $fragment ]]; then
			cd_safe "$dir"
			msg2 "Creating working copy of mercurial $repo repo..."
			if ! hg update -r "$fragment"; then
				error "Failure while creating working copy of mercurial $repo repo"
				plainerr "Aborting..."
				return 1
			fi
		fi
	fi

	[[ -d "$dir" ]] && popd >/dev/null
}

extract_hg() {
	# Set reasonable defaults for an HG checkout
	if [[ -z $1 ]]; then
		warning "Cannot extract an HG archive without a destination directory."
		return 1
	fi

	local netfile=$2
	local dir=$(get_filepath "$netfile")
	[[ -z "$dir" ]] && dir="$SRCDEST/$(get_filename "$netfile")"

	if [[ ! -d "$dir" ]]; then
		error "No valid working copy of mercurial $(get_filename "$netfile") repo"
		plainerr "Aborting..."
		return 1
	fi

	msg2 "Creating working copy of mercurial $(get_filename "$netfile") repo..."
	cp -a "$dir" "$1" || return 1

	# It's an SVN working copy, possibly re-using the existing copy
	if [[ -d "$1/.hg" ]]; then
		pushd "$1" >/dev/null
		hg update --clean
		popd >/dev/null
	fi
}
