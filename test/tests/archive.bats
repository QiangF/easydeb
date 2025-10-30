load ../util/util

@test "correct preinst - valid path" {
    touch file
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild string preinst './file'
    debbuild clean
    easydeb -d

    ar xf testpkg_1.0.0-1_all.deb
    mapfile -t files < <(tar tf control.tar.gz | sort -V)
    mapfile -t expected_files < <(printf '%s\n' './control' './preinst' | sort -V)

    [[ "${#files[@]}" == "${#expected_files[@]}" ]]

    for i in $(seq 0 $(( "${#files[@]}" - 1 )) ); do
        [[ "${files[$i]}" == "${expected_files[$i]}" ]]
    done
}

@test "incorrect preinst - invalid path" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild string preinst './file'
    debbuild clean
    run easydeb -d
    [[ "${status}" != 0 ]]
}
