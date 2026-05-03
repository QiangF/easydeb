load_extensions() {
    local cur_funcs
    local extdir
    local global_env_funcs
    local extension
    local extname
    local pre_build
    local post_package
    local pre_deb
    local msg_extname
    local defined_functions=()
    pre_build_extensions=()
    post_package_extensions=()
    pre_deb_extensions=()

    if [[ "${#extensions[@]}" == 0 ]]; then
        return
    fi

    # A list of global functions currently active, we use this to find out which functions
    # have been declared in the function's environment.
    #
    # We have special handling of the 'main' function below, so add it here for easier parsing.
    global_env_funcs=('main' "${env_funcs[@]}")

    for extension in "${extensions[@]}"; do
        extdir="${EXTENSIONS_DIR}/${extension}"
        extname="easydeb-${extension}"
        defined_functions=("${extname}")

        if ! [[ -e "${extdir}" ]]; then
            error2 "$(gettext "Extension '%s' was unable to be found.")" "${extension}"
            exit "${E_INVALID_EXTENSION}"
        elif ! [[ -d "${extdir}" ]]; then
            error2 "$(gettext "Extension '%s' isn't a directory.")" "${extdir}"
            exit "${E_INVALID_EXTENSION}"
        elif ! [[ -f "${extdir}/main.sh" ]]; then
            error2 "$(gettext "Extension '%s' is missing the 'main.sh' file.")" "${extension}"
            exit "${E_INVALID_EXTENSION}"
        fi
        
        if ! source <(
            if ! source "${extdir}/main.sh"; then
                error2 "$(gettext "Failed to load extension '%s'.")" "${extension}"
                exit "${E_INVALID_EXTENSION}"
            fi

            read_env

            if ! in_array main "${env_funcs[@]}"; then
                error2 "$(gettext "Extension '%s' is missing a 'main' function")" "${extension}"
                return 1
            fi

            echo "${pre_build:+pre_build=1}"
            echo "${post_package:+post_package=1}"
            echo "${pre_deb:+pre_deb=1}"
            type main | sed -e 1d -e "2s|^main|${extname}|"

            local func
            for func in "${env_funcs[@]}"; do
                if echo "${func}" | grep -q "^${extension}-"; then
                    local exposed_func="easydeb-${func}"
                    echo "defined_functions+=('${exposed_func}')"
                    type "${func}" | sed -e 1d -e "2s|^${func}|${exposed_func}|"
                fi
            done
        ); then
            error2 "$(gettext "Failed to load extension '%s'.")" "${extension}"
            exit "${E_INVALID_EXTENSION}"
        fi
        
        # Generate a wrapper around the script's entrypoint and other defined functions.
        # We do this so we can handle easydeb-styled message calls to be formatted with a custom prefix.
        # In theory a function can set these values to a custom value, but at that point it's a matter
        # of the function deliberately trying to break easydeb - we're simply trying to provide
        # sane defaults so the extension doesn't have to add themselves.
        for function in "${defined_functions[@]}"; do
            local msg_extname
            msg_extname="$(echo "${function}" | sed 's|^easydeb-||')"

            source <(
                echo "
                    ${function}() {
                        local MSG_PREFIX=' ${msg_extname}'
                        local EASYDEB_EXTENSION_NAME='${extension}'
                        local EASYDEB_EXTENSION_PATH='${EXTENSIONS_DIR}/${extension}'
                        $(type "${function}" | sed '1,3d' | tac | sed '1d' | tac)
                    }
                "
            )
        done

        if [[ "${pre_build:+x}" == 'x' ]]; then
            pre_build_extensions+=("${extname}")
            unset pre_build
        fi

        if [[ "${post_package:+x}" == 'x' ]]; then
            post_package_extensions+=("${extname}")
            unset post_package
        fi

        if [[ "${pre_deb:+x}" == 'x' ]]; then
            pre_deb_extensions+=("${extname}")
            unset pre_deb
        fi
    done

    declare -r pre_build_extensions
    declare -r post_package_extensions
    declare -r pre_deb_extensions
}

# vim: set sw=4 expandtab:
