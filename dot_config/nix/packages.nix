{ pkgs, ... }:
let

  overlays = [
    # Beispiel: global overlay
    # (final: prev: {
    # myGlobalPkg = prev.hello;
    # })
  ];
in
{
  nixpkgs.overlays = overlays;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.meslo-lg
  ];

  # Search for packages:
  # https://search.nixos.org/packages?channel=unstable
  environment.systemPackages = with pkgs; [
    # Editors
    neovim

    # Shell stuff
    oh-my-posh
    zoxide
    fzf
    neofetch
    ffmpeg
    nmap
    inetutils

    # TUIs
    # vifm-full # not available for macOS
    ncdu
    scooter
    lazygit
    lazysql
    lazydocker

    # AI Agents
    claude-code
    goose-cli
    codex

    # Dev stuff
    yarn-berry
    deno
    bfg-repo-cleaner
    git-filter-repo
    mise # manages different versions of node, python, ...
  ];

  # Cross-platform Homebrew ohne Casks
  homebrew.brews = [
  ];
}
