# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Note that the `[Unreleased]` section contains all changes that haven't yet made it to the `stable` branch.

## Unreleased

### Added
- shellcheck lint in Makefile

### Removed
- rm arch info functios

### Fixed
- typo post-package

### Changed
- trying to satisfy shellcheck
- some double quotes in easydeb.sh.in

## 0.7.0 2026-22-04

### Added
- strip options by type
- ZIPMAN with MAN_DIRS
- pre_build hook and buildflags extensions
- readded clean build folders
- readded hold-vcs
- readded no-extract
- readded no-prepare
- doc environment variables
- readded skip-checksums
- readded rm-docs  rm-emptydirs  rm-libtool  purge  rm-staticlibs
- doc pkgbuild2debbuild-helper
- Priority and Section in control
- Readded --verify-source
- fallback in srcdir for maintainer scripts
- warn deprecated arch linux variables
- lint maintainer scripts
- lint section/priority
- check apt < 3.1.9 for --mark-auto
- no persist privilege config
- gpg source pkg signatures

### Removed
- executable checks conflict with DEBBUILD

### Changed
- refactor check_missing_dependencies
- reverting 51cb302 cleaned up some dead code
- clarified what's broken in conf
- mark-auto bug mitigation
- doc, source packages are custom
- mv lint_debbuild/maintainer.sh inside util/debbuild.sh

### Fixed
- prerm, correct link only removal
- fix ident of checksums in .dsc
- remove hard dependency on locales
- typo no-confirm
- separate messages from lint progress dots

## 0.6.0 2025-11-16

### Added
- no code of conduct
- make install
- CARCH in man
- EASYDEB-EXTENSION in other man
- missing gettext

### Removed
- cleaned up some dead code

### Changed
- default install /usr/local
- translations in prefix
- cleaned up easydeb.conf
- refactor
- test repo for tests
- prefix for install scripts
- hardening of privilege escalation
- prefix for perl and python script

### Fixed
- clarify documentation
- fix srcinfo makedepends
- fix strip/gzip check
- libeasydeb.pc
- check firejail profile folder exist

## 0.5.1 2025-10-31

### Added
- Readded, lint in fakeroot, for pkgver

### Changed
- arch/distro sources are additive
- makedepends renamed to builddepends, legacy fallback

### Fixed
- missing skip-pgp-check in completions

## 0.5.0 - 2025-10-01

### Added
- enhances control field
- messages translation placeholder
- man translation placeholder
- `--no-prelint` no lint before building, other minor lint usability improvements
- toggle color in python module
- AUR check, for registering in the AUR
- translation of python and perl scripts
- python bytecode management extension
- pre-deb extension hook
- rm-local extension, remove local from path
- firejail profile
- build source package

### Removed
- removed DEBBUILD from repo
- no lint checks in fakeroot (bad idea?)
- rm deprecated --printsrcinfo

### Changed
- tests on repo, not installed easydeb
- refresh hidden options
- refresh building
- refactor building
- distro/arch dependencies are additive
- no prelint with --print-srcinfo --print-control

### Fixed
- fixed EASYDEB_DISTRO_CODENAME
- fix tests
- man corrections/formating
- fix version in man
- fix srcinfo missing fields
- updated bash completions
- 0 installed size for print-control
- error handling of build dependencies
- fix sudo tests
- various version fixes
- handle virtual packages when checking mising dependencies
- rm --print-pgp-check from bash completions
- don't generate checksums for hg

## 0.0.1 - 2025-08-05
### Added
- Readded mercurial
- DEBBUILD

### Changed
- mass renaming
- full git clone
- -r remove only added packages
- Support for `predepends`, `recommends` and `suggests` arrays in DEBBUILD files
- Backward compatibility with `optdepends` and `PKGBUILD`
- reorder control
- pkgrel is optional
- Refactor priviledge escalation
- Configuration for alternate priviledge escalation methods

### Fixed
- Fixed bug, only check build and check dependencies, not dependencies
- Fixed bug, installed size
- Fixed bug, duplicates in SRCINFO
- Documenting control_fields
- Fixed zipman
- partial fixes for easydeb.conf
- --no-check ignore checkdepends

## [16.0.0] - 2022-10-10
### Added
- Added `CURRENT_VERSION` variable in Makefile to specify version during builds.
- Added `--no-build` and `--no-check` options (#211).
- Added extension support (#212).
- Format makedeb-styled message calls (`msg`, `msg2`, `warning`, etc.) in PKGBUILD functions with a prefix (#212).
- Added support for the `NO_COLOR` environment variable (#188).
- Allow `MAKEDEB_DPKG_ARCHITECTURE` and `MAKEDEB_DISTRO_CODENAME` to be overwritten by the user (#227).

### Removed
- Dropped support for VCS systems besides Git and SVN (#210).

### Fixed
- Fixed bug where dotfiles are found in the package root (#229).

## [15.1.0] - 2022-06-29
### Added
- Add support for `:` characters in dependencies (#202).

## [15.0.2] - 2022-06-05
### Fixed
- Error properly when a needed VCS package isn't installed (#197).
- Add `--no-color` option to disable colored output from makedeb (#200).
- Add missing newline in `makedeb --mpr-check` output.

## [15.0.1] - 2022-05-25
### Fixed
- Convert relationship operators for dependencies defined in `package()` (#191).

## [15.0.0] - 2022-05-22
### Changed
- Require `pkgver` to start with a digit (#186).

## [14.1.3] - 2022-05.21
### Added
- Add support for custom installing directories during builds (#61).
- Add support for `|` characters in dependency fields.
- Add CLI options to print makedeb-styled message (#156).
- Show error when trying to build Pacstall (#179).

### Fixed
- Allow epochs and pkgrels in dependency version restrictors (#182).

## [14.1.2] - 2022-05-07
### Fixed
- Add compatibility alias for `--print-srcinfo` (#173).

## [14.1.1] - 2022-04-30
### Added
- Added `--pass-env` option to pass the user's enviroment variables to `sudo` calls.
- Added `--allow-downgrades` to pass the option to `apt` calls.

### Fixed
- Add conffiles to built packages (#168).

## [14.1.0] - 2022-04-30
### Added
- Add `build-essential` as a dependency to install makedeb.

## [14.0.5] - 2022-04-29
### Fixed
- Add missing '-z' flag to 'tar' commands used to create gz archives in built packages.

## [14.0.4] - 2022-04-29
### Fixed
- Fix unknown error when checking hashsums with `--skip-pgp-check`.

## [14.0.2] - 2022-04-19
### Fixed
- Revert ZSTD support in built archives, as Debian 11 doesn't support them (#158).

## [14.0.1] - 2022-04-19
### Fixed
-  Fix '--no-confirm' not working properly during builds (#157).

## [14.0.0] - 2022-04-16
### Added
- Added `BUILDING.md`.

### Changed
- Show a warning when using Arch Linux styled architectures (those can be seen from the output of `uname -p`). Such architectures are still allowed for builds, but makedeb prompts the user to switch the architecture listing in the PKGBUILD to the Debian styled one (which can be seen from the output of `dpkg --print-architecture`).
- Updated `CONTRIBUTING.md` with better guidelines.
- Require `pkgdesc` to not be empty and contain characters other than spaces.
- Show warning when `pkgdesc` or a maintainer entry isn't present in PKGBUILDs.
- Show warning when more than one maintainer is specified.
- Disallow distribution and architecture-specific variables from pairing up with each other (#150).
- Require sources with distribution or architecture extensions in the variable name to have a matching hashsum entry with the same extensions (#150).
- Update format of .SRCINFO files.

### Deprecated
- An architecture listing of `any` now sets the package architecture to the system's DPKG architecture (as required by the [Debian control file specification](https://www.debian.org/doc/debian-policy/ch-controlfields.html#s-f-architecture)). Previously `any` was automatically converted to `all` (which identifies an architecture-independent package), and using `all` now fulfills that purpose.
- Removed the `--ignorearch`, `--nodeps`, `--geninteg`, `-Q`/`--no-fields`, and `-v`/`--distro-packages` options. `--ignorearch`, `--nodeps`, and `--geninteg`, should now be replaced with their hyphen-separated counterparts, with those being `--ignore-arch`, `--no-deps`, and `--gen-integ` respectively. All other previously mentioned options have been fully removed.

### Fixed
- Implemented a changelog (#145).
- Moved all code to `src/makepkg` codebase (#130).
- Disabled all colored output if file descriptor 2 isn't a terminal (#81).
- Allow `pkgver` to include all characters allowed in the [Debian control file specification](https://www.debian.org/doc/debian-policy/ch-controlfields.html#s-f-version).
- Don't require `pkgver` to start with a number.
