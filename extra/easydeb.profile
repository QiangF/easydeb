# Firejail profile for easydeb
# Description: A utility to automate the building of Debian packages
# This file is overwritten after every install/update
quiet
# Persistent local customizations
include easydeb.local
# Persistent global definitions
#include globals.local

ignore blacklist ${PATH}/dpkg*
ignore noblacklist /var/lib/pacman

# Redirect
include makepkg.profile
