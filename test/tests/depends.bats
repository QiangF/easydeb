load ../util/util

@test "correct depends - all valid characters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'bats>0' 'bash'
    debbuild clean
    easydeb -d
}

@test "correct depends - install missing dependencies" {
    sudo_check
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'zsh' 'yash>=0.0.1'
    debbuild clean
    easydeb -s --no-confirm --allow-downgrades
}

@test "correct depends - satisfy a build dependency via a provided package" {
    sudo_check
    sudo apt-get satisfy mawk -y
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'awk'
    debbuild clean
    easydeb
}

@test "correct depends - valid dependency prefixes" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'p!bats>0' 'bash'
    debbuild clean
    easydeb -d

    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Pre-Depends')" == "Pre-Depends: bats (>> 0)" ]]
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Depends:')" == "Depends: bash" ]]
}

@test "correct depends - valid dependency prefixes in package()" {
    package() {
        depends=('bats2>0' 'p!bash2')
    }

    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'p!bats>0' 'bash'
    debbuild function package
    debbuild clean
    easydeb -d

    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Pre-Depends')" == "Pre-Depends: bash2" ]]
    [[ "$(cat pkg/testpkg/DEBIAN/control | grep '^Depends:')" == "Depends: bats2 (>> 0)" ]]
}

@test "correct depends - separate by pipe" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'pkg1|pkg2' 'pkg3>=2|pkg4=6'
    debbuild clean
    run easydeb --print-control
    [[ "${status}" == 0 ]]
    [[ "$(echo "${output}" | grep '^Depends:')" == 'Depends: pkg1 | pkg2, pkg3 (>= 2) | pkg4 (= 6)' ]]
}

@test "correct depends - epoch and pkgrel as version specifier" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'pkg1>=1:2.3-4'
    debbuild clean
    easydeb --lint
}

@test "incorrect depends - invalid dependency prefix" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild array depends 'z!bats'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] Dependency 'z!bats' under 'depends' contains an invalid prefix: 'z'"* ]]
}
