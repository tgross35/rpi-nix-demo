#!/bin/sh

set -eux

if [ "$(id -u)" -ne 0 ]; then
	echo "Must be run as root"
	exit 1
fi

nixos-rebuild switch --flake ./#kiwi
