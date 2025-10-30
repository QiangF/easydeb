load ../util/util

@test "correct conflicts - all valid characters" {
    sudo_check
    bats_require_minimum_version 1.5.0
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array conflicts 'krita>0' 'asciidoctor'
    debbuild clean
    easydeb -s --install --no-confirm --allow-downgrades
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Conflicts')" == "Conflicts: krita (>> 0), asciidoctor" ]]
    run ! type make
    run ! type asciidoctor
}
