CURRENT_VERSION ?= 0.7.0
FILESYSTEM_PREFIX ?= /usr/local
ETC_PREFIX ?= /usr/local

.ONESHELL:

all:
	true

install: prepare package

prepare:
	# easydeb
	cat src/easydeb.sh.in | sed -e 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' \
	-e 's|@EASYDEB_RELEASE@|$(RELEASE)|' \
	-e 's|@EASYDEB_INSTALLATION_SOURCE@|$(TARGET)|' \
	-e 's|@FILESYSTEM_PREFIX@|$(FILESYSTEM_PREFIX)|g' \
        -e 's|@ETC_PREFIX@|$(ETC_PREFIX)|' > src/easydeb.sh
	# easydeb-template
	cat src/easydeb-template.in | sed -e 's|@FILESYSTEM_PREFIX@|$(FILESYSTEM_PREFIX)|g' > \
	src/easydeb-template
	# libeasydeb.pc
	cat src/libeasydeb.pc.in | sed -e 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' \
	-e 's|@FILESYSTEM_PREFIX@|$(FILESYSTEM_PREFIX)|g' > src/libeasydeb.pc
	# postinst  prerm
	cat extra/postinst.in | sed -e 's|@FILESYSTEM_PREFIX@|$(FILESYSTEM_PREFIX)|g' > extra/postinst
	cat extra/prerm.in | sed -e 's|@FILESYSTEM_PREFIX@|$(FILESYSTEM_PREFIX)|g' > extra/prerm
	# man pages.
	cat man/easydeb.8.adoc.in | \
	sed 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' > man/easydeb.8.adoc
	cat man/easydeb-extension.5.adoc.in | \
	sed 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' > man/easydeb-extension.5.adoc
	cat man/debbuild.5.adoc.in | \
	sed 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' > man/debbuild.5.adoc

package:
	# easydeb
	install -Dm755 src/easydeb.sh '$(DESTDIR)$(FILESYSTEM_PREFIX)/bin/easydeb'
	# easydeb-template
	install -Dm755 src/easydeb-template '$(DESTDIR)$(FILESYSTEM_PREFIX)/bin/easydeb-template'
	# libeasydeb.pc
	install -Dm644 src/libeasydeb.pc '$(DESTDIR)$(FILESYSTEM_PREFIX)/share/pkgconfig/libeasydeb.pc'
	# functions
	cd src/functions
	find . -type f -exec install -Dm 644 '{}' '$(DESTDIR)$(FILESYSTEM_PREFIX)/share/easydeb/{}' \;
	# extensions
	cd ../extensions
	find . -type f -exec install -Dm 644 '{}' '$(DESTDIR)$(FILESYSTEM_PREFIX)/lib/easydeb/{}' \;
	cd ../..
	# conf
	install -Dm644 src/easydeb.conf '$(DESTDIR)$(ETC_PREFIX)/etc/easydeb.conf'
	# bash completions
	install -Dm644 completions/easydeb.bash '$(DESTDIR)$(FILESYSTEM_PREFIX)/share/bash-completion/completions/easydeb'
	# firejail profile
	install -Dm644 extra/easydeb.profile '$(DESTDIR)$(FILESYSTEM_PREFIX)/share/easydeb/easydeb.profile'
	# doc
	install -Dm644 'README.md' "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/doc/easydeb/readme"
	install -Dm644 'CHANGELOG.md' "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/doc/easydeb/changelog"
	gzip "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/doc/easydeb/changelog"
	# man pages
	asciidoctor -b manpage man/easydeb.8.adoc -o "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/man8/easydeb.8"
	asciidoctor -b manpage man/easydeb-extension.5.adoc -o "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/man5/easydeb-extension.5"
	asciidoctor -b manpage man/debbuild.5.adoc -o "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/man5/debbuild.5"

# Compile and install .mo files
messages-install-compile-translations:
	@for po in po/easydeb/*.po; do \
		lang=$$(basename "$$po" .po); \
		target="$(DESTDIR)$(FILESYSTEM_PREFIX)/share/locale/$$lang/LC_MESSAGES/easydeb.mo"; \
		install -d "$$(dirname "$$target")"; \
		msgfmt -o "$$target" "$$po"; \
	done

# Generate translated man pages from po files
man-translate:
	@po4a po4a.cfg --no-update
	@sed -i 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' po/man/*/*.adoc

# Install translated man pages
man-install-translations: man-translate
	@for lang in po/man/*/; do \
		if [ -d "$$lang" ]; then \
			target_lang=$$(basename "$$lang"); \
			# Process each known man page if it exists
			if [ -f "$$lang/easydeb.8.adoc" ]; then \
				install -d "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/$${target_lang}/man8"; \
				asciidoctor -b manpage -o "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/$${target_lang}/man8/easydeb.8" "$$lang/easydeb.8.adoc"; \
			fi; \
			if [ -f "$$lang/debbuild.5.adoc" ]; then \
				install -d "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/$${target_lang}/man5"; \
				asciidoctor -b manpage -o "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/$${target_lang}/man5/debbuild.5" "$$lang/debbuild.5.adoc"; \
			fi; \
			if [ -f "$$lang/easydeb-extension.5.adoc" ]; then \
				install -d "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/$${target_lang}/man5"; \
				asciidoctor -b manpage -o "$(DESTDIR)$(FILESYSTEM_PREFIX)/share/man/$${target_lang}/man5/easydeb-extension.5" "$$lang/easydeb-extension.5.adoc"; \
			fi; \
		fi; \
	done

messages-pot:
	./po/update-src-pot.sh

messages-po:
	./po/update-src-po.sh

man-pot-po:
	po4a ./po4a.cfg --no-translations

tests:
	@bats test/tests

test-lint:
	shellcheck  -x src/functions/*.sh \
	            -x src/functions/*/*.sh \
	            -x src/extensions/*/main.sh \
	            -x src/easydeb.conf \
	            src/easydeb.sh.in \
	            -S style \
	            -s bash \
	            -e SC2068,SC2059,SC2034,SC2154,SC1090,SC2064,SC2128

# -S error, too many errors
# SC2068 too many unquoted vars
# SC2059 gettext
# SC2034 vars from other files
# SC2154
# SC2064 var expands now
# SC2128 an array name is reused as a normal var

clean:
	rm -f src/easydeb.sh src/easydeb-template src/libeasydeb.pc extra/postinst extra/prerm man/*.adoc po/man/*/*.adoc
