# Setup function run before each test.
setup() {
    cd "${BATS_TEST_DIRNAME}"

    rm test_dir/ -rf
    mkdir test_dir/

    cp ../files/TEMPLATE.DEBBUILD test_dir/DEBBUILD
    cd test_dir/

    lsb_release() {
        echo "jammy"
    }

    easydeb() {
        local PREFIX="../../.."
        export EASYDEB_LIBRARY="$PREFIX/src/functions"
        export EASYDEB_CONF="$PREFIX/src/easydeb.conf"
        export EXTENSIONS_DIR="$PREFIX/src/extensions"
        bash "$PREFIX/src/easydeb.sh.in" "$@"
        return "$?"
    }

    export -f lsb_release
    export -f easydeb
}

# Utilities to format a templated DEBBUILD.
debbuild() {
    cmd="${1}"
    variable="${2}"
    strings=("${@:3}")

    if [[ "${cmd}" == "array" ]]; then
        strings="(${strings[@]@Q})"
        # We have to use a character that isn't use by any strings.
        # For the time being it's a '%', but feel free to change
        # this if you face issues in tests.
        sed -i "s%\$\${${variable}}%${strings}%" "${DEBBUILD:-DEBBUILD}"

    elif [[ "${cmd}" == "string" ]]; then
        strings="${strings[@]}"
        strings="${strings@Q}"
        sed -i "s%\$\${${variable}}%${strings}%" "${DEBBUILD:-DEBBUILD}"

    elif [[ "${cmd}" == "function" ]]; then
        if [[ "$(type -t "${variable}")" != 'function' ]]; then
            echo "'${variable}' isn't a function. Not adding to DEBBUILD."
            return 1
        fi

        type "${variable}" | sed 1d | tee -a DEBBUILD 1> /dev/null

    elif [[ "${cmd}" == "clean" ]]; then
        sed -i '/^.*\$\${[^}]*}.*$/d' "${DEBBUILD:-DEBBUILD}"

    else
        echo "Invalid command '${cmd}'."
        return 1
    fi
}

remove_function() {
    mapfile -t lines < <(cat "${DEBBUILD:-DEBBUILD}")

    for i in $(seq "${#lines[@]}"); do
        if echo "${lines[$i]}" | grep -q "${1}()"; then
            two_more="$(( "${i}" + 3 ))"
            sed -i "${i},${two_more}d" "${DEBBUILD:-DEBBUILD}"
            break
        fi
    done
}

# Check functions.
sudo_check() {
    if [[ "${BATS_SUDO:-x}" == "x" ]]; then
        skip "skipping, as test requires sudo"
    fi
}

experimental_check() {
    skip "skipping, experimental feature"
}

# vim: set ts=4 sw=4 expandtab:
