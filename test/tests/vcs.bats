load ../util/util

@test "correct vcs - missing vcs package" {
    sudo_check
    sudo apt purge git -y
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgdesc "package description"
    debbuild string pkgrel 1
    debbuild array arch all
    debbuild array source 'git+https://github.com'
    debbuild array sha256sums 'SKIP'
    debbuild clean
    run easydeb -d
    [[ "${status}" == "8" ]]
    [[ "${output}" == "[!] Couldn't find the 'git' package needed to handle 'git' sources." ]]
}
