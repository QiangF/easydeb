load ../util/util

@test "correct pkgdesc - all allowed characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "Normal package description: on the package"
    debbuild array arch all
    debbuild clean
    easydeb --lint
}

@test "incorrect pkgdesc - only whitespace" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "     "
    debbuild array arch all
    debbuild clean
    run easydeb --lint
    [[ "${output}" == *"[!] pkgdesc must contain characters other than spaces."* ]]
}

@test "incorrect pkgdesc - empty pkgdesc" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc ""
    debbuild array arch all
    debbuild clean
    run easydeb --lint
    [[ "${output}" == *"[!] pkgdesc cannot be empty."* ]]
}

@test "incorrect pkgdesc - no pkgdesc" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild array arch all
    debbuild clean
    run easydeb --lint
    [[ "${output}" == *"[!] pkgdesc must be set."* ]]
}
