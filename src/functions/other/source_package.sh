#!/bin/bash
#
#   source_package.sh - functions for building source packages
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

[[ -n "$LIBEASYDEB_SOURCE_PACKAGE_SH" ]] && return
LIBEASYDEB_SOURCE_PACKAGE_SH=1

LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

source_checksums(){

    local checksumcommand="$1"
    local source_package_files
    local checksums
    local file
    local netfile

    [ all_sources != '' ] && source_package_files=("${all_sources[@]}")
    source_package_files+=("$debian_archive")

        for netfile in "${source_package_files[@]}"; do
            file="$(get_filename "$netfile")"

            [ -d "$file" ] && continue

            checksums+="\n $($checksumcommand "$file" | cut -d ' ' -f 1) $(du -b "$file" | cut -d$'\t' -f 1) $file"
        done

    echo -e "${checksums}"
}

source_debian_archive() {

    local exclude=("--exclude=\"src\"" "--exclude=\"pkg\"")
    local netfile
    local file

    for netfile in "${all_sources[@]}"; do
        file=$(get_filename "$netfile")
        exclude+=("--exclude=\"$file\"")
    done

    msg "$(gettext "Making debian archive: %s")" "${debian_archive}"
    bsdtar --exclude="$debian_archive" "${exclude[@]}" -Jcf "$debian_archive" .
}

write_dsc() {
    write_control_pair "Generated-by" "easydeb"
#    write_control_pair "Format" "3.0 (quilt)"
#    write_control_pair "Format" "3.0 (custom)"
    write_control_pair "Format" "3.0 (easydeb)"
    write_control_pair "Source" "${pkgbase}"
    write_control_pair "Binary" "${pkgname[@]}"
    write_control_pair "Architecture" "${arch[@]}"
    write_control_pair "Version" "${basever}"
    write_control_pair "Maintainer" "${maintainer}"
    write_control_pair "Uploaders"
    write_control_pair "Homepage" "${url}"
    write_control_pair "Standards-Version"
    write_control_pair "Vcs-Browser"
    write_control_pair "Vcs-Git"
    write_control_pair "Build-Depends" "${builddepends[@]}"
    write_control_pair "Build-Depends-Indep"
    write_control_pair "Package-List"
    write_control_pair "Checksums-Sha1" "$(source_checksums sha1sum)"
    write_control_pair "Checksums-Sha256" "$(source_checksums sha256sum)"
    write_control_pair "Files" "$(source_checksums md5sum)"
}
