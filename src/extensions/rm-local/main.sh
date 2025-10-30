post_package=true

main() {

    if [[ "${EASYDEB_POST_PACKAGE:+x}" != 'x' ]]; then
        error2 "Don't call '${EASYDEB_EXTENSION_NAME}' from the DEBBUILD."
        exit 1
    fi

    msg2 "Removing local folder from path..."
    mv "$pkgdir/usr/local/"* "$pkgdir/usr/"
    rmdir "$pkgdir/usr/local"
}

# vim: set sw=4 expandtab:
