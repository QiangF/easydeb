load ../util/util

@test "correct license - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array license "custom: It's a % whaccky : what is this ? mess#!"
    debbuild clean
    easydeb -d
}
