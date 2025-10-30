load ../util/util

@test "correct prepare()" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d
}

@test "incorrect prepare() - bad exit code" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    remove_function "prepare"
    echo -e '\nprepare() { false; }' >> DEBBUILD
    debbuild clean
    run easydeb -d
    [[ "${status}" == "4" ]]
}

@test "incorrect pkgver() - incorrect syntax for returned version" {
    pkgver() {
        echo "hi me"
    }

    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild function pkgver
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
}

@test "incorrect package() - missing 'package()' function" {
    build() {
        true
    }

    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild function build
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
}
