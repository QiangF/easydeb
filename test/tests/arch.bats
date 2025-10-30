load ../util/util

@test "correct arch - all allowed characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch x86_64
    debbuild clean
    easydeb -d
}

@test "incorrect arch - use any with another architecture" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all amd64
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] Can not use 'any' architecture with other architectures"* ]]
}

@test "incorrect arch - unknown architecture" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgdesc "package description"
    debbuild string pkgrel 1
    debbuild array arch there_is_no_way_this_architecture_exists
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] testpkg is not available for the 'amd64' architecture."* ]]
}
