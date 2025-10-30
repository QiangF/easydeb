load ../util/util

@test "run easydeb with singled short options" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d -r
}

@test "run easydeb with singled long options" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb --no-deps --rm-deps
}

@test "run easydeb with grouped short options" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -dr
}

@test "run easydeb with long options and singled short options" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d --rm-deps
}

@test "run easydeb with long options and grouped short options" {
    sudo_check
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -dr --install --no-confirm
}

@test "run easydeb with invalid singled short option" {
    bats_require_minimum_version 1.5.0
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run ! easydeb -d -z
}

@test "run easydeb with invalid grouped short option" {
    bats_require_minimum_version 1.5.0
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run ! easydeb -dz
}
