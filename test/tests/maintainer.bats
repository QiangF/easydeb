load ../util/util

@test "correct maintainer" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "test"
    debbuild array arch all
    debbuild clean
    easydeb --lint
}

@test "incorrect maintainer - no maintainer" {
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "test"
    debbuild array arch all
    debbuild clean
    run easydeb --lint
    [[ "${output}" == *"[!] A maintainer must be specified. This will be an error in a future release."* ]]
}

@test "incorrect maintainer - more than one maintainer" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string maintainer2 'Bar Foo <bar@foo.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "test"
    debbuild array arch all
    debbuild clean
    run easydeb --lint
    [[ "${output}" == *$'[!] More than one maintainer was specified. This will be an error in a future release.\n[!] Falling back to first maintainer \'\'Foo Bar <foo@bar.com>\'\'...'* ]]
}
