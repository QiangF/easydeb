load ../util/util

@test "correct source - valid URL" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array source 'https://github.com/exponentialmatrix/easydeb'
    debbuild array sha256sums 'SKIP'
    debbuild clean
    easydeb -d
}

@test "correct source - valid hashsum" {
    touch file
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array source "file://${PWD}/file"
    debbuild array sha256sums "$(sha256sum file | awk '{print $1}')"
    debbuild clean
    easydeb -d
}

@test "correct source - noextract" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array source 'easydeb.tar.gz::https://github.com/exponentialmatrix/easydeb/archive/refs/tags/0.0.1.tar.gz'
    debbuild array sha256sums 'SKIP'
    debbuild array noextract 'easydeb.tar.gz'
    debbuild clean
    easydeb -d
    [[ "$(find src/ -maxdepth 1 | wc -l)" == "2" ]]
}

@test "incorrect source - invalid URL" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array source 'https://incorrectgithub.com/exponentialmatrix/easydeb'
    debbuild array sha256sums 'SKIP'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "1" ]]
}

@test "incorrect source - missing hashsum" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array source 'https://github.com/exponentialmatrix/easydeb'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
}

@test "incorrect source - incorrect hashsum" {
    touch file
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array source "file://${PWD}/file"
    debbuild array sha256sums 'no_way_this_is_the_hashsum_man'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "1" ]]
}

@test "correct source - ensure tags are cloned" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc 'package description'
    debbuild array arch all
    debbuild array source 'git+https://github.com/exponentialmatrix/easydeb'
    debbuild array sha256sums 'SKIP'
    debbuild clean
    easydeb -d

    mapfile -t tags < <(cd src/easydeb; git tag)
    [[ "${#tags[@]}" -gt 0 ]]
}
