load ../util/util

@test "correct pkgname - lowercase letters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d
}

@test "correct pkgname - digits and minus sign" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
}

@test "correct pkgname - plus sign" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
}

@test "correct pkgname - period" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
}

@test "incorrect pkgname - capital letters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname Test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] 'pkgname' contains capital letters"* ]]
}

@test "incorrect pkgname - disallowed character" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase testpkg
    debbuild string pkgname 'testp#kg'
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] pkgname contains invalid characters: '#'"* ]]
}
