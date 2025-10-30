post_package=true

main() {
    local manpage
    local manpages

    if [[ "${EASYDEB_POST_PACKAGE:+x}" != 'x' ]]; then
        error2 "Don't call '${EASYDEB_EXTENSION_NAME}' from the DEBBUILD."
        exit 1
    fi
    
    if ! [[ -d "${pkgdir}/usr/share/man" ]]; then
        return 0
    fi

    mapfile -t man_pages < <(find "${pkgdir}/usr/share/man" -type f ! -name '*.gz')

    if [[ "${#man_pages[@]}" -gt 0 ]]; then
        msg2 "Compressing man pages..."

        for manpage in "${man_pages[@]}"; do
            if [[ "${manpage##*.}" != "gz" ]]; then
                if ! gzip -9n "${manpage}"; then
                    warning "Failed to compress man page: ${manpage}"
                fi
            fi
        done
    fi
}

# vim: set sw=4 expandtab:
