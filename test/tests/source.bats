load ../util/util

@test "correct source - valid URL" {
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    pkgbuild array source 'https://mpr.hunterwittenborn.com'
    pkgbuild array sha256sums 'SKIP'
    pkgbuild clean
    easydeb -d
}

@test "correct source - valid hashsum" {
    touch file
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    pkgbuild array source "file://${PWD}/file"
    pkgbuild array sha256sums "$(sha256sum file | awk '{print $1}')"
    pkgbuild clean
    easydeb -d
}

@test "correct source - noextract" {
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    pkgbuild array source 'easydeb.tar.gz::https://github.com/easydeb/easydeb/archive/refs/tags/v8.5.6-1-stable.tar.gz'
    pkgbuild array sha256sums 'SKIP'
    pkgbuild array noextract 'easydeb.tar.gz'
    pkgbuild clean
    easydeb -d
    [[ "$(find src/ -maxdepth 1 | wc -l)" == "2" ]]
}

@test "incorrect source - invalid URL" {
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    pkgbuild array source 'https://mpr.hunterwittenborn.corn'
    pkgbuild array sha256sums 'SKIP'
    pkgbuild clean
    run easydeb -d
    [[ "${status}" == "1" ]]
}

@test "incorrect source - missing hashsum" {
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    pkgbuild array source 'https://mpr.hunterwittenborn.com'
    pkgbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
}

@test "incorrect source - incorrect hashsum" {
    touch file
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    pkgbuild array source "file://${PWD}/file"
    pkgbuild array sha256sums 'no_way_this_is_the_hashsum_man'
    pkgbuild clean
    run easydeb -d
    [[ "${status}" == "1" ]]
}

@test "correct source - ensure tags are cloned" {
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc 'package description'
    pkgbuild array arch any
    pkgbuild array source 'git+https://github.com/easydeb/easydeb'
    pkgbuild array sha256sums 'SKIP'
    pkgbuild clean
    easydeb -d

    mapfile -t tags < <(cd src/easydeb; git tag)
    [[ "${#tags[@]}" -gt 0 ]]
}
