load ../util/util

@test "correct conflicts - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    debbuild array conflicts 'krita>0' 'asciidoctor'
    debbuild clean
    easydeb -s --install --no-confirm --allow-downgrades
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Conflicts')" == "Conflicts: krita (>> 0), asciidoctor" ]]
    run ! type make
    run ! type asciidoctor
}
