{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  profileInput = "work";
in
{
  home.username = "donato";
  home.homeDirectory = "/home/donato";

  imports = [

    # Services
    ../../modules/home/services/pueue.nix

    # Other
    inputs.sops-nix.homeManagerModules.sops
    (import ../../modules/home/development/secrets.nix {
      inherit profileInput config lib;
    })
    (import ../../modules/home/development/nvimdeps.nix {
      inherit pkgs;
      javahome = pkgs.temurin-bin-17;
      lsjavahome = pkgs.temurin-bin-25;
    })
    (import ../../modules/home/programs/git.nix {
      inherit profileInput config lib;
    })
    (import ../../modules/home/programs/zsh.nix {
      inherit pkgs;
    })
    (import ../../modules/home/programs/zsh.nix {
      inherit pkgs;
    })
  ];

  home.packages = with pkgs; [
    maven # java projects build automation tool
    nodejs_24 # frontend projects
    starship # better shell prompt
    fzf # fuzzy finder
    sops # secret operations
    age # dev encryption
    python3 # python 3
    xdg-utils # xdg-utils
    bruno-cli # bruno cli
    zip # zip
    unzip # unzip
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.
}
