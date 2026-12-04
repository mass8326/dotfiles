{
  description = "Home Manager configuration";

  # Standalone home-manager for non-NixOS machines (Arch, ...). chezmoi deploys
  # this directory to ~/.config/home-manager (rendering flags.nix.tmpl). Update the lock in the
  # source with `nfu`. NixOS hosts live in a separate repo with its own lock.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-code = {
      url = "github:sadjow/claude-code-nix?ref=v2.1.332";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    {
      nixpkgs,
      home-manager,
      claude-code,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      legacyPackages.${system} = pkgs;

      # Consumed by the separate NixOS repo
      homeModules.default = ./home.nix;
      overlays.default = claude-code.overlays.default;

      # nh home switch (or: home-manager switch)
      homeConfigurations.mass = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          { nixpkgs.overlays = [ claude-code.overlays.default ]; }
          ./home.nix
          ./flags.nix
        ];
      };
    };
}
