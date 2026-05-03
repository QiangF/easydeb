check_distro_dependencies() {
    local variable_ref="" package_data=""

    # Skip checking of distribution dependencies if the system's codename isn't a
    # valid variable name.
    bad_variable_chars="$(echo "${EASYDEB_DISTRO_CODENAME}" | sed 's|^[a-zA-Z_][a-zA-Z0-9_]*||')"

    if [[ "${bad_variable_chars}" != "" ]]; then
        return
    fi

    # Process each dependency type
    local dep_type
    for dep_type in \
        depends \
        predepends \
        builddepends \
        checkdepends \
        optdepends \
        recommends \
        suggests \
        conflicts \
        provides \
        replaces \
        breaks; do
        
        # Initialize combined array
        local combined=()
        
        # Helper function to safely add array elements
        add_to_combined() {
            local var_name="$1"
            if declare -p "$var_name" &>/dev/null && [[ "$(declare -p "$var_name" 2>/dev/null)" == "declare -a"* ]]; then
                local tmp
                eval "tmp=(\"\${${var_name}[@]}\")"
                combined+=("${tmp[@]}")
            fi
        }
        
        # 1. Add base dependencies (e.g., 'depends')
        add_to_combined "$dep_type"
        
        # 2. Add distro-specific dependencies (e.g., 'focal_depends')
        local distro_var="${EASYDEB_DISTRO_CODENAME}_${dep_type}"
        add_to_combined "$distro_var"
        
        # 3. Add architecture-specific dependencies (e.g., 'depends_amd64')
        local arch_var="${dep_type}_${EASYDEB_DPKG_ARCHITECTURE}"
        add_to_combined "$arch_var"
        
        # 4. Add distro-architecture-specific dependencies (e.g., 'focal_depends_amd64')
        local distro_arch_var="${EASYDEB_DISTRO_CODENAME}_${dep_type}_${EASYDEB_DPKG_ARCHITECTURE}"
        add_to_combined "$distro_arch_var"
        
        # Remove duplicates while preserving order
        if [[ ${#combined[@]} -gt 0 ]]; then
            local unique=()
            local seen
            declare -A seen=()
            for item in "${combined[@]}"; do
                if [[ -z "${seen[$item]+x}" ]]; then
                    unique+=("$item")
                    seen["$item"]=1
                fi
            done
            
            # Update the original array
            create_array "${dep_type}" "${unique[@]}"
        fi
    done
}

# vim: set syntax=bash ts=4 sw=4 expandtab:
