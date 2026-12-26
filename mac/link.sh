#!/bin/sh

set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

link_file() {
    source=$1
    target=$2
    parent=$(dirname "$target")

    if [ ! -e "$source" ]; then
        printf 'Source does not exist: %s\n' "$source" >&2
        exit 1
    fi

    if [ -L "$target" ]; then
        if [ "$(readlink "$target")" = "$source" ]; then
            printf 'Already linked: %s\n' "$target"
            return
        fi
    elif [ -e "$target" ]; then
        printf 'Conflicting path exists: %s\n' "$target" >&2
        exit 1
    fi

    mkdir -p "$parent"
    ln -s "$source" "$target"
    printf 'Linked: %s -> %s\n' "$target" "$source"
}

link_file "$repo/bash/bashrc" "$HOME/.bashrc"
link_file "$repo/bash/bash_aliases" "$HOME/.bash_aliases"
link_file "$repo/zsh/zshrc" "$HOME/.zshrc"
link_file "$repo/zsh/starship.toml" "$HOME/.config/starship.toml"
link_file "$repo/tmux/tmux.conf" "$HOME/.tmux.conf"
link_file "$repo/nvim" "$HOME/.config/nvim"
link_file "$repo/.agents/skills" "$HOME/.agents/skills"
