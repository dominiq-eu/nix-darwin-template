#! /usr/bin/env bash

# We need to install a `nix` distribution. There are two possibilities:
# 
#   - Determinate NIX -- for a graphical installer
#   - lix -- for a community based nix distribution (https://lix.systems)
#

# Install lix distribution
curl -sSf -L https://install.lix.systems/lix | sh -s -- install
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# Prepare for nix-darwin setup
sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin

# Setup nix-darwin
sudo nix run nix-darwin --extra-experimental-features "nix-command flakes" -- switch --flake ~/.config/nix

# dot-update.sh
darwin-rebuild switch --flake ~/.config/nix

