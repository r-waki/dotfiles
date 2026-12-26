#!/bin/sh

set -eu

if [ "$(id -u)" -eq 0 ]; then
    sudo=
else
    sudo=sudo
fi

repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
packages_file="$repo/platforms/ubuntu/packages.txt"

$sudo apt-get update

available=
missing=
while IFS= read -r package || [ -n "$package" ]; do
    [ -z "$package" ] && continue
    if apt-cache show "$package" >/dev/null 2>&1; then
        available="$available $package"
    else
        missing="$missing $package"
    fi
done < "$packages_file"

if [ -n "$available" ]; then
    # shellcheck disable=SC2086
    $sudo apt-get install -y $available
fi

if [ -n "$missing" ]; then
    printf 'Packages unavailable from configured APT repositories:%s\n' "$missing" >&2
fi

"$repo/platforms/common/stow.sh"
