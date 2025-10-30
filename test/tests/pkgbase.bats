load ../util/util

@test "correct pkgbase - lowercase letters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase testpkg
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    easydeb -d
}

@test "correct pkgbase - digits and minus sign" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase test-123
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
}

@test "correct pkgbase - plus sign" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase 'test-1+3'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
}

@test "correct pkgbase - period" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase 'test-1.3'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
}

@test "incorrect pkgbase - capital letters" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase test-Akg
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] 'pkgbase' contains capital letters"* ]]
}

@test "incorrect pkgbase - invalid character" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgbase 'test-#kg'
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *"[!] pkgbase contains invalid characters: '#'"* ]]
}
    
@test "incorrect pkgbase - array" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild array pkgbase test-pkg test-pkg2
    debbuild string pkgname test-pkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch all
    debbuild clean
    run easydeb -d
    [[ "${status}" == "12" ]]
    [[ "${output}" == *'[!] pkgbase should not be an array'* ]]
}
