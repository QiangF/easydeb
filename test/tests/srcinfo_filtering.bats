load ../util/util

@test ".SRCINFO dependency variables appear once, user variables do not appear (debbuild helper style)" {
    debbuild string maintainer1 'Foo Bar <foo@bar.com>'
    debbuild string pkgname testpkg
    debbuild string pkgver 1.0.0
    debbuild string pkgrel 1
    debbuild string pkgdesc "package description"
    debbuild array arch any
    # Add dependency variables (should appear once)
    debbuild array var_makedepends 'bats'
    debbuild array makedepends_x86_64 'bash'
    debbuild array bullseye_makedepends 'zsh'
    debbuild array makedepends_test 'fish'
    # Add user variables (should not appear)
    debbuild array _user_makedepends 'shouldnotappear'
    debbuild array makedepends_ 'shouldnotappear2'
    debbuild array _var_makedepends 'shouldnotappear3'
    debbuild array var_ 'shouldnotappear4'
    debbuild clean
    easydeb --print-srcinfo | tee .SRCINFO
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
