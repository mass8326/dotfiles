# https://home-manager-options.extranix.com
# Shared home-manager module. Used standalone through ./flake.nix on any distro,
# where chezmoi renders flags.nix, and imported by the separate NixOS repo, which
# sets `my.*` per host. Must not depend on NixOS.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.my) desktop dev;
in
{
  options.my = {
    desktop = lib.mkEnableOption "desktop GUI";
    dev = lib.mkEnableOption "development environment";
  };

  config = lib.mkMerge [
    {
      home = {
        username = "mass";
        homeDirectory = "/home/mass";
        stateVersion = "25.11";
        # https://search.nixos.org/packages
        packages = with pkgs; [
          chezmoi
          git
          ncdu
          rsync
          tmux
        ];
      };
      programs = {
        btop.enable = true;
        fastfetch.enable = true;
        fd.enable = true;
        fzf.enable = true;
        home-manager.enable = lib.mkDefault true;
        neovim = {
          enable = true;
          # init.lua is managed by chezmoi; pass HM's provider settings via the wrapper
          sideloadInitLua = true;
          withPython3 = false;
          withRuby = false;
        };
        nh = {
          enable = true;
          # NH_FLAKE for standalone use; the NixOS repo overrides it with its own path
          flake = lib.mkDefault "${config.xdg.configHome}/home-manager";
          clean.enable = true;
          clean.extraArgs = "--keep-since 4d --keep 3";
        };
        xplr.enable = true;
      };
    }

    # LSPs, formatters, debuggers and treesitter parsers for neovim (replaces mason)
    (lib.mkIf dev (import ./neovim.nix { inherit lib pkgs; }))

    (lib.mkIf dev {
      home.packages = with pkgs; [
        claude-code
        deadnix
        fio
        # `nom`: build progress for nix-direnv rebuilds in repos whose .envrc pipes through it
        nix-output-monitor
        nixd
        nixfmt
        statix
      ];
      programs = {
        direnv = {
          enable = true;
          enableZshIntegration = true;
          nix-direnv.enable = true;
        };
        jq.enable = true;
        lazydocker.enable = true;
        lazygit = {
          enable = true;
          enableZshIntegration = true;
        };
        npm.enable = true;
      };
    })

    (lib.mkIf (dev && desktop) {
      home.packages = with pkgs; [
        docker-credential-helpers
        git-credential-manager
      ];
    })
  ];
}
