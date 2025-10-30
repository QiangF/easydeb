load ../util/util

@test "correct optdepends - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array optdepends 'bats>0: good shell testing framework' 'bash: king of shell'
    debbuild clean
    easydeb -d
}

@test "correct optdepends - install missing dependencies" {
    sudo_check
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array optdepends 'zsh: adding a reason so we can see if easydeb strips it before adding it to the control file' 'yash>=0.0.1'
    debbuild clean
    easydeb -s --no-confirm --allow-downgrades
}

@test "correct optdepends - valid dependency prefixes" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array optdepends 'r!bats>0' 's!bash' 'yash'
    debbuild clean
    easydeb -d

    [[ "$(cat pkg/testpkg/DEBIAN/control | grep 'Suggests:')" == "Suggests: bash, yash" ]]
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep 'Recommends:')" == "Recommends: bats (>> 0)" ]]
}

@test "incorrect optdepends - invalid dependency prefix" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array optdepends 'z!bats'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] Dependency 'z!bats' under 'optdepends' contains an invalid prefix: 'z'"* ]]
}
