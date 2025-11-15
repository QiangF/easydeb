remove_installed_dependencies() {
    if [[ "${#missing_build_dependencies_no_relations[@]}" == "0" ]]; then
        return 0
    fi

    msg "$(gettext "Removing installed build dependencies...")"

    if ! run_privileged /usr/bin/apt-get purge "${APTARGS[@]}" -- "${missing_build_dependencies_no_relations[@]}"; then
        error "$(gettext "There was an error removing build dependencies.")"
        exit 1
    fi
    msg "$(gettext "Done.")"
}

# vim: set syntax=bash ts=4 sw=4 expandtab:
