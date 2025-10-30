load ../util/util

@test "correct conflicts - all valid characters" {
    bats_require_minimum_version 1.5.0
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array conflicts 'testpkg2>0' 'testpkg3'
    debbuild clean
    easydeb -d
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Conflicts')" == "Conflicts: testpkg2 (>> 0), testpkg3" ]]
}
