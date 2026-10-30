#!/bin/sh

CONFIG="${HOME}/.config/nixos-flake"
SRC="$(cd "$(dirname "${0}")" && pwd)"


# setting hostname
if [ -z "${1}" ]; then
    printf "Automatically detecting hostname...\n\n"
    HOSTNAME="$(hostname)"
else
    printf "Found hostname from command line argument...\n\n"
    HOSTNAME="${1}"
fi

# setting username
if [ -z "${2}" ]; then
    printf "Automatically detecting username...\n\n"
    USERNAME="$(whoami | tr -d '\n')"
else
    printf "Found username from command line argument...\n\n"
    USERNAME="${2}"
fi

# creating config dir
if [ -d "${CONFIG}" ]; then
    printf "ERROR: \"%s\" already exists\n\n" "${CONFIG}"
    exit 1
else
    mkdir -pv "${CONFIG}"
    echo
fi

# copying flake templates
cp -v "${SRC}/flake.nix" "${SRC}/configuration.nix" "${CONFIG}"
echo

# applying variables to templates
find "${CONFIG}" -type f -print0 | xargs -0 sed -i "s|<hostname>|${HOSTNAME}|g"
find "${CONFIG}" -type f -print0 | xargs -0 sed -i "s|<user>|${USERNAME}|g"

# coping system config
printf "Coping hardware configuration from /etc/nixos\n\n"
cp -v /etc/nixos/hardware-configuration.nix "${CONFIG}"
echo

# rebuilding config
printf "Building NixOS configuration\n\n"
nixos-rebuild switch --use-remote-sudo --flake "${CONFIG}#${HOSTNAME}"
