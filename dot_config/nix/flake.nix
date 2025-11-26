{
  description = "MacOS Nix configuration";

  inputs = {
    # Nix repository
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # nix-darwin
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # Use nix instead of brew to install homebrew packages.
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";

    # Homebrew taps / repositories.
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      nix-homebrew,
      # vscode-langservers-extracted,
      ...
    }@inputs:
    let
      system = nixpkgs.stdenv.hostPlatform.system;

      packages = import ./packages.nix;

      macosModule = import ./macos.nix {
        inherit inputs;
        system = "aarch64-darwin";
        pkgs = import nixpkgs {
          system = "aarch64-darwin";
          config.allowUnfree = true;
        };
        lib = nixpkgs.lib;
      };

    in
    {
      darwinConfigurations = builtins.listToAttrs (
        map (host: {
          name = host.hostname;
          value = nix-darwin.lib.darwinSystem {
            system = "aarch64-darwin";
            modules = [
              (
                { pkgs, ... }:
                {
                  # allowUnfree is required to install some packages that are not "free" software.
                  nixpkgs.config.allowUnfree = true;
                  # Necessary for using flakes on this system.
                  nix.settings.experimental-features = "nix-command flakes";
                  # Disable to be usable with determinate nix or lix
                  nix.enable = false;
                  # Used for backwards compatibility, please read the changelog before changing.
                  # $ darwin-rebuild changelog
                  system.stateVersion = 6;
                  # The platform the configuration will be used on.
                  nixpkgs.hostPlatform = "aarch64-darwin";
                  # Set Git commit hash for darwin-version.
                  system.configurationRevision = self.rev or self.dirtyRev or null;
                }
              )
              inputs.nix-homebrew.darwinModules.nix-homebrew
              packages
              host.module
            ];
            specialArgs = {
              inherit inputs;
              userName = host.userName;
            };
          };
        }) macosModule.hosts
      );
    };
}
