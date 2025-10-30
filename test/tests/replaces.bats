load ../util/util

@test "correct replaces - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild array replaces 'bats>=0' 'bash'
    debbuild clean
    easydeb -d

    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Replaces:')" == "Replaces: bats (>= 0), bash" ]]
}
