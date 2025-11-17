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
