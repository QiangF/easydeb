# easydeb

easydeb is a packaging tool for Debian and Ubuntu based systems that aims to be simple and easy to use, whilst still remaining just as powerful as standard Debian tooling.

It's a fork of makedeb, that in turn is a fork of makepkg from Arch. The tool, is very similar to makepkg.

It's early days, expect issues.

## Installing
The recommended way to install easydeb is through the [releases](https://gitea.com/easydeb/easydeb/releases).

Once you have it installed, you can also use the DEBBUILD for easydeb to package its self.:

```
git clone https://gitea.com/easydeb/easydeb-git
cd easydeb-git
easydeb
```

## Building
See [BUILDING.md](./BUILDING.md).

## Contributing
See [CONTRIBUTING.md](./CONTRIBUTING.md).

## Usage
See:
```
man debbuild # DEBBUILD format
man easydeb # command
easydeb --help
```

## See also

[DEBBUILDs](https://gitea.com/DUR), a collection of building profiles.

DEBBUILD for [pkgbuild2debbuild-helper](https://gitea.com/easydeb/pkgbuild2debbuild-helper-git), helper for converting PKGBUILDs to DEBBUILDs.

