# FIXME mv from main
check_missing_dependencies() {
    declare -g missing_dependencies=() \
               missing_build_dependencies=() \
               missing_dependencies_no_relations=() \
               missing_build_dependencies_no_relations=()

    # Get list of missing dependencies.
    if ! tmpdepends="$(NOCOLOR="${NOCOLOR}" python3 "${LIBRARY}/dependencies/missing_apt_dependencies.py" "${predepends[@]}" "${depends[@]}")" ; then
        error "$(gettext "Failed to check missing build dependencies.")"
        exit "${E_INSTALL_DEPS_FAILED}"
    else
        mapfile -t missing_dependencies <<< "$tmpdepends"
    fi
    if ! tmpdepends="$(NOCOLOR="${NOCOLOR}" python3 "${LIBRARY}/dependencies/missing_apt_dependencies.py" "${builddepends[@]}" "${checkdepends[@]}")" ; then
        error "$(gettext "Failed to check missing build dependencies.")"
        exit "${E_INSTALL_DEPS_FAILED}"
    else
        mapfile -t missing_dependencies <<< "$tmpdepends"
    fi

    # Create dependency arrays without relationships attached (for when removing
    # build dependencies).
    declare -g missing_dependencies_no_relations=()
    declare -g missing_build_dependencies_no_relations=()

    for i in 'missing_dependencies' 'missing_build_dependencies'; do
        declare current_array=()
        declare var_string="${i}[@]"

        for j in "${!var_string}"; do
            declare current_program="$(echo "${j}" | grep -o '^[^ ]*')"
            declare current_array+=("${current_program}")
        done

        create_array "${i}_no_relations" "${current_array[@]}"
        unset current_array
    done
}

# vim: set syntax=bash ts=4 sw=4 expandtab:
