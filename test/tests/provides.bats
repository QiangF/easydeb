load ../util/util

@test "correct provides - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array provides 'bats=0' 'bash'
    debbuild clean
    easydeb -d

    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Provides:')" == "Provides: bats (= 0), bash" ]]
}

@test "incorrect provides - uses comparison operators" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array provides 'bats>=0'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] Version restrictor '>=' in 'bats>=0' isn't allowed on 'provides'."* ]]
}
