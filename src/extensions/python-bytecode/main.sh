pre_deb=true

main() {

    if [[ "${EASYDEB_PRE_DEB:+x}" != 'x' ]]; then
        error2 "$(gettext "Don't call '%s' from the DEBBUILD.")" "${EASYDEB_EXTENSION_NAME}"
        exit 1
    fi

    msg2 "$(gettext "Installing python bytecode scripts")"

    # install postinst"
    if [ -e "${pkgdir}/DEBIAN/postinst" ]; then
        cat "$EASYDEB_EXTENSION_PATH/postinst" | sed "s!@pkgname@!${pkgname}!" | tail -n +3 >> "${pkgdir}/DEBIAN/postinst"
    else
        cat "$EASYDEB_EXTENSION_PATH/postinst" | sed "s!@pkgname@!${pkgname}!" > "${pkgdir}/DEBIAN/postinst"
        chmod 755 "${pkgdir}/DEBIAN/postinst"
    fi
    # install prerm
    if [ -e "${pkgdir}/DEBIAN/prerm" ]; then
        cat "$EASYDEB_EXTENSION_PATH/prerm" | sed "s!@pkgname@!${pkgname}!" | tail -n +3 >> "${pkgdir}/DEBIAN/prerm"
    else
        cat "$EASYDEB_EXTENSION_PATH/prerm" | sed "s!@pkgname@!${pkgname}!" > "${pkgdir}/DEBIAN/prerm"
        chmod 755 "${pkgdir}/DEBIAN/prerm"
    fi
}

# vim: set sw=4 expandtab:
