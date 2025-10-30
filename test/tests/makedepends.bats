load ../util/util

@test "correct makedepends - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array makedepends 'bats>0' 'bash'
    debbuild clean
    easydeb -s --no-confirm --allow-downgrades
}

@test "correct makedepends - don't add to 'Depends' in control file" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array makedepends 'zsh' 'yash>=0.0.1'
    debbuild clean
    easydeb -d
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep 'Depends:')" == "" ]]
}

@test "correct makedepends - remove installed build dependencies" {
    sudo_check
    sudo apt-get purge restic -y
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array makedepends restic
    debbuild clean
    easydeb -sr --no-confirm --allow-downgrades

    run dpkg -s restic
    [[ "${lines[0]}" == "dpkg-query: package 'restic' is not installed and no information is available" ]]
}

@test "incorrect makedepends - invalid dependency prefix" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array makedepends 'z!bats'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] Dependency 'z!bats' under 'makedepends' contains an invalid prefix: 'z'"* ]]
}
