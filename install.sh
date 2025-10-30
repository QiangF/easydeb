#!/usr/bin/env bash
# The installation script for easydeb. This is the script that's shown and gets ran from https://easydeb.org.
set -e

# Handy env vars.
MAKEDEB_RELEASE="${MAKEDEB_RELEASE:-}"
easydeb_url='easydeb.org'
color_normal="$(tput sgr0)"
color_bold="$(tput bold)"
color_green="$(tput setaf 77)"
color_orange="$(tput setaf 214)"
color_blue="$(tput setaf 14)"
color_red="$(tput setaf 202)"
color_purple="$(tput setaf 135)"
noninteractive_mode=0
apt_args=()

# Handy functions.
msg() {
    echo "${color_blue}[>]${color_normal} ${1}"
}

error() {
    echo "${color_red}[!]${color_normal} ${1}"
}

question() {
    echo "${color_purple}[?]${color_normal} ${1}"
}

die_cmd() {
    error "${1}"
    exit 1
}

answered_yes() {
    if [[ "${1}" == "" || "${1,,}" == "y" ]]; then
        return 0
    else
        return 1
    fi
}

# Pre-checks.
if [[ "${UID}" == "0" ]]; then
    die_cmd "This script is not allowed to be run under the root user. Please run as a normal user and try again."
fi

# Program start.
echo "-------------------------"
echo "${color_green}[#]${color_normal} ${color_orange}easydeb Installer${color_normal} ${color_green}[#]${color_normal}"
echo "-------------------------"
echo

if ! echo "${-}" | grep -q i; then
    msg "Running in noninteractive mode."
    noninteractive_mode=1
    export DEBIAN_FRONTEND=noninteractive
    apt_args+=('-y')
fi

msg "Ensuring needed packages are installed..."
if ! sudo apt-get update "${apt_args[@]}"; then
    die_cmd "Failed to update APT cache."
fi

missing_dependencies=()
dpkg-query -W 'wget' > /dev/null 2>&1 || missing_dependencies+=('wget')
dpkg-query -W 'gpg' > /dev/null 2>&1 || missing_dependencies+=('gpg')

if ! ( test -z "${missing_dependencies[*]}" || sudo apt-get install "${apt_args[@]}" --mark-auto "${missing_dependencies[@]}" ); then
    die_cmd "Failed to install needed packages."
fi

echo

if (( "${noninteractive_mode}" )) && [[ "${MAKEDEB_RELEASE:+x}" == '' ]]; then
    error "The script was ran in noninteractive mode, but no easydeb package was specified to install."
    die_cmd "Please specify a package to install via the 'MAKEDEB_RELEASE' environment variable."
elif [[ "${MAKEDEB_RELEASE:+x}" == '' ]]; then
    msg "Multiple releases of easydeb are available for installation."
    msg "Currently, you can install one of 'easydeb', 'easydeb-beta', or"
    msg "'easydeb-alpha'."
    
    while true; do
        read -p "$(question "Which release would you like? ")" MAKEDEB_RELEASE

        if ! echo "${MAKEDEB_RELEASE}" | grep -qE '^easydeb$|^easydeb-beta$|^easydeb-alpha$'; then
            error "Invalid response: ${MAKEDEB_RELEASE}"
            continue
        fi

        break
    done
    
    echo
fi

case "${MAKEDEB_RELEASE}" in
    easydeb|easydeb-alpha|easydeb-beta)
        ;;
    *)
        echo
        error "Invalid \$MAKEDEB_RELEASE: '${MAKEDEB_RELEASE}'"
        exit 1 ;;
esac

msg "Setting up easydeb APT repository..."
if ! wget -qO - "https://proget.${easydeb_url}/debian-feeds/easydeb.pub" | gpg --dearmor | sudo tee /usr/share/keyrings/easydeb-archive-keyring.gpg 1> /dev/null; then
    die_cmd "Failed to set up easydeb APT repository."
fi
echo "deb [signed-by=/usr/share/keyrings/easydeb-archive-keyring.gpg arch=all] https://proget.${easydeb_url} easydeb main" | sudo tee /etc/apt/sources.list.d/easydeb.list 1> /dev/null

msg "Updating APT cache..."
if ! sudo apt-get update "${apt_args[@]}"; then
    die_cmd "Failed to update APT cache."
fi

echo
msg "Installing '${MAKEDEB_RELEASE}'..."
if ! sudo apt-get install "${apt_args[@]}" -- "${MAKEDEB_RELEASE}"; then
    die_cmd "Failed to install package."
fi

msg "Finished! If you need help of any kind, feel free to reach out:"
echo
msg "${color_bold}easydeb Homepage:${color_normal}            https://${easydeb_url}"
msg "${color_bold}easydeb Package Repository:${color_normal}  https://mpr.${easydeb_url}"
msg "${color_bold}easydeb Documentation:${color_normal}       https://docs.${easydeb_url}"
msg "${color_bold}easydeb Support:${color_normal}             https://docs.${easydeb_url}/support/obtaining-support"
echo
msg "Enjoy easydeb!"

# vim: set sw=4 expandtab:
