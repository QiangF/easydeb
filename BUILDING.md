# Building easydeb
The following instructions are for people who want to create their own packaging for easydeb without using easydeb it self.

The recommended way to build/package is with easydeb it self from the release by following the [standard installation instructions](./README.md/#installing).

## Cloning the easydeb repository.
First, you need to clone the easydeb repositories:

```sh
git clone 'https://gitea.com/easydeb/easydeb'
git clone 'https://gitea.com/easydeb/easydeb-git'
```

easydeb is the real repo, easydeb-git is the DEBBUILD for packaging easydeb with it self.

## Building easydeb

### Prerequisites

You need a few packages in order to build easydeb. Look at the variable `builddepends` in  `easydeb-git/DEBBUILD`. They should be:

```
asciidoctor
git
make
jq
```

easydeb also has some runtime dependencies. Look at the variables `depends` and `suggests` in  `easydeb-git/DEBBUILD`. They should be:

depends:
```
apt
binutils
build-essential
curl
fakeroot
file
gettext
gawk
libarchive-tools
lsb-release
python3
python3-apt
zst
```

suggests:
```
subversion
mercurial
```

(note that the listed dependencies will apply to that of Debian/Ubuntu - if you're packaging for a different distribution, you may need to change them):

### Building
After you have the needed build dependencies installed, run the following command from the root of your repository:

```sh
make prepare RELEASE="{release}" TARGET="{target}" FILESYSTEM_PREFIX="{filesystem_prefix}" ETC_PREFIX="{etc_prefix}" CURRENT_VERSION="{version}"
make package DESTDIR="{pkgdir}" FILESYSTEM_PREFIX="{filesystem_prefix}" ETC_PREFIX="{etc_prefix}"
```
or
```sh
make install DESTDIR="{pkgdir}" RELEASE="{release}" TARGET="{target}" FILESYSTEM_PREFIX="{filesystem_prefix}" ETC_PREFIX="{etc_prefix}" CURRENT_VERSION="{version}"
```

`{version}` should contain the version of easydeb you're packaging, without a `v` prefix (so you would use `0.5.1` instead of `v0.5.1`)

`{release}` documents the release channel, for example `stable` or `unstable`.

`{target}` documents the target of the packaging. For example `apt` or `debbuild`.

`{pkgdir}` should be the location you want to install easydeb to. Binaries automatically install into `/usr` after your specified prefix, so don't enter that as part of your directory.
 
`{filesystem_prefix}` sets the prefix for almost everything to install to, default is `/usr/local`

`{etc_prefix}` sets the prefix for `etc` to install to, default is `/usr/local`
