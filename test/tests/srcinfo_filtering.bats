load ../util/util

@test ".SRCINFO dependency variables appear once, user variables do not appear (pkgbuild helper style)" {
    pkgbuild string maintainer1 'Foo Bar <foo@bar.com>'
    pkgbuild string pkgname testpkg
    pkgbuild string pkgver 1.0.0
    pkgbuild string pkgrel 1
    pkgbuild string pkgdesc "package description"
    pkgbuild array arch any
    # Add dependency variables (should appear once)
    pkgbuild array var_makedepends 'bats'
    pkgbuild array makedepends_x86_64 'bash'
    pkgbuild array bullseye_makedepends 'zsh'
    pkgbuild array makedepends_test 'fish'
    # Add user variables (should not appear)
    pkgbuild array _user_makedepends 'shouldnotappear'
    pkgbuild array makedepends_ 'shouldnotappear2'
    pkgbuild array _var_makedepends 'shouldnotappear3'
    pkgbuild array var_ 'shouldnotappear4'
    pkgbuild clean
    makedeb-bash --print-srcinfo | tee .SRCINFO
    # Check that each dependency variable appears exactly once
    for dep in var_makedepends makedepends_x86_64 bullseye_makedepends makedepends_test; do
        count=$(grep -c "^$dep =" .SRCINFO)
        if (( count != 1 )); then
            echo "$dep appears $count times in .SRCINFO (expected once)" >&2
            exit 1
        fi
    done
    # Check that user variables do not appear
    for uservar in _user_makedepends makedepends_ _var_makedepends var_; do
        if grep -q "^$uservar =" .SRCINFO; then
            echo "User variable $uservar should not appear in .SRCINFO" >&2
            exit 1
        fi
    done
}
