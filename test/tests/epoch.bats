load ../util/util

@test "install a package with '-i' that contains an epoch" {
    sudo_check
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string epoch 2
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -i --allow-downgrades
}

@test "correct epoch - all allowed characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string epoch 200
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d
}

@test "incorrect epoch - negative number" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string epoch '-50'
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *'[!] epoch must be an integer, not -50.'* ]]
}

@test "incorrect epoch - decimal" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string epoch 20.1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *'[!] epoch must be an integer, not 20.1.'* ]]
}

@test "incorrect epoch - letter" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string epoch a5
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
}

# vim: set ts=4 sw=4 expandtab:
