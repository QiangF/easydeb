load ../util/util

@test "correct pkgver - all allowed characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0+alpha
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d
}

@test "incorrect pkgver - starts with a letter" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver alpha1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] pkgver doesn't start with a digit."* ]]
}

@test "incorrect pkgver - invalid character" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver '1.0.0+al#ha'
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == '12' ]]
    [[ "${output}" == *"[!] pkgver contains invalid characters."* ]]
}
