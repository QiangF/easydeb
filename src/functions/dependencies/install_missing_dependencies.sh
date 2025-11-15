install_missing_dependencies() {
    if [[ "${#missing_dependencies}" == "0" && "${#missing_build_dependencies}" == "0" ]]; then
        return 0
    fi

    msg2 "$(gettext "Installing required build dependencies...")"

    if ! run_privileged /usr/bin/apt-get satisfy "${APTARGS[@]}" -- "${missing_dependencies[@]}" "${missing_build_dependencies[@]}"; then
        error "$(gettext "There was an error installing build dependencies.")"
        return 1
    fi

    if ! run_privileged /usr/bin/apt-mark auto -- "${missing_dependencies_no_relations[@]}" "${missing_build_dependencies_no_relations[@]}" 1> /dev/null; then
        error "$(gettext "There was an error marking installed build dependencies as automatically installed.")"
        error "$(gettext "You may need to mark the following packages as automatically installed via '%s':")" "apt-mark auto"

        for i in "${missing_dependencies_no_relations[@]}" "${missing_build_dependencies_no_relations[@]}"; do
            msg2 "${i}"
        done

        return 1
    fi
}

# vim: set syntax=bash ts=4 sw=4 expandtab:
