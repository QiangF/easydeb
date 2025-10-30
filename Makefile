CONFIG_FILE = $(shell cat .data.json)
CURRENT_VERSION = ?= git
FILESYTEM_PREFIX ?=

.ONESHELL:

all:
	true

prepare:
	# easydeb.
	cd src/
	sed -i 's|{EASYDEB_VERSION}|$(CURRENT_VERSION)|' main.sh
	sed -i 's|{EASYDEB_RELEASE}|$(RELEASE)|' main.sh
	sed -i 's|{EASYDEB_INSTALLATION_SOURCE}|$(TARGET)|' main.sh
	sed -i 's|{FILESYSTEM_PREFIX}|$(FILESYSTEM_PREFIX)|' main.sh
	find ./main.sh functions/ -type f -exec sed -i 's|^.*# COMP_RM$$||' '{}' \;
	cd ../
	
	# man pages.
	sed -i 's|$$$${EASYDEB_VERSION}|$(CURRENT_VERSION)|' man/easydeb.8.adoc
	sed -i 's|$$$${EASYDEB_VERSION}|$(CURRENT_VERSION)|' man/debbuild.5.adoc

# Compile and install .mo files
install-messages-translations:
	@for po in po/easydeb/*.po; do \
		lang=$$(basename "$$po" .po); \
		target="$(DESTDIR)/usr/share/locale/$$lang/LC_MESSAGES/easydeb.mo"; \
		install -d "$$(dirname "$$target")"; \
		msgfmt -o "$$target" "$$po"; \
	done

# Generate translated man pages from po files
translate-manpages:
	po4a po4a.cfg --no-update

# Install translated man pages
install-man-translations: translate-manpages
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

package:
	# bash completions
	install -Dm 644 ./completions/easydeb.bash '$(DESTDIR)/usr/share/bash-completion/completions/easydeb'
	# easydeb
	cd src/
	install -Dm 755 ./main.sh '$(DESTDIR)/usr/bin/easydeb'
	# functions
	cd functions/
	find ./ -type f -exec install -Dm 644 '{}' '$(DESTDIR)/usr/share/easydeb/{}' \;
	cd ../
	# extensions
	cd extensions/
	find ./ -type f -exec install -Dm 644 '{}' '$(DESTDIR)/usr/lib/easydeb/{}' \;
	cd ../
	# conf
	install -Dm 644 ./easydeb.conf '$(DESTDIR)/etc/easydeb.conf'
	# easydeb-template
	install -Dm 755 ./easydeb-template '$(DESTDIR)/usr/bin/easydeb-template'
	cd ../
	# man pages
	asciidoctor -b manpage man/easydeb.8.adoc -o "$(DESTDIR)/usr/share/man/man8/easydeb.8"
	asciidoctor -b manpage man/easydeb-extension.5.adoc -o "$(DESTDIR)/usr/share/man/man5/easydeb-extension.5"
	asciidoctor -b manpage man/debbuild.5.adoc -o "$(DESTDIR)/usr/share/man/man5/debbuild.5"
