_easydeb() {
    shortopts=(
        '-A'
        '-c'
        '-C'
        '-d'
        '-e'
        '-F'
        '-p'
        '-g'
        '-h'
        '-H'
        '-i'
        '-v'
        '-r'
        '-s'
    )

    longopts=(
        '--allow-downgrades'
        '--as-deps'
        '--aur-check'
        '--clean'
        '--clean-build'
        '--field'
        '--file'
        '--gen-integ'
        '--help'
        '--hold-vcs'
        '--ignore-arch'
        '--install'
        '--lint'
        '--no-extract'
        '--no-prelint'
        '--no-prepare'
        '--no-build'
        '--no-check'
        '--no-color'
        '--no-confirm'
        '--no-deps'
        '--pass-env'
        '--print-control'
        '--print-srcinfo'
        '--rm-deps'
        '--skip-checksums'
        '--skip-pgp-check'
        '--sync-deps'
        '--source-package'
        '--light-source'
        '--verify-source'
        '--version'
        '--msg'
        '--msg2'
        '--warning'
        '--warning2'
        '--error'
        '--error2'
    )

    local cur prev words cword
    _init_completion || return

    # We only want to show long options when '--' is provided.
    if [[ "${cur:0:2}" == "--" ]]; then
        mapfile -t COMPREPLY < <(compgen -W '${longopts[@]}' -- "${cur}")
    else
        mapfile -t COMPREPLY < <(compgen -W '${shortopts[@]}' -- "${cur}")
    fi
}

complete -F _easydeb easydeb

# vim: set sw=4 expandtab:
