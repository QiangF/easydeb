load ../util/util

@test "correct checkdepends - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array checkdepends 'bats>0' 'bash'
    debbuild clean
    easydeb -s --no-confirm --allow-downgrades
}

@test "correct checkdepends - don't add to 'Depends' in control file" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array checkdepends 'zsh' 'yash>=0.0.1'
    debbuild clean
    easydeb -d
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep 'Depends:')" == "" ]]
}

@test "incorrect checkdepends - invalid dependency prefix" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array checkdepends 'z!bats'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] Dependency 'z!bats' under 'checkdepends' contains an invalid prefix: 'z'"* ]]
}
