#!/bin/sh

set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
errors=

link_skill_directory() {
    source=$1
    target=$2
    parent=$(dirname "$target")

    if [ ! -e "$source" ]; then
        printf 'Source does not exist: %s\n' "$source" >&2
        return 1
    fi

    if [ -L "$target" ]; then
        if [ "$(readlink "$target")" = "$source" ]; then
            printf 'Already linked: %s\n' "$target"
            return
        fi
    elif [ -e "$target" ]; then
        printf 'Conflicting path exists: %s\n' "$target" >&2
        return 1
    fi

    mkdir -p "$parent"
    ln -s "$source" "$target"
    printf 'Linked: %s -> %s\n' "$target" "$source"
}

if ! stow --dir="$repo/home" --target="$HOME" --restow --ignore='^powershell$' shell terminal; then
    errors="${errors}
- Failed to apply shell and terminal packages"
fi

if ! stow --dir="$repo/home/config" --target="$HOME" --restow git nvim; then
    errors="${errors}
- Failed to apply Git and Neovim packages"
fi

if ! link_skill_directory "$repo/.agents/skills" "$HOME/.agents/skills"; then
    errors="${errors}
- Failed to link agent skills"
fi

if [ -n "$errors" ]; then
    printf 'Stow completed with errors:%s\n' "$errors" >&2
    exit 1
fi
