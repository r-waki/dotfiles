{ config, ... }:
let
  skillRoot = ../../../.agents/skills;
  skillLinks = builtins.listToAttrs (
    builtins.map (name: {
      name = ".agents/skills/${name}";
      value.source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dotfiles/.agents/skills/${name}";
    }) (builtins.filter
      (name: builtins.pathExists (skillRoot + "/${name}/SKILL.md"))
      (builtins.attrNames (builtins.readDir skillRoot)))
  );
in
{
  home.file = {
    ".bashrc".source = ../../../bash/bashrc;
    ".bash_aliases".source = ../../../bash/bash_aliases;
    ".zshrc".source = ../../../zsh/zshrc;
    ".config/starship.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh/starship.toml";
    ".tmux.conf".source = ../../../tmux/tmux.conf;
    ".config/nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nvim";
  } // skillLinks;
}
