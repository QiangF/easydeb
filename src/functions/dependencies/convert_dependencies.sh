convert_dependencies() {
    # Convert depends.
    local old_depends=("${depends[@]}")
    local depname
    declare -g depends=()
    [[ -z "${predepends+set}" ]] && declare -g predepends=() || declare -g predepends=("${predepends[@]}")

    for dep in "${old_depends[@]}"; do
	if echo "${dep}" | grep -q '^p!'; then
	    depname="$(echo "${dep}" | sed 's|^p!||')"
	    predepends+=("${depname}")
	else
	    depends+=("${dep}")
	fi
    done

    # Convert makedepends to builddepends as fallback.
    # If makedepends has content, merge it with builddepends.
    if [[ -n "${makedepends+set}" ]]; then
        if [[ -z "${builddepends+set}" ]]; then
            # If builddepends doesn't exist, create it with makedepends content
echo 01
            declare -g builddepends=("${makedepends[@]}")
        elif [[ "${#builddepends[@]}" -eq 0 ]]; then
            # If builddepends exists but is empty, set it to makedepends content
echo 02
            builddepends=("${makedepends[@]}")
        else
            # If both have content, merge them
echo 03
            builddepends+=("${makedepends[@]}")
        fi
    fi

    # Convert 'optdepends'.
    local old_optdepends=("${optdepends[@]}")
    unset optdepends
    [[ -z "${recommends+set}" ]] && declare -g recommends=() || declare -g recommends=("${recommends[@]}")
    [[ -z "${suggests+set}" ]] && declare -g suggests=() ||  declare -g suggests=("${suggests[@]}")

    for dep in "${old_optdepends[@]}"; do
        if echo "${dep}" | grep -Eq '^r!|^s!'; then
            prefix="$(echo "${dep}" | grep -o '^[a-z]!')"
            depname="$(echo "${dep}" | sed 's|^[a-z]!||')"
        else
            depname="${dep}"
        fi

        if [[ "${prefix}" == 's!' ]]; then
            suggests+=("${depname}")
        else
            recommends+=("${depname}")
        fi
    done
}

# vim: set sw=4 expandtab:
