post_package=true

main() {
    local man_dir
    local manpage
    local man_pages
    local path
    local -a search_paths

    if [[ "${EASYDEB_POST_PACKAGE:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi

    if [[ ${#MAN_DIRS[@]} -eq 0 ]]; then
        warning "$(gettext "Aborting ZIPMAN, MAN_DIRS empty")"
    fi

    shopt -s nullglob
    for man_dir in "${MAN_DIRS[@]}"; do
        # expand glob and add to search_paths if directory exists
        for path in ${pkgdir}/${man_dir}; do
            if [[ -d "${path}" ]]; then
                search_paths+=("${path}")
            fi
        done
    done
    shopt -u nullglob

    if [[ ${#search_paths[@]} -eq 0 ]]; then
        return 0
    fi

    mapfile -t man_pages < <(find "${search_paths[@]}" -type f ! -name '*.gz')

    if [[ "${#man_pages[@]}" -gt 0 ]]; then
        msg2 "$(gettext "Compressing man pages...")"

        for manpage in "${man_pages[@]}"; do
            gzip -9n "${manpage}" || warning "$(gettext "Failed to compress man page: %s")" "${manpage}"
        done
    fi
}

# vim: set sw=4 expandtab:
