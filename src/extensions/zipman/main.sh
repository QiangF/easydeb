post_package=true

main() {
    local manpage
    local manpages

    if [[ "${EASYDEB_POST_PACKAGE:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi

    if ! [[ -d "${pkgdir}/usr/share/man" ]]; then
        return 0
    fi

    mapfile -t man_pages < <(find "${pkgdir}/usr/share/man" -type f ! -name '*.gz')

    if [[ "${#man_pages[@]}" -gt 0 ]]; then
        msg2 "$(gettext "Compressing man pages...")"

        for manpage in "${man_pages[@]}"; do
            gzip -9n "${manpage}" || warning "$(gettext "Failed to compress man page: %s")" "${manpage}"
        done
    fi
}

# vim: set sw=4 expandtab:
