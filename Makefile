CURRENT_VERSION ?= 0.0.1
FILESYTEM_PREFIX ?=

.ONESHELL:

all:
	true

prepare:
	# easydeb.
	cat src/easydeb.sh.in | sed -e 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' \
	-e 's|@EASYDEB_RELEASE@|$(RELEASE)|' \
	-e 's|@EASYDEB_INSTALLATION_SOURCE@|$(TARGET)|' \
	-e 's|@FILESYSTEM_PREFIX@|$(FILESYSTEM_PREFIX)|' > src/easydeb.sh
	# man pages.
	cat man/easydeb.8.adoc.in | \
	sed 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' > man/easydeb.8.adoc
	cat man/easydeb-extension.5.adoc.in | \
	sed 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' > man/easydeb-extension.5.adoc
	cat man/debbuild.5.adoc.in | \
	sed 's|@EASYDEB_VERSION@|$(CURRENT_VERSION)|' > man/debbuild.5.adoc

package:
	# easydeb
	install -Dm755 src/easydeb.sh '$(DESTDIR)/usr/bin/easydeb'
	# functions
	cd src/functions
	find . -type f -exec install -Dm 644 '{}' '$(DESTDIR)/usr/share/easydeb/{}' \;
	# extensions
	cd ../extensions
	find . -type f -exec install -Dm 644 '{}' '$(DESTDIR)/usr/lib/easydeb/{}' \;
	cd ../..
	# conf
	install -Dm644 src/easydeb.conf '$(DESTDIR)/etc/easydeb.conf'
	# easydeb-template
	install -Dm755 src/easydeb-template '$(DESTDIR)/usr/bin/easydeb-template'
	# bash completions
	install -Dm644 completions/easydeb.bash '$(DESTDIR)/usr/share/bash-completion/completions/easydeb'
	# firejail profile
	install -Dm644 extra/easydeb.profile '$(DESTDIR)/usr/share/easydeb/easydeb.profile'
	# doc
	install -Dm644 'README.md' "$(DESTDIR)/usr/share/doc/easydeb/readme"
	install -Dm644 'CHANGELOG.md' "$(DESTDIR)/usr/share/doc/easydeb/changelog"
	gzip "$(DESTDIR)/usr/share/doc/easydeb/changelog"
	# man pages
	asciidoctor -b manpage man/easydeb.8.adoc -o "$(DESTDIR)/usr/share/man/man8/easydeb.8"
	asciidoctor -b manpage man/easydeb-extension.5.adoc -o "$(DESTDIR)/usr/share/man/man5/easydeb-extension.5"
	asciidoctor -b manpage man/debbuild.5.adoc -o "$(DESTDIR)/usr/share/man/man5/debbuild.5"

# Compile and install .mo files
messages-install-compile-translations:
	@for po in po/easydeb/*.po; do \
		lang=$$(basename "$$po" .po); \
		target="$(DESTDIR)/usr/share/locale/$$lang/LC_MESSAGES/easydeb.mo"; \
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
				install -d "$(DESTDIR)/usr/share/man/$${target_lang}/man8"; \
				asciidoctor -b manpage -o "$(DESTDIR)/usr/share/man/$${target_lang}/man8/easydeb.8" "$$lang/easydeb.8.adoc"; \
			fi; \
			if [ -f "$$lang/debbuild.5.adoc" ]; then \
				install -d "$(DESTDIR)/usr/share/man/$${target_lang}/man5"; \
				asciidoctor -b manpage -o "$(DESTDIR)/usr/share/man/$${target_lang}/man5/debbuild.5" "$$lang/debbuild.5.adoc"; \
			fi; \
			if [ -f "$$lang/easydeb-extension.5.adoc" ]; then \
				install -d "$(DESTDIR)/usr/share/man/$${target_lang}/man5"; \
				asciidoctor -b manpage -o "$(DESTDIR)/usr/share/man/$${target_lang}/man5/easydeb-extension.5" "$$lang/easydeb-extension.5.adoc"; \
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

clean:
	rm src/easydeb.sh man/*.adoc po/man/*/*.adoc
