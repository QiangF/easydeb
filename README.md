# easydeb
[![Deployment - Stable](https://img.shields.io/drone/build/easydeb/easydeb/stable?label=stable&logo=drone&server=https%3A%2F%2Fdrone.hunterwittenborn.com)](https://drone.hunterwittenborn.com/easydeb/easydeb/branches)
[![Deployment - Beta](https://img.shields.io/drone/build/easydeb/easydeb/beta?label=beta&logo=drone&server=https%3A%2F%2Fdrone.hunterwittenborn.com)](https://drone.hunterwittenborn.com/easydeb/easydeb/branches)
[![Deployment - Alpha](https://img.shields.io/drone/build/easydeb/easydeb/alpha?label=alpha&logo=drone&server=https%3A%2F%2Fdrone.hunterwittenborn.com)](https://drone.hunterwittenborn.com/easydeb/easydeb/branches)

easydeb is a packaging tool for Debian and Ubuntu based systems that aims to be simple and easy to use, whilst still remaining just as powerful as standard Debian tooling.

## Installing
The recommended way to install easydeb is through the interactive installer. This will set up the needed repositories on your system, allow you to choose which easydeb release you want, as well as provide options for extra utilities for use with easydeb.

You can use the installer by running the following:

```sh
bash -c "$(wget -qO - 'https://shlink.easydeb.org/install')"
```

If you'd like to install easydeb in a different manner (such as if you want to install from the MPR or with Docker), you can find instructions for such in [easydeb Docs](https://docs.easydeb.org/installing).

## Building
See [BUILDING.md](./BUILDING.md).

## Contributing
See [CONTRIBUTING.md](./CONTRIBUTING.md).

## Usage
Online documentation can be found in the aformentioned [documentation](https://docs.easydeb.org).
Help with available usage can also be found after installation with `easydeb --help`.

## Support
See [Obtaining Support](https://docs.easydeb.org/support/obtaining-support) in the easydeb Docs.

## Donate
Thank you to the following companies who have generously given resources to help the easydeb project:

[Inedo](https://inedo.com/): For their universal package manager and Docker registry tool, [ProGet](https://inedo.com/proget). ProGet is used in the easydeb project to manage both Debian packages and Docker images. In addition, ProGet also supports private repositories and registries, as well as numerous package formats, including RPM, NuGet, and npm.

If you or your own organization finds easydeb to be useful, please consider [donating](https://easydeb.org/donate).
