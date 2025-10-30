load ../util/util

package() {
    mkdir "${pkgdir}/etc/"
    touch "${pkgdir}/etc/config.conf"
}

@test "correct backup" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch 'any'
    debbuild array backup '/etc/hi'
    debbuild function package
    debbuild clean
    easydeb
    mapfile -t conffiles < <(cat pkg/testpkg/DEBIAN/conffiles)
    [[ "${#conffiles[@]}" == 1 ]]
    [[ "${conffiles}" == "/etc/hi" ]]
}

@test "incorrect backup - doesn't start with forward slash" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch 'any'
    debbuild array backup 'etc/hi'
    debbuild function package
    debbuild clean
    run easydeb

    [[ "{status}" != "0" ]]
}
