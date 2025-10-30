load ../util/util

@test "correct - build and install a package" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild clean
    easydeb -si --no-confirm --allow-downgrades
}

@test "correct - set dependencies from a distro-dependency variable" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild array depends 'gimp'
    debbuild array jammy_depends 'krita'
    debbuild clean
    easydeb -d
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep 'Depends:')" == "Depends: krita" ]]
}

@test "correct - generate SRCINFO and control files" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild clean
    easydeb --print-srcinfo
    easydeb --print-control
}

@test "incorrect - set distro-specific sources without distro-specific hashsums" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild array source 'https://mpr.hunterwittenborn.com'
    debbuild array focal_source 'https://proget.hunterwittenborn.com'
    debbuild array sha256sums 'SKIP'
    debbuild clean
    easydeb -d
}
