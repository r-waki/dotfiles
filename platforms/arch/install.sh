#!/bin/sh

set -eu

if [ "$(id -u)" -eq 0 ]; then
    sudo=
else
    sudo=sudo
fi

repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
packages_file="$repo/platforms/arch/packages.txt"

$sudo pacman -Syu --needed --noconfirm

packages=
missing=
while IFS= read -r package || [ -n "$package" ]; do
    [ -z "$package" ] && continue
    if pacman -Si "$package" >/dev/null 2>&1; then
        packages="$packages $package"
    else
        missing="$missing $package"
    fi
done < "$packages_file"

if [ -n "$packages" ]; then
    # shellcheck disable=SC2086
    $sudo pacman -S --needed --noconfirm $packages
fi

if [ -n "$missing" ]; then
    printf 'Packages unavailable from configured pacman repositories:%s\n' "$missing" >&2
fi

"$repo/platforms/common/stow.sh"
